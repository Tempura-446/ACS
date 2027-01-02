extends SceneTree
## godot --headless --path . -s tests/run.gd [-- bot [seed ...] | part I N | only NAME ...]

var failed := 0
var count := 0

func ok(cond: bool, what: String) -> void:
	count += 1
	if not cond:
		failed += 1
		printerr("FAIL  ", what)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("bot"):
		Bot.new().run(self, Array(args.slice(1)).map(func(a: String) -> int: return int(a)) if args.size() > 1 else [1, 2, 3])
		for s: String in Zh.missed: print("ENGLISH ", s.c_escape(), " => ", Zh.missed[s].c_escape())
	elif args.has("only"): for n: String in args.slice(1): call("test_" + n)
	else:
		# "part 0 4" runs every fourth test, so four of these side by side cover them all.
		var share: Array = [int(args[1]), int(args[2])] if args.size() == 3 and args[0] == "part" else [0, 1]
		var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
		for i in tests.size():
			if i % share[1] != share[0]: continue
			var from := Time.get_ticks_msec()
			call(tests[i])
			var took := (Time.get_ticks_msec() - from) / 1000.0
			if took > 8: print("  slow: %s %.1f s" % [tests[i], took])
	print("%d checks, %d failed" % [count, failed])
	quit(1 if failed else 0)

func eq(a: Variant, b: Variant, what: String) -> void: ok(a == b, "%s (%s, not %s)" % [what, a, b])

func game(s := 7) -> Dictionary: return Sim.new_game(s, "Test")

func put(g: Dictionary, type: String, mat := "timber") -> Dictionary:
	# Near the middle, as a player would build: a corner of the land is most of a day's walk away.
	var home := Wide.home(g).intersection(Rect2i(World.center(g) - Vector2i(24, 24), Vector2i(72, 72)))
	for y in range(home.position.y, home.end.y):
		for x in range(home.position.x, home.end.x):
			if World.place_problem(g, type, x, y) == "":
				var r := {"id": g.next_id, "type": type, "mat": mat, "x": x, "y": y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
				g.next_id += 1
				g.rooms.append(r)
				return r
	return {}

func test_chinese() -> void:
	Zh.turn(true)
	for k: String in Furnace.SIMPLES: ok(RegEx.create_from_string("[A-Za-z]").search(Zh.of(Furnace.SIMPLES[k].text)) == null, "Chinese for the words about %s" % k)
	Zh.turn(false)
	ok(Zh.of("Rice terrace") == "Rice terrace", "nothing is translated while the game is in English")
	Zh.on = true
	for x: Array in [["Rice terrace", "灵田"], ["Lin Heyu and Wei Anzhi have become close friends.", "林和玉与魏安之结为挚友。"], ["%s", "%s"],
			["Qi Refining 6 炼气六层", "炼气六层"], ["Strikes with water 水, guards with fire 火", "出手属水，护身属火"], ["09:00, Water", "巳时，水"], ["Middle grade spirit artifact 中品灵器. Takes 13% less damage.", "中品灵器。所受伤害少13%。"],
			["Heyu: to The Lynx Stair, 15 hours left", "和玉：前往猞猁梯，还剩7个半时辰"], ["Heyu found Anzhi alive at The Lynx Stair.", "和玉找到了安之，人还平安，就在猞猁梯。"],
			["Everyone's mood +6. Heyu loses 25% health.", "全宗心情+6。和玉气血-25%。"]]:
		eq(Zh.of(x[0]), x[1], "in Chinese")
	Zh.leave(["Peach Blossom Sect", "Bob"])
	ok(Zh.of("Bob is home from The Lynx Stair.").begins_with("Bob"), "a name somebody typed stays as it was typed")
	Zh.leave([])
	eq("".join(Zh.words("掌门，请坐。Hello there")), "掌门，请坐。Hello there", "cutting a line loses nothing")
	for w: String in Zh.words("「掌门，请坐。」"): ok(w[0] not in "，。」", "a line never begins with a closing mark")
	var hole := RegEx.create_from_string("%[-+0-9.]*[sdf]|\\{\\w+\\}")
	for l: String in FileAccess.get_file_as_string(Zh.FILE).split("\n", false):
		var en := l.get_slice("\t", 0)
		var zh := l.get_slice("\t", 1)
		var there := hole.search_all(en)
		var used := hole.search_all(zh)
		ok(l.count("\t") == 1, "one tab a line: " + l)
		ok(used.size() <= there.size() or zh.contains("{"), "nothing is asked for that is not there: " + l)
		for m: RegExMatch in used: if m.get_string()[0] == "{": ok(en.contains(m.get_string()), "a named part exists: " + l)
		for i in 9: if zh.contains(Zh.MARKS[i]): ok(i < there.size() and not zh.contains("%s"), "a numbered part exists: " + l)
	var t := Time.get_ticks_msec()
	Zh.of("They say nobody has ever, and of the for in on at by with, seen the like of it. Not here, and not there, and not in the hills of the west; nor by the river, where it was, they say, and is not.")
	ok(Time.get_ticks_msec() - t < 1000, "a text nobody has translated does not hold up the game")
	Zh.on = false

func test_pictures() -> void:
	for p: String in Pictures.problems(): ok(false, p)
	var known := Pictures.slots()
	for k: String in ["sprites/pine0", "people/hair0-1", "relics/snowless", "relics/dragonling-0", "beasts/fox-4", "buildings/kitchen", "buildings/kitchen-jade", "buildings/field-inside", "medals/arts", "icons/rice", "sites/lair"]: ok(known.has(k), "a picture can be made for " + k)
	# Everything we can own has been painted, and the page shows that picture.
	for n: String in ItemArt.names(): ok(ItemArt.picture(n) != null, "items/%s is painted" % n)
	for n: String in Pictures.ICONS: ok(Pictures.find("icons/" + n, Vector2i(24, 24)) != null, "icons/%s is painted" % n)
	for n: String in Fabao.THINGS: ok(Pictures.find("things/" + n, Vector2i(64, 64)) != null, "things/%s is painted" % n)
	for n: String in Furnace.SIMPLES.keys() + Data.ELS.map(func(e: String) -> String: return "core_" + e) + ["star"]: ok(Pictures.find("simples/" + n, Vector2i(32, 32)) != null, "simples/%s is painted" % n)
	for n: String in RelicArt.GLOW: if n not in RelicArt.FORMS.values(): ok(Pictures.find("relics/" + n, Vector2i(112, 112)) != null, "relics/%s is painted" % n)
	var g := game()
	for slot: String in ["weapon", "armor", "charm"]:
		for k: String in Data.GEAR[slot]:
			var it := Items.make(g, slot, k, 2)
			ok(ItemArt.texture(g, it) != null, "%s has a picture" % it.name)
	for t: Dictionary in Fabao.things(g):
		var woken := {"slot": "charm", "kind": Fabao.KIND, "el": t.el, "fab": {"key": "item" if t.has("item") else t.key, "form": t.get("was", "")}}
		ok(ItemArt.texture(g, woken) != null, "%s still looks like itself once it wakes" % t.name)
	var line := {}
	for o: Dictionary in Person.everyone(g): line[Portraits.resolved_file(Portraits.pick(o))] = true
	ok(line.size() == Person.everyone(g).size(), "and for those who were here first")
	for i in 9:
		var d := Person.create(g, Vector2(20, 20))
		var face := Portraits.resolved_file(Portraits.pick(d))
		ok(not line.has(face), "a new face for everybody")
		line[face] = true
		g.disciples.append(d)
	for e: Dictionary in [{"grown": 0}, {"grown": 9999}]: ok(known.has("beasts/dragon-%d" % Relics.grade_of(e)), "a great beast has a picture at every age")

## The world map: every place can be found under a finger however close one looks, and tells nothing it should not.
func test_world_map() -> void:
	var g := game()
	g.goal = 9
	var m := RegionMap.new()
	m.g = g
	m.size = RegionMap.SIZE
	for z: float in [1.0, 1.7, RegionMap.NEAR]:
		for s: Dictionary in g.region.sites:
			var at := Vector2(s.x, s.y)
			m.look_at_place(at, z)
			ok(Rect2(Vector2.ZERO, m.size).has_point(m.to_view(at)), "%s is in view at %.1f" % [s.name, z])
			ok(m.at_point(m.to_view(at)) == s.id, "and can be tapped")
			ok(m.to_world(m.to_view(at)).distance_to(at) < 0.01, "there and back")
		for corner: Vector2 in [Vector2.ZERO, RegionMap.SIZE]:
			m.look_at_place(corner, z)
			ok(m.to_view(Vector2.ZERO).x < 0.01 and m.to_view(RegionMap.SIZE).y > m.size.y - 0.01, "the view stays on the map")
	m.look_at_place(RegionMap.SIZE / 2, 1.0)
	var under := m.to_world(Vector2(100, 90))
	m._zoom_at(Vector2(100, 90), 1.8)
	ok(m.to_world(Vector2(100, 90)).distance_to(under) < 0.5, "what is under the fingers stays there")
	m.look_at_place(RegionMap.SIZE / 2, 1.0)
	m._zoom_at(Vector2(100, 90), 0.2)
	eq(m.zoom, 1.0, "no further out than the whole")
	var f := m.facts()
	eq(f.places.size(), g.region.sites.size(), "every place has its facts")
	for p: Dictionary in f.places:
		eq(p.size(), f.home.size(), "the same facts for each, home included")
		for k: String in p: ok(f.home.has(k), "home has " + k)
		if not p.known: ok(p.kind == "mist" and p.land == "" and p.owner == "" and p.label == "" and not p.town, "an unknown place keeps its secrets")
		else: ok(p.kind in Pictures.SITES and (p.land == "" or Lands.BIOMES.has(p.land)), "a kind that can be drawn: %s, %s" % [p.kind, p.land])
	var trip := {"id": 1, "site": 2, "stage": "out", "start": g.time - 10, "at": g.time + 10, "who": [], "aim": "journey"}
	g.region.trips.append(trip)
	ok(m.facts().roads.size() == 1 and is_equal_approx(m.facts().roads[0].at, 0.5), "half way there")
	trip.stage = "kept"
	ok(m.facts().roads.is_empty(), "prisoners are not on the road")
	# Fingers: a drag moves the map and chooses nothing, two fingers bring it closer, a tap chooses.
	var got := []
	m.chosen.connect(func(id: int) -> void: got.append(id))
	g.region.trips.clear()
	m.look_at_place(RegionMap.SIZE / 2, 2.0)
	var from := m.middle
	_finger(m, 0, Vector2(200, 200), true)
	_mouse(m, Vector2(200, 200), true)
	for i in 5: _drag(m, 0, Vector2(200 - i * 12, 200))
	_finger(m, 0, Vector2(152, 200), false)
	_mouse(m, Vector2(152, 200), false)
	ok(m.middle.x > from.x + 5 and got.is_empty(), "dragging moves the map and chooses nothing")
	m.look_at_place(RegionMap.SIZE / 2, 1.0)
	_finger(m, 0, Vector2(180, 200), true)
	_mouse(m, Vector2(180, 200), true)
	_finger(m, 1, Vector2(220, 200), true)
	_drag(m, 1, Vector2(270, 200))
	ok(m.zoom > 1.5, "two fingers bring it closer: %.2f" % m.zoom)
	_finger(m, 1, Vector2(270, 200), false)
	_finger(m, 0, Vector2(180, 200), false)
	_mouse(m, Vector2(180, 200), false)
	ok(got.is_empty(), "and choose nothing")
	var s: Dictionary = g.region.sites[3]
	m.look_at_place(Vector2(s.x, s.y), 2.0)
	_mouse(m, m.to_view(Vector2(s.x, s.y)), true)
	_mouse(m, m.to_view(Vector2(s.x, s.y)), false)
	eq(got, [3], "a tap chooses")
	m.free()

func _finger(m: RegionMap, i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = down
	m._gui_input(e)

func _drag(m: RegionMap, i: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at
	m._gui_input(e)

func _mouse(m: RegionMap, at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = at
	e.pressed = down
	m._gui_input(e)

func test_skies() -> void:
	var g := game()
	var seen := {}
	for i in 1200:
		g.time = i * Data.HOUR * 3 + 7
		var home := Skies.at(g, Region.HOME)
		eq(Skies.plain(g, Region.HOME), Sim.valley_sky(g), "the map and the valley agree on day %d" % int(g.time / Data.DAY))
		ok(home in ["", "rain", "snow"], "nothing else over the valley")
		for f: Dictionary in Skies.fronts(g): seen[f.kind] = seen.get(f.kind, 0) + 1
		if Cultivation.season(g)[0] != "Winter": ok(not Skies.fronts(g).any(func(f: Dictionary) -> bool: return f.kind == "snow"), "snow belongs to winter")
	eq(seen.size(), 4, "all four kinds of weather")
	var covered := 0
	for i in 400:
		g.time = i * 111
		for s: Dictionary in g.region.sites: if Skies.at(g, Vector2(s.x, s.y)): covered += 1
	var part := covered / float(400 * g.region.sites.size())
	ok(part > 0.05 and part < 0.4, "most of the land has an open sky most of the time: %.2f" % part)
	g.year.rain = g.time + 50
	eq(Skies.plain(g, Region.HOME), "rain", "a ritual's rain is on the map too")

func roads_game() -> Dictionary:
	var g := game()
	g.goal = 9
	g.time = 20 * Data.DAY
	g.next_raid = g.time + 9 * Data.DAY
	for i in 5: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	for s: Dictionary in g.region.sites: s.known = true
	return g

func _ids(g: Dictionary, n: int) -> Array: return g.disciples.slice(0, n).map(func(d: Dictionary) -> int: return d.id)

func test_afoot_life() -> void:
	var kinds := {}
	for s in [1, 2, 3]:
		var g := roads_game()
		g.afoot.rng = s * 999
		g.wars = [{"a": "iron", "b": "kite", "until": g.time + 99 * Data.DAY}]
		var luck: int = g.rng
		var ids: int = g.next_id
		for hour in 24 * 40:
			g.time += Data.HOUR
			if hour % 24 == 0: Afoot.daily(g)
			Afoot.hourly(g)
			for m: Dictionary in g.afoot.list:
				kinds[m.kind] = kinds.get(m.kind, 0) + 1
				if hour % 4: continue
				ok(m.at > m.start and Rect2(Vector2.ZERO, RegionMap.SIZE).grow(20).has_point(Afoot.pos(g, m)), "everybody is somewhere: %s" % m.kind)
				ok(Afoot.name_of(g, m) != "" and Afoot.line(g, m) != "", "and has a name")
			ok(g.afoot.list.size() < 12, "the roads are not crowded")
		eq(g.rng, luck, "the valley's luck is left alone")
		eq(g.next_id, ids, "and its numbers")
	for k: String in ["cart", "envoy", "army", "tide"]: ok(kinds.get(k, 0) > 20, "%s seen on the road" % k)
	# It survives being saved.
	var g := roads_game()
	Afoot.caravan(g, "reed")
	var back: Dictionary = str_to_var(var_to_str(g))
	eq(back.afoot, g.afoot, "saved and read")
	back.erase("afoot")
	Sim.upgrade(back)
	ok(back.afoot.list.is_empty(), "an old save has empty roads")

func test_afoot_meet() -> void:
	var g := roads_game()
	Afoot.caravan(g, "reed")
	var m: Dictionary = g.afoot.list[0]
	var spot := Afoot.intercept(g, g.disciples.slice(0, 2), m)
	ok(not spot.is_empty() and spot.hours * Data.HOUR <= m.at - g.time, "they can be met before they arrive")
	eq(Afoot.problem(g, [], m, "guard"), "Choose who goes", "somebody has to go")
	ok(Afoot.problem(g, _ids(g, 2), m, "rob") != "", "nobody robs a gift to themselves")
	g.time = m.at - 5 * Data.HOUR
	m.trouble = g.time + 22 * Data.HOUR
	ok(Afoot.danger(g, m, "guard") > 0, "bandits mean a fight")
	var held := Afoot.pos(g, m)
	g.time += Data.HOUR
	Afoot.hourly(g)
	ok(Afoot.pos(g, m).distance_to(held) < 0.01, "a stopped cart stands still")
	for d: Dictionary in g.disciples: d.stage = 5
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	var n: int = g.disciples.size()
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key.begins_with("beset")), "the desk says so")
	ok(Afoot.send(g, _ids(g, 2), m.id, "guard") and g.disciples.size() == n - 2, "two set out")
	ok(Afoot.problem(g, _ids(g, 1), m, "guard") == "A party is already on its way", "one party is enough")
	var rel: float = g.sects.reed.rel
	for i in 60:
		g.time += Data.HOUR
		Afoot.hourly(g)
		Region.hourly(g)
		g.event = {}
	ok(g.disciples.size() == n and g.region.trips.is_empty(), "home again")
	eq(g.afoot.met, 1, "they met")
	ok(g.sects.reed.rel != rel, "and the Reed Court heard")
	# Each way of meeting, won and lost.
	for case: Array in [["cart", "rob"], ["envoy", "greet"], ["army", "join"], ["army", "harry"], ["tide", "hunt"], ["cart", "guard"]]:
		for strong: bool in [true, false]:
			g = roads_game()
			var who := Afoot.add(g, case[0], Afoot.seat(g, "iron"), Afoot.seat(g, "kite"), {"sect": "" if case[0] == "tide" else "iron", "foe": "kite", "goods": {"ore": 6} if case[0] == "cart" else {}, "might": 0.01 if strong else 1e6, "beast": "Ash wolf", "way": [], "left": 0})
			if case == ["cart", "guard"]: who.trouble = g.time + 500
			g.sects.kite.power = 0.1 if strong else 1e6
			var t := {"id": 5, "party": [g.disciples.pop_back()], "site": 0, "stage": "out", "start": g.time - 100, "at": g.time, "loot": {}, "finds": [], "aim": "meet", "own": false, "well": true, "cargo": {}, "taking": 0.0, "road": false, "meet": {"id": who.id, "how": case[1], "x": 100.0, "y": 100.0, "name": "x"}}
			g.region.trips = [t]
			var said: int = g.log_n
			var before: float = g.sects.iron.rel
			g.afoot.rng = 4242
			Region.hourly(g)
			ok(t.stage == "back" and g.log_n > said, "%s: something came of it" % case[1])
			ok(g.sects.iron.rel != before or case[0] == "tide" or case[1] == "guard" and not t.well, "%s: the Iron Lotus noticed" % case[1])
			if strong and case[1] == "hunt" and t.well: ok(t.loot.hide == 6 and not g.afoot.list.has(who), "the herd is broken")
			if strong and case[1] == "rob" and t.well: ok(t.loot.ore == 6 and g.virtue < 0, "goods and shame")
			g.time = t.at
			Region.hourly(g)
			ok(g.region.trips.is_empty(), "%s: and home" % case[1])

func test_afoot_raid() -> void:
	var g := roads_game()
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.next_raid = g.time + 2 * Data.DAY
	Afoot.hourly(g)
	ok(g.afoot.list.is_empty(), "nobody has seen them yet")
	g.foretold = true
	Afoot.hourly(g)
	ok(g.afoot.list.size() == 1 and g.afoot.list[0].kind == "raid" and g.afoot.list[0].at == g.next_raid, "now they are on the map")
	var m: Dictionary = g.afoot.list[0]
	g.next_raid += Data.DAY / 2
	Afoot.hourly(g)
	eq(m.at, g.next_raid, "and keep in step with the calendar")
	Afoot._side(g, m, "harry", true, "Somebody")
	eq(g.trap, g.next_raid, "a harried band arrives weaker")
	g.raiding = true
	Afoot.hourly(g)
	ok(g.afoot.list.is_empty(), "and is gone from the road when it is here")
	g.raiding = false
	g.foretold = false
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
	s.owner = "us"
	s.threat = {"sect": "iron", "until": g.time + 3 * Data.DAY}
	Afoot.hourly(g)
	ok(g.afoot.list.size() == 1 and g.afoot.list[0].to == s.id, "a march on our land is on the map")
	Afoot._side(g, g.afoot.list[0], "harry", true, "Somebody")
	ok(s.threat.is_empty() and s.owner == "us", "and can be stopped on the way")

func test_afoot_tide() -> void:
	var g := roads_game()
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0]
	s.owner = "us"
	var rice: float = g.stock.rice
	Region.daily(g)
	ok(g.stock.rice > rice, "our village sends rice")
	Afoot._trample(g, {"kind": "tide", "might": 5.0, "id": 1}, s)
	ok(Afoot.hurt(g, s), "the beasts went through it")
	rice = g.stock.rice
	Region.daily(g)
	eq(g.stock.rice, rice, "and it has nothing to send")
	g.stock.rice = 50
	g.stock.wood = 50
	ok(Afoot.aid(g, s) and not Afoot.hurt(g, s) and g.stock.rice == 38 and g.virtue > 0, "help puts it back on its feet")
	ok(not Afoot.aid(g, s), "once")

## The roads of the world on the map: who is shown can be tapped, and places can still be.
func test_afoot_map() -> void:
	var g := roads_game()
	g.wars = [{"a": "iron", "b": "kite", "until": g.time + 99 * Data.DAY}]
	var m := RegionMap.new()
	m.g = g
	m.size = RegionMap.SIZE
	for day in 25:
		Afoot.daily(g)
		for i in 24:
			g.time += Data.HOUR
			Afoot.hourly(g)
		for s: Dictionary in g.region.sites: ok(m.at_point(m.to_view(Vector2(s.x, s.y))) == s.id and m.mover_at(m.to_view(Vector2(s.x, s.y))) < 0, "a place wins over whoever passes it")
		var f := m.facts()
		eq(f.movers.size(), Afoot.all_seen(g).size(), "all who are seen are shown")
		for x: Dictionary in f.movers:
			var place := m.at_point(m.to_view(x.at))
			ok(m.mover_at(m.to_view(x.at)) >= 0 or place >= 0 and Lands.spot(g, place).distance_to(x.at) < 0.5, "and can be tapped")
	m.free()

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

## Mountain behind, water in front: what a new valley promises on every seed.
func test_valley_shape() -> void:
	for s in 25:
		var g := game(s * 7 + 1)
		var c := World.center(g)
		eq(g.shape, 2, "a new valley knows its shape")
		var halls := 0
		var sites := 0
		for y in range(c.y - 10, c.y + 9): for x in range(c.x - 12, c.x + 11): if World.place_problem(g, "dorm", x, y) == "":
			sites += 1
			var why: Array = FengShui.score(g, {"type": "hall", "mat": "timber", "x": x, "y": y}).why.map(func(w: Array) -> String: return w[0])
			halls += int(why.has("Mountain at its back (north)")) + int(why.has("Water at its front (south)"))
		ok(sites >= 250, "seed %d has room to build near home: %d" % [s, sites])
		ok(halls >= 40, "seed %d has a ridge and a river within reach: %d" % [s, halls])
		var roads := 0
		var short := 0
		for a in 16:
			var best := 999
			for far in [15, 16, 17, 18]:
				var p := Vector2i((Vector2(c) + Vector2.from_angle(a * TAU / 16) * far).round())
				if World.reachable(g, p.x, p.y): best = mini(best, World.path(g, p, c).size())
			roads += int(best < 999)
			short += int(best <= 28)
		ok(roads >= 8 and short >= roads * 0.6, "seed %d can be reached from most sides: %d of %d" % [s, short, roads])
		for y in range(c.y, c.y + 25): ok(World.reachable(g, c.x, y), "the road south is open, seed %d at %d" % [s, y])
		ok(World.reachable(g, c.x, 24) or range(10, 28).any(func(y: int) -> bool: return World.reachable(g, c.x, y)), "there is land behind the ridge, seed %d" % s)

func test_raiders_find_a_road() -> void:
	for s in 24:
		var g := staffed(s + 1, 4, 3)
		g.time = 20 * Data.DAY
		g.raids = 2
		g.raid_kind = "rival"
		g.raid_sect = "iron"
		g.plan = "flank" if s % 2 else ""
		g.next_raid = g.time
		Sim.step(g)
		ok(not g.enemies.is_empty(), "they came")
		for e: Dictionary in g.enemies:
			var at := Vector2i(e.pos.round())
			ok(World.path(g, e.pos, World.center(g)).size() <= 36 and Vector2(at - World.center(g)).length() > 8, "nobody has to walk round the mountain, seed %d: %d" % [s, World.path(g, e.pos, World.center(g)).size()])

func test_works() -> void:
	var g := staffed(3, 3, 4)
	var r := put(g, "hall")
	for res: String in g.stock: g.stock[res] = 200
	g.goal = Works.GOAL[2] - 1
	ok(Works.problem(g, r).begins_with("Not before"), "grades come later on the path")
	g.goal = Works.GOAL[2]
	eq(Works.problem(g, r), "Build the great hall first", "the great hall leads the way")
	var seat := put(g, "great")
	ok("great hall" in Works.problem(g, r) and Works.problem(g, seat) == "", "it is raised before the others")
	seat.grade = 2
	var before: Dictionary = g.stock.duplicate()
	var power := FengShui.power(g, r)
	var d: Dictionary = g.disciples[0]
	var qi := Cultivation.qi_rate(g, d, r)
	ok(Works.begin(g, r.id), "the work begins")
	ok(r.done and Works.wanted(r) and g.stock.spirit < before.spirit, "it stays in use, is paid for and wants builders")
	ok(not Works.begin(g, r.id), "not twice")
	Works.stop(g, r.id)
	eq(g.stock, before, "stopping gives everything back")
	Works.begin(g, r.id)
	r.up = 0.98
	d.pos = Vector2(r.x, r.y + 1)
	for i in 400:
		if d.task.get("kind", "") != "build": d.task = {"kind": "build", "pos": Vector2i(r.x, r.y + 1), "left": 60, "path": [], "room": r.id}
		Brain._work(g, d)
		if Works.grade(r) == 2: break
	eq(Works.grade(r), 2, "builders raise it")
	ok(not r.has("up") and not Works.wanted(r), "and then go away")
	ok(FengShui.power(g, r) > power and Cultivation.qi_rate(g, d, r) > qi, "a better hall serves better")
	eq(Works.seats(r), Data.ROOMS.hall.cap + 1, "and seats one more")
	ok(Works.problem(g, r).begins_with("Not before"), "the highest grade comes later still")
	g.goal = Works.GOAL[3]
	ok("great hall" in Works.problem(g, r), "but nothing stands above the great hall")
	seat.grade = 3
	eq(Works.problem(g, r), "", "and then it may be done")
	r.grade = 3
	eq(Works.problem(g, r), "There is no higher grade", "three are all there are")
	var paid := Works.spent(r)
	ok(Sim.refund(r).spirit == (Sim.room_cost("hall", "timber").get("spirit", 0) + paid.spirit) / 2, "half of it all comes back")
	for type: String in Data.ROOMS:
		if not Works.GIVES.has(type): continue
		for n in [2, 3]:
			ok(Works.gains(type, n).size() >= 2, "%s gains something" % type)
			for t: String in Works.gains(type, n): ok(not t.contains("%d"), t)
	# Rooms that hold people and beasts hold more.
	var a := [Events.beds(g), Beasts.room_for(g), Captives.room_left(g), Outer.most(g)]
	for type: String in ["dorm", "den", "cell", "outer"]: put(g, type)
	var b := [Events.beds(g), Beasts.room_for(g), Captives.room_left(g), Outer.most(g)]
	for x: Dictionary in g.rooms: x.grade = 3
	var c := [Events.beds(g), Beasts.room_for(g), Captives.room_left(g), Outer.most(g)]
	for i in 4: ok(a[i] <= b[i] and b[i] < c[i], "more room in better rooms: %s %s %s" % [a, b, c])
	eq(JSON.stringify(g).length() > 0, true, "it can be written down")

func test_great_hall() -> void:
	var g := staffed(5, 6, 4)
	g.time = 20 * Data.DAY + 9 * Data.HOUR
	for res: String in g.stock: g.stock[res] = 300
	eq(Court.problem(g), "Needs a great hall", "court needs a hall")
	var fame: int = g.fame
	var r := put(g, "great")
	# On level ground near the middle, where people can walk to it.
	var c := Vector2(World.center(g))
	var spot := Vector2i(-99, -99)
	for y in range(1, g.h - 5): for x in range(1, g.w - 6):
		if World.place_problem(g, "great", x, y, r.id) == "" and World.path(g, c, Vector2i(x + 2, y + 2)) and Vector2(x, y).distance_to(c) < Vector2(spot).distance_to(c): spot = Vector2i(x, y)
	r.x = spot.x
	r.y = spot.y
	ok(Sim.build_problem(g, "great", "timber", 1, 1) == "A sect has only one great hall", "there is only one")
	Court.hourly(g)
	Court.hourly(g)
	eq(g.fame, fame + Court.FAME[1], "it is talked about once")
	r.grade = 3
	Court.hourly(g)
	eq(g.fame, fame + Court.FAME[1] + Court.FAME[2] + Court.FAME[3], "and again when it is raised")
	g.raid_warned = true
	for d: Dictionary in g.disciples:
		d.food = 100.0
		d.rest = 100.0
		d.hp = Person.max_hp(d)
	# A talk: everyone comes by themselves and listens.
	eq(Court.problem(g), "", "the hall is ready by day")
	ok(Court.begin(g, "talk") and not Court.begin(g, "talk"), "one audience at a time")
	var insight: float = g.disciples[0].insight
	for i in (Court.LONG + Court.LATE + 1) * Data.HOUR:
		if g.event: g.event = {}
		Sim.step(g)
		if not g.court.on: break
	ok(g.court.on.is_empty() and g.court.held == 1, "it ends by itself")
	ok(g.disciples.filter(func(d: Dictionary) -> bool: return d.get("heard", 0) > g.time).size() >= 4, "most of them were there")
	ok(g.disciples[0].insight > insight, "and learned something")
	ok(Cultivation.qi_reasons(g, g.disciples[0], {}).any(func(x: Array) -> bool: return x[1] == Court.TALK[3]), "Qi comes faster for a day")
	ok(Court.problem(g).begins_with("Again in"), "and not again at once")
	# The rest, with everybody in place.
	var at := func(kind: String, a := -1, b := -1, rule := "") -> bool:
		g.court.next = 0
		g.court.on = {}
		g.time = int(g.time / Data.DAY) * Data.DAY + 9 * Data.HOUR
		for d: Dictionary in g.disciples: d.task = {}
		if not Court.begin(g, kind, a, b, rule): return false
		for d: Dictionary in g.disciples: d.pos = Vector2(r.x + 1, r.y + 1)
		Court._close(g)
		return g.court.next > g.time
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	var loyal: float = a.loyal
	ok(at.call("praise", a.id) and (a.loyal > loyal or a.loyal >= 100), "praise is heard")
	ok(not at.call("praise", 987654), "nobody is not praised")
	a.bonds[b.id] = -60.0
	b.bonds[a.id] = -60.0
	a.feud = b.id
	b.feud = a.id
	eq(Court.quarrels(g)[0].slice(0, 2).map(func(d: Dictionary) -> int: return d.id), [mini(a.id, b.id), maxi(a.id, b.id)], "the worst quarrel comes first")
	ok(at.call("settle", a.id, b.id) and a.bonds[b.id] > -40 and a.feud < 0 and b.feud < 0, "a quarrel is settled")
	var blow := Person.attack(a)
	var pace := Person.work_speed(a, "build")
	ok(at.call("rule", -1, -1, "blade") and Person.attack(a) > blow, "a rule changes how they fight")
	ok(not at.call("rule", -1, -1, "blade"), "the same rule is not given twice")
	ok(at.call("rule", -1, -1, "early") and Person.work_speed(a, "build") > pace and is_equal_approx(Person.attack(a), blow), "a new one takes the place of the old")
	ok(at.call("rule") and is_equal_approx(Person.work_speed(a, "build"), pace), "and it can be lifted")
	# On show, and brought down.
	var mood := Person.mood_target(a)
	var it: String = Relics.with(g, "rumour")[0] if Relics.with(g, "rumour") else Relics.LEGEND.keys()[0]
	var thing := {"id": 9100, "slot": "charm", "kind": "x", "name": "A thing", "tier": 4, "unique": it}
	g.vault.append(thing)
	Court.hang(g, it)
	ok(Court.hung(g) == thing and Person.mood_reasons(a).any(func(x: Array) -> bool: return x[1] == Court.HUNG), "a treasure on show lifts everyone")
	g.vault.erase(thing)
	Court.hourly(g)
	ok(Court.hung(g).is_empty() and is_equal_approx(Person.mood_target(a), mood), "until it is taken away")
	g.raid_kind = "siege"
	eq(Combat._mark(g, {"aim": "rooms", "pos": Vector2(1, 1)}), Vector2i(r.x + 1, r.y + 1), "a siege goes for the hall")
	r.done = false
	Court.wrecked(g)
	ok(Person.mood_reasons(a).any(func(x: Array) -> bool: return x[1] == Court.RUIN), "losing it hurts")
	eq(Sim.build_problem(g, "great", "timber", 1, 1), "A sect has only one great hall", "it is rebuilt, not built twice")
	r.done = true
	Court.hourly(g)
	ok(not g.court.ruin and not Person.mood_reasons(a).any(func(x: Array) -> bool: return x[1] == Court.RUIN), "until it stands again")
	var rel: float = g.sects.iron.rel
	Sects.change(g, "iron", 10, "x")
	ok(is_equal_approx(g.sects.iron.rel, rel + 11.5), "guests think better of us")
	# Older saves.
	g.erase("court")
	Sim.upgrade(g)
	ok(g.court.on.is_empty() and Court.problem(g) != "x", "an older save gets one too")

## A sect with a great hall in reach of everyone, and pillars around it.
func _guarded(seed_: int, stage := 5) -> Dictionary:
	var g := staffed(seed_, 6, stage)
	for res: String in g.stock: g.stock[res] = 400
	g.time = 20 * Data.DAY + 9 * Data.HOUR
	var r := put(g, "great")
	var c := Vector2(World.center(g))
	var spot := Vector2i(-99, -99)
	for y in range(1, g.h - 5): for x in range(1, g.w - 6):
		if World.place_problem(g, "great", x, y, r.id) == "" and World.path(g, c, Vector2i(x + 2, y + 2)) and Vector2(x, y).distance_to(c) < Vector2(spot).distance_to(c): spot = Vector2i(x, y)
	r.x = spot.x
	r.y = spot.y
	return g

func _ring(g: Dictionary, n := 5, wide := 9.0) -> void:
	for i in n:
		var want := Aegis.heart(g) + Vector2.from_angle(i * TAU / n) * wide
		var best := Vector2i(-99, -99)
		for y in g.h: for x in g.w: if Vector2(x, y).distance_to(want) < Vector2(best).distance_to(want) and Aegis.problem(g, Vector2i(x, y)) == "": best = Vector2i(x, y)
		if best.x >= 0: Sim.paint(g, "pillar", [best] as Array[Vector2i])

func test_great_formation() -> void:
	var g := _guarded(5)
	eq(Aegis.raise_problem(g), "The heart has to be laid first", "nothing without a heart")
	eq(Aegis.problem(g, World.center(g)), "The heart has to be laid first", "and no pillars either")
	ok(Aegis.lay(g) and not Aegis.lay(g), "the heart is laid once")
	eq(Aegis.raise_problem(g), "It needs three standing pillars", "it needs pillars")
	_ring(g)
	eq(g.aegis.pillars.size(), 5, "five pillars stand")
	ok(Aegis.problem(g, World.center(g)).begins_with("The hall can feed"), "and no more than the hall can feed")
	var x: Dictionary = g.aegis.pillars[0]
	ok(World.place_problem(g, "cell", x.x, x.y) == "A formation pillar stands here", "no building on a pillar")
	eq(Aegis.why_not(g), "", "the hall stands inside")
	ok(Aegis.inside(g, Aegis.heart(g)) and not Aegis.inside(g, Vector2(0, 0)), "it has an inside")
	g.aegis.power = 1.0
	var spirit: float = g.stock.spirit
	var bill := Aegis.price(g)
	ok(Aegis.raise(g) and g.stock.spirit == spirit - bill, "raising it costs stones")
	# An enemy before it.
	g.raiding = true
	g.raid_ends = g.time + 9 * Data.DAY
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	var pts := Aegis.shape(g)
	var rim := (pts[0] + pts[1]) / 2.0
	var away := (rim - Aegis.heart(g)).normalized()
	var foe := func(at: Vector2) -> Dictionary: return {"id": g.next_id + g.enemies.size() + 1, "kind": "Iron Lotus blade", "el": "metal", "pos": at, "hp": 500.0, "max_hp": 500.0, "atk": 20.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}}
	var e: Dictionary = foe.call(rim + away * 0.4)
	g.enemies = [e]
	for d: Dictionary in g.disciples: d.pos = Aegis.heart(g)
	e.path = [Vector2i(Aegis.heart(g))]
	var full: float = g.aegis.power
	ok(Aegis.stops(g, e, g.disciples[0]) and g.aegis.power < full, "they beat at the light")
	ok(not Aegis.stops(g, foe.call(Aegis.heart(g)), g.disciples[0]), "whoever is inside is not held")
	ok(not Aegis.stops(g, foe.call(Vector2(0, 0)), g.disciples[0]), "nor whoever is still far off")
	full = g.aegis.power
	ok(Aegis.takes(g, e.pos, Aegis.heart(g), 50.0) and g.aegis.power < full and not Aegis.takes(g, Aegis.heart(g), Aegis.heart(g), 50.0), "it takes blows from outside")
	# Striking back.
	full = e.hp
	ok(Aegis.strike(g) and e.hp < full and Aegis.back_problem(g) == "Gathering again", "it strikes back, and not twice")
	# Somebody holds it up.
	var d: Dictionary = g.disciples[0]
	g.battle.stations[d.id] = "heart"
	ok(Aegis.holds(g, d) and not Combat.wants_to_fight(g, d), "whoever holds it does not fight")
	d.qi = Cultivation.need(d) * 0.5
	var qi: float = d.qi
	g.aegis.power = 0.5
	e.pos = Vector2(1, 1)
	for i in 120: Aegis.uphold(g, d)
	ok(g.aegis.power > 0.5 and d.qi < qi, "their Qi goes into it")
	# A pillar comes down.
	var weak := Aegis.weakest(g)
	ok(weak >= 0, "one pillar matters most")
	var area := Aegis.area(Aegis.shape(g))
	e.merge({"aim": "pillar", "pillar": weak, "pos": Aegis.where(Aegis.by_id(g, weak)), "cool": 0}, true)
	Aegis._pull(g, Aegis.by_id(g, weak), 999.0)
	ok(Aegis.broken(g).size() == 1 and Aegis.area(Aegis.shape(g)) < area and e.aim == "people", "without it the formation is smaller")
	ok(not Aegis.mend(g), "nobody mends while they are here")
	# It breaks.
	Aegis.wear(g, 99999.0)
	ok(not g.aegis.up and Aegis.raise_problem(g) != "" and not Aegis.holds(g, d), "worn out, it is gone")
	g.enemies = []
	g.raiding = false
	ok(Aegis.mend(g) and Aegis.broken(g).is_empty(), "a pillar can be mended")
	g.time = g.aegis.crack + 1
	g.aegis.power = 0.0
	for i in 30: Aegis.hourly(g)
	ok(g.aegis.power >= 0.99, "it fills again")
	# In peace.
	g.aegis.stay = true
	Aegis.hourly(g)
	ok(g.aegis.up and Aegis.up(g), "told to stay, it stays")
	g.disciples[1].pos = Aegis.heart(g)
	ok(Cultivation.qi_reasons(g, g.disciples[1], {}).any(func(r: Array) -> bool: return r[0] == "Under the great formation"), "Qi is thicker under it")
	g.band = {"kind": "thief", "seen": false, "next": 0, "waves": 0}
	g.raiding = true
	var t: Dictionary = foe.call(rim + away * 0.4)
	t.merge({"kind": "Thief", "aim": "stores", "path": [Vector2i(Aegis.heart(g))]}, true)
	g.enemies = [t]
	Aegis.stops(g, t, {})
	ok(t.aim == "away" and g.band.seen, "a thief who touches it runs")
	g.enemies = []
	g.raiding = false
	g.aegis.stay = false
	Aegis.hourly(g)
	ok(not g.aegis.up, "it is let down when the danger is over")
	eq(Aegis.known(g, "iron"), 0.0, "nobody has seen it")
	Aegis.told(g, "iron")
	eq(Aegis.known(g, "iron"), 1.0, "until somebody tells them")
	Aegis.remove(g, g.aegis.pillars[0])
	eq(g.aegis.pillars.size(), 4, "a pillar can be taken up")
	g.erase("aegis")
	Sim.upgrade(g)
	ok(not g.aegis.laid, "an older save starts without one")

func _bless(g: Dictionary) -> void:
	for k: String in Furnace.SIMPLES: g.simples[k] = 9
	for el: String in Data.ELS: g.cores[el] = 9
	g.charts.jade = 9
	g.charts.sand = 9
	for res: String in g.stock: g.stock[res] = 900

func test_formation_charts() -> void:
	# Every world holds its own.
	var pools := {}
	for s in 12:
		var g := staffed(s + 1, 5, 3)
		pools[str(g.charts.pool)] = true
		for t in 5: eq(g.charts.pool.filter(func(k: String) -> bool: return Charts.KINDS[k].tier == t).size(), Charts.HOLDS[t], "so many of tier %d" % t)
		eq(staffed(s + 1, 5, 3).charts.pool, g.charts.pool, "the same world, the same charts")
	ok(pools.size() >= 6, "worlds differ")
	var g := _guarded(5)
	eq(Charts.now(g), {}, "nothing is laid")
	ok(Aegis.lay(g) and g.charts.now == "plain", "the plain one comes first")
	# Harder places give higher tiers.
	var mean := {}
	for way: String in ["pedlar", "captain", "realm", "thunder"]:
		var sum := 0.0
		for i in 200: sum += Charts.tier(Charts._roll(g, way, []))
		mean[way] = sum / 200
	ok(mean.pedlar < mean.captain and mean.captain < mean.realm and mean.realm < mean.thunder, "the harder the way, the higher the tier: %s" % mean)
	# One out of three.
	ok(Charts.find(g, "captain") and g.charts.offers.size() == 1, "charts come to light")
	var o: Dictionary = g.charts.offers[0]
	eq(o.picks.map(func(c: Dictionary) -> String: return c.kind).reduce(func(a: Dictionary, k: String) -> Dictionary: return a.merged({k: true}), {}).size(), 3, "three different ones")
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "chart%d" % o.id), "it is on the desk")
	ok(Charts.take(g, o.id, 1) and g.charts.known.size() == 2 and g.charts.offers.is_empty() and not Charts.take(g, o.id, 0), "one is kept, once")
	Charts.find(g, "captain")
	ok(not g.charts.offers[0].picks.any(func(c: Dictionary) -> bool: return c.kind == g.charts.known[1].kind), "nothing we already hold")
	Charts.take(g, g.charts.offers[0].id, -1)
	Charts.take(g, -1, 0)
	eq(g.charts.scraps, 2, "or all of them are cut up")
	g.charts.scraps = 4
	ok(Charts.piece(g) and g.charts.scraps == 0 and g.charts.offers.size() == 1 and not Charts.piece(g), "four scraps make a chart")
	g.charts.offers = []
	# Luck owes more to those it has passed over.
	var found: int = g.charts.found
	for i in 60:
		Charts.hook(g, "trip")
		g.charts.offers = []
	ok(g.charts.found > found + 3 and g.charts.jade > 0, "roads give charts and jade")
	# Bills grow.
	g.charts.known = [Charts._plain()]
	g.charts.pool = Charts.KINDS.keys()
	var last := 0
	for k: String in ["plain", "mist", "swords", "dragon", "void"]:
		if k != "plain": g.charts.known.append(Charts.copy(g, k))
		var c := Charts.of(g, k)
		var bill: int = c.bill.res.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		ok(bill > last, "%s wants more" % k)
		last = bill
		ok(c.bill.herbs.keys().all(func(h: String) -> bool: return Furnace.SIMPLES.has(h)), "of things that exist")
	var c := Charts.of(g, "swords")
	c.quirk = ""
	g.simples = {}
	g.charts.jade = 0
	g.cores = {}
	eq(Charts.lay_problem(g, c), "Something is still missing", "without its materials it stays a drawing")
	_bless(g)
	eq(Charts.lay_problem(g, c), "", "with them it can be tried")
	ok(Charts.odds(g, c) < 100 and Charts.odds(g, Charts.of(g, "void")) < Charts.odds(g, c), "the higher the harder")
	eq(Charts.lay_problem(g, Charts.of(g, "void")), "Needs a great hall of grade 3", "and the greatest want a great hall that is great")
	# Jade stands in for what cannot be found.
	g.simples = {}
	g.charts.jade = Charts.gaps(g, c) - 1
	ok(Charts.lay_problem(g, c) != "", "too little jade")
	g.charts.jade += 1
	eq(Charts.lay_problem(g, c), "", "enough jade for what is missing")
	var held: int = g.charts.jade
	Charts._pay(g, c, 0.5)
	eq(g.charts.jade, held, "jade survives a failure")
	_bless(g)
	g.simples = {}
	held = g.charts.jade
	Charts._pay(g, c, 1.0)
	ok(g.charts.jade < held and g.simples.values().all(func(n: int) -> bool: return n >= 0), "and is spent when it holds")
	_bless(g)
	var fails := 0
	var before := Charts.odds(g, c)
	while g.charts.now != "swords" and fails < 40:
		_bless(g)
		var ore: float = g.stock.ore
		if Charts.lay(g, "swords") == "failed":
			fails += 1
			ok(g.stock.ore < ore and g.charts.now == "plain" and Charts.odds(g, c) > before, "a failure burns half and teaches")
	eq(g.charts.now, "swords", "in the end it lies there")
	ok(c.drawn and Charts.wants(g, c).size() == 1, "laying it again wants only spirit stones")
	ok(Charts.lay(g, "plain") != "" and Charts.lay(g, "swords") != "" and g.charts.now == "swords", "one can go back and forth")
	# It matters.
	_ring(g)
	ok(Aegis.reasons(g).any(func(r: Array) -> bool: return r[0] == Charts.KINDS.swords.name and r[1] > 0), "it bears more")
	g.aegis.power = 1.0
	ok(Aegis.raise(g), "up")
	g.raiding = true
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	var pts := Aegis.shape(g)
	var rim := (pts[0] + pts[1]) / 2.0
	var at := rim + (rim - Aegis.heart(g)).normalized() * 0.4
	var foe := func() -> Dictionary: return {"id": 9000 + Rng.i(g, 0, 99999), "kind": "Iron Lotus blade", "el": "metal", "pos": at, "hp": 500.0, "max_hp": 500.0, "atk": 20.0, "human": true, "path": [Vector2i(Aegis.heart(g))], "cool": 0, "aim": "people", "loot": {}}
	for d: Dictionary in g.disciples: d.pos = Aegis.heart(g)
	var acts := func(kind: String) -> Dictionary:
		g.charts.now = kind
		if Charts.of(g, kind).is_empty(): g.charts.known.append(Charts.copy(g, kind))
		Charts.of(g, kind).merge({"quirk": "", "whole": 1, "fine": false}, true)
		var e: Dictionary = foe.call()
		g.enemies = [e]
		g.aegis.merge({"up": true, "power": 1.0, "next": 0}, true)
		return e
	for k: String in ["swords", "flame", "thunder", "void"]:
		var e: Dictionary = acts.call(k)
		g.time = 30 * Data.DAY + 12 * Data.HOUR
		Charts.step(g)
		ok(e.hp < 500, "%s strikes by itself" % k)
	var e: Dictionary = acts.call("ridge")
	e.hp = 500.0
	Charts.step(g)
	eq(e.hp, 500.0, "others do not")
	e = acts.call("mirror")
	ok(Aegis.stops(g, e, g.disciples[0]) and e.hp < 500, "the mirror gives blows back")
	e = acts.call("mist")
	Aegis.stops(g, e, g.disciples[0])
	eq(e.cool, 18, "in the mist they strike less often")
	acts.call("wheel")
	ok(Charts.soften(g, "metal") < 1 and Charts.soften(g, "") == 1.0, "elements turn aside")
	acts.call("stars")
	g.time = 30 * Data.DAY + 12 * Data.HOUR
	eq(Charts.soften(g, ""), 1.0, "no stars by day")
	g.time += 10 * Data.HOUR
	eq(Charts.soften(g, ""), 0.5, "stars by night")
	acts.call("dragon")
	eq(Aegis.rent(g), 0, "the mountain feeds it")
	acts.call("ridge")
	var x: Dictionary = g.aegis.pillars[0]
	e = foe.call()
	e.merge({"aim": "pillar", "pillar": x.id, "pos": Aegis.where(x)}, true)
	Aegis.stops(g, e, {})
	ok(is_equal_approx(Aegis.HOLD - x.hold, 4.5), "its pillars bear twice as much")
	acts.call("primal")
	Aegis.wear(g, 1e6)
	ok(g.aegis.up and g.aegis.power == 0.5, "it closes again")
	Aegis.wear(g, 1e6)
	ok(not g.aegis.up, "once")
	g.enemies = []
	g.raiding = false
	Aegis.over(g)
	ok(g.charts.again, "and again in the next raid")
	# Friends and sellers.
	var s: String = g.sects.keys()[0]
	g.sects[s].merge({"rel": 10.0, "ally": false}, true)
	ok(Charts.ask_problem(g, s) != "" and not Charts.ask(g, s), "strangers are not asked")
	g.sects[s].rel = 95.0
	g.charts.known = [Charts._plain()]
	g.charts.now = "plain"
	ok(Charts.ask(g, s) and Charts.ask_problem(g, s) != "", "friends are, and not twice")
	g.charts.offers = []
	for i in 80:
		Charts.daily(g)
		if g.charts.ware: break
	ok(not g.charts.ware.is_empty(), "a seller comes by")
	g.stock.spirit = 0
	ok(not Charts.buy(g), "no stones, no chart")
	g.stock.spirit = 900
	ok(Charts.buy(g) and g.charts.ware.is_empty() and g.stock.spirit < 900, "bought")
	# Sellers hear what we are looking for.
	g.charts.known.append(Charts.copy(g, "void"))
	g.simples = {}
	g.cores = {}
	var sold := {}
	for i in 60:
		var w := Charts._ware(g)
		sold[w.get("what", "")] = true
		g.charts.ware = w
		if w and w.what == "core":
			g.stock.spirit = 99
			ok(Charts.buy(g) and g.cores.get(w.key, 0) > 0 and g.stock.spirit == 99 - w.price, "a core is bought")
			g.cores = {}
	ok(sold.has("herb") and sold.has("core"), "what we need finds its way to us")
	# Older saves.
	g.erase("charts")
	Sim.upgrade(g)
	ok(g.charts.now == "plain" and g.charts.known.size() == 1, "an older formation is the plain one")

## Whole raids against it: they have to get through first, and in the end they do or they leave.
func test_raid_on_the_formation() -> void:
	var stood := 0
	for s in [3, 5, 7]:
		var g := _guarded(s, 4)
		Aegis.lay(g)
		_ring(g)
		g.aegis.power = 1.0
		g.hard = 1
		g.raids = 3
		g.raid_kind = "rival"
		g.raid_sect = "iron"
		g.next_raid = g.time
		var first := -1
		var lowest := 1.0
		for i in 30 * Data.HOUR:
			if g.event: g.event = {}
			Sim.step(g)
			if g.aegis.up and first < 0: first = i
			lowest = minf(lowest, g.aegis.power)
			if i > 40 and not g.raiding: break
		ok(first >= 0, "it goes up with the alarm")
		ok(not g.raiding, "the raid ends")
		stood += int(lowest < 0.95)
	# Often their captain falls before they reach a pillar: of eleven valleys it was strained in three to five.
	ok(stood >= 1, "and they had to work for it")

func test_discipline_hall() -> void:
	var g := _guarded(6, 4)
	eq(Justice.task(g), {}, "no hall, no case work")
	var r := put(g, "law")
	ok(Justice.open(g), "the hall is open")
	for d: Dictionary in g.disciples: d.loyal = 40.0
	var spirit: float = g.stock.spirit
	var c := Justice.accuse(g, "theft")
	ok(c and c.loss > 0 and g.stock.spirit == spirit - c.loss, "something is missing, and somebody is accused")
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "case%d" % c.id), "it is on the desk")
	ok(Justice.hear(g, c) and not Justice.hear(g, c), "the master asks once a day")
	eq(Justice.task(g).get("kind", ""), "probe", "there is work for an arbiter")
	# The truth comes out the more they look, on average.
	var right := 0
	for i in 40:
		var guilty := i % 2 == 0
		var k := {"id": 90000 + i, "name": "Somebody", "kind": "rule", "who": g.disciples[0].id, "real": g.disciples[0].id if guilty else -5, "harmed": -1, "loss": 0, "sect": "", "sure": 50.0, "clues": [], "at": g.time, "heard": 0}
		for j in 5: Justice.probe(g, k, g.disciples[1], 9.0)
		right += int((k.sure > 50) == guilty)
	ok(right >= 32, "looking into it finds the truth, %d of 40" % right)
	# Sentences.
	var on := func(kind: String, guilty: bool, how: String) -> Dictionary:
		var d: Dictionary = g.disciples[0]
		d.loyal = 50.0
		g.justice.order = 50.0
		g.justice.later = []
		var k := {"id": g.next_id, "name": "Somebody", "kind": kind, "who": d.id, "real": d.id if guilty else g.disciples[1].id, "harmed": -1, "loss": 0, "sect": "iron", "sure": 80.0, "clues": [], "at": g.time, "heard": 0}
		g.next_id += 1
		g.justice.cases = [k]
		ok(Justice.judge(g, k, how), "judged: %s" % how)
		return d
	var d: Dictionary = on.call("theft", true, "wall")
	ok(g.justice.order > 50 and Justice.held(g, d), "a fair sentence makes good order")
	Brain._choose(g, d)
	eq(d.task.kind, "penance", "and they serve it")
	d.penance.until = g.time
	d.demon = 40.0
	ok(not Justice.held(g, d) and d.demon < 40 and not d.has("penance"), "until it is over")
	on.call("theft", true, "mercy")
	ok(g.justice.order < 50 and d.loyal > 50, "mercy costs order and wins a heart")
	on.call("rule", true, "wall")
	ok(d.loyal < 45, "too hard a sentence is not forgiven")
	d.erase("penance")
	on.call("theft", false, "wall")
	ok(d.loyal < 40 and g.justice.later.size() == 1, "the wrong one was judged")
	g.time = g.justice.later[0].at + 1
	Justice._later(g)
	ok(g.justice.past[0].wrong and not d.has("penance") and g.justice.cases.size() == 1 and g.justice.cases[0].who == g.disciples[1].id, "and it comes out, with the right one")
	on.call("theft", false, "clear")
	ok(g.justice.order > 50 and d.loyal > 50, "a clean name")
	var n: int = g.disciples.size()
	var was: int = d.id
	on.call("leak", true, "out")
	ok(g.disciples.size() == n - 1 and Person.find(g, was).is_empty() and g.exiles.any(func(x: Dictionary) -> bool: return x.id == was), "cast out")
	# Plain dislike is enough for a fight.
	g.justice.cases = []
	var one: Dictionary = g.disciples[0]
	var two: Dictionary = g.disciples[1]
	for x: Dictionary in g.disciples: x.merge({"feud": -1, "bonds": {}, "downed": false}, true)
	one.erase("penance")
	two.erase("penance")
	ok(Justice.accuse(g, "brawl").is_empty(), "friends do not fight")
	one.bonds[two.id] = -10.0
	c = Justice.accuse(g, "brawl")
	ok(c and [c.who, c.harmed].has(one.id) and [c.who, c.harmed].has(two.id) and c.who != c.harmed, "two who dislike each other come to blows")
	# On the road they cannot be judged, and the case waits for them.
	var gone := Person.find(g, c.who)
	g.justice.next = g.time + 99 * Data.DAY
	g.disciples.erase(gone)
	g.region.trips.append({"party": [gone]})
	var began: int = c.at
	Justice.daily(g)
	ok(g.justice.cases == [c] and c.at == began + Data.DAY and Justice.hear_problem(g, c) != "" and not Justice.judge(g, c, "scold"), "a case waits for whoever is on the road")
	g.region.trips.clear()
	Justice.daily(g)
	ok(g.justice.cases.is_empty(), "and ends if they never come back")
	g.disciples.append(gone)
	# Nobody judges.
	c = {}
	for i in 20:
		g.justice.cases = []
		c = Justice.accuse(g, "theft")
		if c: break
	g.justice.order = 60.0
	g.justice.next = g.time + 99 * Data.DAY
	c.at = g.time - 7 * Data.DAY
	Justice.daily(g)
	ok(g.justice.cases.is_empty() and g.justice.order < 60, "a case goes cold")
	# Order and the rule on the wall.
	g.court.rule = "blade"
	g.justice.order = 80.0
	Court.stamp(g)
	var o: Dictionary = g.disciples[0]
	ok(is_equal_approx(Court.by_rule(o, "attack"), 10.0) and Person.mood_reasons(o).any(func(x: Array) -> bool: return x[0] == "A sect where right is right"), "good order gives rules teeth")
	g.justice.order = 20.0
	Court.stamp(g)
	ok(is_equal_approx(Court.by_rule(o, "attack"), 8.0) and Person.mood_reasons(o).any(func(x: Array) -> bool: return x[1] == -5), "and bad order costs everyone")
	g.erase("justice")
	Sim.upgrade(g)
	ok(g.justice.cases.is_empty() and r.done, "an older save starts with a clean slate")

func test_moving_a_building() -> void:
	var g := staffed(4, 3, 4)
	var r := put(g, "garden")
	r.grade = 2
	r.growth = 0.7
	var stock: Dictionary = g.stock.duplicate()
	var to := Vector2i(-1, -1)
	for y in range(g.h - 1, 0, -1): for x in g.w: if to.x < 0 and Works.move_problem(g, r, x, y) == "" and not g.nodes.any(func(n: Dictionary) -> bool: return Rect2i(x, y, 3, 3).has_point(Vector2i(n.x, n.y))): to = Vector2i(x, y)
	eq(Works.move_problem(g, r, r.x, r.y), "It stands here already", "it has to go somewhere")
	ok(Works.move_problem(g, r, r.x + 1, r.y) != "Overlaps the herb garden", "it is not in its own way")
	g.enemies.append({"x": 1})
	ok(not Works.move(g, r.id, to.x, to.y), "not in a fight")
	g.enemies.clear()
	ok(Works.move(g, r.id, to.x, to.y), "it moves")
	ok(r.x == to.x and r.y == to.y and not r.done and Works.grade(r) == 2 and r.growth < 0, "it keeps its grade and must be put up again")
	eq(g.stock, stock, "nothing is lost")
	Works.work(g, r, 1000)
	ok(r.done, "and stands again")

## 0.20.1 wrote a treasure's old shape where the number of its former owner belongs.
func test_treasure_shape_and_owner() -> void:
	var g := staffed(4, 3, 4)
	var it := {"id": 9001, "slot": "charm", "kind": Fabao.KIND, "name": "Pan", "tier": 1, "el": "fire", "fab": {"key": "item", "was": "sword", "stat": "attack", "power": "stun", "lv": 1, "xp": 0.0, "runes": [], "offer": [], "since": 0, "natal": -1, "kills": 0}}
	g.vault.append(it)
	Sim.upgrade(g)
	ok(it.fab.form == "sword" and not it.fab.has("was"), "the shape moves to a place of its own")
	eq(Husk.treasure(g, 77), {}, "nobody owned it")
	it.fab.was = 77
	eq(Husk.treasure(g, 77), it, "its former owner finds it")

func test_old_valleys_stay() -> void:
	var g := game(5)
	g.erase("shape")
	var land: PackedByteArray = g.terrain.duplicate()
	Sim.upgrade(g)
	ok(g.terrain == land and not g.has("shape"), "an old save keeps its valley")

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
	ok(d.stage == 1 and d.qi == 0, "choosing a law begins Qi Refining")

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
	ok(h.disciples.size() == 4 and h.disciples[0].scars.has("meridian") and h.disciples[0].stage == 6, "withdrawing saves a life at a price")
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
			if g.event: last_answer(g)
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
	for k: String in ["sects", "region", "guests", "told", "wonders", "raid_sect"]: g.erase(k)
	for d: Dictionary in g.disciples: for k: String in ["mem", "wish", "last", "why"]: d.erase(k)
	g.rivalry = 2
	g.raid_kind = "rival"
	SaveGame.store(g, "user://old.save")
	var h := SaveGame.load_game("user://old.save")
	ok(h.sects.iron.rel == -36.0 and not h.has("rivalry"), "old grudges carry over: %s" % h.sects.iron.rel)
	ok(h.region.sites.size() == 23 + Nine.PLACES.size() + Nine.LODGES.size() and h.wonders.size() > 0, "an old valley gets a region and old places")
	for i in Data.DAY * 3:
		Sim.step(h)
		if h.event: Events.choose(h, 0 if Events.view(h).options[0][2] else Events.view(h).options.size() - 1)
	ok(h.time > g.time + Data.DAY * 2, "and plays on")

## A sect really saved by 0.4.0, day 40, just before its tribulation.
func test_a_real_old_save() -> void:
	var g := SaveGame.load_game("res://tests/v0.4.save")
	ok(g.v == Data.SAVE_VERSION and g.goal < Goals.LIST.size(), "it opens, at \"%s\"" % Goals.LIST[g.goal][0])
	ok(not g.has("relics") and g.vault.any(func(it: Dictionary) -> bool: return it.kind == "bell"), "its treasures are in the armoury")
	ok(g.disciples[0].gear.charm.kind == "needle", "and worn by whoever wore them")
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.has("loyal") and not Lives.may_rise(g, d)), "ranks are what they have earned")
	for i in Data.DAY * 6:
		Sim.step(g)
		if g.event: _answer(g)
		if g.bout: g.bout = {}
		g.trib = {}
	ok(g.time > 45 * Data.DAY and not g.lost, "and plays on")

func test_every_tale() -> void:
	for id: String in Tales.LIST:
		var t: Dictionary = Tales.LIST[id]
		if t.at == "called": continue
		for i: int in t.options.size():
			for luck in 2:
				if luck and t.at == "past" and not t.options[i].has("chance"): continue
				var g := game(luck * 31 + i)
				g.goal = 10
				for r: String in g.stock: g.stock[r] = 60
				for p: String in g.pills: g.pills[p] = 2
				if t.has("sect"): for s: String in g.sects: g.sects[s].rel = (t.sect[0] + t.sect[1]) / 2.0
				put(g, "dorm")
				put(g, "dorm")
				var e := {}
				if t.at == "roam":
					for d: Dictionary in g.disciples:
						d.stage = 4
						d.hp = Person.max_hp(d)
					g.disciples.append(Person.create(g, Vector2(World.center(g))))
					var wild: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "ruin")[0]
					ok(Roam.set_out(g, [g.disciples[0].id, g.disciples[1].id], wild.id, 3, 20), "a journey begins: %s" % Roam.problem(g, [g.disciples[0].id, g.disciples[1].id], 3, 20))
					Roam.trip(g).road = false
					Roam.enter(g, wild.id)
					g.event = {}
					for res: String in g.stock: Roam.trip(g).loot[res] = 60
					e = {"trip": g.roam.trip, "site": wild.id, "sect": ""}
				elif not t.at in ["home", "early", "after", "matter", "due", "past"]:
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
				var had: Dictionary = g.stock.duplicate()
				for res: String in g.stock: g.stock[res] = 0
				ok(Events.view(g).options.any(func(o: Array) -> bool: return o[2]), "%s can be answered with empty stores" % id)
				g.stock.assign(had)
				ok(v.options[i][2], "%s option %d affordable when rich" % [id, i])
				var from: Dictionary = Roam.trip(g).loot if t.at == "roam" else g.stock
				var before: int = from.herbs
				Events.choose(g, i)
				if t.at == "past" and g.event.get("id", "") == "cast": Events.choose(g, 0)
				ok(g.event.is_empty(), "%s option %d resolves" % [id, i])
				if t.options[i].get("gain", {}).get("herbs", 0) < 0: ok(from.herbs == before + t.options[i].gain.herbs, "%s takes what it says" % id)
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
	ok(Region.problem(g, ids, s) == "Three at most", "the mountain is never left empty")
	var me: Dictionary = g.disciples.pop_back()
	ok(Region.problem(g, ids.slice(0, 3), s) == "Someone must stay home", "not even when the master is away")
	g.disciples.append(me)
	ok(Region.send(g, ids.slice(0, 2), s.id) and g.disciples.size() == 2 and Person.everyone(g).size() == 4, "two leave, one stays")
	var first: int = g.region.trips[0].id
	ok(Region.problem(g, [ids[2]], s) != "", "nobody follows to the same place")
	SaveGame.store(g, "user://j.save")
	g = SaveGame.load_game("user://j.save")
	g.next_raid = 99999
	for i in Data.DAY * 9:
		Sim.step(g)
		if g.event: Events.choose(g, 0 if Events.view(g).options[0][2] else 1)
		fence(g)
	# Somebody may have gone somewhere on their own by now, but this journey is over.
	ok(not g.region.trips.any(func(t: Dictionary) -> bool: return t.id == first) and ids.all(func(id: int) -> bool: return Person.any(g, id) != {}) and g.region.done >= 1, "they come home")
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
	ok(g.stock.herbs == herbs and g.afoot.list.size() == 1, "and the caravan sets out")
	var cart: Dictionary = g.afoot.list[0]
	g.time = cart.at
	Afoot._arrive(g, cart)
	ok(g.stock.herbs == herbs + 10 and g.afoot.list.is_empty(), "and comes")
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
	var g := {}
	var kinds := {}
	for s in 3:
		g = game(s + 5)
		g.next_raid = 999999
		g.stock.rice = 200
		for i in Data.DAY * 8:
			Sim.step(g)
			if g.event: last_answer(g)
			for d: Dictionary in g.disciples: kinds[d.task.get("kind", "")] = kinds.get(d.task.get("kind", ""), 0) + 1
	ok(kinds.has("chat") and kinds.has("visit"), "people talk and explore on their own: %s" % kinds)
	ok(kinds.get("gather", 0) > kinds.get("chat", 0) * 0.6, "but the work still gets done: %s" % kinds)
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
	d.roots.metal = 30  # nothing extra from its element
	var was := Person.attack(d)
	var needle := Items.make(g, "charm", "needle", 2, "", 1)
	var bell := Items.make(g, "charm", "bell", 2, "", 1)
	g.vault = [needle, bell]
	Items.give(g, d, needle)
	ok(absf(Person.attack(d) / was - 1.2) < 0.01 and g.vault == [bell], "a treasure helps its bearer")
	Items.give(g, d, bell)
	ok(d.gear.charm == needle and d.bag == [bell], "an equal one is kept in the bag, and is theirs")
	Items.wear(g, d, bell)
	ok(is_equal_approx(Person.attack(d), was) and d.bag == [needle], "one each")
	d.bonds = {}
	Person.remove(g, d, true)
	ok(g.vault.size() == 2, "and nothing is lost with the friendless")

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

# --- 0.5: things, arts, missions, lives, land, contest ---

## Built close to home, as a player would.
func near(g: Dictionary, type: String) -> Dictionary:
	var p := Sim.suggest(g, type, "timber")
	var r := {"id": g.next_id, "type": type, "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
	g.next_id += 1
	g.rooms.append(r)
	return r

func rich(s := 7) -> Dictionary:
	var g := game(s)
	for res: String in g.stock: g.stock[res] = 200
	g.next_raid = 999999
	g.next_thief = 999999
	return g

func grown(g: Dictionary, i: int, stage: int, law := "blade") -> Dictionary:
	var d: Dictionary = g.disciples[i]
	d.law = law
	d.stage = stage
	d.hp = Person.max_hp(d)
	return d

func test_items() -> void:
	var g := rich()
	for slot: String in Data.GEAR: for kind: String in Data.GEAR[slot]:
		var last := -1.0
		for t in range(2 if slot == "charm" else 0, 5):
			var it := Items.make(g, slot, kind, t)
			var v := 0.0
			for x: float in Items.stats(it).values(): v += x
			ok(v > last and Items.describe(g, it) != "" and it.name != "", "%s grows with its tier" % kind)
			last = v
	var d := grown(g, 0, 4)
	var o: Dictionary = g.disciples[1]
	# An unloyal finder keeps or hides; a loyal one shares.
	var outcomes := {}
	for i in 60:
		d.loyal = [5.0, 45.0, 95.0][i % 3]
		d.gear = {"weapon": Items.make(g, "weapon", "sword", 4)}
		for x: Dictionary in g.disciples: if x != d: x.gear = {"weapon": Items.make(g, "weapon", "sword", 4)}
		d.bag = []
		g.vault = []
		var it := Items.make(g, "weapon", "spear", 1)
		Items.decide(g, d, it)
		var got := "given" if g.vault.has(it) else ("hidden" if it.hidden else ("sale" if it.has("price") else "?"))
		outcomes["%d %s" % [[5, 45, 95][i % 3], got]] = true
	ok(outcomes.has("5 hidden") and outcomes.has("95 given") and not outcomes.has("95 hidden") and not outcomes.keys().any(func(k: String) -> bool: return k.contains("?")), "what people do with a find depends on them: %s" % [outcomes.keys()])
	d.gear = {}
	var better := Items.make(g, "weapon", "spear", 2)
	Items.decide(g, d, better)
	ok(d.gear.weapon == better, "a finder wears what is better")
	d.loyal = 100.0
	ok(Items.ask_odds(g, d, better).chance > 30, "the devoted may hand it over")
	var purse: float = d.purse
	ok(Items.buy(g, d, better) and d.purse > purse and g.vault.has(better) and d.gear.is_empty(), "buying pays them")
	Items.borrow(g, o)
	o.gear = {}
	o.rank = 3
	Items.borrow(g, o)
	ok(o.gear.has("weapon") and o.gear.weapon.loan, "people borrow spare gear")
	Items.take_off(g, o, "weapon")
	ok(o.bag.is_empty() and not g.vault.is_empty(), "and loans go back to the stores")
	put(g, "forge")
	var odds0 := Items.craft_odds(d, 0)
	d.skills.craft = 18.0
	var odds1 := Items.craft_odds(d, 2)
	ok(absi(odds0.reduce(func(a: int, b: int) -> int: return a + b, 0) - 100) <= 2 and odds1[3] + odds1[4] > odds0[3] + odds0[4], "skill and care make finer things")
	g.smith.weapon = 9
	Person.set_focus(d, "alchemy")
	d.prio.forge = 3
	var before: int = g.crafted
	for i in Data.DAY * 3:
		Sim.step(g)
		if g.event: Events.choose(g, 0)
	ok(g.crafted > before and Titles.count(g, d, "forge") > 0, "the forge is worked")

func test_arts() -> void:
	var g := rich()
	var d := grown(g, 0, 5)
	for power: String in Data.POWERS:
		var last := 0
		for t in 5:
			var id := Arts.invent(g, "form", "fire", t, "", power)
			var p := Arts.power(g.arts[id])
			ok(p >= last and not Arts.describe(g.arts[id]).contains("%%"), "%s grows" % power)
			last = p
	d.forms = {}
	for i in 5: Arts.learn(g, d, Arts.invent(g, "form", "metal", i, ""))
	ok(d.forms.size() == Arts.room_for(d) and d.forms.keys().all(func(id: int) -> bool: return g.arts[id].tier >= 2), "the best forms stay when there is no more room")
	var qi := Cultivation.qi_rate(g, d, {})
	var wrong := Arts.invent(g, "heart", "fire", 4, "")
	ok(not Arts.learn(g, d, wrong), "a heart method needs its law")
	var right := Arts.invent(g, "heart", "metal", 3, "")
	ok(Arts.learn(g, d, right) and Cultivation.qi_rate(g, d, {}) > qi, "the right one deepens it")
	Cultivation.choose_law(g, d, "tide")
	ok(d.heart == -1, "changing the law drops the method")
	# writing
	var young: Dictionary = g.disciples[1]
	young.stage = 1
	young.law = "ember"
	young.insight = 60.0
	young.traits = ["warm", "serene"]
	ok(not Arts.may_write(g, young), "ordinary people do not invent arts early")
	young.traits.append("prodigy")
	ok(Arts.may_write(g, young), "a prodigy does")
	young.loyal = 90.0
	Arts.muse(g, young, Arts.MUSE + 1)
	ok(g.written == 1 and young.forms.size() + int(young.heart >= 0) == 1 and g.arts[g.shelf[-1]].author == young.name, "a loyal author shares")
	d.insight = 100.0
	d.loyal = 5.0
	d.mused = -999999
	Arts.muse(g, d, Arts.MUSE + 1)
	ok(Arts.secrets(g, d).size() == 1 and not g.shelf.has(Arts.secrets(g, d)[0].id), "a cold one keeps it secret")
	var names := {}
	for i in 60: names[g.arts[Arts.invent(g, "form", Rng.pick(g, Data.ELS), 1, "")].name] = true
	ok(names.size() == 60, "no two arts share a name")
	# in a fight
	var foe := {"id": 1, "pos": d.pos + Vector2(1, 0), "hp": 1e6, "max_hp": 1e6, "atk": 5.0, "human": false, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}, "kind": "Ash wolf"}
	g.enemies = [foe]
	for power: String in Data.POWERS:
		d.forms = {Arts.invent(g, "form", "metal", 3, "", power): 100.0}
		d.charge = 999
		d.hp = 20.0
		var hp: float = foe.hp
		Arts.loose(g, d, foe, 1.0)
		ok(d.charge <= 25 and (foe.hp < hp or d.ward > 0 or d.slip > 0 or d.hp > 20 or foe.cool > 0), "%s does something" % power)

func test_missions() -> void:
	var g := rich()
	g.goal = 12
	for t: String in ["alchemy", "alchemy", "alchemy", "forge", "loom", "library", "yard", "dorm", "dorm", "kitchen"]: near(g, t)
	var d := grown(g, 0, 4)
	var o: Dictionary = g.disciples[1]
	d.stage = 5
	Region.site(g, 6).known = true
	for kind: String in Board.KINDS:
		if kind in ["hold", "rescue"]: continue
		var what: Variant = {"res": "herbs", "pill": "qi", "slot": "weapon", "person": o.id, "site": 6}.get(Board.KINDS[kind].ask, "")
		var m := Board.make(g, Board.BOSS, kind, what, Board.KINDS[kind].n, 2)
		ok(not Board.text(g, m).contains("%") and Board.problem(g, d, m) == "" or kind == "meditate", "%s reads well and can be done: %s, %s" % [kind, Board.text(g, m), Board.problem(g, d, m)])
		var why := Board.reasons(g, d, m, true)
		ok(why.size() >= 2, "an answer has reasons")
		d.mission = -1
		d.traits = ["diligent", "warm"]
		Board.post(g, m)
		Board._take(g, d, m)
		for x: Dictionary in g.disciples:
			x.task = {}
			x.food = 90.0
			x.rest = 90.0
		var t := Board.task(g, d, m)
		ok(t.has("pos") or kind == "meditate", "%s leads to something to do" % kind)
		for i in Data.DAY * 5:
			if not g.board.has(m) or g.disciples.size() < 3: break
			d.food = 90.0
			d.rest = 90.0
			d.qi = 0.0
			for x: Dictionary in g.disciples: x.looked = g.time
			Sim.step(g)
			if g.event: _answer(g)
			while g.trib: g.trib = {}
		if kind == "journey":
			ok(not g.disciples.has(d) or not g.board.has(m), "they set out")
			for i in Data.DAY * 6:
				if g.disciples.has(d): break
				Sim.step(g)
				if g.event: _answer(g)
		ok(not g.board.has(m) and d.mission != m.id, "%s gets done" % kind)
		for x: Dictionary in g.board.duplicate(): Board.remove(g, x)
		for x: Dictionary in g.disciples: x.loyal = 70.0
	# yes and no
	var hard := Board.make(g, Board.BOSS, "watch", "", 12, 0)
	d.loyal = 95.0
	var warm := Board.odds(g, d, hard, true)
	d.loyal = 5.0
	d.mood = 10.0
	d.hp = 10.0
	var cold := Board.odds(g, d, hard, true)
	ok(warm > cold + 40, "loyalty decides: %d against %d" % [warm, cold])
	hard.pay = 8
	ok(Board.odds(g, d, hard, true) > cold, "and so does money")
	var answers := {}
	for i in 60:
		d.loyal = 30.0
		d.refused = 0
		d.mission = -1
		var m := Board.make(g, Board.BOSS, "watch", "", 4, 0)
		Board.post(g, m)
		var a := Board.order(g, d, m)
		answers[a.yes] = true
		ok(a.line.length() > 6 and (a.yes == (d.mission == m.id)), "every answer is spoken")
		Board.remove(g, m)
	ok(answers.size() == 2, "the restless sometimes refuse, and sometimes do not")

func _answer(g: Dictionary) -> void:
	var o: Array = Events.view(g).options
	for i in o.size():
		if o[i][2]:
			Events.choose(g, i)
			return

func test_everyone_posts() -> void:
	# Two valleys, since in one of them people may have two quiet weeks.
	var by := {}
	var taken := 0
	var done := 0
	for sd in [3, 4]:
		var g := rich(sd)
		g.goal = 10
		for t: String in ["alchemy", "forge", "loom", "yard", "library", "dorm"]: near(g, t)
		for d: Dictionary in g.disciples: d.purse = 12.0
		var seen := {}
		for i in Data.DAY * 14:
			Sim.step(g)
			if g.event: Events.choose(g, 0)
			if g.bout: g.bout = {}
			for m: Dictionary in g.board:
				by[m.by] = true
				if m.taken >= 0 and not seen.has(m.id):
					seen[m.id] = true
					taken += 1
		done += g.tasks_done
		var money: float = g.board.reduce(func(a: float, m: Dictionary) -> float: return a + m.pay, 0.0)
		ok(money >= 0 and g.disciples.all(func(d: Dictionary) -> bool: return d.purse >= 0), "nobody spends what they do not have")
	ok(by.keys().any(func(id: int) -> bool: return id >= 0), "disciples post papers themselves")
	ok(taken >= 2 and done >= 1, "and others take them: %d taken, %d done" % [taken, done])

func test_own_roads() -> void:
	var went := 0
	var kept := 0
	for s in 3:
		var g := rich(s + 20)
		g.goal = 8
		for i in 4: g.disciples.append(Person.create(g, Vector2(World.center(g))))
		for i in 4: near(g, "dorm")
		for d: Dictionary in g.disciples:
			d.stage = 4
			d.path = "sword"
			d.roamed = -99999
			d.hp = Person.max_hp(d)
		for i in Data.DAY * 14:
			Sim.step(g)
			if g.event:
				ok(not g.event.get("auto", false), "nobody asks the master about their own journey")
				Events.choose(g, Events.view(g).options.size() - 1)
			if g.bout: g.bout = {}
			for t: Dictionary in g.region.trips: if t.own and t.stage == "out" and g.time == t.start + 1: went += 1
		for d: Dictionary in Person.everyone(g): kept += Items.all_of(d).size() + d.forms.size()
		g.rules.roam = false
		for d: Dictionary in g.disciples: d.loyal = 80.0
		ok(Mind.options(g, g.disciples[0]).all(func(o: Dictionary) -> bool: return o.kind != "depart"), "the loyal stay when told to")
	ok(went >= 3, "people leave on journeys of their own: %d" % went)
	ok(kept > 0, "and own things afterwards")

func test_stranded() -> void:
	var g := rich()
	g.goal = 8
	for i in 3: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var d: Dictionary = g.disciples[0]
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "vale")[0]
	ok(Region.send(g, [d.id], s.id, "journey", true), "alone into the wild")
	var t: Dictionary = g.region.trips[0]
	t.stage = "lost"
	t.at = g.time + 5 * Data.DAY
	ok(Region.problem(g, [g.disciples[0].id], s, "rescue") == "" and Region.send(g, [g.disciples[0].id], s.id, "rescue"), "a rescue can set out")
	for i in Data.DAY * 8:
		Sim.step(g)
		if g.event: last_answer(g)
	ok(g.disciples.has(d) and d.mem.any(func(m: Dictionary) -> bool: return m.kind == "saved"), "and brings them home")

func test_land() -> void:
	var g := rich()
	g.goal = 8
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "vein")[0]
	ok(not Region.claim(g, s), "land must be visited first")
	s.visits = 1
	ok(Region.claim(g, s) and Region.held(g).size() == 1, "then it can be held")
	var ore: int = g.stock.ore
	Region.daily(g)
	ok(g.stock.ore > ore, "and it pays")
	s.threat = {"sect": "iron", "until": g.time + Data.DAY}
	g.sects.iron.power = 20.0
	var d := grown(g, 0, 6)
	ok(Region.send(g, [d.id], s.id, "hold"), "someone goes to hold it")
	for i in Data.DAY * 6:
		Sim.step(g)
		if g.event: last_answer(g)
		if s.threat.is_empty(): break
	ok(s.threat.is_empty(), "and it is settled there")
	s.owner = "us"
	s.threat = {"sect": "iron", "until": g.time - 1}
	Region.daily(g)
	ok(s.owner == "iron", "undefended land is lost")

func test_lives() -> void:
	var g := rich()
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	for d: Dictionary in [a, b]: d.born = g.time - 25 * Data.YEAR
	for i in 500:
		b.look = i
		if Lives.spark(g, a, b): break
	ok(Lives.spark(g, a, b), "some pairs have a spark")
	b.born = g.time - 19 * Data.YEAR
	ok(not Lives.spark(g, a, b), "not before twenty")
	b.born = a.born
	b.parents = [a.id]
	ok(not Lives.spark(g, a, b), "never in a family")
	b.parents = []
	b.master = a.id
	ok(not Lives.spark(g, a, b), "nor between teacher and student")
	b.master = -1
	a.bonds[b.id] = 70.0
	b.bonds[a.id] = 70.0
	for i in 40:
		if g.event: break
		Lives._love(g, a)
	ok(g.event.get("id", "") == "courting", "they come to ask")
	Events.choose(g, 0)
	ok(a.partner == b.id and b.partner == a.id, "and are married")
	Lives._child(g, a, b)
	var c: Dictionary = g.children[0]
	ok(c.parents == [a.id, b.id] and not g.disciples.has(c), "a child is not a disciple yet")
	c.since = g.time - Lives.GROWN * Data.DAY
	Lives._children(g)
	ok(g.disciples.has(c) and Lives.age(g, c) >= Lives.GROWN and not Lives.spark(g, a, c), "until they are grown")
	# promises
	Lives.promise(g, a, "gift")
	var loyal: float = a.loyal
	g.vault = [Items.make(g, "weapon", "sword", 1)]
	Items.give(g, a, g.vault[0])
	ok(a.oath.is_empty() and a.loyal > loyal + 10, "a kept promise is worth a lot")
	Lives.promise(g, b, "rank")
	loyal = b.loyal
	b.oath.until = g.time - 1
	Lives.hourly(g, b)
	ok(b.oath.is_empty() and b.loyal < loyal - 10, "a broken one costs more")
	for what: String in Lives.WORDS:
		ok(Lives.tell(g, c, what).length() > 8, "%s gets an answer" % what)
	ok(Lives.tell(g, c, "praise").contains("already"), "not twice in a day")
	# rank, path, age, betrayal
	a.stage = 5
	ok(Lives.may_rise(g, a), "rank is earned")
	Lives.promote(g, a)
	ok(a.rank == 1, "and given")
	Lives.choose_path(g, a, "body")
	ok(a.path == "body" and Person.sum(a, "health") > 0.3, "a path changes the body")
	for i in 5: ok(Data.PATHS.has(Lives.leaning(g.disciples[i % g.disciples.size()])), "everyone leans somewhere")
	b.purse = 9.0
	b.gear = {"weapon": Items.make(g, "weapon", "fan", 4)}
	var had: float = a.purse
	b.stage = 0
	b.born = g.time - 90 * Data.YEAR
	for i in 40: if g.disciples.has(b): Lives._years(g, b)
	ok(not g.disciples.has(b) and a.purse == had + 9 and a.gear.weapon.kind == "fan" and a.partner == b.id, "the old pass on, and leave their things to those they loved")
	Lives.hourly(g, a)
	ok(a.partner == -1, "and someone is alone")
	c.loyal = 0.0
	g.disciples.append(Person.create(g, a.pos))
	for i in 60: if g.disciples.has(c): Lives._leave(g, c)
	ok(not g.disciples.has(c), "nobody stays without a reason")

func test_forgotten() -> void:
	var g := rich()
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	for d: Dictionary in [a, b]:
		d.loyal = 60.0
		d.mood = 70.0
		d.heard = g.time
		d.traits = []
	for i in 24:
		g.time += Data.DAY
		if not g.disciples.has(b): break
		Lives.tell(g, a, "praise")
		Lives.daily(g)
	ok(a.loyal > 38, "those the master speaks to stay loyal: %d" % a.loyal)
	ok(b.loyal < 32 and Lives.neglect(g, b) > 20, "those forgotten do not: %d" % b.loyal)
	g = rich()
	g.event = {"id": "poach", "who": g.disciples[0].id, "sect": "iron"}
	Person.remove(g, g.disciples[0], false)
	ok(g.event.is_empty(), "nobody is asked about someone who has gone")

## Every post: someone signs, does the work, and is paid on payday.
func test_posts() -> void:
	var merit := 0.0
	for j: String in Halls.JOBS:
		var g := rich(3)
		g.goal = 9
		for t: String in ["kitchen", "field", "dorm"]: near(g, t)
		if Halls.JOBS[j].room not in ["", "kitchen", "field"]: near(g, Halls.JOBS[j].room)
		for res: String in ["wood", "stone", "herbs"]: g.stock[res] = 20
		g.stock.meals = 2
		g.stock.ore = 9
		g.stock.hide = 9
		g.orders.heal = 9
		g.smith.weapon = 6
		g.smith.armor = 6
		var d := grown(g, 0, 3)
		d.traits = ["diligent"]
		d.focus = "balanced"
		Halls.take_post(g, d, j)
		ok(d.job.id == j and d.hall == Halls.JOBS[j].hall, "%s signs on" % j)
		ok(Halls.problem(g, d, "cook") != "", "and is bound")
		var kinds := {}
		var worked := false
		for i in Data.DAY * 5 - 6 * Data.HOUR + 2:
			g.next_event = g.time + 9999
			g.disciples[1].hp = 30.0
			Sim.step(g)
			if g.event: _answer(g)
			if d.task.has("for_job"):
				worked = true
				kinds[d.task.kind] = true
		ok(worked, "%s works: %s" % [j, kinds.keys()])
		ok(g.market.last.get("Wages", 0.0) <= -2 and d.job.owed == 0, "%s is paid: %s" % [j, g.market.last.get("Wages", 0.0)])
		# Someone may have an idle day when there is nothing to do, but not all of them.
		ok(d.merit.get(d.hall, 0) >= 2, "%s earns merit: %s" % [j, d.merit])
		merit += d.merit.get(d.hall, 0)
	ok(merit >= Halls.JOBS.size() * 3, "a week of honest work: %.1f good days each" % (merit / Halls.JOBS.size()))

func test_signing() -> void:
	var g := rich()
	g.goal = 9
	for t: String in ["alchemy", "yard", "forge"]: near(g, t)
	var d: Dictionary = g.disciples[0]
	d.traits = []
	d.hall = "cauldron"
	d.skills.alchemy = 8.0
	var own := Halls.odds(g, d, "alchemist")
	d.hall = "blade"
	ok(own > Halls.odds(g, d, "alchemist") + 20, "their own hall's work appeals more")
	d.hall = "cauldron"
	g.posts.alchemist.pay = 1
	var low := Halls.odds(g, d, "alchemist")
	g.posts.alchemist.pay = 14
	ok(Halls.odds(g, d, "alchemist") > low + 30, "and so does pay")
	var yes := 0
	for i in 60:
		d.job = {}
		if Halls.offer(g, d, "alchemist").yes: yes += 1
	ok(yes > 30, "a good offer is usually taken: %d" % yes)
	g.posts.guard.pay = 1
	d.loyal = 5.0
	yes = 0
	for i in 60:
		d.job = {}
		if Halls.offer(g, d, "guard").yes: yes += 1
	ok(yes < 20, "a bad one is usually refused: %d" % yes)
	# Open posts fill by themselves.
	for x: Dictionary in g.disciples:
		x.job = {}
		x.loyal = 80.0
	g.posts.gatherer = {"seats": 1, "pay": 9}
	for i in 12: Halls.daily(g)
	ok(Halls.holders(g, "gatherer").size() == 1, "one seat, one holder")
	# Bound: no leaving in the night, no wandering off, unless the pay stops.
	var w: Dictionary = Halls.holders(g, "gatherer")[0]
	w.loyal = 5.0
	w.packing = 9
	for i in 20: Lives._leave(g, w)
	ok(g.disciples.has(w) and Region.dream(g, w).is_empty(), "a signature holds")
	g.stock.spirit = 0
	w.job.owed = 0
	w.job.have = 5.0
	w.job.days = 5
	Halls._payday(g)
	ok(w.job.owed > 0 and g.late == 1, "an empty chest is remembered")
	w.job.have = 5.0
	w.job.days = 5
	Halls._payday(g)
	ok(w.job.is_empty(), "and twice is enough")

func test_terms() -> void:
	var g := rich()
	g.goal = 9
	var d: Dictionary = g.disciples[0]
	d.traits = ["diligent"]
	g.posts.builder.pay = 2
	Halls.take_post(g, d, "builder")
	d.job.until = g.time
	d.job.days = 5
	d.job.have = 5.0
	Halls._payday(g)
	ok(d.job.ask > 2, "underpaid people ask for more: %d" % d.job.ask)
	ok(Sim.alerts(g).any(func(a: Array) -> bool: return a[0].contains("raise")), "and the player hears of it")
	Halls.answer_raise(g, d, true)
	ok(d.job.wage > 2 and d.job.ask == 0 and Halls.days_left(g, d) == 10, "a raise buys another term")
	d.job.ask = 9
	Halls.answer_raise(g, d, false)
	ok(d.job.is_empty(), "a refusal frees them")
	d.merit = {"works": 9.0}
	d.hall = "works"
	Halls.set_head(g, "works", d)
	ok(g.halls.works.head == d.id, "a journeyman can lead")
	Halls.join(g, d, "hearth")
	ok(g.halls.works.head == -1, "and stops when they leave the hall")

func test_prices() -> void:
	var g := rich()
	g.goal = 9
	var v := {}
	for i in 400:
		g.time += Data.DAY
		Market.daily(g)
		for k: String in g.market.now: v[k] = [minf(v.get(k, [9, 0])[0], g.market.now[k]), maxf(v.get(k, [9, 0])[1], g.market.now[k])]
	for k: String in v: ok(v[k][0] >= 0.3 and v[k][1] < 3.5 and v[k][1] / v[k][0] > 1.4, "%s moves but does not run away: %.2f to %.2f" % [k, v[k][0], v[k][1]])
	g = rich()
	ok(Market.living(g) == 1.0, "life costs what it costs")
	g.market.now.rice = 2.0
	ok(Halls.fair(g, g.disciples[0], "cook") > 3, "dear rice means dear cooks")
	# Buying and selling the same cart is never free money.
	for skill: Dictionary in [{}, g.disciples[0]]:
		var s: float = g.stock.spirit + g.market.small
		for i in 10:
			g.market.deal.wood = {"sell": 50, "buy": 0}
			g.stock.wood = 200
			Market.trade(g, skill)
			g.market.deal.wood = {"sell": 0, "buy": 900}
			Market.trade(g, skill)
		ok(g.stock.spirit + g.market.small < s, "no money from nothing: %.1f" % (g.stock.spirit + g.market.small - s))
	var p := Market.price(g, "stone")
	g.market.deal.wood = {"sell": 0, "buy": 0}
	g.market.deal.stone = {"sell": 50, "buy": 0}
	for i in 5: Market.trade(g, {})
	ok(Market.price(g, "stone") < p * 0.8, "flooding the market sinks the price")
	ok(g.stock.stone == 150, "five lots went")

func test_paid_orders() -> void:
	var g := rich()
	g.goal = 9
	for t: String in ["alchemy", "forge", "loom", "yard", "library", "kitchen"]: near(g, t)
	var d: Dictionary = g.disciples[0]
	var seen := {}
	for j: String in ["alchemist", "smith", "guard", "scribe", "cook", "gatherer"]:
		d.job = {}
		Halls.take_post(g, d, j)
		for i in 200:
			g.market.orders = []
			Market._ask(g)
			if g.market.orders.is_empty(): continue
			var o: Dictionary = g.market.orders[0]
			seen[o.kind] = true
			ok(o.fee > 0 and Market.order_text(o) != "", "%s: %s" % [j, Market.order_text(o)])
			ok(not Market.deliver(g, o), "nothing is delivered before it is accepted")
			Market.accept(g, o)
			if o.kind == "pill":
				g.pills[o.what] = 0
				ok(Sim.next_order(g) != "", "the furnace knows")
				g.pills[o.what] = o.n
			if o.kind == "gear": g.vault = [Items.make(g, o.what, Data.GEAR[o.what].keys()[0], 4)]
			if o.kind == "hours": Market.hours(g, o.hall, o.n)
			var before: float = g.stock.spirit + g.market.small
			ok(Market.deliver(g, o) and g.stock.spirit + g.market.small > before + 0.9, "and paid for")
			break
	ok(seen.size() == 4, "all kinds of orders come: %s" % [seen.keys()])

func test_caravan() -> void:
	var g := rich()
	g.goal = 9
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0]
	s.known = true
	g.next_event = 999999
	var cart := Market.cargo(g, s, 1)
	ok(cart.size() > 0 and Market.worth(g, s, cart, [g.disciples[0]]) > 3, "a cart is worth the walk: %s" % cart)
	var wood: float = g.stock.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	ok(Region.send(g, [g.disciples[0].id], s.id, "trade"), "it sets out")
	ok(g.stock.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0) < wood, "with goods from the stores")
	for i in Data.DAY * 6:
		Sim.step(g)
		if g.event: _answer(g)
	ok(g.region.trips.is_empty() and (g.market.book.get("Caravans", 0) > 0 or g.market.last.get("Caravans", 0) > 0), "and comes home with money: %s %s" % [g.market.book, g.market.last])

func test_loan_and_books() -> void:
	var g := rich()
	g.goal = 9
	g.stock.spirit = 0
	g.market.opened = 0
	ok(Market.borrow(g) and g.stock.spirit == 30 and not Market.borrow(g), "one loan")
	g.stock.spirit += 4
	ok(Market.rest(g) == 4, "unnamed money shows up in the books")
	g.stock.spirit = 5
	g.vault = [Items.make(g, "weapon", "sword", 3)]
	g.fame = 20
	g.time += 16 * Data.DAY
	Market.daily(g)
	ok(g.market.loan.is_empty() and g.vault.is_empty() and g.stock.spirit == 0 and g.fame <= 10, "the lender collects")
	g.stock.spirit = 0
	var d: Dictionary = g.disciples[0]
	d.purse = 20.0
	d.gear = {}
	g.vault = [Items.make(g, "weapon", "sword", 1)]
	Market.shop(g, d)
	ok(d.gear.has("weapon") and g.stock.spirit > 0 and d.purse < 20, "wages come back over the counter")

func test_called_tales() -> void:
	for id: String in Tales.LIST:
		var t: Dictionary = Tales.LIST[id]
		if t.at not in ["called", "home"]: continue
		for i in t.options.size():
			for luck in 3:
				var g := rich(luck + 40)
				g.goal = 16
				for n in 2: put(g, "dorm")
				var e := {"who": g.disciples[0].id, "other": g.disciples[1].id}
				if t.has("sect"): for s: String in g.sects: g.sects[s].rel = clampf(g.sects[s].rel, t.sect[0], t.sect[1])
				if id in ["poach", "callarms"]: e.sect = "reed"
				if id == "callarms": e.foe = "iron"
				Tales.begin(g, [id], e)
				for k in 4000:
					if g.event: break
					Guests.step(g)
				ok(g.event.get("id", "") == id, "%s begins" % id)
				var v := Tales.view(g)
				ok(not (v.title + v.text + str(v.options)).contains("{") and v.options[i][1] != "", "%s explains itself: %s" % [id, v.options[i]])
				if v.options[i][2]: Tales.choose(g, i)
				else: ok(not Tales.can(g, g.event, t.options[i]), "only the unaffordable is closed")
				for d: Dictionary in g.disciples: ok(is_finite(d.hp) and d.hp > 0, "people survive a story")

func test_contest() -> void:
	var titles := 0
	for s in 12:
		var g := rich(s + 60)
		g.goal = 9
		var d := grown(g, 0, 6 if s % 2 else 1)
		Arts.learn(g, d, g.shelf[0])
		Cup.daily(g)
		g.cup.who = d.id
		g.time = g.cup.next
		Cup.daily(g)
		ok(g.bout.get("who", -1) == d.id, "the champion steps up")
		var t: int = g.time
		Sim.step(g)
		ok(g.time == t, "time waits")
		for i in 60:
			if g.bout.result: break
			ok(Cup.even(g) >= 10 and g.bout.tell != "", "the odds are shown")
			Cup.act(g, "art" if g.bout.art else ["press", "wait", "feint"][i % 3])
		ok(g.bout.result in ["won", "lost"], "it ends")
		titles += g.cup.titles
		Cup.close(g)
		ok(g.bout.is_empty(), "and life goes on")
	ok(titles >= 1 and titles < 12, "strong champions win sometimes: %d" % titles)

func test_threats() -> void:
	for hard in 3:
		var g := Sim.new_game(5 + hard, "Test", hard)
		for res: String in g.stock: g.stock[res] = 200
		g.time = 30 * Data.DAY
		g.goal = 9
		put(g, "kitchen")
		g.raid_sect = "iron"
		for kind: String in ["beast", "rival", "siege", "thief"]:
			for d: Dictionary in g.disciples:
				d.stage = 6
				d.downed = false
				d.hp = Person.max_hp(d)
			g.band = {"kind": kind, "seen": kind != "thief", "next": 0, "waves": 1 if kind == "siege" else 0}
			g.next_thief = 999999
			g.raid_kind = kind if kind != "thief" else "beast"
			g.raid_sect = "iron"
			Combat._spawn(g, kind)
			var stock: int = g.stock.spirit
			for i in Data.DAY * 3:
				Sim.step(g)
				if g.event: Events.choose(g, 0)
				if g.bout: g.bout = {}
				if not g.raiding: break
			ok(not g.raiding and g.enemies.is_empty(), "%s ends at difficulty %d" % [kind, hard])
			g.next_raid = g.time + 99 * Data.DAY
			if g.disciples.is_empty(): break
			ok(g.stock.spirit >= 0 and stock > 0, "stores stay sane")
	# an unseen thief gets away with something
	var g := rich()
	g.time = 30 * Data.DAY
	put(g, "kitchen")
	for d: Dictionary in g.disciples:
		d.downed = true
		d.hp = 1.0
	g.band = {"kind": "thief", "seen": false, "next": 0, "waves": 0}
	Combat._spawn(g, "thief")
	for i in Data.DAY:
		Sim.step(g)
		for d: Dictionary in g.disciples: d.hp = 1.0
	ok(g.band.get("lost", false) and g.stock.spirit < 200, "a thief nobody sees gets away")

func test_sect_wars() -> void:
	var g := rich()
	g.goal = 3
	var wars := 0
	for i in 120:
		g.time += Data.DAY
		Sects.daily(g)
		wars = maxi(wars, g.wars.size())
		g.event = {}
		g.guests = []
	ok(wars > 0, "the sects go to war")
	for s: Dictionary in g.sects.values(): ok(s.power >= 15 and is_finite(s.power), "nobody vanishes")
	Sects.change(g, "reed", -40, "test")
	ok(g.sects.reed.grudge > 20, "injuries leave a grudge")

func test_admission() -> void:
	var g := rich()
	for i in 4: put(g, "dorm")
	g.time = 25 * Data.DAY
	Admission.daily(g)
	ok(g.gate.size() > 0 and g.gate.people.size() >= 4, "the gate opens on the first of spring")
	ok(Sim.alerts(g)[0][1] == -5, "and says so")
	var d: Dictionary = g.gate.people[0]
	var n: int = g.gate.trials
	ok(Admission.test(g, d.id, "stone") and not Admission.test(g, d.id, "stone") and g.gate.trials == n - 1, "a trial is spent once")
	var had: int = g.disciples.size()
	ok(Admission.admit(g, d.id) and g.disciples.size() == had + 1, "someone is taken in")
	g.time += Data.DAY
	Admission.daily(g)
	ok(g.gate.is_empty(), "and the gate closes")
	var gifts := {"prodigy": 0, "poor": 0}
	for i in 200:
		var a := Admission.applicant(g)
		if a.traits.has("prodigy"): gifts.prodigy += 1
		if a.roots[Admission.best_root(a)] < 55: gifts.poor += 1
		ok(Lives.age(g, a) >= 18, "grown") if Lives.age(g, a) < 18 else null
	ok(gifts.prodigy > 15 and gifts.prodigy < 80 and gifts.poor > 10, "gifts vary: %s" % gifts)
	d.rank = 3
	for i in 60:
		if g.event: break
		Admission.bring(g, [d], true)
	ok(g.event.get("id", "") == "protege", "an elder brings someone home")
	had = g.disciples.size()
	Events.choose(g, 0)
	ok(g.disciples.size() == had + 1 and d.student == g.disciples[-1].id and g.disciples[-1].master == d.id, "and teaches them")
	for id: String in ["kneeling", "unwanted", "bought"]:
		g.event = {}
		Tales.begin(g, [id], {})
		ok(not Events.view(g).text.contains("{") and Events.view(g).text.length() > 20, "%s reads well" % id)
		had = g.disciples.size()
		Events.choose(g, 0)
		ok(g.disciples.size() == had + 1, "%s joins" % id)

func test_fairs() -> void:
	for kind: String in Fairs.LIST:
		var g := rich()
		for i in 6: put(g, "dorm")
		g.wars = [{"a": "iron", "b": "kite", "until": g.time + 99 * Data.DAY}]
		for r: String in g.stock: g.stock[r] = 200
		for host: String in ["reed", ""]:
			for a: String in Fairs.LIST[kind].acts:
				ok(Fairs.ACTS.has(a), "%s is an act" % a)
				for luck in 4:
					Fairs._begin(g, kind, host, -1, g.disciples[0].id)
					var v := Events.view(g)
					ok(v.options.size() == Fairs.LIST[kind].acts.size() + 1 and v.options.all(func(o: Array) -> bool: return o[1] != ""), "%s offers things to do" % kind)
					Events.choose(g, Fairs.choices(g).find(a))
					if g.event.did: ok(g.event.said.length() > 20 and not g.event.said.contains("%"), "%s, %s: %s" % [kind, a, g.event.said])
					Events.choose(g, Events.view(g).options.size() - 1)
					ok(g.event.is_empty(), "and ends")
	var g := rich()
	g.goal = 9
	g.fame = 30
	g.fair = {"at": g.time + 3 * Data.DAY, "kind": "", "host": "", "party": [], "ours": false, "last": "white"}
	g.event = {}
	Fairs.daily(g)
	ok(g.fair.kind != "" and g.fair.kind != "white", "an invitation comes")
	g.fair.kind = "pills"
	g.fair.host = "reed"
	g.fair.party = [g.disciples[0].id]
	g.time = g.fair.at
	Fairs.daily(g)
	ok(g.region.trips.size() == 1 and g.region.trips[0].aim == "fair", "the chosen leave for it")
	g.region.trips[0].road = false
	g.time = g.region.trips[0].at
	Region.hourly(g)
	ok(g.event.get("id", "") == "fair" and g.event.kind == "pills", "and arrive")
	g.event = {}
	g.region.trips = []
	g.fair.kind = "exchange"
	ok(Fairs.host(g), "we can hold one")
	g.fair.at = g.time
	Fairs.daily(g)
	ok(g.event.get("id", "") == "fair" and g.guests.size() == 5, "and all five come")

func test_master() -> void:
	var g := rich()
	for r: String in g.stock: g.stock[r] = 300
	var d := Master.meet(g, "reed")
	var h: Dictionary = g.me.hearts[0]
	ok(Lives.age(g, d) >= 22 and h.state == "met", "someone is met")
	var say := func(x: Dictionary, what: String) -> void:
		g.me.acted = -99999
		ok(Master.act(g, x, what) != "", "%s gets an answer" % what)
	say.call(h, "gift")
	ok(Master.problem(g, h, "walk") != "", "one evening at a time")
	h.bond = 95.0
	for i in 60:
		if h.state == "lover": break
		h.bond = 95.0
		say.call(h, "court")
	for i in 60:
		if h.state == "married": break
		h.bond = 95.0
		say.call(h, "propose")
	ok(h.state == "married" and g.disciples.has(d) and d.spouse and d.loyal >= 88, "and marries into the house")
	ok(not Lives._drawn(g, d, g.disciples[0]), "and is not looking elsewhere")
	h.since = -99 * Data.DAY
	for i in 200:
		if g.children: break
		g.event = {}
		h.bond = 95.0
		Master.daily(g)
	ok(g.children.size() == 1 and g.children[0].get("mine", false), "a child of the house")
	g.children[0].since = g.time - Lives.GROWN * Data.DAY
	Lives._children(g)
	ok(g.disciples[-1].get("mine", false) and not Master.may_court(g, g.disciples[-1]), "grows up, and is family")
	# an affair
	var o := Master.meet(g, "kite")
	var h2: Dictionary = g.me.hearts[-1]
	for i in 90:
		if h2.state == "lover": break
		h2.bond = 95.0
		say.call(h2, "court")
	ok(h2.secret, "a second love is a secret")
	h.open = false
	for i in 200:
		if g.event: break
		h.bond = 80.0
		h2.bond = 80.0
		Master.daily(g)
	ok(g.event.get("id", "") == "found" and Events.view(g).options.size() == 3, "until it is not")
	var keep: Dictionary = g.duplicate(true)
	for i in 3:
		var k: Dictionary = keep.duplicate(true)
		Events.choose(k, i)
		ok(k.event.is_empty(), "every answer ends the talk")
	Events.choose(g, 0)
	ok(Master.heart(g, o.id).is_empty() and Master.heart(g, d.id).size() > 0, "ending it ends it")
	for i in 200: Master.daily(g)
	ok(not g.disciples.has(d) or not d.get("spouse", false), "a marriage left alone goes cold")
	# disciples have affairs too
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	a.partner = b.id
	b.partner = a.id
	g.event = {}
	Tales.begin(g, ["stray"], {"who": a.id, "other": g.disciples[2].id})
	Events.choose(g, 2)
	ok(a.partner == -1 and b.partner == -1, "marriages can end")

func test_endless() -> void:
	ok(Sim.plain("in 1 days, 21 days") == "in 1 day, 21 days", "one day is a day")
	var g := rich()
	var d: Dictionary = g.disciples[0]
	g.trib = {"who": d.id}
	ok(Region.problem(g, [d.id], g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")[0]) != "", "nobody travels out of their own storm")
	g.trib = {}
	d.stage = 7
	d.law = "tide"
	ok(Cultivation.grows(g, d), "the Golden Core is not the end for anybody")
	Cultivation.gain(g, d, 99999)
	ok(Cultivation.is_full(d) and d.stage == 7, "and the next step is a storm")
	# A sect that stopped there in an older version goes on.
	var old := Sim.new_game(3, "Old")
	old.won = true
	old.endless = false
	Sim.upgrade(old)
	ok(old.endless, "an older sect goes on as well")
	# The first core opens the years of the world by itself.
	var young := staffed(4, 3, 6)
	put(young, "altar")
	var c: Dictionary = young.disciples[0]
	c.law = "tide"
	Cultivation.gain(young, c, 99999)
	c.hp = Person.max_hp(c)
	Trib.start(young, c, false)
	while not young.trib.result:
		young.trib.hp = 500
		Trib.strike(young, "endure")
	ok(young.won and young.endless and c.stage == 7, "the first core, and the road goes on")
	Endless.begin(g)
	if Trib.altar(g).is_empty(): put(g, "altar")
	for i in Endless.TOP - 7:
		Cultivation.gain(g, d, 99999)
		d.hp = Person.max_hp(d)
		ok(Trib.ready(g, d), "ready for the next storm")
		Trib.start(g, d, false)
		for k in 9:
			g.trib.hp = 500
			Trib.strike(g, "endure")
		Trib.close(g)
		ok(d.stage == 8 + i, "a realm higher: %s" % Data.STAGES[d.stage].name)
	ok(Endless.may_ascend(d) and not Cultivation.grows(g, d), "the top")
	Endless.ascend(g, d)
	ok(g.risen == 1 and not g.disciples.has(d), "and beyond")
	g.goal = Goals.LIST.size()
	for i in 40:
		Goals.step(g)
		var now := Goals.now(g)
		ok(now.size() == 3 and not now[1].contains("%"), "goal: %s" % [now])
		g.decree.want = 0
	for i in 12:
		g.age.until = 0 if g.age else 0
		if g.age.size() < 2: g.age = {}
		Endless.daily(g)
		ok(Endless.AGES.has(g.age.id), "an age")
		Market.pull(g, "rice")

# --- 4.7: above the Golden Core ---

func high(seed_: int, stage: int, n := 5) -> Dictionary:
	var g := staffed(seed_, n)
	g.goal = maxi(g.goal, 8)
	var d: Dictionary = g.disciples[0]
	d.law = "tide"
	d.stage = stage
	d.hp = Person.max_hp(d)
	g.next_raid = g.time + 30 * Data.DAY
	return g

func test_beyond_gifts() -> void:
	for k: String in Beyond.LIST:
		var low := high(5, Beyond.LIST[k].stage - 1)
		ok(Beyond.problem(low, low.disciples[0], k) != "", "%s is not for the realm below" % k)
		ok(Travel.ways(low, [low.disciples[0]]).has("void") == (Beyond.LIST[k].stage - 1 >= 10), "the void opens at Void Refining")
	var g := high(6, 8)
	var d: Dictionary = g.disciples[0]
	var far: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known).back()
	var before := Region.odds(g, [g.disciples[1]], far)
	ok(Beyond.use(g, d, "soul", {"site": far.id}) and far.known and Beyond.empty(g, d), "the soul finds a place")
	eq(Region.odds(g, [g.disciples[1]], far), mini(94, before + Beyond.HELP), "and helps whoever goes there")
	ok(Region.can_go(d) != "" and not Combat.wants_to_fight(g, d) and Hand.problem(g, d) != "", "the body stays where it is")
	eq(Beyond.taken(g, d), 2.0, "and is easy to hurt")
	d.qi = 100.0
	var hurt := d.duplicate(true)
	Beyond.struck(g, d)
	ok(not d.has("soul") and d.qi < hurt.qi, "a blow calls it back")
	ok(Beyond.problem(g, d, "soul") != "", "and then it has to rest")
	d.gifts.clear()
	Beyond.use(g, d, "soul", {"site": far.id})
	run_to(g, 0.6)
	ok(not d.has("soul"), "it comes home by itself")

func test_beyond_sense_and_void() -> void:
	var g := high(7, 10)
	var d: Dictionary = g.disciples[0]
	Husk.seize(g, g.disciples[2], "Somebody")
	var known: int = g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size()
	ok(Beyond.use(g, d, "sense"), "a mind over the land")
	ok(g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size() > known and g.husk.sure == g.disciples[2].id, "it finds places and people")
	ok(Afoot.seen(g, {"kind": "cart", "from": -1, "to": -1, "start": 0, "at": 1}), "every road lies open")
	var far: Dictionary = g.region.sites.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Region.hours(a) > Region.hours(b) else b)
	ok(Region.road(far, [d, g.disciples[1]], g) <= 3, "the far end of the map is two hours away")
	ok(Beyond.problem(g, d, "home") != "", "nobody to fetch yet")
	var two: Dictionary = g.disciples[1]
	ok(Region.send(g, [two.id], far.id), "one sets out alone")
	var n: int = g.disciples.size()
	g.enemies.append({"id": 1, "kind": "Ash wolf", "pos": Vector2(2, 2), "hp": 9.0, "max_hp": 9.0, "atk": 1.0, "human": false, "path": [], "cool": 9, "aim": "people", "loot": {}, "item": {}})
	ok(Beyond.use(g, d, "home") and g.disciples.size() == n + 1 and g.region.trips.is_empty(), "and is fetched home, even in a fight")
	ok(two.pos.distance_to(d.pos) < 2, "beside whoever fetched them")

func test_beyond_high() -> void:
	var g := high(8, 13)
	var d: Dictionary = g.disciples[0]
	var two: Dictionary = g.disciples[1]
	two.hp = 5.0
	ok(Beyond.use(g, d, "hill") and is_equal_approx(Beyond.taken(g, two), 0.6), "blows do less on an awake mountain")
	Beyond.hourly(g)
	ok(two.hp > 5.0, "and wounds close")
	for w: String in Beyond.WORDS:
		var x := high(9, 12)
		var e: Dictionary = x.disciples[0]
		for id: String in x.sects: x.sects[id].rel = 0.0
		var id: String = x.sects.keys()[0]
		x.sects[id].rel = -60.0
		if w == "halt": x.enemies = [{"id": 1, "kind": "Thief", "pos": Vector2(2, 2), "hp": 9.0, "max_hp": 9.0, "atk": 1.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}}]
		if w == "grow": x.nodes.filter(func(q: Dictionary) -> bool: return q.kind == "tree")[0].regrow = x.time + 999
		var raid: int = x.next_raid
		x.disciples[1].downed = true
		ok(Beyond.use(x, e, "word", {"word": w}), "a word: %s" % w)
		match w:
			"halt": ok(x.enemies[0].still > x.time, "they stand")
			"back": eq(x.next_raid, raid + 4 * Data.DAY, "they come later")
			"grow": ok(x.nodes.all(func(q: Dictionary) -> bool: return q.kind != "tree" or q.regrow <= x.time), "the trees stand")
			"peace": ok(x.sects[id].rel > -35, "they forget half of it")
			"well": ok(not x.disciples[1].downed, "they get up")
	g.enemies = []
	for i in 3: g.enemies.append({"id": 50 + i, "kind": "Thief", "pos": Vector2(4 + i, 4), "hp": 1e6, "max_hp": 1e6, "atk": 1.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}, "captain": i == 0})
	g.raiding = true
	ok(Beyond.use(g, d, "sky") and g.enemies[0].hp < g.enemies[0].max_hp - Person.attack(d) * 5, "the sky remembers who leads")

func test_beyond_storms() -> void:
	for stage in range(7, 13):
		ok(Beyond.face(stage).size() == 2, "a face for the storm out of %d" % stage)
	var g := high(10, 7)
	var d: Dictionary = g.disciples[0]
	var t := {"who": d.id, "wave": 0, "ward": 40, "temper": 0, "stage": 7, "qi": 100}
	d.demon = 0.0
	var calm := Trib.expected(g, t, "endure")
	d.demon = 100.0
	ok(Trib.expected(g, t, "endure")[1] > calm[1] * 1.3, "the fire burns what is not forgiven")
	t.stage = 8
	eq(Beyond.guard_cost(t), 30, "the wind loosens")
	t.stage = 9
	var wild := Trib.expected(g, t, "endure")
	ok(wild[1] > wild[0] * 2.5, "the empty storm")
	t.stage = 11
	t.wave = 2
	var beast := Trib.expected(g, t, "endure")
	t.wave = 1
	ok(beast[1] > Trib.expected(g, t, "endure")[1] * 1.5, "every third is a beast")
	var two: Dictionary = g.disciples[1]
	two.stage = 11
	ok(Beyond.beside(g, d)[0][1] == 16 and Beyond.beside(g, two).is_empty(), "whoever came further stands beside them")

func test_beyond_old_ones() -> void:
	for i in 3:
		for sure: bool in [true, false]:
			var g := high(20 + i, 13 if sure else 8)
			g.stock.spirit = 60
			g.fame = 30
			g.beyond.next = g.time
			Beyond.hourly(g)
			ok(g.event.get("id", "") == "beyond", "an old one comes to look")
			g.sects[g.event.sect].rel = 20.0
			var v := Events.view(g)
			ok(v.options.size() == 3 and not v.text.contains("%"), "they can be answered")
			Events.choose(g, i)
			ok(g.event.is_empty() and g.beyond.met == 1, "and go again")
	var came := 0
	for s in 12:
		var g := high(40 + s, 11)
		g.raid_sect = "kite" if g.sects.has("kite") else g.sects.keys()[0]
		g.raid_kind = "rival"
		g.enemies = [{"id": 1, "kind": "Swordsman", "pos": Vector2(2, 2), "hp": 100.0, "max_hp": 100.0, "atk": 10.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}, "captain": true}]
		g.beyond.rng = hash(s * 977) & 0xffffffff
		Beyond.arm(g)
		if g.enemies[0].has("ancestor"):
			came += 1
			ok(g.enemies[0].hp > 150 and g.enemies[0].atk > 12, "and is strong")
			var fame: int = g.fame
			Beyond.fell(g, g.enemies[0], g.disciples[0])
			ok(g.fame > fame, "it counts to have beaten one")
		g.enemies[0].erase("ancestor")
		g.sects[g.raid_sect].fear = g.time + 99
		Beyond.arm(g)
		ok(not g.enemies[0].has("ancestor"), "a house that was stared down leaves them asleep")
	ok(came > 2 and came < 12, "sometimes an ancestor comes: %d of 12" % came)

func test_beyond_in_chinese() -> void:
	Zh.on = true
	Zh.missed = {}
	var latin := RegEx.create_from_string("[A-Za-z]{2,}")
	var said := []
	for k: String in Beyond.LIST: said.append_array([Beyond.LIST[k].name, Beyond.LIST[k].does + "."])
	for w: String in Beyond.WORDS: said.append_array([Beyond.WORDS[w][0], Beyond.WORDS[w][2] + "."])
	for f: Array in Beyond.FACES.values(): said.append_array(f)
	for stage in [8, 12]:
		for i in 3:
			var g := high(60 + i, stage)
			g.stock.spirit = 60
			g.log = []
			var d: Dictionary = g.disciples[0]
			for k: String in ["sense", "home"]: if Beyond.can(d, k): Beyond.use(g, d, k)
			for w: String in Beyond.WORDS if stage == 12 else {}:
				d.gifts = {}
				Beyond.use(g, d, "word", {"word": w})
			d.gifts = {}
			Beyond.use(g, d, "soul", {"site": g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect != "")[i].id})
			said.append(Beyond.problem(g, d, "soul"))
			Beyond.struck(g, d)
			Beyond.opened(g, d)
			said.append(Beyond.problem(g, d, "soul"))
			g.beyond.next = g.time
			g.enemies = []
			Beyond.hourly(g)
			g.sects[g.event.sect].rel = 20.0
			var v := Events.view(g)
			said.append_array([v.title, v.text])
			for o: Array in v.options: said.append_array([o[0], o[1]])
			Events.choose(g, i)
			for l: Dictionary in g.log: said.append(l.text)
	for t: String in said: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s -> %s" % [t, Zh.of(t)])
	Zh.turn(false)

# --- 0.6 ---

func run_to(g: Dictionary, days: float) -> void:
	var end: int = g.time + int(days * Data.DAY)
	while g.time < end and not g.lost:
		Sim.step(g)
		if g.event: last_answer(g)
		if g.trib: g.trib = {}
		if g.bout: g.bout = {}
		g.fx.clear()

## The last answer that is open. There has to be one, or the game would stand still.
func last_answer(g: Dictionary) -> void:
	var all: Array = Events.view(g).options
	for i in range(all.size() - 1, -1, -1):
		if not all[i][2]: continue
		Events.choose(g, i)
		return
	ok(false, "a question that nobody can answer: %s" % g.event)
	g.event = {}

func staffed(s := 7, n := 6, stage := 4) -> Dictionary:
	var g := game(s)
	g.goal = 20
	for t: String in ["dorm", "dorm", "dorm", "dorm", "kitchen", "yard", "treasury"]: put(g, t)
	while Person.folk(g).size() < n: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	# The master stands behind the others.
	var me := Myself.here(g)
	g.disciples.erase(me)
	g.disciples.append(me)
	for d: Dictionary in g.disciples:
		Admission.season(d, stage)
		d.path = "body"
		d.rank = 2
		d.hp = Person.max_hp(d)
		d.born = g.time - 30 * Data.YEAR
		Arts.tally(g, d)
	g.next_raid = g.time + 9999 * Data.DAY
	g.next_event = g.next_raid
	g.next_want = g.next_raid
	return g

func test_old_save_5() -> void:
	var g := SaveGame.load_game("res://tests/v0.5.save")
	ok(not g.is_empty() and g.disciples.size() > 3, "a sect from 0.5 opens")
	ok(g.lessons.has("posts") and g.standing.has("raise") and g.me.has("born") and g.peak == {}, "and has everything new")
	ok(Steward.lesson(g) in ["", "want", "heir", "core"], "without lectures about what it knows: %s" % Steward.lesson(g))
	run_to(g, 12)
	ok(not g.lost, "and goes on")

func test_desk() -> void:
	var g := staffed()
	var d: Dictionary = g.disciples[0]
	d.rank = 0
	var key := func(k: String) -> Dictionary:
		for a: Dictionary in Steward.asks(g): if a.key.begins_with(k): return a
		return {}
	ok(key.call("rank").get("to", -9) == d.id, "a rank waits on the desk")
	ok(Steward.settle(g, key.call("rank"), "yes") and d.rank == 1, "and is given from there")
	ok(not Steward.settle(g, {"key": "rank%d" % 999, "to": 999}, "yes"), "what is settled stays settled")
	g.market.orders = [{"id": 501, "hall": "hearth", "from": "Salt Bridge", "sect": "", "taken": false, "until": g.time + 9999, "have": 0.0, "kind": "res", "what": "rice", "n": 20, "fee": 5}]
	ok(key.call("order").acts.size() == 2, "paid work can be taken or declined")
	ok(Steward.settle(g, key.call("order"), "take") and g.market.orders[0].taken, "taken")
	g.stock.rice = 30
	g.standing.keep.rice = 20
	ok(not Market.order_ready(g, g.market.orders[0]), "what is kept back is not handed over")
	g.standing.keep.rice = 0
	ok(Steward.settle(g, key.call("ready"), "give") and g.stock.rice == 10, "handed over")
	Halls.take_post(g, d, "guard")
	d.job.ask = 6
	g.stock.spirit = 100
	Steward.hourly(g)
	ok(d.job.ask == 6, "without orders nobody decides for you")
	for k: String in ["raise", "rank", "work", "champion", "land"]: g.standing[k] = true
	Steward.hourly(g)
	ok(d.job.ask == 0 and d.job.wage == 6, "a standing order agrees to the raise")
	d.job.ask = 9
	g.stock.spirit = 2
	Steward.hourly(g)
	ok(d.job.ask == 9, "but not with money we do not have")
	g.stock.spirit = 100
	g.cup.next = g.time + Data.DAY / 2
	Steward.hourly(g)
	ok(g.cup.who == Steward.champion(g).get("id", -1), "the strongest goes to the contest")
	for a: Array in Sim.alerts(g): ok(a.size() == 2 and a[0] is String, "chips have words")

func test_report() -> void:
	var g := staffed()
	g.time = 20 * Data.DAY + 5 * Data.HOUR
	g.disciples[0].rank = 0
	Sim.say(g, "Something bad", "bad")
	Sim.say(g, "Something dull", "info")
	run_to(g, 0.1)
	ok(g.report.get("show", false) and g.report.keys.size() > 0, "new matters open the report")
	ok(g.report.news.any(func(l: Dictionary) -> bool: return l.text == "Something bad") and g.report.news.all(func(l: Dictionary) -> bool: return l.tone != "info"), "the news leaves out what is dull")
	g.report.show = false
	Steward._lay(g)
	ok(not g.report.show, "old matters do not")
	g.standing.report = "daily"
	Steward._lay(g)
	ok(g.report.show, "unless you want it every morning")
	g.standing.report = "never"
	g.disciples[1].rank = 0
	Steward._lay(g)
	ok(not g.report.show, "or never")

func test_lessons() -> void:
	var g := game()
	ok(Steward.lesson(g) == "", "nothing to explain yet")
	g.goal = 3
	ok(Steward.lesson(g) == "world", "the world is explained when it opens: %s" % Steward.lesson(g))
	Steward.learned(g, "world")
	g.goal = 4
	ok(Steward.lesson(g) == "", "one thing at a time")
	g.time += Data.DAY
	ok(Steward.lesson(g) == "posts", "then the next")
	g.standing.teach = false
	ok(Steward.lesson(g) == "", "unless you have heard enough")
	eq(Steward.unread(g), [], "and nothing lies on the desk either")
	g.standing.teach = true
	g.lessons.at = -9999
	g.year.seen = "x"
	Steward._lay_out(g)
	ok("year" in Steward.unread(g), "what can wait lies on the desk")
	for id: String in Steward.URGENT: ok(Steward.LESSONS.has(id) and id not in Steward.unread(g), "%s is told at once" % id)
	ok(Sim.alerts(g).any(func(a: Array) -> bool: return a[1] == -33), "and one note says so")
	for id: String in Steward.unread(g): Steward.learned(g, id)
	Steward._lay_out(g)
	ok(not Sim.alerts(g).any(func(a: Array) -> bool: return a[1] == -33), "until it has been read")
	for id: String in Steward.LESSONS: ok(Steward.LESSONS[id].size() == 3 and Steward.LESSONS[id][1].length() < 330, "lesson %s is short" % id)

## A raid by one of the five sects that is about to be fought in the courtyard.
func raid(s: int, hard := 1, sect := "iron") -> Dictionary:
	var g := staffed(s)
	g.hard = hard
	g.time = 40 * Data.DAY
	g.raids = 4
	g.raid_kind = "rival"
	g.raid_sect = sect
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	for d: Dictionary in g.disciples:
		d.prio.guard = 3
		d.downed = false
		d.hp = Person.max_hp(d)
		d.pos = Vector2(World.center(g)) + Vector2(d.id % 3, d.id % 2)
	Battle.prepare(g)
	Battle.begin(g)
	Combat._spawn(g, "rival")
	return g

func test_battle() -> void:
	for a: String in ["sword", "crane", "tortoise"]:
		eq(["sword", "crane", "tortoise"].filter(func(b: String) -> bool: return Battle.beats(a, b)).size(), 1, "each formation is somebody's answer")
	for o: String in Captain.OUR: ok(Battle.ORDERS.has(o) and Captain.BOOK.has(o), "the captain knows our order " + o)
	for o: String in Captain.THEIR:
		ok(Battle.FOE.has(o) and Battle.MEET.has(o), "their order has words and weight: " + o)
		for k: String in Battle.MEET[o]: ok(k == "" or Battle.ORDERS.has(k), "met by a real order")
	eq(CaptainMind.W.size(), Captain.SIZE, "the mind fits the head")
	var g := raid(5)
	var head := Battle.chief(g)
	ok(not head.is_empty(), "someone leads them")
	ok(g.battle.foe.form in Battle.FORMS, "they have a formation")
	eq(Captain.sees(g, head, g.disciples).size(), Captain.IN, "what the captain sees")
	# The same moment read twice gives the same order; the difficulty changes only how sure they are.
	var seen := {}
	for i in 60: seen[Captain.choose(g, head, g.disciples)] = true
	ok(seen.size() > 1, "a captain cannot be learned by heart")
	# Formations and orders weigh on blows.
	var d: Dictionary = g.disciples[0]
	g.battle.known = {"sword": 50.0, "tortoise": 50.0}
	var fig := func(form: String, id: int) -> Dictionary: return {"form": form, "at": Vector2.ZERO, "way": Vector2.DOWN, "who": [id], "team": "lead", "up": true, "hold": 1.0, "light": 0.0, "off": Vector2.ZERO, "wide": 2.0}
	g.battle.figs = {"us": [fig.call("sword", d.id)], "them": [fig.call("crane", head.id)]}
	var good := Battle.ours(g, d, head)
	g.battle.figs.them[0].form = "tortoise"
	ok(good > Battle.ours(g, d, head) * 1.2, "the right formation tells")
	g.battle.figs = Zhen.fresh()
	var plain := Battle.theirs(g, d)
	g.battle.order = "back"
	ok(Battle.theirs(g, d) < plain, "falling back saves blood")
	g.battle.foe.order = "brace"
	g.battle.order = "charge"
	var rash := Battle.ours(g, d, head)
	g.battle.foe.order = "lure"
	ok(Battle.ours(g, d, head) > rash, "charge a split line, not a closed one")
	# Orders.
	g.battle.auto = true
	Battle.order(g, "hold")
	ok(not g.battle.auto and g.battle.order == "hold", "the master takes over by speaking")
	ok(Battle.post(g, d) != null, "holding is a place")
	g.battle.stations[d.id] = "back"
	ok(not Combat.wants_to_fight(g, d), "someone told to stay back stays back")
	g.battle.stations.clear()
	# The master's own hand works once.
	g.battle.act = "spring"
	d.hp = 5.0
	ok(Battle.act(g) and d.hp > 5, "a breath of spring")
	ok(not Battle.act(g), "and only once")
	# Without the captain there are no orders and no formation.
	g.battle.foe.order = "press"
	g.enemies.erase(head)
	Battle.fell(g, head, d)
	Battle.tick(g)
	eq(g.battle.foe.order, "", "nobody gives orders")
	eq(g.battle.now.them, "", "and nothing holds them together")
	ok(g.battle.marks.size() > 0, "it is remembered as the turn of the fight")

func test_battle_memory() -> void:
	var g := raid(6, 2, "moss")
	g.battle.held = "sword"
	Battle.over(g, true)
	eq(Battle.usual(g, "moss"), "sword", "they remember what they met")
	eq(Battle.usual(g, "iron"), "", "and others do not know it")
	ok(g.battle.report.won and g.battle.unseen, "there is an account of it")
	g.sects.moss.seen = {"sword": 4.0}
	var ready := 0
	for i in 200:
		Battle.prepare(g)
		if Battle.beats(g.battle.foe.form, "sword") and g.battle.foe.why == "seen": ready += 1
	ok(ready > 120, "they come prepared for it")
	g.hard = 0
	ready = 0
	for i in 200:
		Battle.prepare(g)
		ready += int(g.battle.foe.why == "seen")
		eq(g.battle.foe.said, g.battle.foe.form, "nobody lies on Gentle")
	ok(ready < 60, "Gentle enemies seldom learn")
	# The captain expects what we have done before.
	g = raid(7, 2, "moss")
	g.battle.order = "hold"
	ok(Captain.expect(g)[Captain.OUR.find("charge")] < 0.01, "nothing is expected without reason")
	g.sects.moss.ways = {"hold": {"charge": 9.0, "hold": 1.0}}
	ok(Captain.expect(g)[Captain.OUR.find("charge")] > 0.4, "a habit is")
	# Beasts have no captain.
	g = raid(8)
	g.enemies = []
	g.raid_kind = "beast"
	g.raid_sect = ""
	g.band.kind = "beast"
	Battle.prepare(g)
	Battle.begin(g)
	Combat._spawn(g, "beast")
	ok(Battle.chief(g).is_empty(), "beasts follow nobody")
	Battle.tick(g)
	eq(g.battle.now.them, "", "and stand in no line")

func test_battle_whole() -> void:
	for hard in 3:
		var g := raid(20 + hard, hard, ["iron", "reed", "kite"][hard])
		var i := 0
		while g.raiding and i < 700:
			Sim.step(g)
			i += 1
		ok(not g.raiding, "a raid ends")
		ok(not g.battle.report.is_empty(), "and is told afterwards")
		eq(g.battle.foe, {}, "nothing is left over")
	# A sect saved before there were battles to command.
	var g := game(9)
	g.erase("battle")
	for k: String in g.sects:
		g.sects[k].erase("seen")
		g.sects[k].erase("ways")
	Sim.upgrade(g)
	ok(g.battle.known.has("tortoise"), "an old sect knows one formation")
	g.raid_kind = "rival"
	g.raid_sect = "reed"
	Battle.prepare(g)
	Battle.begin(g)
	Combat._spawn(g, "rival")
	g.battle.held = "tortoise"
	Battle.over(g, true)
	eq(Battle.usual(g, "reed"), "tortoise", "and is remembered too")
	# The formation master.
	g.battle.study = 0.0
	var wise: Dictionary = g.disciples[0]
	for i in 200: Battle.study(g, wise, 10)
	eq(g.battle.known.size(), 1, "without a manual, only a formation master works anything out")
	wise.job = {"id": "arraymaster"}
	for i in 200: Battle.study(g, wise, 10)
	ok(Halls.holders(g, "arraymaster").has(wise), "there is one now")
	ok(g.battle.known.size() > 5 and g.battle.known.keys().all(func(k: String) -> bool: return Forms.LIST[k].tier <= 2), "who finds the simpler ones alone, and never the great ones")

func test_updates() -> void:
	for x: Array in [["0.9.1", "0.9.0", true], ["v0.10.0", "0.9.9", true], ["1.0", "0.99.9", true], ["0.9.0", "0.9.0", false], ["0.8.9", "0.9.0", false], ["junk", "0.9.0", false], ["0.9", "0.9.0", false]]:
		eq(Updater.newer(x[0], x[1]), x[2], "%s after %s" % [x[0], x[1]])
	var sum := "sha256:" + "a".repeat(64)
	var make := func(url: String, digest: String) -> String:
		return JSON.stringify({"tag_name": "v9.1.0", "body": "**Big.** Open `Cloudroot.apk` on the phone.\n\n- **One.** Thing", "assets": [{"browser_download_url": url + ".sha256", "digest": sum, "size": 9}, {"browser_download_url": url, "digest": digest, "size": 5}]})
	var good := Updater.read(make.call(Updater.HOME + "v9.1.0/a.apk", sum), Updater.HOME)
	eq([good.version, good.size, good.sum, good.notes], ["9.1.0", 5, "a".repeat(64), "- One. Thing"], "a release is understood")
	eq(Updater.read(make.call("https://example.com/a.apk", sum), Updater.HOME), {}, "nothing from anywhere else")
	eq(Updater.read(make.call(Updater.HOME + "a.apk", ""), Updater.HOME), {}, "nothing that cannot be checked")
	for junk: String in ["", "[]", "{", "{\"tag_name\": 4}", "{\"tag_name\": \"v1\", \"assets\": [3]}"]: eq(Updater.read(junk, Updater.HOME), {}, "nonsense is refused")

func test_plans() -> void:
	for plan: String in Combat.PLANS:
		var g := staffed(11)
		g.hard = 2
		g.time = 60 * Data.DAY
		g.raids = 5
		g.raid_kind = "rival"
		g.raid_sect = "iron"
		g.plan = plan
		if plan == "away":
			Region.send(g, [g.disciples[0].id, g.disciples[1].id], g.region.sites.filter(func(s: Dictionary) -> bool: return s.known and s.kind != "seat")[0].id)
		g.next_thief = g.time + 9 * Data.DAY  # a thief in the same night is another story
		g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
		Combat._spawn(g, "rival")
		var aims: Array = g.enemies.map(func(e: Dictionary) -> String: return e.aim)
		if plan == "purse": ok(aims.all(func(a: String) -> bool: return a == "stores"), "all of them want the stores")
		if plan == "wounded": ok(aims.all(func(a: String) -> bool: return a == "weak"), "all of them hunt the weak")
		if plan == "fire": ok(aims.has("rooms"), "they burn")
		if plan == "flank": ok(g.enemies[0].pos.distance_to(g.enemies[1].pos) > 12, "two sides: %s" % g.enemies[0].pos.distance_to(g.enemies[1].pos))
		run_to(g, 1.2)
		ok(not g.raiding, "%s ends" % plan)
	var g := staffed(12)
	g.hard = 2
	g.raids = 5
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	var seen := {}
	for i in 60:
		g.stock.spirit = [5, 120][i % 2]
		for d: Dictionary in g.disciples: d.hp = Person.max_hp(d) * (0.3 if i % 3 == 0 else 1.0)
		Combat.scout(g)
		seen[g.plan] = seen.get(g.plan, 0) + 1
		if g.plan == "night": ok(Brain.hour({"time": g.next_raid}) < 1.1 and g.next_raid > g.time + 6 * Data.HOUR, "night falls first: %s" % Brain.hour({"time": g.next_raid}))
	ok(seen.size() >= 3 and seen.has("purse") and seen.has("wounded"), "they look for the weak spot: %s" % seen)
	g.hard = 0
	Combat.scout(g)
	ok(g.plan == "", "a gentle world has no plans")

func test_hardship() -> void:
	for id: String in Hardship.LIST:
		var g := staffed(9)
		g.hard = 2
		g.stock.wood = 0
		g.stock.rice = 200
		g.pills.heal = 1
		g.want = {"id": id, "from": g.time + Data.DAY, "until": g.time + 4 * Data.DAY}
		ok(not Hardship.active(g) and Hardship.text(g).length() > 10 and not Hardship.text(g).contains("%"), "%s is announced: %s" % [id, Hardship.text(g)])
		var hp: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0)
		g.time += Data.DAY
		for i in 2: Hardship.daily(g)
		var now: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0)
		ok(Hardship.active(g), "%s has come" % id)
		if id in ["frost", "fever"]: ok(now < hp, "%s hurts" % id)
		if id == "drought": ok(Hardship.mod(g, "field", 1.0) < 0.5 and Market.aim(g, "rice") > 1.2, "rice is slow and dear")
		if id == "thin": ok(Hardship.mod(g, "qi", 0) == -25, "Qi is thin")
		if id == "fever": ok(g.pills.heal == 0, "a pill was used")
		ok(g.stock.rice < 200 or Halls.has_room(g, "treasury"), "merciless stores leak")
		g.time += 5 * Data.DAY
		Hardship.daily(g)
		ok(g.want.is_empty() and g.next_want > g.time, "%s passes" % id)
	var g := staffed(9)
	g.next_want = g.time
	Hardship.daily(g)
	ok(g.want.size() > 0 and g.want.from == g.time + 2 * Data.DAY, "two days of warning")

func test_heir() -> void:
	var g := staffed()
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	var wife: Dictionary = g.disciples[2]
	Lives.wed(g, d, wife, true)
	d.loyal = 100.0
	d.path = "sword"
	ok(Heir.candidates(g).size() == 6, "six could follow you")
	ok(not Heir.pressing(g), "there is time")
	g.me.born = g.time - 69 * Data.YEAR
	ok(Heir.pressing(g) and Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "heir"), "and then there is not")
	for i in 40:
		if g.me.heir == d.id: break
		d.declined = -999999
		Heir.ask(g, d)
	ok(g.me.heir == d.id and not Heir.pressing(g), "named")
	var was: String = g.me.name
	var before := Person.attack(o)
	ok(Heir.succeed(g, "age"), "the seat changes hands")
	ok(g.me.name == d.name and Myself.of(g).id == d.id and not Person.folk(g).has(d) and g.line[0].name == was, "you are %s now" % g.me.name)
	ok(Person.attack(o) > before, "the new seat's gift reaches everyone")
	ok(Master.heart(g, wife.id).get("state", "") == "married" and wife.spouse and wife.partner == -1, "and their marriage is yours")
	ok(g.event.id == "seat" and Events.view(g).options.size() == 1, "you are told")
	Events.choose(g, 0)
	ok(g.event.is_empty(), "and sit down")
	ok(Heir.aside_problem(g) != "" and Heir.sky_problem(g) != "", "not again so soon")
	run_to(g, 3)
	# nobody named
	var h := staffed(8)
	h.me.born = h.time - 300 * Data.YEAR
	for i in 25: if h.line.is_empty(): run_to(h, 1)
	ok(h.line.size() == 1 and not h.lost, "someone always sits down in the end")
	# through the sky
	var s := staffed(9)
	put(s, "altar")
	s.endless = true
	s.risen = 1
	s.fame = 200
	s.me.heir = s.disciples[0].id
	ok(Heir.sky_problem(s) == "" and Heir.succeed(s, "sky") and s.sky.size() == 1 and s.risen == 2, "or leaves upwards")

func test_return() -> void:
	for tale: String in ["foe", "friend", "caught"]:
		for i in 4:
			for s in 2:
				var g := staffed(20 + s)
				g.stock.spirit = 40
				var d: Dictionary = g.disciples[0]
				d.bonds[g.disciples[1].id] = 60.0
				Lives.loyalty(g, d, -7, "My wages were not paid")
				Saga.leave(g, d, "kite", "friend" if tale == "friend" else "foe")
				Person.remove(g, d, false)
				ok(g.exiles.size() == 1 and g.exiles[0].why == "wages", "they remember why")
				g.event = {"id": "saga", "tale": tale, "x": d.id, "recruit": g.exiles[0].person}
				var v := Events.view(g)
				if i >= v.options.size(): continue
				ok(not (v.title + v.text + str(v.options)).contains("%s") and not v.text.contains("{"), "%s reads well" % tale)
				Events.choose(g, i)
				ok(g.event.is_empty() or g.event.id != "saga", "%s %d is settled" % [tale, i])
				run_to(g, 4)
				ok(g.disciples.filter(func(x: Dictionary) -> bool: return x.id == d.id).size() <= 1 and not g.lost, "nobody is here twice")
	# leading a raid, falling, and being judged
	var g := staffed(33, 8, 6)
	var d: Dictionary = g.disciples[0]
	Lives.betray(g, d, "kite")
	ok(g.exiles.size() == 1 and g.exiles[0].sect == "kite", "a traitor is remembered")
	Saga._lead(g, g.exiles[0])
	ok(g.raid_sect == "kite" and g.next_raid < g.time + 2 * Data.DAY, "and comes back at the head of others")
	g.time = 40 * Data.DAY
	g.next_raid = g.time
	Sim.step(g)
	var led: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.has("exile"))
	ok(led.size() == 1 and led[0].name == d.name, "walking in front")
	if led: Combat._hit_enemy(g, led[0], 99999, g.disciples[0])
	for e: Dictionary in g.enemies.duplicate(): Combat._hit_enemy(g, e, 99999, g.disciples[0])
	run_to(g, 0.1)
	ok(g.exiles.size() == 1 and g.exiles[0].state == "caught", "caught")
	Saga.daily(g)
	ok(g.event.get("tale", "") == "caught", "and judged")

func test_blood() -> void:
	var g := staffed()
	var a: Dictionary = g.disciples[0]
	var foe: Dictionary = g.disciples[1]
	var c: Dictionary = g.disciples[2]
	c.parents = [a.id]
	a.feud = foe.id
	foe.feud = a.id
	Person.remove(g, a, true)
	ok(g.vows.size() == 1 and g.vows[0].child == c.id and g.vows[0].foe == foe.id, "a child remembers")
	# the debt passes on again
	var son: Dictionary = g.disciples[3]
	son.parents = [foe.id]
	Person.remove(g, foe, true)
	ok(g.vows.any(func(v: Dictionary) -> bool: return v.child == c.id and v.foe == son.id), "and so does the other side: %s" % [g.vows])
	for i in 3:
		var h := staffed(40 + i)
		h.event = {"id": "saga", "tale": "vow", "who": h.disciples[0].id, "other": h.disciples[1].id, "of": "Lin Heyu"}
		ok(Events.view(h).options.size() == 3, "three ways")
		Events.choose(h, i)
		ok(h.event.is_empty(), "vow %d" % i)
		h.event = {"id": "saga", "tale": "stranger", "of": "Lin Heyu", "recruit": Person.create(h, Vector2.ONE)}
		ok(Events.view(h).title.length() > 3, "stranger")
		Events.choose(h, i)
		run_to(h, 2)
	g.vows = [{"child": -1, "foe": -1, "of": "Mo Anzhi", "stage": 4, "at": 0}]
	Saga._vows(g)
	ok(g.event.get("tale", "") == "stranger" and g.event.recruit.name.begins_with("Mo"), "someone's child comes")

func test_letters() -> void:
	for i in 3:
		var g := staffed(50 + i)
		var home: Dictionary = g.disciples[0]
		var other: Dictionary = g.disciples[1]
		g.me.hearts = [{"who": home.id, "person": {}, "bond": 60.0, "state": "married", "since": g.time, "secret": false}, {"who": other.id, "person": {}, "bond": 60.0, "state": "lover", "since": g.time, "secret": true}]
		var c := Lives.born(g, home, {"name": g.me.name, "roots": g.me.roots, "stage": 5})
		c.mine = true
		c.parents = [home.id]
		c.since = g.time - 12 * Data.DAY
		var found := false
		for k in 200:
			found = Saga._letters(g)
			if found: break
		ok(found and g.event.tale == "letters", "a child reads")
		Events.choose(g, i)
		ok(g.event.is_empty() or g.event.id == "found", "answered %d" % i)
		if i == 2: ok(Master.heart(g, other.id).is_empty(), "it is over")
		run_to(g, 2)

func test_sects_change() -> void:
	var g := staffed()
	var was: String = Sects.ALL.kite.name
	g.region.sites.filter(func(s: Dictionary) -> bool: return Region.LAND.has(s.kind))[0].owner = "kite"
	g.wars = [{"a": "kite", "b": "iron", "until": g.time + 99999}]
	Sects.fall(g, "kite", "iron")
	ok(Sects.ALL.kite.name != was and g.wars.is_empty() and Region.held(g, "iron").size() == 1, "%s fell, %s rose" % [was, Sects.ALL.kite.name])
	ok(g.region.sites.any(func(s: Dictionary) -> bool: return s.sect == "kite" and s.name == Sects.ALL.kite.name), "on the same peak")
	var name: String = Sects.ALL.kite.name
	ok(SaveGame.store(g, "user://sects.save"), "stored")
	var fresh := game(3)
	ok(Sects.ALL.kite.name == was, "another game keeps its own sects")
	run_to(fresh, 1)
	var back := SaveGame.load_game("user://sects.save")
	ok(Sects.ALL.kite.name == name, "and a loaded one gets its own back")
	run_to(back, 6)
	g.sects.iron.gen = 1
	g.goal = 19
	ok(Goals.met(g), "a fallen Iron Lotus takes no tribute")

func test_above() -> void:
	for id: String in ["skyletter", "skyrain", "skyteacher", "skyhound", "skytax", "skyrival"]:
		for i in 3:
			var g := staffed(60 + i)
			g.stock.spirit = 60
			g.stock.rice = 60
			Tales.begin(g, [id], {"above": "Lin Heyu", "face": {}})
			ok(g.event.get("id", "") == id and Events.view(g).text.contains("Lin Heyu"), "%s names them" % id)
			Events.choose(g, i)
			run_to(g, 1.5)
	var g := staffed(61, 7, Endless.TOP)
	g.endless = true
	var d: Dictionary = g.disciples[0]
	Endless.ascend(g, d)
	ok(g.sky.size() == 1 and g.sky[0].name == d.name, "remembered above")
	g.next_sky = g.time
	var told := 0
	for i in 40:
		g.next_sky = maxi(1, g.time)
		Above.daily(g)
		if g.event:
			told += 1
			Events.choose(g, 0)
		g.raid_warned = false
		g.next_raid = g.time + 99999
		g.enemies = []
		g.time += Data.DAY
	ok(told >= 20, "they write: %d" % told)

func test_peak() -> void:
	var g := staffed(70, 10)
	ok(Peak.problem(g) != "", "no land, no house")
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
	s.owner = "us"
	s.known = true
	for r: String in Peak.COST: g.stock[r] = 200
	ok(Peak.problem(g) == "", "now we can: %s" % Peak.problem(g))
	var ids: Array = g.disciples.slice(0, 3).map(func(d: Dictionary) -> int: return d.id)
	var beds := Admission.free_beds(g)
	ok(Peak.found(g, s.id, ids, "field") and g.disciples.size() == 8 and g.peak.people.size() == 3, "founded")
	ok(Admission.free_beds(g) == beds + 3, "three beds are free")
	ok(Person.any(g, ids[1]).get("id", -1) == ids[1] and Sects.my_power(g) > 0, "they are still ours")
	var rice: int = g.stock.rice
	Peak.daily(g)
	ok(g.stock.rice == rice + 6, "rice comes home")
	ok(Peak.act(g, "letter") and not Peak.act(g, "letter"), "one letter at a time")
	for id: String in Tales.LIST.keys().filter(func(x: String) -> bool: return x.begins_with("peak") and x != "peaksplit"):
		for i in 3:
			g.event = {}
			Tales.begin(g, [id], {"who": g.peak.head})
			ok(not str(Events.view(g)).contains("{who}") and (Events.view(g).title + Events.view(g).text).contains(g.peak.name), "%s" % Events.view(g).title)
			Events.choose(g, i)
	ok(SaveGame.store(g, "user://peak.save") and SaveGame.load_game("user://peak.save").peak.people.size() == 3, "it is saved")
	var before: int = g.disciples.size()
	ok(Peak.recall(g, g.peak.people[1]) and g.disciples.size() == before + 1, "someone comes home")
	ok(Peak.send(g, g.disciples[0]), "someone else goes")
	g.stock.rice = 900
	g.stock.meals = 900
	run_to(g, 30)
	ok(not g.lost, "a month passes: %s" % [g.log.slice(-5).map(func(l: Dictionary) -> String: return l.text)])
	# parting
	for kindly: bool in [true, false]:
		var h := staffed(71, 10)
		var t: Dictionary = h.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
		t.owner = "us"
		for r: String in Peak.COST: h.stock[r] = 200
		Peak.found(h, t.id, h.disciples.slice(0, 3).map(func(d: Dictionary) -> int: return d.id), "watch")
		var chief: String = Person.any(h, h.peak.head).name
		Tales.begin(h, ["peaksplit"], {"who": h.peak.head})
		Peak.part(h, kindly)
		ok(h.peak.is_empty() and Sects.ALL.values().any(func(x: Dictionary) -> bool: return x.leader == chief), "%s leads a sect now" % chief)
		run_to(h, 3)
	# losing the land
	var h := staffed(72, 10)
	var t: Dictionary = h.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
	t.owner = "us"
	for r: String in Peak.COST: h.stock[r] = 200
	Peak.found(h, t.id, h.disciples.slice(0, 3).map(func(d: Dictionary) -> int: return d.id), "vein")
	t.owner = "iron"
	Peak.daily(h)
	ok(h.peak.is_empty() and h.disciples.size() == 11, "everyone walks home")

## Nobody can listen here, so the sounds are measured.
func test_sounds() -> void:
	var s := Sound.new()
	s._clips = s.clips()
	ok(s.ready_now(), "sounds are made")
	for name: String in s._clips:
		var w: AudioStreamWAV = s._clips[name]
		var n := w.data.size() / 2
		var top := 0
		var full := 0
		var sum := 0.0
		for i in n:
			var v := absi(w.data.decode_s16(i * 2))
			top = maxi(top, v)
			full += int(v >= 31990)
			sum += v
		ok(top > 3000 and sum / n > 60, "%s is heard: peak %d mean %d" % [name, top, sum / n])
		ok(full < n / 200, "%s does not clip: %d of %d" % [name, full, n])
		if w.loop_mode == AudioStreamWAV.LOOP_DISABLED: ok(absi(w.data.decode_s16(n * 2 - 2)) < 1300, "%s ends quietly: %d" % [name, w.data.decode_s16(n * 2 - 2)])
		else: ok(absi(w.data.decode_s16(0) - w.data.decode_s16(w.loop_end * 2 - 2)) < 9000, "%s has no seam: %d" % [name, w.data.decode_s16(0) - w.data.decode_s16(w.loop_end * 2 - 2)])
	for m: Dictionary in Sound.MODES.values() + [Sound.BATTLE]:
		for i in 30:
			var last := 0.0
			for n: Array in s.phrase(m):
				ok(n[0] >= last and s._clips.has(n[1]) and n[2] > 0.2 and n[2] < 5.0, "a note that can be played: %s" % [n])
				if n[1] != "drum":
					var semi: float = 12 * log(n[2] * 196.0 / m.root) / log(2)
					ok(m.steps.any(func(x: int) -> bool: return absf(fposmod(semi - x + 0.5, 12) - 0.5) < 0.01), "in the scale: %s" % semi)
				last = n[0]
	for k: String in Sound.HALLS:
		ok(s._clips.has(Sound.HALLS[k][0]) and (k == "build" or Data.ROOMS.has(k)), "hall %s" % k)
	s.free()

func test_ladder() -> void:
	var g := Sim.new_game(77, "Ladder")
	var d: Dictionary = g.disciples[0]
	d.law = "tide"
	var seen := []
	for st in range(1, 7):
		d.stage = st
		for f: float in [0.0, 0.4, 0.7]:
			d.qi = Cultivation.need(d) * f
			if not seen.has(Cultivation.title(d)): seen.append(Cultivation.title(d))
	ok(seen.size() == 12 and seen[0] == "Qi Refining, layer 1" and seen[8] == "Qi Refining, layer 9" and seen[11] == "Foundation, late", "nine layers, then three steps: %s" % [seen])
	d.stage = 3
	d.qi = Cultivation.need(d)
	ok(Cultivation.han(d) == "炼气圆满", "a full vessel is a peak")
	d.stage = 8
	d.qi = Cultivation.need(d) * 0.5
	ok(Cultivation.title(d) == "Nascent Soul, middle" and Cultivation.han(d) == "元婴中期", "later realms have steps too")
	var last := 0.0
	for st in Data.STAGES.size():
		d.stage = st
		for f: float in [0.0, 0.34, 0.67]:
			d.qi = Cultivation.need(d) * f if st < Endless.TOP else 0.0
			ok(Person.max_hp(d) >= last, "nobody grows weaker by climbing")
			last = Person.max_hp(d)
	ok(Data.LIFESPAN.size() == Data.REALMS.size() and Data.STAGES[-1].realm == Data.REALMS.size() - 1 and Endless.TOP == Data.STAGES.size() - 1, "every realm has its years")
	# Qi inside a stage lifts a layer and says so.
	d.stage = 1
	d.qi = 0.0
	g.fx.clear()
	Cultivation.gain(g, d, 100)
	ok(g.fx.any(func(x: Dictionary) -> bool: return x.kind == "layer" and x.text == "炼气二层"), "a layer is seen")
	# Things: a higher tier is always better, whatever the grade.
	var was := 0.0
	var qi := 0
	for t in 5:
		for gr in 4:
			var it := Items.make(g, "weapon", "sword", t, "", gr)
			ok(Items.stats(it).attack > was, "%s beats the one before" % Items.stamp(it))
			was = Items.stats(it).attack
			var a: Dictionary = g.arts[Arts.invent(g, "heart", "water", t, "", "", gr)]
			# A named method may give Qi of its own on top; what is compared is what every method of its tier gives.
			var own: float = Canon.HEARTS[a.canon][4].get("qi", 0.0) * Data.GRADE_MULT[gr] if a.canon else 0.0
			ok(Arts.effects(a).qi - own >= qi, "%s too" % Items.stamp(a))
			qi = roundi(Arts.effects(a).qi - own)
	var fine := Items.make(g, "weapon", "sword", 2, "", 3)
	ok(Items.full_tier(fine) == "Peerless grade spirit artifact 极品灵器", Items.full_tier(fine))
	ok(Items.stamp(Items.make(g, "beast", Data.GEAR.beast.keys()[0], 2)) == "三阶", "beasts go by order")
	d.gear.weapon = Items.make(g, "weapon", "sword", 2, "", 1)
	ok(Items.better(d, fine) and not Items.better(d, Items.make(g, "weapon", "sword", 1, "", 3)), "people know a better grade when they see one")
	var hands := [0, 0]
	for i in 400:
		hands[0] += Items.roll_grade(g, 0)
		hands[1] += Items.roll_grade(g, 20)
	ok(hands[1] > hands[0] * 1.3, "skill shows: %s" % [hands])
	# An old save: things without a grade are middling, and those at the old summit stand at the new one.
	fine.erase("grade")
	ok(Items.grade(fine) == 1, "ungraded is middling")
	d.stage = 10
	g.v = 2
	Sim.upgrade(g)
	ok(d.stage == Endless.TOP, "the summit is still the summit")

func test_tide() -> void:
	var g := game()
	g.hard = 2
	g.band = {"kind": "beast", "dead": 2}
	Combat._turn(g)
	ok(g.tide < -0.2, "after a bad raid the next is smaller")
	g.band = {"kind": "beast"}
	for i in 12: Combat._turn(g)
	ok(g.tide > 0.2 and g.tide <= 0.3, "a sect that never bleeds draws a crowd: %s" % g.tide)
	g.told = {}
	var got := []
	for i in 5:
		g.event = {}
		Tales.begin(g, ["peakwell", "peakcook", "peakghost", "peakharvest", "peakguest"], {"who": g.disciples[0].id})
		got.append(g.last_event)
	ok(got.all(func(x: String) -> bool: return got.count(x) == 1), "five stories, five different ones: %s" % [got])

func test_polish() -> void:
	# The watchtower keeps its promise.
	var g := staffed(80, 10)
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
	s.owner = "us"
	s.known = true
	for r: String in Peak.COST: g.stock[r] = 200
	g.goal = 22
	ok(not Goals.met(g), "a daughter house is asked for")
	Peak.found(g, s.id, g.disciples.slice(0, 3).map(func(d: Dictionary) -> int: return d.id), "watch")
	ok(Goals.met(g), "and counts")
	g.guests = []
	Guests.call_allies(g)
	ok(g.guests.size() == 2 and g.guests.all(func(u: Dictionary) -> bool: return u.stage == "fight" and u.title == g.peak.name), "two come running")
	# Six letters pass before one comes round again.
	var said := []
	for i in 9:
		g.event = {}
		g.peak.bond = 80.0
		g.peak.next = g.time
		Peak.daily(g)
		ok(g.event.id not in said.slice(-6), "a new letter: %s" % g.event.id)
		said.append(g.event.id)
	g.goal = 20
	g.me.heir = -1
	g.line = []
	ok(not Goals.met(g), "an heir is asked for")
	g.me.heir = g.disciples[0].id
	ok(Goals.met(g), "and named")
	g.goal = 21
	ok(not Goals.met(g), "nobody has come back yet")
	Saga.leave(g, g.disciples[1], "", "friend")
	g.exiles[0].at = g.time
	g.event = {}
	Saga.daily(g)
	ok(g.event.get("tale", "") == "friend" and Goals.met(g), "now they have")
	# Someone who finished every goal in 0.6.0 gets the new ones.
	var old := SaveGame.load_game("res://tests/v0.5.save")
	old.goal = 21
	ok(Goals.now(old).size() == 3 and old.hints == {}, "an old sect has something to do again")

## A grown sect with the world's treasures set out.
func legends(s := 80) -> Dictionary:
	var g := staffed(s, 8)
	g.goal = 12
	g.time = 70 * Data.DAY
	g.next_raid = g.time + 40 * Data.DAY
	g.treasures.next = 1 << 40
	g.treasures.ask = 1 << 40
	g.next_event = g.time + 40 * Data.DAY
	for d: Dictionary in g.disciples: d.born = g.time - 25 * Data.YEAR
	return g

func own(g: Dictionary, id: String, d := {}) -> Dictionary:
	Relics.win(g, id, "Found")
	var it := Relics.piece(g, id)
	if d: Items.wear(g, d, it)
	else: g.vault.append(it)
	return it

func test_relic_world() -> void:
	for s in 8:
		var g := game(s + 1)
		ok(Relics.with(g, "sect").size() == 3 and Relics.with(g, "prize").size() == 1, "three are held, one is a prize")
		ok(g.treasures.list.size() == Relics.LEGEND.size() + Relics.MYTH.size(), "all are somewhere")
	var hans := {}
	for id: String in Relics.LEGEND.keys() + Relics.MYTH.keys():
		var d: Dictionary = Relics.LEGEND.get(id, Relics.MYTH.get(id, {}))
		ok(Relics.POWER.has(d.power) and Data.GEAR[d.slot].has(d.kind) or d.slot == "beast", "%s has a power and a shape" % id)
		ok(d.clues.size() == (3 if Relics.MYTH.has(id) else 2) and d.clues.all(func(c: String) -> bool: return c.contains("{place}")), "%s leaves a trail" % id)
		ok(not hans.has(d.han), "one name each")
		hans[d.han] = 1
	for slot: String in Relics.MADE: for m: Array in Relics.MADE[slot]: ok(Relics.POWER.has(m[2]), "%s can do something" % m[0])
	var g := legends()
	var it := Relics.piece(g, "snowless")
	ok(Items.stats(it).attack > Items.stats(Items.make(g, "weapon", "sword", 4, "", 3)).attack, "better than anything made")
	ok(Items.tier_text(it) == "legendary treasure" and Items.stamp(it) == "传世灵宝" and Items.better(g.disciples[0], it), Items.describe(g, it))
	ok(Items.rank(Relics.piece(g, "banner")) > Items.rank(it), "and the old ones stand above that")

func test_relic_trail() -> void:
	for id: String in Relics.LEGEND.keys() + Relics.MYTH.keys():
		var got := false
		var g := legends(90)
		for d: Dictionary in g.disciples: grown(g, g.disciples.find(d), 7)
		Relics.rumour(g, id)
		ok(g.event.tale == "rumour" and not Events.view(g).text.contains("{"), "%s is talked about" % id)
		Events.choose(g, 0)
		var party: Array = [g.disciples[0].id, g.disciples[1].id]
		for n in 30:
			if g.treasures.list[id].at != "rumour": break
			var s := Region.site(g, Relics.next_stop(Relics.entry(g, id)))
			s.ready = 1 << 40  # a trail does not care that a place has been picked clean
			Relics.entry(g, id).erase("rest")
			ok(s.known and Region.send(g, party, s.id), "the way is known: %s" % Region.problem(g, party, s))
			var t: Dictionary = g.region.trips[-1]
			t.road = false
			Region._arrive(g, t, s)
			ok(g.event.get("id", "") == "relic", "the place has something to say")
			var v := Events.view(g)
			ok(not str(v).contains("{who") and not v.text.contains("{"), "in full sentences")
			Events.choose(g, n % 2 if g.event.tale == "guard" else 0)
			ok(g.event.is_empty(), "and it is settled")
			for d: Dictionary in t.party: d.hp = Person.max_hp(d)
			Region._home(g, t)
			g.event = {}
			g.stock.spirit = 60
			g.stock.herbs = 60
		ok(g.treasures.list[id].at == "ours", "%s was found in the end" % id)
		ok(not Relics.find(g, id).is_empty(), "%s is really here" % id)
		if Relics.LEGEND.has(id) and Relics.LEGEND[id].slot == "beast": ok(Relics.find(g, id).where == "worn", "and has chosen somebody")
	# Left alone, a rival is quicker.
	var g := legends()
	Relics.rumour(g, "drunkard")
	g.event = {}
	g.time = Relics.entry(g, "drunkard").until + 1
	Relics.daily(g)
	ok(Relics.entry(g, "drunkard").at == "sect", "someone else followed it")
	# In endless play the talk turns to older things, twice at the most.
	g.endless = true
	g.time = 100 * Data.DAY
	for id: String in ["snowless", "lastgate"]: own(g, id)
	var quiet := 0
	for n in 200:
		g.treasures.next = 0
		# Legends that led nowhere may be spoken of again; the oldest things never are.
		for id: String in Relics.with(g, "rumour"): Relics.entry(g, id).at = "gone" if Relics.is_myth(id) else "unheard"
		var held := Relics.with(g, "sect").size()
		g.event = {}
		Relics._rumours(g)
		quiet += int(Relics.with(g, "sect").size() > held)
	ok(Relics.MYTH.keys().filter(func(id: String) -> bool: return Relics.entry(g, id).at != "unheard").size() == 2, "two mythical trails in one long life")
	ok(quiet > 0, "and rivals find some without us")

func test_relic_hands() -> void:
	var g := legends()
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	own(g, "snowless", d)
	Relics.daily(g)
	ok(Relics.entry(g, "snowless").log[-1][1] == "Carried by %s" % d.name, "it remembers who carries it")
	d.partner = o.id
	Person.remove(g, d, true)
	ok(Relics.find(g, "snowless").who.id == o.id, "it passes to the one they loved")
	Lives.betray(g, o, "iron")
	ok(Relics.entry(g, "snowless").at == "sect" and Relics.entry(g, "snowless").sect == "iron", "and walks out with a traitor")
	g = legends()
	own(g, "eelskin")
	Items.sell(g, g.vault[-1])
	ok(Relics.entry(g, "eelskin").at == "sect" and Relics.find(g, "eelskin").is_empty(), "sold, it hangs in somebody's hall")
	own(g, "ninetail", g.disciples[2])
	var friend: Dictionary = g.disciples[3]
	friend.bonds[g.disciples[2].id] = 70.0
	Person.remove(g, g.disciples[2], true)
	ok(Relics.find(g, "ninetail").get("who", {}).get("id", -1) == friend.id, "the fox chooses again")
	for n in 30: Relics.daily(g)
	ok(friend.gear.beast.tier >= 3, "and grows up: %s" % Items.tier_text(friend.gear.beast))
	friend.hp = 5.0
	ok(Relics.saves(g, friend) and not Relics.saves(g, friend), "one tail a year")
	own(g, "firstbell")
	g.vault.clear()
	Relics.daily(g)
	ok(Relics.entry(g, "firstbell").at == "lost", "what nobody has is out in the world")
	# The dead of the road leave theirs there.
	own(g, "nobody", friend)
	friend.fell_at = 9
	Person.remove(g, friend, true)
	ok(Relics.entry(g, "nobody").at == "lost" and Relics.entry(g, "nobody").site == 9, "it lies where they fell")
	# War.
	Relics.entry(g, "boneglass").merge({"at": "sect", "sect": "reed"}, true)
	Relics.spoils(g, "reed", "iron")
	ok(Relics.entry(g, "boneglass").sect == "iron", "war moves it")
	g.sects.iron.rel = 50.0
	g.stock.spirit = 200
	ok(Relics.buy(g, "boneglass") and Relics.find(g, "boneglass").where == "vault", "a friend may sell it")
	var tries := 0
	Relics.goes(g, "boneglass", "iron", "test")
	g.sects.iron.power = 20.0
	while Relics.entry(g, "boneglass").at == "sect" and tries < 20:
		g.treasures.dared = -99999
		for x: Dictionary in g.disciples: x.hp = Person.max_hp(x)
		Relics.dare(g, "boneglass")
		tries += 1
	ok(Relics.entry(g, "boneglass").at == "ours", "or lose it in a wager")

func test_relic_fights() -> void:
	# A rival's champion brings theirs, and may leave it here.
	var g := legends(31)
	g.raid_sect = "iron"
	g.raid_kind = "rival"
	g.raids = 5
	for id: String in Relics.with(g, "sect"): Relics.entry(g, id).sect = "iron"
	var seen := false
	for n in 20:
		g.enemies = []
		Combat._spawn(g, "rival")
		var bearer: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.has("relic"))
		if bearer.is_empty(): continue
		seen = true
		var id: String = bearer[0].relic
		Combat._hit_enemy(g, bearer[0], 1e6, g.disciples[0])
		ok(Relics.entry(g, id).at == "ours" and Relics.find(g, id).where == "vault", "taken in our own valley")
		break
	ok(seen, "they do bring it")
	# They come for ours: whoever wears it is hunted, and it can be won back before the pass.
	g = legends(32)
	var d: Dictionary = g.disciples[0]
	own(g, "ninefold", d)
	g.hard = 2
	g.raids = 5
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.treasures.grab = g.next_raid
	Combat.scout(g)
	ok(g.plan == "relic" and Combat.sign_text(g).contains("Nine Returns"), Combat.sign_text(g))
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Combat._spawn(g, "rival")
	var thief: Dictionary = g.enemies.filter(func(e: Dictionary) -> bool: return e.aim == "relic")[0]
	thief.pos = d.pos
	d.hp = 1.0
	Relics.entry(g, "ninefold").used = g.time
	for n in 40:
		if thief.item: break
		Combat._enemy(g, thief)
	ok(thief.item.get("unique", "") == "ninefold" and thief.aim == "away", "torn from their back")
	ok(Relics.find(g, "ninefold").where == "raid", "still in the valley")
	Combat._hit_enemy(g, thief, 1e6, g.disciples[1])
	ok(Relics.find(g, "ninefold").where == "vault", "and won back")
	thief = g.enemies[0]
	g.vault.clear()
	thief.item = Relics.piece(g, "ninefold")
	Combat._leave(g, "They leave.")
	ok(Relics.entry(g, "ninefold").sect == "iron", "or not")
	# The robe dies instead.
	own(g, "ninefold", d)
	Relics.entry(g, "ninefold").used = -99999
	ok(Relics.saves(g, d) and not Relics.saves(g, d), "once a year")
	# First blow, thunder, bell.
	g = legends(33)
	d = g.disciples[0]
	own(g, "snowless", d)
	own(g, "dragonling", d)
	var before := Person.attack(d)
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.enemies = []
	Combat._spawn(g, "rival")
	for e: Dictionary in g.enemies:
		e.hp = 1e6
		e.max_hp = 1e6
	d.pos = g.enemies[0].pos
	d.cool = 0
	Combat.fight(g, d)
	ok(g.enemies.any(func(e: Dictionary) -> bool: return 1e6 - e.hp > before * 3.9 * Battle.PACE), "the first blow counts")
	d.cool = 999
	g.fx.clear()
	for n in 90: Combat.fight(g, d)
	ok(g.fx.any(func(x: Dictionary) -> bool: return x.kind == "bolt"), "small thunder")
	# An old friend is let go.
	Saga.leave(g, g.disciples[2], "iron", "foe")
	var x: Dictionary = g.exiles[-1]
	d.bonds[x.id] = 60.0
	g.enemies[0].merge({"exile": x.id, "name": x.person.name, "hp": 10.0}, true)
	g.enemies = [g.enemies[0]]
	d.pos = g.enemies[0].pos
	d.cool = 0
	Combat.fight(g, d)
	ok(g.enemies.is_empty() and g.log.any(func(l: Dictionary) -> bool: return l.text.contains("would not be drawn")), "it will not be drawn against a friend")
	own(g, "firstbell", g.disciples[1])
	g.band = {"kind": "thief", "seen": false, "next": 0, "waves": 0}
	Combat._spawn(g, "thief")
	ok(Combat.alarm(g), "the bell rings first")

func test_relic_spirit() -> void:
	for id: String in Relics.MYTH:
		for way in 3:
			var g := legends(44)
			own(g, id)
			Relics.daily(g)
			ok(g.event.get("tale", "") == "wake", "%s wakes" % id)
			var who: int = g.event.who
			ok(not str(Events.view(g).values()).contains("{"), "and introduces itself")
			Events.choose(g, way)
			Relics.rouse(g)
			ok(Relics.on(g, id) == (way == 0), "%s works with the one it chose" % id)
			ok((Relics.entry(g, id).at == "gone") == (way == 2), "or goes")
			if way: continue
			var d := Person.find(g, who)
			ok(d.gear.charm.unique == id, "worn")
			ok(Relics.speak(g, id) != "" and Relics.speak(g, id) == "", "one talk a day")
			g.stock.spirit = 50
			g.stock.herbs = 50
			ok(Relics.offer(g, id) and not Relics.offer(g, id), "one offering at a time")
			var rel: float = g.sects.reed.rel
			var born: int = d.born
			g.next_event = 1e9
			for r in 3: Relics.daily(g)
			ok(g.sects.reed.rel < rel, "the others do not like it")
			if id == "waterclock": ok(d.born == born + 3 * Data.DAY, "nobody grows older")
			if id == "cauldron":
				var had: int = g.pills.foundation
				d.skills.alchemy = 0.0
				for r in 20:
					g.stock.herbs = 50
					g.stock.spirit = 50
					Brain._finish_pill(g, d, "foundation")
				ok(g.pills.foundation == had + 40, "never spoiled, always two")
			ok(Trib.wards(g, d, false).any(func(w: Array) -> bool: return w[1] == -12), "heaven has noticed")
			# Neglect: it walks to another, and in the end out of the world.
			Items.take_off(g, d, "charm")
			for n in 160:
				g.event = {}
				Relics.daily(g)
				for o: Dictionary in g.disciples: if o.gear.has("charm"): Items.take_off(g, o, "charm")
				g.time += Data.DAY
				if Relics.entry(g, id).at == "gone": break
			ok(Relics.entry(g, id).at == "gone" and Relics.entry(g, id).log.any(func(l: Array) -> bool: return str(l[1]).begins_with("Left ")), "the unworthy lose it")

func test_relic_asks() -> void:
	for tale: String in ["covet", "union"]:
		for way in 3:
			for luck in 3:
				var g := legends(50 + luck)
				g.stock.spirit = 60
				var id := "unfinished" if tale == "covet" else "seed"
				own(g, id)
				g.event = {"id": "relic", "tale": tale, "t": id, "sect": "kite", "who": g.disciples[0].id}
				var v := Events.view(g)
				ok(v.options.size() == 3 and not str(v.values()).contains("{"), "%s is clear" % tale)
				Events.choose(g, way)
				ok(g.event.is_empty() and Relics.entry(g, id).at in ["ours", "sect"], "%s %d is settled" % [tale, way])
				if way == 2: ok(Relics.entry(g, id).sect == "kite", "given away")
				if tale == "union" and way == 0: ok(g.raid_kind == "siege" and g.next_raid < g.time + 3 * Data.DAY, "and they come")

func test_masterpiece() -> void:
	var g := legends(61)
	var d: Dictionary = g.disciples[0]
	d.skills.craft = 19.0
	d.traits.append("makerhand")
	d.path = "cauldron"
	g.smith.fine = 2
	var made := {}
	for n in 300:
		for r: String in g.stock: g.stock[r] = 90
		var it := Items.craft(g, d, "armor" if n % 2 else "weapon")
		if it.get("unique", ""):
			ok(made.is_empty(), "only one in a lifetime")
			made = it
	ok(not made.is_empty() and made.maker == d.name and Relics.def(g, made.unique).name == made.name, "a master makes one: %s" % made.get("name", ""))
	g.vault.append(made)
	Lives.betray(g, g.disciples[1], "iron")
	ok(Relics.entry(g, made.unique).log.size() >= 1, "and it has a history")

func test_dawn() -> void:
	for gift: String in Dawn.GIFTS:
		ok(Data.TRAITS.has(gift) and (gift in Data.TRAITS.keys().slice(Data.BORN) or gift == "prodigy"), "%s is a gift nobody is born with" % gift)
	for s in 30: for t: String in Person.create(game(s + 1), Vector2.ZERO).traits: ok(t in Data.TRAITS.keys().slice(0, Data.BORN), "born plain")
	for stage: int in [1, 2, 3, 4, 5, 6, 8]:
		for way in 4:
			for luck in 2:
				var g := legends(70 + luck)
				g.endless = true
				var d := grown(g, 0, stage)
				d.scars = ["limp"] if luck else []
				g.event = Dawn.begin(g, d, "Test.")
				var gift: String = g.event.gift
				var v := Events.view(g)
				ok(v.options.size() == 4 and not str(v).contains("%s"), "four doors")
				ok(v.options[way][2], "all open")
				Events.choose(g, way)
				ok(g.event.is_empty(), "and one taken")
				if way == 0: ok(d.stage == stage + 1 if stage < 6 else (Cultivation.is_full(d) and d.clear_sky), "stage %d leaps" % stage)
				if way == 1: ok(d.traits.has(gift) and not Dawn.ready(g, d), "%s stays" % gift)
				if way == 2 and luck: ok(d.scars.is_empty() and d.demon == 0, "everything set down")
	var g := legends(75)
	var d := grown(g, 0, 4)
	var was := [Person.attack(d), Person.max_hp(d), Lives.lifespan(d), Brain.pill_chance(d, "heal"), Person.armor(d)]
	d.traits += ["swordheart", "adamant", "longbreath", "emberear"]
	ok(Person.attack(d) > was[0] and Person.max_hp(d) > was[1] and Lives.lifespan(d) > was[2] and Brain.pill_chance(d, "heal") >= was[3] and Person.armor(d) > was[4], "the gifts do what they say")
	# Left to itself it happens now and then, not every day.
	var n := 0
	for s in [75, 76]:
		g = legends(s)
		g.next_dawn = 0
		for i in 60 * Data.DAY:
			Sim.step(g)
			if g.event:
				if g.event.id == "dawn": n += 1
				Events.choose(g, 0 if Events.view(g).options[0][2] else 1)
				fence(g)
			if g.enemies: Combat._leave(g, "")
			if g.trib: Trib.withdraw(g)
			Trib.close(g)
	ok(n >= 3 and n <= 16, "%d revelations in twice sixty days" % n)

func test_stats() -> void:
	var g := game(5)
	var d: Dictionary = g.disciples[0]
	for k: String in Stats.SKILLS: ok(d.skills.has(k) and d.flair.has(k), "has skill " + k)
	for k: String in Stats.BATTLE: ok(Stats.SKILLS.has(k) and k not in Stats.life(), k + " is a battle skill")
	eq(Stats.life().size() + Stats.BATTLE.size(), Stats.SKILLS.size(), "every skill is in one of the two sections")
	for j: String in Halls.JOBS: ok(not Halls.JOBS[j].skill or Stats.SKILLS.has(Halls.JOBS[j].skill), j + " asks for a real skill")
	for t: String in Stats.TRAIT: ok(Data.TRAITS.has(t), t + " is a trait")
	for k: String in Stats.OBSESS: ok(Stats.obsess_text(k) != "", k + " does something")
	# Ten is the middle for most people.
	var total := 0
	for i in 200: total += Stats.of({"look": i, "id": i, "six": _six(i), "stage": 0}, "bone")
	ok(absi(total / 200 - 10) <= 1, "ten is ordinary")
	# Every attribute moves what it says it moves.
	d.traits = []
	var at := func(k: String, v: int, what: Callable) -> float:
		d.six[k] = v
		var out: float = what.call()
		d.six[k] = 10
		return out
	for x: Array in [["bone", func() -> float: return Person.max_hp(d)], ["bone", func() -> float: return Person.armor(d)], ["bone", func() -> float: return float(Lives.lifespan(d))], ["wit", func() -> float: return Person.sum(d, "insight")],
		["sense", func() -> float: return Stats.dodge(d)], ["sense", func() -> float: return float(Brain.pill_chance(d, "qi"))], ["luck", func() -> float: return Stats.crit(d)], ["will", func() -> float: return float(Cultivation.odds(g, d, false).chance)]]:
		ok(at.call(x[0], 17, x[1]) > at.call(x[0], 4, x[1]), "%s matters" % x[0])
	# So does every skill that feeds a number.
	for x: Array in [["guard", func() -> float: return Person.armor(d)], ["step", func() -> float: return Stats.dodge(d)], ["step", func() -> float: return Brain.pace(d)], ["qisense", func() -> float: return Person.attack(d)], ["lore", func() -> float: return Person.sum(d, "insight")], ["combat", func() -> float: return Stats.crit(d)]]:
		d.skills[x[0]] = 0.0
		var low: float = x[1].call()
		d.skills[x[0]] = 12.0
		ok(x[1].call() > low, "%s matters" % x[0])
	# Talent and practice.
	d.skills.farm = 0.0
	d.flair.farm = 0
	Person.learn(d, "farm", 1.0)
	var plain: float = d.skills.farm
	d.skills.farm = 0.0
	d.flair.farm = 3
	Person.learn(d, "farm", 1.0)
	ok(d.skills.farm > plain * 2, "talent more than doubles it")
	for i in 1000: Stats.grow(d, "bone", 1.0)
	eq(Stats.practised(d, "bone"), Stats.PRACTICE, "practice has an end")
	var sum := 0
	for p: Array in Stats.parts(d, "bone"): sum += p[1]
	eq(sum, Stats.of(d, "bone"), "the reasons add up")

func _six(i: int) -> Dictionary:
	var d := {"look": i * 37 % 9999, "id": i, "skills": {}}
	Stats.fresh(d)
	return d.six

func test_obsession() -> void:
	var g := game(6)
	var d: Dictionary = g.disciples[0]
	d.demon = 20.0
	Stats.daily(g)
	eq(d.obsess, "", "a quiet demon has no shape")
	d.demon = 60.0
	d.feud = g.disciples[1].id
	d.traits = ["reckless"]
	for i in 3: d.bonds[g.disciples[1].id] = -80.0
	Stats.daily(g)
	ok(d.obsess != "", "a strong one takes a shape")
	var was: String = d.obsess
	d.demon = 30.0
	Stats.daily(g)
	eq(d.obsess, was, "and keeps it")
	d.demon = 10.0
	Stats.daily(g)
	eq(d.obsess, "", "until it is talked down")
	d.obsess = "anger"
	var hot := Person.attack(d)
	d.obsess = "fear"
	ok(hot > Person.attack(d), "anger hits harder than fear")

func test_old_stats() -> void:
	var g := game(7)
	var skills := {"labor": 9.0, "alchemy": 3.0, "combat": 7.0, "craft": 1.0}
	var known: Array = g.disciples + [Lives.born(g, g.disciples[0], g.disciples[1])]
	for d: Dictionary in known:
		for k: String in ["six", "flair", "grown", "obsess"]: d.erase(k)
		d.skills = skills.duplicate()
	g.sky.append({"name": "Someone", "look": 3, "law": "ember", "loyal": 50.0, "person": known[0].duplicate(true), "at": 0})
	Sim.upgrade(g)
	for d: Dictionary in known + [g.sky[-1].person]:
		ok(not d.skills.has("labor") and d.skills.size() == Stats.SKILLS.size(), "labour is split up")
		for k: String in ["farm", "cook", "build", "gather", "mine"]: ok(absf(d.skills[k] - 9) < 1.6, "%s keeps what labour learned" % k)
		for k: String in ["guard", "step"]: ok(absf(d.skills[k] - 7) < 1.6, "%s keeps what fighting learned" % k)
		eq(d.six.size(), 6, "six attributes")
	for i in Data.DAY: Sim.step(g)

func test_callings() -> void:
	var g := game(8)
	for type: String in ["library", "kitchen", "den", "yard", "market", "tower"]: put(g, type)
	while g.disciples.size() < 5: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var d: Dictionary = g.disciples[0]
	for k: String in d.skills: d.skills[k] = 12.0
	for k: String in Callings.KINDS:
		ok(Stats.SKILLS.has(Callings.KINDS[k].skill) and Stats.SIX.has(Callings.KINDS[k].hone), k + " uses real skills")
		ok(Brain.describe(d.merged({"task": {"kind": k, "path": [], "with": -1}}, true), g) != "", k + " can be described")
	var beast := Items.make(g, "beast", Data.GEAR.beast.keys()[0], 0)
	Items.wear(g, g.disciples[1], beast)
	Person.change_bond(g, g.disciples[1], g.disciples[2], -50)
	Lives.born(g, g.disciples[3], g.disciples[4]).parents = [g.disciples[3].id, g.disciples[4].id]
	for j: String in ["storyteller", "chronicler", "diviner", "musician", "beastkeeper", "charmwright", "arbiter", "tutor", "mapmaker", "spy", "matchmaker", "arraymaster", "teamaster"]:
		ok(not Callings.task(g, d, j).is_empty(), j + " finds something to do")
	var finish := func(kind: String, extra := {}) -> void: Callings.work(g, d, {"kind": kind, "left": 1}.merged(extra))
	var before: Dictionary = g.children[0].skills.duplicate()
	finish.call("record")
	eq(g.annals.size(), 1, "a chapter is written")
	ok(g.annals[0].text != "" and Callings.learned(g) > 1.0, "and it is worth reading")
	finish.call("record")
	eq(g.annals.size(), 1, "nothing new, nothing written")
	finish.call("tell")
	ok(g.disciples[1].moodlets.any(func(m: Dictionary) -> bool: return m.text.begins_with("Heard")), "people heard the story")
	g.disciples[1].demon = 30.0
	finish.call("play")
	ok(g.disciples[1].demon < 30, "music quiets a demon")
	finish.call("groom")
	ok(beast.get("grown", 0.0) > 0, "the beast grows")
	finish.call("settle", {"with": g.disciples[1].id, "other": g.disciples[2].id})
	ok(g.disciples[1].bonds[g.disciples[2].id] > -50, "the quarrel cools")
	finish.call("tutor")
	ok(before != g.children[0].skills, "children learn")
	var known: int = g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size()
	for i in 40: finish.call("chart")
	ok(g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size() > known, "the map fills in")
	for i in 40: finish.call("divine")
	ok(g.foretold, "the raid is foretold")
	for i in 40:
		g.stock.wood = 5
		finish.call("inscribe")
	eq(g.charms, Callings.CHARMS, "charms stop at the limit")
	d.traits.erase("timid")  # who would sit the fight out and need no charm
	Callings.brace(g)
	ok(d.ward > 0 and g.charms < Callings.CHARMS, "charms are burnt before a raid")
	for i in 5: finish.call("array")
	ok(g.array > 20, "the formation charges")
	var held: float = g.array
	Person.change_bond(g, g.disciples[1], g.disciples[2], 5)
	before = {"bond": g.disciples[1].bonds[g.disciples[2].id]}
	finish.call("match", {"with": g.disciples[1].id, "other": g.disciples[2].id})
	ok(g.disciples[1].bonds[g.disciples[2].id] > before.bond, "a meeting is arranged")
	g.stock.herbs = 1
	for i in 2: finish.call("tea")
	eq(g.stock.herbs, 0, "a pot of tea takes a herb, and never more than there is")
	for i in 60: finish.call("spy")
	Combat._schedule(g)
	eq(g.array, held * 0.5, "a raid drains half the formation")
	ok(not g.foretold, "the next raid is unknown again")
	for j: String in Halls.JOBS: Callings.note(g, j)
	for i in 2 * Data.DAY: Sim.step(g)

func test_ties() -> void:
	var g := game(9)
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	Person.change_bond(g, d, o, 60)
	d.partner = o.id
	o.partner = d.id
	var kid := Lives.born(g, d, o)
	kid.parents = [d.id, o.id]
	var all := TiesPage.all(g, d)
	eq(all.size(), 4, "everyone is on the page, the master too")
	eq(all[0].kind, "love", "a spouse stands nearest")
	ok(all.any(func(t: Dictionary) -> bool: return t.words == "Child"), "children are family")
	ok(d.story.any(func(s: Dictionary) -> bool: return "close friends" in s.text), "a friendship is part of a life")

func test_titles() -> void:
	var g := game(10)
	var d: Dictionary = g.disciples[0]
	for k: String in Titles.LIST:
		var x: Dictionary = Titles.LIST[k]
		ok(Titles.need_text(k) != "" and Items.stat_text(x.plus) != "", k + " can be read")
		Titles.count(g, d, x.count)
	Titles.daily(g)
	eq(d.titles, [], "nobody starts with a name")
	var hits := Person.attack(d)
	d.kills = 12
	Titles.daily(g)
	eq(d.title, "breaker", "twelve foes earn one")
	ok(Person.attack(d) > hits, "and it helps")
	Titles.wear(d, "breaker")
	for i in 15: Titles.did(d, "tell")
	Titles.daily(g)
	ok("tongue" in d.titles and d.title == "breaker", "the master's choice stands")
	Titles.daily(g)
	eq(d.titles.size(), 2, "each name is given once")

func test_kin() -> void:
	var g := game(11)
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	Lives.wed(g, a, b, true)
	var c := Lives.born(g, a, b)
	c.parents = [a.id, b.id]
	var grand := Lives.born(g, c, a)
	grand.parents = [c.id]
	Kin.daily(g)
	eq(Kin.tree(g, c.id).map(func(r: Array) -> int: return r.size()), [0, 2, 1, 1, 0], "a child stands between parents and children")
	ok(Kin.tree(g, a.id)[4] == [grand.id], "a grandparent sees the grandchild")
	Person.remove(g, a, true)
	Kin.daily(g)
	ok(Kin.entry(g, a.id).end > 0 and a.id in Kin.tree(g, c.id)[1], "the dead stay in the book")
	var lone := Person.create(g, Vector2.ZERO)
	g.disciples.append(lone)
	Kin.daily(g)
	Person.remove(g, lone, false)
	Kin.daily(g)
	ok(Kin.entry(g, lone.id).is_empty(), "strangers are let go")
	c.mine = true
	Kin.daily(g)
	ok(Kin.ME in Kin.tree(g, c.id)[1] and Kin.entry(g, Kin.ME).name == g.me.name, "the master is a parent too")

func test_waiting_does_not_age() -> void:
	var g := game(12)
	var d := Person.create(g, Vector2.ZERO)
	var old := Lives.age(g, d)
	g.time += 10 * Data.DAY
	Admission.join(g, d)
	eq(Lives.age(g, d), old, "someone met long ago arrives at the age they were met")

func test_elements() -> void:
	var g := game(13)
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	for e: String in Data.ELS:
		d.roots[e] = 20
		o.roots[e] = 20
	d.roots.fire = 100
	for slot: String in ["weapon", "armor"]: for k: String in Data.GEAR[slot]: for e: String in Data.ELS:
		var it := Items.make(g, slot, k, 2, "", 1, e)
		eq(Items.element(it), e, "it is what it was made of")
		it.erase("el")
		eq(Items.element(it), e, "and its name says so: " + it.name)
	for slot: String in ["charm", "beast"]: for k: String in Data.GEAR[slot]: ok(Items.element(Items.make(g, slot, k, 2)) in Data.ELS, k + " has an element")
	for id: String in g.treasures.list: ok(Items.element(Relics.piece(g, id)) in Data.ELS + ["any"], id + " has an element")
	eq(Items.element(Items.make(g, "weapon", "sword", 0)), "", "plain goods have none")
	eq(Items.fit(d, "fire"), 1.5, "a perfect root takes half as much again")
	eq(Items.fit(o, "fire"), 1.0, "a weak one loses nothing")
	eq(Items.fit(d, "any"), 1.5, "the empty book suits everyone")
	var hot := Items.make(g, "weapon", "sword", 2, "", 1, "fire")
	var wet := Items.make(g, "weapon", "sword", 2, "", 1, "water")
	ok(Items.better(d, hot), "bare hands take it")
	Items.receive(g, d, wet)
	Items.wear(g, d, wet)
	var cold := Person.attack(d)
	ok(Items.better(d, hot), "their own element is better")
	Items.wear(g, d, hot)
	ok(Person.attack(d) > cold and not Items.better(d, wet), "and hits harder")
	Items.wear(g, o, wet)
	ok(not Items.better(o, hot), "to anyone else they are the same")
	var form: Dictionary = g.arts[Arts.invent(g, "form", "fire", 2, "", "strike", 1)]
	ok(Arts.power(form, 100.0, d) > Arts.power(form, 100.0, o) and Arts.effects(form, 100.0, d).attack > Arts.effects(form).attack, "a form burns brighter")
	var heart: Dictionary = g.arts[Arts.invent(g, "heart", "fire", 2, "", "", 1)]
	ok(Arts.effects(heart, 100.0, d).qi > Arts.effects(heart).qi, "a heart method runs deeper")
	ok(Items.fit_text(d, "fire").contains("50%") and Items.fit_text(o, "fire") == "", "and people can read it")

func test_ring() -> void:
	for a: String in Data.ELS:
		eq(Data.ELS.filter(func(b: String) -> bool: return Elements.beats(a, b)).size(), 1, a + " beats one")
		ok(Elements.beats(Elements.answer(a), a) and not Elements.beats(a, a) and Elements.edge("", a) == 1.0 and Elements.edge(a, "") == 1.0, a + " is fair")
		ok(Elements.WHY[a].to_lower() == ("%s %s %s" % [a, Elements.WHY[a].get_slice(" ", 1), Data.CONTROLS[a]]), Elements.WHY[a])
		ok(Elements.text(a).contains(Data.EL_NAME[Elements.answer(a)]), "and can be read")
	var g := game(14)
	var d: Dictionary = g.disciples[0]
	d.law = "tide"
	d.gear = {}
	eq([Elements.strikes(d), Elements.guards(d)], ["water", "water"], "bare hands have the element of the law")
	ok(is_equal_approx(Elements.standing(d, "fire"), 0.5) and is_equal_approx(Elements.standing(d, "earth"), -0.5) and Elements.standing(d, "wood") == 0.0, "water, fire, earth, wood")
	d.gear.weapon = Items.make(g, "weapon", "sword", 2, "", 1, "metal")
	eq([Elements.strikes(d), Elements.guards(d)], ["metal", "water"], "a weapon decides the blow")
	d.gear.weapon = Items.make(g, "weapon", "sword", 0)
	eq(Elements.strikes(d), "water", "plain iron adds nothing")
	var foe := {"id": 1, "kind": "Ash wolf", "el": "fire", "pos": Vector2.ZERO, "hp": 100.0, "max_hp": 100.0, "human": false}
	g.enemies = [foe]
	Combat._hit_enemy(g, foe, 10, d, "water")
	ok(is_equal_approx(foe.hp, 87.0), "water does 30% more to fire")
	Combat._hit_enemy(g, foe, 10, d, "metal")
	ok(is_equal_approx(foe.hp, 79.0), "metal does 20% less")
	Combat._hit_enemy(g, foe, 10, d)
	ok(is_equal_approx(foe.hp, 69.0), "and a plain blow is a plain blow")
	foe.erase("el")
	Combat._hit_enemy(g, foe, 10, d, "water")
	ok(is_equal_approx(foe.hp, 59.0), "a raid from an older save has no element")
	g.enemies = []
	for i in 12:
		g.raid_kind = "beast"
		Combat.scout(g)
		var said := Elements.raid(g)
		Combat._spawn(g, "beast")
		ok(said in Data.ELS and g.enemies.all(func(e: Dictionary) -> bool: return e.el == said), "the scouts were right")
		g.enemies = []
	for id: String in g.sects:
		g.raid_kind = "rival"
		g.raid_sect = id
		Combat._spawn(g, "rival")
		ok(g.enemies.all(func(e: Dictionary) -> bool: return e.el == Sects.ALL[id].el), id + " fights in its own element")
		g.enemies = []
	Combat._spawn(g, "thief")
	ok(g.enemies.all(func(e: Dictionary) -> bool: return e.el == ""), "thieves have none")
	g.enemies = []
	g.raiding = false
	for n: String in Elements.LAIRS: ok(g.region.sites.any(func(s: Dictionary) -> bool: return s.name == n), n + " is on the map")
	var hall: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return s.name == "Ash Wolf Hollow")[0]
	d.gear = {}
	d.stage = 3
	d.law = "tide"
	var wet := Region.odds(g, [d], hall)
	d.law = "blade"
	eq([Elements.odds([d], "fire"), Elements.odds([d], "water"), Elements.odds([], "fire")], [-20, 0, 0], "worth to a party")
	d.law = "tide"
	eq(Elements.odds([d], "fire"), 20, "the right person is worth twenty points")
	hall.name = "Nowhere"
	ok(wet >= Region.odds(g, [d], hall), "and it shows in the odds")

## A party of ours below the mountain of another sect, waiting for a word.
func besieging(s: int, hard := 1, sect := "iron", strong := 1.0) -> Dictionary:
	var g := staffed(s, 8, 5)
	g.hard = hard
	g.time = 40 * Data.DAY
	g.next_event = g.time + 9999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 100
	var ids: Array = g.disciples.slice(0, 5).map(func(d: Dictionary) -> int: return d.id)
	g.sects[sect].power = maxf(1, (Region.might(War.party(g, ids)) * strong - Sects.my_power(g) * War.CALLED[hard]) / War.SHARE)
	ok(War.march(g, ids, sect), "they set out")
	War.arrive(g, g.region.trips[-1])
	War.hourly(g)
	return g

func fought(g: Dictionary) -> void:
	for i in 900:
		if not War.on(g): return
		Sim.step(g)
		g.fx.clear()
	ok(false, "a battle ends")

func test_war_march() -> void:
	var g := staffed(3, 8, 5)
	var ids: Array = g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id)
	for res: String in g.stock: g.stock[res] = 100
	ok(War.problem(g, ids.slice(0, 2), "iron") != "", "two are not an army")
	ok(War.problem(g, g.disciples.map(func(d: Dictionary) -> int: return d.id), "iron") != "", "nor is everyone")
	g.sects.reed.ally = true
	ok(War.problem(g, ids, "reed") != "", "nobody marches on a friend")
	g.sects.reed.ally = false
	eq(War.problem(g, ids, "iron"), "", "four can go")
	var rel: float = g.sects.moss.rel
	var rice: int = g.stock.rice
	ok(War.march(g, ids, "iron"), "and do")
	eq(g.stock.rice, rice - 16, "with provisions")
	eq([g.feud.sect, g.disciples.size(), Person.everyone(g).size()], ["iron", 5, 9], "it is war, and half of us are gone")
	ok(g.sects.moss.rel < rel, "a war without a reason is noticed")
	ok(War.problem(g, ids, "kite").begins_with("One war"), "one at a time")
	ok(Sects.problem(g, "iron", "gift") != "", "no gifts to an enemy")
	ok(War.offer(g) == false, "no peace while they march")
	var army: int = g.region.trips[-1].id
	Region.recall(g, army)
	ok(War.offer(g) and g.feud == {}, "peace can be had")
	run_to(g, 1.5)
	# Others may be out on an errand of their own by then.
	ok(not g.region.trips.any(func(t: Dictionary) -> bool: return t.id == army), "and the army comes home")
	eq(Person.everyone(g).size(), 9, "all of them alive")
	# With a reason nobody minds.
	g.sects.kite.struck = g.time
	rel = g.sects.moss.rel
	War.declare(g, "kite")
	eq(g.sects.moss.rel, rel, "they started it")
	# Whoever arrives after the war is over turns round.
	g.next_raid = g.time + 99 * Data.DAY
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	var again: Array = g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id)
	g.enemies = []
	g.raiding = false
	g.next_thief = g.time + 99 * Data.DAY
	eq(War.problem(g, again, "kite"), "", "nothing stops them")
	ok(War.march(g, again, "kite"), "off again")
	army = g.region.trips[-1].id
	g.feud = {}
	run_to(g, 3)
	ok(not g.region.trips.any(func(t: Dictionary) -> bool: return t.id == army), "they turn round and come home")
	eq(Person.everyone(g).size(), 9, "nothing happens to them")

func test_war_home() -> void:
	var g := besieging(4)
	eq(g.event.get("tale", ""), "foot", "the master is asked which way")
	eq(Events.view(g).options.size(), 4, "three ways up and one home")
	var home := {}
	for k: String in War.HOME: home[k] = str(g[k])
	var trip: Dictionary = War.camped(g)
	var names: Array = trip.party.map(func(d: Dictionary) -> int: return d.id)
	Events.choose(g, 0)
	ok(War.on(g) and g.enemies.size() > 5 and g.disciples.size() == 5, "a battle on another mountain")
	eq(Person.everyone(g).size(), 9, "those at home still exist")
	eq(Steward.asks(g), [], "and can wait")
	ok(Sim.build_problem(g, "dorm", "timber", 3, 3) != "", "nobody builds there")
	for e: Dictionary in g.enemies: ok(World.reachable(g, int(e.post.x), int(e.post.y)), "every post can be reached")
	# The game can be put down in the middle and taken up again.
	ok(SaveGame.store(g, "user://war.save"), "saved")
	var h := SaveGame.load_game("user://war.save")
	for x: Dictionary in [g, h]:
		fought(x)
		# Those at home mourn whoever fell out there. Nothing else about them may have changed.
		for d: Dictionary in x.disciples:
			if d.id in names: continue
			d.moodlets = d.moodlets.filter(func(m: Dictionary) -> bool: return not m.text.begins_with("Mourning"))
			d.mem = d.mem.filter(func(m: Dictionary) -> bool: return m.kind != "loss")
		for k: String in War.HOME: eq(str(x[k]), home[k], "home is as it was: " + k)
		eq(x.battle.foe, {}, "nothing left of the battle")
		ok(x.battle.report.war, "there is an account")
	eq(g.battle.report.won, h.battle.report.won, "and it ends the same way")
	var there: Array = Region.trip(g, trip.id).get("party", []) + War.captives(g, "iron").get("party", [])
	eq(there.size() + g.fallen.size(), 5, "everyone is accounted for")
	for d: Dictionary in there: ok(names.has(d.id) and d.hp > 0 and not d.downed, "and can walk")

## Tiles one can walk to from a point, with walls and houses in the way.
static func _walk(land: Dictionary, from: Vector2i) -> Dictionary:
	var shut := {}
	for r: Dictionary in land.rooms: for y in range(r.y, r.y + Data.ROOMS[r.type].h): for x in range(r.x, r.x + Data.ROOMS[r.type].w): shut[Vector2i(x, y)] = true
	shut.merge(land.walls)
	var been := {from: true}
	var front: Array = [from]
	while front:
		var at: Vector2i = front.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := at + d
			if n.x < 0 or n.y < 0 or n.x >= land.w or n.y >= land.h or been.has(n) or shut.has(n) or land.terrain[n.y * land.w + n.x] != World.GRASS: continue
			been[n] = true
			front.append(n)
	return been

func test_mounts() -> void:
	for id: String in Mounts.PEAKS:
		for built: float in [0.0, 0.5, 1.0]: for dice: int in [3, 77]:
			var land := Mounts.ground(id, "metal", built, dice)
			var name := "%s at %.1f" % [id, built]
			eq(land.rooms.size(), Mounts.standing(id, built), name + ": as many halls as it can pay for")
			var been := _walk(land, Vector2i(Mounts.mark(id, "camp")))
			for k: String in Mounts.MARKS: ok(been.has(Vector2i(Mounts.mark(id, k))), "%s: the %s can be reached" % [name, k])
			for r: Dictionary in land.rooms:
				var box := World.room_rect(r)
				ok(Rect2i(1, 1, 50, 50).encloses(box), "%s: the %s stands on the map" % [name, r.type])
				ok(range(box.position.x, box.end.x).any(func(x: int) -> bool: return been.has(Vector2i(x, box.end.y))), "%s: one can walk up to the %s at %s" % [name, r.type, box.position])
				for o: Dictionary in land.rooms: if o.id > r.id: ok(not box.intersects(World.room_rect(o)), "%s: %s and %s at %s stand apart" % [name, r.type, o.type, box.position])
			# Room for a fight behind the gate and before the great hall.
			if Mounts.PEAKS[id].core >= 6: for k: String in ["gate", "hall", "camp", "night"]:
				var free := 0
				for y in range(-1, 2): for x in range(-2, 3): if been.has(Vector2i(Mounts.mark(id, k)) + Vector2i(x, y)): free += 1
				ok(free >= 9, "%s: room to stand at the %s (%d)" % [name, k, free])
			eq(Mounts.doors(land.rooms).values().size(), mini(5, land.rooms.size() - 1) if land.rooms.any(func(r: Dictionary) -> bool: return r.type == "great") else mini(5, land.rooms.size()), name + ": every trade has a door")
		eq(Mounts.ground(id, "fire", 0.4, 9), Mounts.ground(id, "fire", 0.4, 9), id + ": a mountain does not move")

func test_war_ground() -> void:
	var g := staffed(5)
	for id: String in g.sects:
		for el: String in Data.ELS:
			Sects.ALL[id].el = el
			var f := War.ground(g, id)
			g.merge(f, true)
			for k: String in ["camp", "path", "hall"]:
				var at := Mounts.mark(id, k)
				ok(World.reachable(g, int(at.x), int(at.y)), "%s of %s can be climbed: %s" % [id, el, k])
			for k: String in ["camp", "path"]:
				var way := World.path(g, Mounts.mark(id, k), Vector2i(Mounts.mark(id, "hall")))
				ok(way.size() > 3 and way.all(func(p: Vector2i) -> bool: return not f.walls.has(p)), "%s: from the %s to the great hall, and through no wall" % [id, k])
			eq(War.ground(g, id), f, "a mountain does not move")
	Sects.wake(g)

func test_war_memory() -> void:
	var g := besieging(6, 2, "moss")
	g.event = {}
	g.feud.ask = ""
	g.sects.moss.came = {"night": 3.0}
	var n := 0
	for i in 200:
		var t: Dictionary = g.region.trips[-1]
		War.arrive(g, t)
		n += int(t.watch == "night")
	ok(n > 120, "they watch the way we came: %d" % n)
	g.hard = 0
	n = 0
	for i in 200:
		War.arrive(g, g.region.trips[-1])
		n += int(g.region.trips[-1].watch == "night")
		eq(g.region.trips[-1].said, g.region.trips[-1].watch, "scouts are right on Gentle")
	ok(n < 130, "Gentle sects learn slowly: %d" % n)
	War.begin(g, g.region.trips[-1], "path")
	ok(g.sects.moss.came.path >= 1, "and remember this time too")

func test_war_ends() -> void:
	var won := 0
	var lost := 0
	for i in 24:
		var hard := i % 3
		var g := besieging(30 + i, hard, Sects.ALL.keys()[i % 5], [0.6, 1.6][i / 3 % 2])
		Events.choose(g, i % 3)
		fought(g)
		var id: String = g.feud.sect
		if g.battle.report.won:
			won += 1
			eq(g.feud.ask, "terms", "they ask what we want")
			War.hourly(g)
			ok(Events.view(g).options.size() >= 2, "and there is something to choose")
			Events.choose(g, i % Events.view(g).options.size())
			eq(g.feud, {}, "that ends it")
			ok(War.captives(g, id).is_empty(), "nobody is left behind")
		else:
			lost += 1
			ok(g.feud.score < 0, "they are ahead")
	# Over 72 wars about one in four is won, so six of 24 is the middle and not the least.
	ok(won >= 3 and lost >= 4, "strength tells: %d won, %d lost" % [won, lost])

func test_war_terms() -> void:
	for pick: String in ["tribute", "relic", "land", "bow", "end", "mercy"]:
		var g := staffed(8, 9, 6)
		g.feud = {"sect": "kite", "by": "us", "since": 0, "until": 9999999, "score": 2, "ask": "terms", "won": true}
		g.sects.kite.power = 30.0
		for x: String in Relics.with(g, "sect"): if Relics.entry(g, x).sect == "kite": Relics.entry(g, x).sect = "iron"
		var id: String = g.treasures.list.keys()[0]
		if pick == "relic": Relics.goes(g, id, "kite", "test")
		else: g.region.sites[7].owner = "kite"
		var spirit: int = g.stock.spirit
		War.hourly(g)
		var keys: Array = War.options(g).map(func(o: Array) -> String: return o[0])
		ok(keys.has(pick), "%s can be asked for" % pick)
		Events.choose(g, keys.find(pick))
		eq(g.feud, {}, "peace after " + pick)
		match pick:
			"tribute": ok(g.stock.spirit > spirit, "they pay")
			"relic": eq([Relics.entry(g, id).at, g.vault.any(func(it: Dictionary) -> bool: return it.get("unique", "") == id)], ["ours", true], "it is ours")
			"land": eq(g.region.sites[7].owner, "us", "so is the land")
			"mercy": ok(g.sects.kite.grudge == 0 and g.battle.books.size() == 1 and g.battle.known.size() == 1, "forgiven, and given a manual")
			"end":
				eq(g.sects.kite.get("gen", 0), 1, "others live there now")
				ok(War.foe(g) == "" and Sects.ALL.kite.name != "Kite Pavilion", "with another name")
			"bow":
				ok(War.bowed(g, "kite") and War.barred(g, "kite") != "", "they bow")
				g.sects.kite.rel = -90.0
				ok(Sects.most_hostile(g) != "kite", "and keep the peace")
				g.time += 4 * Data.DAY
				spirit = g.stock.spirit
				War.daily(g)
				eq(g.stock.spirit, spirit + 3, "and pay")
				g.sects.kite.power = 9999.0
				for i in 60: War.daily(g)
				ok(not War.bowed(g, "kite"), "until they are stronger")
	Sects.wake(staffed(1))

func test_war_captives() -> void:
	for how: String in ["pay", "wait", "peace"]:
		var g := besieging(12)
		g.event = {}
		g.feud.ask = ""
		g.sects.iron.power = 900.0
		War.begin(g, g.region.trips[-1], "gate")
		for d: Dictionary in g.disciples: d.downed = true
		var i := 0
		while War.captives(g, "iron").is_empty() and i < 40:
			i += 1
			if War.on(g): War.retreat(g)
			else: War._taken(g, {"party": g.region.trips[0].party.map(func(d: Dictionary) -> Dictionary: d.downed = true; return d), "site": War.seat(g, "iron").id}, "iron")
			if g.region.trips.size() > 1: break
		var held := War.captives(g, "iron")
		if held.is_empty(): continue
		ok(g.feud.score < 0 and War.cause(g, "iron") != "", "a reason to go back")
		var who: Dictionary = held.party[0]
		ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key.begins_with("captive")), "it is on the desk")
		var loyal: float = who.loyal
		g.next_raid = g.time + 999 * Data.DAY
		match how:
			"pay": ok(War.buy_back(g, "iron") and who.loyal > loyal, "bought back, and grateful")
			"wait": run_to(g, War.HELD + 0.2)
			"peace":
				for t: Dictionary in g.region.trips: if t.aim == "war" and not t.has("captive"): t.stage = "back"
				ok(War.offer(g), "peace")
		ok(War.captives(g, "iron").is_empty(), "nobody is held after: " + how)
		run_to(g, 2)
		# Whoever came home may still say yes to another sect a day later: that is their right, and it is in the log.
		ok(not Person.any(g, who.id).is_empty() or g.log.any(func(l: Dictionary) -> bool: return l.text.begins_with(who.name + " left for the ")), "free again after: %s %s, %s" % [how, who.name, g.log.slice(-6).map(func(l: Dictionary) -> String: return l.text)])

func test_war_tally() -> void:
	var g := raid(14, 1, "reed")
	g.feud = {"sect": "reed", "by": "them", "since": g.time, "until": g.time + 100, "score": 1, "ask": ""}
	g.enemies = []
	Combat._won(g)
	eq([g.feud.score, g.feud.ask], [2, "terms"], "two ahead, and they talk")
	var asked := g.duplicate(true)
	asked.event = {"sect": "reed", "tale": "terms"}
	ok(not War.options(asked).any(func(o: Array) -> bool: return o[0] in ["bow", "end"]), "but keep their gate")
	eq(War.cause(g, "reed"), "They declared this war", "and it was theirs")
	g.feud.merge({"score": -1, "ask": ""}, true)
	War.tally(g, "reed", -1)
	eq(g.feud.ask, "demand", "two behind, and they want to be paid")
	War.hourly(g)
	g.stock.spirit = 90
	Events.choose(g, 0)
	eq(g.feud, {}, "paid")
	# They declare war when they hate us and are strong enough.
	g.goal = 20
	g.sects.iron.merge({"rel": -90.0, "power": 999.0}, true)
	for i in 400: if not g.feud: War.daily(g)
	eq(War.foe(g), "iron", "they come of their own accord")
	# A sect from before there were wars.
	var old := game(9)
	for k: String in ["feud", "away"]: old.erase(k)
	for id: String in old.sects: for k: String in ["came", "bow", "struck"]: old.sects[id].erase(k)
	Sim.upgrade(old)
	ok(old.feud == {} and not War.on(old), "an old sect is at peace")
	War.daily(old)

## What happens on their mountain does not empty our stores at home.
func test_war_stores() -> void:
	for way in 3:
		var g := besieging(50 + way, 1, "moss", 4.0)
		var stock: Dictionary = g.stock.duplicate()
		Events.choose(g, way)
		fought(g)
		ok(not g.battle.report.won, "four times our strength is too much")
		for res: String in stock: ok(g.stock[res] >= stock[res], "they carry off no %s from another valley" % res)

## A party at the door of a realm that has just opened.
func gate(s: int, el := "wood", hard := 1, stage := 5) -> Dictionary:
	var g := staffed(s, 8, stage)
	g.hard = hard
	g.time = 40 * Data.DAY
	for k: String in ["next_event", "next_raid", "next_thief", "next_dawn"]: g[k] = g.time + 9999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 100
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	Realm._stir(g)
	g.realm.el = el
	g.time = g.realm.opens
	Realm.hourly(g)
	return g

func through(g: Dictionary) -> void:
	Realm.send(g, g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id))
	Realm.arrive(g, g.region.trips[-1])
	# The gate asks what they will carry. Most tests want to know what happens without it.
	if g.realm.get("mode", "") == "boon":
		g.realm.pick = []
		g.realm.mode = "path"

func realm_fight(g: Dictionary) -> void:
	var n := 0
	while Realm.fighting(g) and n < 3000:
		Sim.step(g)
		g.fx.clear()
		n += 1
	ok(n < 3000, "every fight ends")

func test_realm_gate() -> void:
	var g := game(4)
	g.goal = 4
	g.next_realm = 0
	Realm.hourly(g)
	eq(g.realm, {}, "nothing opens for a sect that has never left the valley")
	g = gate(4)
	ok(Realm.open(g), "the gate opens")
	eq(Realm.hours_left(g), 72, "for three days")
	var ids: Array = g.disciples.map(func(d: Dictionary) -> int: return d.id)
	ok(Realm.problem(g, ids.slice(0, 5)) != "", "five are too many")
	ok(Realm.problem(g, []) != "", "and none too few")
	ok(Realm.send(g, ids.slice(0, 4)), "four may go")
	ok(not Realm.send(g, ids.slice(4, 6)), "once")
	var t: Dictionary = g.region.trips[-1]
	# Trouble at home comes first.
	g.event = {"id": "fair"}
	Realm.arrive(g, t)
	eq([g.event.id, t.stage], ["fair", "out"], "they wait outside while there is something to decide")
	g.event = {}
	Realm.arrive(g, t)
	eq([g.event.id, t.stage, g.disciples.size(), Person.everyone(g).size()], ["realm", "inside", 5, 9], "in they go")
	var now: int = g.time
	for i in 100: Sim.step(g)
	eq(g.time, now, "and time stands still outside")
	# Whoever never goes reads about it.
	g = gate(5)
	var power := 0.0
	for id: String in g.sects: power += g.sects[id].power
	g.time = g.realm.shuts
	Realm.hourly(g)
	var after := 0.0
	for id: String in g.sects: after += g.sects[id].power
	eq([g.realm, after - power], [{}, 4.0], "somebody else has the treasure")
	ok(g.next_realm > g.time + 11 * Data.DAY, "the next one takes its time")

func test_realm_map() -> void:
	for s in 60:
		var g := gate(1) if s == 0 else game(s)
		var rooms := Realm._lay(g, Data.ELS[s % 5])
		var seen := {}
		var todo := range(rooms.size()).filter(func(i: int) -> bool: return rooms[i].row == 0)
		while todo:
			var i: int = todo.pop_back()
			seen[i] = true
			for j: int in rooms[i].to:
				if rooms[j].row != rooms[i].row + 1: ok(false, "paths only lead on")
				if not seen.has(j): todo.append(j)
		eq(seen.size(), rooms.size(), "every chamber can be reached")
		ok(range(rooms.size() - 1).all(func(i: int) -> bool: return not rooms[i].to.is_empty()), "and none is a dead end")
		eq(rooms[-1].kind, "heart", "to the heart")
		for k: String in ["spring", "guard"]: ok(rooms.any(func(c: Dictionary) -> bool: return c.kind == k), "there is always a " + k)
	# Going straight in, all the way and out again is possible in every realm.
	ok(Realm.AIR - 2 >= Realm.DEPTH + 1 + ceili((Realm.DEPTH + 1) / 2.0), "there is air enough for the shortest way")

func test_realm_rooms() -> void:
	for kind: String in Realm.KINDS:
		if kind == "bare": continue
		var n := 1
		var i := 0
		while i < n:
			var g := gate(11 + i, Data.ELS[i % 5])
			through(g)
			var r: Dictionary = g.realm
			r.rival.state = "gone"
			var at: int = r.rooms.size() - 1 if kind == "heart" else 3
			r.at = at
			r.rooms[at].merge({"kind": kind, "done": false}, true)
			r.mode = "room"
			var all := Realm.options(g)
			n = maxi(n, all.size())
			if i >= all.size(): break
			ok(n > 0 and Realm.view(g).options.size() == all.size(), "%s can be dealt with" % kind)
			var air: int = r.air
			Events.choose(g, i)
			var what := "%s, %s" % [kind, all[i][0]]
			if Realm.fighting(g): realm_fight(g)
			elif all[i][0] == "out": eq([g.event, r.state], [{}, "done"], "out is out")
			elif all[i][0] == "think": ok(r.mode == "room" and Realm.options(g).size() < all.size(), what + " leaves fewer answers")
			else:
				ok(r.mode in ["path", "boon"] and r.rooms[at].done and r.said != "", what + " is settled")
				ok(r.air <= air + 3, what + " costs what it says")
			ok(Person.everyone(g).size() + g.fallen.size() >= 8, what + ": nobody is lost")
			i += 1

func test_realm_runs() -> void:
	for s in 15:
		var g := gate(30 + s, Data.ELS[s % 5], s % 3, 4 + s % 3)
		var before := Person.everyone(g).size()
		var home := [g.w, g.rooms.size(), g.disciples.size()]
		through(g)
		var n := 0
		while Realm.inside(g) and n < 200:
			n += 1
			if n % 5 == 3:
				var h: Variant = bytes_to_var(var_to_bytes(g))
				ok(h is Dictionary and hash(h.realm) == hash(g.realm), "it can be saved in the middle")
				g = h
			if Realm.fighting(g): realm_fight(g)
			else: Events.choose(g, Rng.i(g, 0, Realm.options(g).size() - 1) if s % 2 else Realm.sensible(g))
		ok(n < 200, "every visit comes to an end")
		eq([g.w, g.rooms.size(), g.event, g.away], [home[0], home[1], {}, {}], "home is as it was")
		eq(Person.everyone(g).size() + g.fallen.size() - g.depths.freed, before, "and everyone is accounted for")
		eq(g.disciples.size(), home[2] - 4, "the four are still on the road")
		ok(g.region.trips.all(func(t: Dictionary) -> bool: return not t.party.is_empty()), "no empty parties walk about")
		var kept: Array = g.region.trips.filter(func(t: Dictionary) -> bool: return t.stage == "kept")
		run_to(g, 2)
		ok(g.region.trips.all(func(t: Dictionary) -> bool: return t.aim != "realm" or t.stage == "kept"), "they come home")
		if kept: ok(g.region.trips.any(func(t: Dictionary) -> bool: return t.stage == "kept"), "all but those who could not")

func test_realm_kept() -> void:
	var g := gate(8)
	through(g)
	var r: Dictionary = g.realm
	r.at = r.rooms.size() - 1
	r.air = 0
	r.mode = "path"
	var t := Region.trip(g, r.trip)
	eq(Realm.options(g).size(), 1, "without air there is only the way out")
	ok("Not everyone" in Realm.options(g)[0][2], "and it says what that means")
	var lost: Dictionary = t.party[1]
	Realm._strand(g, t, [lost])
	Realm._gone(g, t)
	eq(g.region.trips.filter(func(x: Dictionary) -> bool: return x.stage == "kept").size(), 1, "one is behind the gate")
	var born: int = lost.born
	g.time = r.shuts
	Realm.hourly(g)
	Realm.hourly(g)
	eq([g.realm, Person.everyone(g).has(lost)], [{}, true], "it closes, and they are not forgotten")
	g.next_realm = g.time
	Realm.hourly(g)
	g.time = g.realm.opens
	Realm.hourly(g)
	ok(g.region.trips.all(func(x: Dictionary) -> bool: return x.stage != "kept"), "the next gate lets them out")
	ok(lost.born <= born - 3 * Data.YEAR, "older")
	run_to(g, 2)
	ok(g.disciples.has(lost), "and home")

func test_realm_others() -> void:
	# At the heart the other sect stands before the prize; friends share it, the rest fight over it.
	for how: String in ["join", "fight", "wait"]:
		var g := gate(21)
		through(g)
		var r: Dictionary = g.realm
		g.sects[r.rival.sect].rel = 30
		r.rival.state = "in"
		r.rival.at = r.rooms.size() - 1
		r.at = r.rival.at
		r.mode = "meet"
		ok(Realm.options(g).any(func(o: Array) -> bool: return o[0] == how), how + " is possible")
		var rel: float = g.sects[r.rival.sect].rel
		Realm.act(g, how)
		if how == "join":
			eq([r.allies, r.mode], [r.rival.sect, "room"], "together before the keeper")
			ok(g.sects[r.rival.sect].rel > rel, "and better friends")
			Realm.act(g, "fight")
			eq(g.guests.size(), 2, "two of theirs beside us")
			realm_fight(g)
		elif how == "fight":
			ok(Realm.fighting(g) and g.enemies.size() >= 4, "swords")
			realm_fight(g)
			if g.realm.state == "in": eq(g.realm.mode, "gift", "whoever beats them there takes the prize")
		else: eq([r.rival.state, r.mode], ["gone", "path" if r.rooms[r.at].get("taken", false) else "gift"], "or they take it and go")
	# The breath of a guardian hurts whoever stands close, and nobody else.
	var g := gate(22)
	through(g)
	g.realm.at = 3
	g.realm.rooms[3].kind = "guard"
	g.realm.mode = "room"
	Realm.act(g, "fight")
	var big: Dictionary = g.enemies[0]
	g.disciples[0].pos = big.pos + Vector2(1, 0)
	for d: Dictionary in g.disciples.slice(1): d.pos = big.pos + Vector2(0, 9)
	big.breath = g.time
	Realm.tick(g)
	ok(Realm.drawing(g), "it gives warning")
	var hp: Array = g.disciples.map(func(d: Dictionary) -> float: return d.hp)
	g.time = big.breath
	Realm.tick(g)
	ok(g.disciples[0].hp < hp[0] and g.disciples[1].hp == hp[1], "and spares those who stepped back")
	# Seeds pay every day.
	g = game(3)
	g.seeds = 2
	var spirit: int = g.stock.spirit
	Realm.daily(g)
	eq(g.stock.spirit, spirit + 2, "a seed is a spirit stone a day")
	# A game from before realms.
	g = game(3)
	for k: String in ["realm", "next_realm", "realms", "seeds"]: g.erase(k)
	Sim.upgrade(g)
	ok(g.realm == {} and g.next_realm > g.time and g.seeds == 0, "old games learn about it")

# --- the depths of a secret realm ---

func depth_room(seed_: int, kind: String, n := 0, el := "wood") -> Dictionary:
	var g := gate(seed_, el)
	through(g)
	var r: Dictionary = g.realm
	r.rival.state = "gone"
	r.at = 3
	r.rooms[3].merge({"kind": kind, "done": false, "n": n}, true)
	r.mode = "room"
	return g

func test_depths_blessings() -> void:
	var g := gate(5)
	Realm.send(g, g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id))
	Realm.arrive(g, g.region.trips[-1])
	var r: Dictionary = g.realm
	eq([r.mode, r.floor, Realm.options(g).size()], ["boon", 1, 3], "the gate offers three things")
	Events.choose(g, 1)
	eq([r.boons.size(), r.mode], [1, "path"], "one of them comes along")
	for s in 40:
		var h := gate(40 + s, Data.ELS[s % 5])
		through(h)
		h.realm.boons = ["whet", "long"]
		h.realm.mode = "path"
		Depths.offer(h)
		var p: Array = h.realm.pick
		if p.size() != 3 or p.any(func(k: String) -> bool: return h.realm.boons.has(k) or p.count(k) > 1) or p.filter(func(k: String) -> bool: return DepthLore.BOONS[k].has("pact")).size() > 1 or not p.any(func(k: String) -> bool: return DepthLore.BOONS[k].thread in ["edge", "breath"]): ok(false, "three different ones, one of a thread we hold, one bargain at most")
	# Each says what it does, and does it.
	for k: String in DepthLore.BOONS:
		var b: Dictionary = DepthLore.BOONS[k]
		ok(b.does != "" and DepthLore.THREADS.has(b.thread) and b.has("pact") == b.do.values().any(func(n: int) -> bool: return n < 0) or k == "oath", k + ": a bargain has another side, a blessing has none")
	for t: String in DepthLore.THREADS: ok(DepthLore.BOONS.values().filter(func(b: Dictionary) -> bool: return b.thread == t).size() >= 5, "there are enough of each thread")
	r.boons = []
	r.next = "path"
	var air: int = r.air
	Depths.take(g, "long")
	eq(r.air, air + 4, "air at once")
	r.at = 5
	r.rooms[5].row = 4
	var out := Realm.way_out(g)
	Depths.take(g, "back")
	eq(Realm.way_out(g), out - 2, "a shorter way out")
	var who := Realm.party(g)
	var odds := Realm.mirror_odds(g, who[0])
	r.curses.append("cold")
	eq(Realm.mirror_odds(g, who[0]), odds - 9, "a curse is felt")
	r.said = ""
	Depths.lift(g)
	eq([r.curses, Realm.mirror_odds(g, who[0])], [[], odds], "until it is washed off")
	# Three of one thread.
	r.boons = ["long", "deep", "knit"]
	r.paces = 1
	eq(Depths.pace(g), 0, "every second step is free")
	r.boons = ["whet", "steady", "first"]
	var soft := Depths.soft(g, false)
	ok(soft.start == 0.8 and soft.hp < 0.85 and soft.atk < 0.85 and Depths.soft_all(g, false) < 0.8, "and foes are weaker by what was said")

func test_depths_fight() -> void:
	var life := []
	for boons: Array in [[], ["whet"], ["debt"], ["whet", "steady", "first"]]:
		var g := depth_room(23, "champion")
		g.realm.boons = boons
		Realm.act(g, "fight")
		life.append(g.enemies[0].max_hp)
		eq(g.enemies[0].hp < g.enemies[0].max_hp, boons.size() == 3, "three edges draw blood first")
	ok(absf(life[1] / life[0] - 0.88) < 0.01 and absf(life[2] / life[0] - 1.12) < 0.01, "12% is 12%")
	var g := depth_room(24, "champion")
	Realm.act(g, "fight")
	for e: Dictionary in g.enemies: e.hp = 1.0
	realm_fight(g)
	eq([g.realm.mode, g.realm.rooms[3].done], ["boon", true], "whoever beats a sworn guardian chooses a blessing")

func test_depths_scenes() -> void:
	# Every answer to every scene, twice: when it goes well and when it does not.
	for kind: String in DepthLore.SCENES:
		for n in DepthLore.SCENES[kind].size():
			for i in DepthLore.SCENES[kind][n].opts.size():
				for luck: bool in [true, false]:
					var g := depth_room(60 + i, kind, n, Data.ELS[i])
					var o: Array = DepthLore.SCENES[kind][n].opts[i]
					if o[3] == 100 and not luck: continue
					var t := Region.trip(g, g.realm.trip)
					t.loot.spirit = 9
					g.realm.boons = [] if luck else []
					if luck: g.realm.sure = true
					var key := "s%d" % i
					var what := "%s %d, %s, %s" % [kind, n, key, luck]
					var all := Realm.options(g).filter(func(x: Array) -> bool: return x[0] == key)
					ok(all.size() == 1 and "%s" not in all[0][1] and "%s" not in all[0][2], what + " is offered")
					var had := [g.realm.curses.size(), g.realm.air]
					if luck: Realm.act(g, key)
					else:
						# Tries until it fails once.
						for x in 60:
							var h: Dictionary = bytes_to_var(var_to_bytes(g))
							h.rng = x * 7717 + 3
							if Rng.chance(h, Depths.scene_odds(h, o) / 100.0): continue
							h.rng = x * 7717 + 3
							g = h
							break
						Realm.act(g, key)
					var r: Dictionary = g.realm
					var fx: Dictionary = o[4] if luck else o[6]
					ok(r.rooms[3].done and r.mode in ["path", "boon", "meet"] and r.said != "" and "%" not in r.said, what + " is told: " + r.said)
					eq(r.mode == "boon", fx.has("boon") or fx.has("edge"), what + ": a blessing if it says so")
					if fx.has("curse"): eq(r.curses.size(), had[0] + 1, what + ": a curse if it says so")
					if fx.has("air") and fx.air > 0: eq(r.air, had[1] + fx.air, what + ": air")
					if fx.has("free"): eq(Region.trip(g, r.trip).saved.size(), 1, what + ": somebody comes along")
					ok(Realm.party(g).all(func(d: Dictionary) -> bool: return d.hp > 0 and d.demon >= 0), what + ": and everybody lives")

func test_depths_riddle_and_bridge() -> void:
	for n in 60:
		var c := {"kind": "riddle", "n": n}
		var a := Depths.answers(c)
		if a.size() != 3 or not a.has(0): ok(false, "the right answer is always there")
	ok(range(60).map(func(n: int) -> int: return Depths.answers({"n": n})[0]).count(0) < 35, "and not always first")
	var g := depth_room(70, "riddle", 8)
	Realm.act(g, "think")
	eq(Depths.answers(g.realm.rooms[3]).size(), 2, "wit takes one away")
	ok(Depths.answers(g.realm.rooms[3]).has(0), "a wrong one")
	Realm.act(g, "a0")
	eq(g.realm.mode, "boon", "a right answer is rewarded")
	g = depth_room(70, "riddle", 8)
	Realm.act(g, "a1")
	eq([g.realm.mode, g.realm.curses.size()], ["path", 1], "a wrong one is not")
	# The better the friend, the surer the hand.
	g = depth_room(71, "chasm", 1)
	var d := Depths.hanging(g)
	for o: Dictionary in Realm.party(g): for x: Dictionary in Realm.party(g): o.bonds[x.id] = 0.0
	var cold := Depths.pull_odds(g)
	var f: Dictionary = Realm.party(g).filter(func(o: Dictionary) -> bool: return o.id != d.id)[1]
	f.bonds[d.id] = 80.0
	d.bonds[f.id] = 80.0
	eq(Depths.friend_of(d, Realm.party(g)).id, f.id, "the friend goes")
	ok(Depths.pull_odds(g) > cold + 15, "and holds on harder")
	Realm.act(g, "pull")
	ok(d.mem.any(func(m: Dictionary) -> bool: return m.with == f.id), "which is remembered")
	# One alone, and one with a full sack.
	g = depth_room(72, "chasm", 1)
	var t := Region.trip(g, g.realm.trip)
	t.finds = [[t.party[0].id, Items.make(g, "weapon", "spear", 1)], [t.party[0].id, Items.make(g, "weapon", "spear", 2)]]
	t.loot = {"spirit": 9}
	Realm.act(g, "cut")
	eq([t.finds.size(), t.loot.spirit], [1, 4], "a sack cut loose is gone")
	g = depth_room(73, "chasm", 1)
	t = Region.trip(g, g.realm.trip)
	t.party = t.party.slice(0, 1)
	ok(Realm.options(g).any(func(o: Array) -> bool: return o[1] == "Climb out alone"), "alone one climbs")
	Realm.act(g, "pull")
	ok(g.realm.rooms[3].done, "and gets there")

func test_depths_doors() -> void:
	for i in DepthLore.DOORS.size():
		var x: Dictionary = DepthLore.DOORS[i]
		for kind: String in x.in:
			var g := depth_room(80 + i, kind)
			if kind == "heart": g.realm.at = g.realm.rooms.size() - 1
			var d: Dictionary = Realm.party(g)[2]
			ok(not Realm.options(g).any(func(o: Array) -> bool: return o[0] == "door%d" % i), "not for everybody")
			if x.has("might"): Might.give(g, d, x.might)
			if x.has("past"): Cast.of(g, d).merge({"k": x.past, "n": 1}, true)
			if x.has("trait"): d.traits.append(x.trait)
			var what := "%s in %s" % [x.get("might", x.get("past", x.get("trait", ""))), kind]
			ok(Realm.options(g).any(func(o: Array) -> bool: return o[0] == "door%d" % i and Lives.short(d) in o[1]), what + " opens a door")
			Realm.act(g, "door%d" % i)
			if x.how == "weak":
				ok(Realm.fighting(g) and g.enemies[0].hp < g.enemies[0].max_hp * 0.7, what + " weakens it")
				realm_fight(g)
				ok(not g.realm.get("weak", false), "once")
			else: ok(g.realm.rooms[g.realm.at].done and g.realm.curses.is_empty() and not g.realm.sure and g.realm.said.begins_with(x.say), what + " goes well")
			if x.has("might"): eq(d.might.charge, 0.0, "and takes all their force")
	var g := depth_room(99, "guard", 0, "earth")
	Realm.party(g)[0].traits.append("beastborn")
	ok(Depths.doors(g).is_empty(), "nothing passes lightly under the fields")

func test_depths_floors() -> void:
	for s in 6:
		var g := gate(110 + s, Data.ELS[s % 5])
		through(g)
		var r: Dictionary = g.realm
		var t := Region.trip(g, r.trip)
		for n in 3:
			ok(not Realm.options(g).any(func(o: Array) -> bool: return o[0] == "down"), "no stair before the heart")
			var last: int = r.rooms.size() - 1
			eq([r.floor, r.rooms[last].row], [n + 1, 5 if n == 0 else 3], "floor %d" % (n + 1))
			for k: String in [DepthLore.THEMES[r.theme].own, "shrine", "spring", "guard"] + (["champion"] if n else []): ok(r.rooms.any(func(c: Dictionary) -> bool: return c.kind == k or c.kind == "bare"), "%s on floor %d" % [k, n + 1])
			r.rival.state = "gone"
			r.at = last
			r.mode = "room"
			var much := Realm.danger(g)
			Realm._offer(g)
			if n == 2: ok("keep" in r.gifts, "what lies at the bottom")
			else: ok("keep" not in r.gifts, "only at the bottom")
			ok(r.gifts.size() >= 3, "three gifts")
			var before: int = g.depths.keeps.size()
			while r.mode == "gift": Realm.act(g, r.gifts[0])
			eq(g.depths.keeps.size(), before + int(n == 2), "it is ours")
			ok(r.won and Realm.way_out(g) == 0, "and there is a way home")
			if n == 2: break
			Realm.party(g)[0].hp = 5.0
			var tired: int = r.air
			Realm.act(g, "sit")
			ok(r.air == tired - 2 and Realm.party(g)[0].hp > 5.0 and r.won, "air is strength for those who sit")
			var air: int = r.air
			var curse := Depths.air_below(g)
			Realm.act(g, "down")
			eq([r.mode, r.air, Realm.way_out(g)], ["boon", air + curse, 0], "down, with air, a blessing and a way back")
			r.pick = []
			r.mode = "path"
			r.at = r.rooms.size() - 1
			ok(Realm.danger(g) > much, "and stronger things")
			r.at = -1
		eq(g.depths.best, {r.theme: 3}, "the book knows how deep we have been")
		eq(Realm.options(g).size(), 1, "there is nothing under the bottom")
		Realm.act(g, "out")
		eq([g.realm.state, t.stage], ["done", "back"], "home")
	# What each of them does at home.
	for k: String in DepthLore.KEEPS:
		var g := game(3)
		var what: String = DepthLore.KEEPS[k].do.keys()[0]
		var was := Fate.sum(g, what)
		g.depths.keeps.append(k)
		eq(Fate.sum(g, what), was + DepthLore.KEEPS[k].do[what], k + " works at home")
	# A legend, an egg of old blood, a formation.
	var g := gate(120)
	through(g)
	g.realm.floor = 3
	g.realm.at = g.realm.rooms.size() - 1
	var id := Depths.legend(g)
	ok(id != "", "there are legends nobody has heard of")
	g.realm.merge({"mode": "gift", "gifts": ["legend", "egg", "chart"], "gives": 3}, true)
	for k: String in ["legend", "egg", "chart"]: Realm.act(g, k)
	eq(Relics.entry(g, id).at, "ours", "the legend is ours")
	Realm.act(g, "out")
	for i in 2 * Data.DAY:
		g.event = {}
		Sim.step(g)
	ok(not Relics.find(g, id).is_empty(), "and comes home")
	ok(g.eggs.any(func(x: Dictionary) -> bool: return x.get("old", false)), "and so does the egg")

func test_depths_freed() -> void:
	var g := depth_room(130, "captive")
	var n := Person.everyone(g).size()
	g.realm.sure = true
	Realm.act(g, "s0")
	g.realm.sure = false
	var d: Dictionary = Region.trip(g, g.realm.trip).saved[0]
	ok(d.name in g.realm.said or Lives.short(d) in g.realm.said, "we are told who")
	g.realm.mode = "path"
	g.realm.air = 9
	Realm.act(g, "out")
	for i in 2 * Data.DAY:
		g.event = {}
		Sim.step(g)
	ok(g.disciples.has(d) and Person.everyone(g).size() == n + 1, "they come home with us")
	ok(Renown.why(d) != "" and d.stage >= 1, "and we know why")

func test_depths_friends() -> void:
	# Whoever has a friend inside turns round in the gate.
	var back := 0
	var lost := 0
	for s in 30:
		var g := gate(140 + s)
		through(g)
		var all := Realm.party(g)
		var held := [all[0]]
		var out := [all[1], all[2], all[3]]
		for d: Dictionary in all: for o: Dictionary in all: d.bonds[o.id] = 0.0
		all[2].bonds[all[0].id] = 90.0
		Depths.go_back(g, out, held)
		if held.is_empty(): back += 1
		else:
			lost += 1
			eq(held, [all[0], all[2]], "both stay")
		eq(out.size() + held.size(), 4, "nobody is lost")
	ok(back > 5 and lost > 3, "sometimes it ends well: %d of 30" % back)
	var g := gate(139)
	through(g)
	var all := Realm.party(g)
	for d: Dictionary in all: d.bonds.clear()
	var held := [all[0]]
	Depths.go_back(g, [all[1]], held)
	eq(held, [all[0]], "strangers do not")

func test_depths_rivals() -> void:
	for how: String in ["trade", "race"]:
		for luck: bool in [true, false]:
			var g := gate(150)
			through(g)
			var r: Dictionary = g.realm
			r.at = 0
			r.rooms[0].merge({"kind": "heap", "done": false}, true)
			r.rival.merge({"state": "in", "at": 0}, true)
			g.sects[r.rival.sect].rel = 0
			r.mode = "meet"
			ok(Realm.options(g).any(func(o: Array) -> bool: return o[0] == how), how + " is possible")
			r.sure = luck
			if not luck: g.sects[r.rival.sect].rel = 0
			Realm.act(g, how)
			r.sure = false
			ok(not Realm.met(g) and r.mode in ["room", "path"], how + " settles it")
			if how == "trade": ok(r.rooms.all(func(c: Dictionary) -> bool: return c.sign != ""), "and shows the whole floor")

func test_depths_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]{2,}")
	var said := {}
	for t: Dictionary in DepthLore.THEMES.values(): for k: String in ["name", "rumour", "text"]: said[t[k]] = true
	for x: Dictionary in DepthLore.BOONS.values() + DepthLore.CURSES.values() + DepthLore.KEEPS.values() + DepthLore.THREADS.values(): for k: String in ["name", "does", "text", "full"]: if x.has(k): said[x[k]] = true
	for q: Array in DepthLore.RIDDLES: for a: String in [q[0]] + q[1]: said[a] = true
	for i in DepthLore.DOORS.size():
		var x: Dictionary = DepthLore.DOORS[i]
		said[x.say] = true
		said[x.label % "Bai"] = true
	for kind: String in Realm.KINDS:
		for n in maxi(1, DepthLore.SCENES.get(kind, [0]).size()):
			for luck in 3:
				var g := depth_room(170 + luck, kind, n, Data.ELS[(n + luck) % 5])
				g.realm.sure = luck == 0
				var all := Realm.options(g)
				said[Realm.view(g).text] = true
				for i in all.size():
					said[all[i][1]] = true
					said[all[i][2]] = true
					var h: Dictionary = bytes_to_var(var_to_bytes(g))
					h.rng += i * 999
					Realm.act(h, all[i][0])
					if Realm.fighting(h) or not Realm.inside(h): continue
					said[Realm.view(h).title] = true
					said[Realm.view(h).text] = true
					for o: Array in Realm.options(h):
						said[o[1]] = true
						said[o[2]] = true
	for s in 8:
		var g := gate(180 + s, Data.ELS[s % 5], 0)
		Realm.send(g, g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id))
		Realm.arrive(g, g.region.trips[-1])
		var n := 0
		while Realm.inside(g) and n < 200:
			n += 1
			if Realm.fighting(g):
				for e: Dictionary in g.enemies: e.hp = minf(e.hp, 3.0)
				realm_fight(g)
				continue
			var v := Realm.view(g)
			for x: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[x] = true
			Events.choose(g, Realm.sensible(g))
		for l: Dictionary in g.log.slice(-12): said[l.text] = true
	var bad := said.keys().filter(func(x: String) -> bool: return x != "" and latin.search(Zh.of(x)) != null)
	for x: String in bad.slice(0, 25): print("  no Chinese: ", x.replace("\n", " / "), "  ->  ", Zh.of(x).replace("\n", " / "))
	if OS.has_environment("SAID"): for x: String in said: print("@", x.replace("\n", " / "), "\t", Zh.of(x).replace("\n", " / "))
	Zh.turn(false)
	eq(bad.size(), 0, "the depths speak Chinese, %d things said" % said.size())

func test_depths_old_saves() -> void:
	# A game saved inside a realm before there were depths.
	var g := gate(160)
	through(g)
	for k: String in ["floor", "boons", "curses", "pick", "next", "paces", "sure", "weak", "gives", "theme"]: g.realm.erase(k)
	for c: Dictionary in g.realm.rooms: c.erase("n")
	g.erase("depths")
	Sim.upgrade(g)
	ok(g.realm.floor == 1 and DepthLore.THEMES.has(g.realm.theme) and g.depths.keeps == [], "old visits go on")
	var n := 0
	while Realm.inside(g) and n < 200:
		n += 1
		if Realm.fighting(g): realm_fight(g)
		else: Events.choose(g, Realm.sensible(g))
	ok(n < 200, "to the end")
	# And one that was only a gate.
	g = gate(161)
	g.realm.erase("theme")
	g.erase("depths")
	Sim.upgrade(g)
	through(g)
	ok(Realm.inside(g), "old gates open")

# --- the pill furnace and the forge ---

func hearth(seed_: int, skill := 8.0) -> Dictionary:
	var g := staffed(seed_, 4, 3)
	g.goal = 12
	for t: String in ["alchemy", "forge", "loom"]: g.rooms.append({"id": g.next_id + 900 + g.rooms.size(), "type": t, "mat": "timber", "x": 0, "y": 0, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	for k: String in g.stock: g.stock[k] = 90
	for k: String in Furnace.SIMPLES: g.simples[k] = 9
	for e: String in Data.ELS: g.cores[e] = 3
	g.star = 6
	g.event = {}
	g.enemies = []
	for d: Dictionary in g.disciples:
		d.skills.alchemy = skill
		d.skills.craft = skill
		d.hp = Person.max_hp(d)
	return g

func plan(g: Dictionary, more := {}) -> Dictionary:
	var p := {"kind": "pill", "what": "qi", "mix": [], "who": g.disciples[0].id, "shape": "sword", "core": "", "star": 0}
	p.merge(more, true)
	return p

## Any choice at any moment leads somewhere, and every firing ends.
func test_fire_ends() -> void:
	for s in 60:
		var g := hearth(s % 6 + 1, s % 20)
		g.rng = g.rng + s * 101
		var kind: String = ["pill", "try", "gear"][s % 3]
		var p := plan(g, {"kind": kind, "mix": ["vine", "crow", "yam"].slice(0, 2 + s % 2)} if kind != "gear" else {"kind": kind, "what": ["weapon", "armor"][s % 2], "shape": ["sword", "robe"][s % 2], "core": Data.ELS[s % 5], "star": s % 4})
		g.flame = Furnace.FLAMES.keys()[s % 6]
		ok(Furnace.light(g, p), "it lights: %s" % Furnace.problem(g, p))
		ok(not Furnace.light(g, p), "not twice at once")
		var now: int = g.time
		Sim.step(g)
		eq(g.time, now, "time waits for the fire")
		var turns := 0
		while g.event and turns < 30:
			var v := Events.view(g)
			ok(v.title != "" and v.text != "" and v.options.size() > 0, "there is something to read")
			Events.choose(g, Rng.i(g, 0, v.options.size() - 1))
			turns += 1
			ok(g.work.is_empty() or (g.work.heat >= 0 and g.work.heat <= 10 and g.work.breath <= Furnace.BREATHS), "the fire keeps to its bounds")
		ok(turns < 30 and g.work.is_empty(), "it ends")
		ok(Furnace.problem(g, p) != "", "and has to cool")
		g.time += Furnace.REST * Data.HOUR
		eq(Furnace.problem(g, plan(g)), "", "by tomorrow it is ready again")

func test_fire_rewards_care() -> void:
	var sum := {"right": 0, "wrong": 0}
	for how: String in sum:
		for s in 40:
			var g := hearth(s % 5 + 1, 8)
			g.rng = g.rng + s * 37
			Furnace.light(g, plan(g))
			while g.work.stage == "fire": Furnace.act(g, ("open" if Furnace._enough(g) else Furnace.right(g)) if how == "right" else Rng.pick(g, Furnace.ORDER))
			sum[how] += g.work.get("grade", -1)
	ok(sum.right > sum.wrong + 40, "a steady hand does better than a careless one: %s" % sum)

func test_fire_costs() -> void:
	var g := hearth(2)
	var herbs: int = g.stock.herbs
	Furnace.light(g, plan(g, {"mix": ["dew"]}))
	eq(g.stock.herbs, herbs - Data.PILLS.qi.cost.herbs, "common herbs are used")
	eq(g.simples.dew, 8, "and the rare one")
	g = hearth(2)
	ok("two herbs" in Furnace.problem(g, plan(g, {"kind": "try", "mix": ["dew"]})), "one herb is no recipe")
	g.simples.dew = 1
	ok(Furnace.problem(g, plan(g, {"kind": "try", "mix": ["dew", "dew"]})) != "", "you cannot use what is not there")
	g.cores = {}
	ok(Furnace.problem(g, plan(g, {"kind": "gear", "what": "weapon", "core": "fire"})) != "", "nor a core")
	g.rooms = []
	ok(Furnace.problem(g, plan(g)) != "", "nor a furnace")

func test_recipes() -> void:
	var g := hearth(3)
	var seen := {}
	for i in 5: for j in range(i, 5):
		var key := Furnace.pair(Data.ELS[j], Data.ELS[i])
		var kind := Furnace.makes(g, key)
		ok(kind in Furnace.ELIXIRS, "%s makes something" % key)
		if i == j: eq(kind, "root", "one element washes the marrow")
		else:
			ok(not seen.has(kind), "%s only once" % kind)
			seen[kind] = key
	eq(seen.size(), 10, "every pill can be found")
	eq(Furnace.makes(g, seen.truth), "truth", "and stays where it is")
	var other := hearth(4)
	ok(seen.keys().any(func(k: String) -> bool: return Furnace.makes(other, seen[k]) != k), "another valley has other recipes")
	# Finding one, naming it, and giving it away.
	Furnace.light(g, plan(g, {"kind": "try", "mix": ["ginseng", "vine"]}))
	g.work.essence = 80.0
	g.work.breath = 5
	Furnace.act(g, "open")
	eq(g.elixirs.size(), 2, "a high grade makes two")
	ok(g.book.has("wood+wood"), "it is in the book")
	Furnace.name_recipe(g, "wood+wood", "  Old Pine pill ")
	eq(g.elixirs[0].name, "Old Pine pill", "and goes by our name")
	Furnace.name_recipe(g, "wood+wood", "   ")
	eq(g.book["wood+wood"].name, "Old Pine pill", "nobody can call it nothing")

func test_elixirs() -> void:
	for k: String in Furnace.ELIXIRS:
		if k == "slag": continue
		for grade in 5:
			var g := hearth(5)
			var d: Dictionary = g.disciples[0]
			d.demon = 60.0
			d.toxin = 70.0
			d.insight = 10.0
			var e := {"id": 1, "kind": k, "key": "wood+wood", "name": "Test pill", "el": "wood" if k == "root" else "", "grade": grade, "pure": false, "maker": "x"}
			g.elixirs = [e]
			ok(Furnace.give(g, d, e) != "", "%s of grade %d does something" % [k, grade])
			eq(g.elixirs.size(), 0, "and is gone")
			eq(Furnace.give(g, d, e), "", "it cannot be eaten twice")
			ok(d.toxin >= 0 and d.toxin <= 100 and d.demon >= 0 and d.insight <= 100 and d.roots.wood <= 100, "within bounds")
			ok(Furnace.does(k, "wood", grade) != "", "it can be read")
	var g := hearth(5)
	var d: Dictionary = g.disciples[0]
	d.roots.wood = 20
	var gains := []
	for i in 3:
		var e := {"id": i, "kind": "root", "key": "wood+wood", "name": "P", "el": "wood", "grade": 2, "pure": true, "maker": "x"}
		g.elixirs = [e]
		var was: int = d.roots.wood
		Furnace.give(g, d, e)
		gains.append(d.roots.wood - was)
	ok(gains[0] > gains[1] and gains[1] >= gains[2] and gains[2] >= 1, "each does less: %s" % [gains])

func test_pill_grades() -> void:
	var g := hearth(6)
	var d: Dictionary = g.disciples[0]
	g.pills.qi = 0
	g.finer = {}
	Furnace.store(g, "qi", 2, 0)
	Furnace.store(g, "qi", 1, 3)
	eq(Furnace.best(g, "qi"), 3, "the best is known")
	eq(Furnace.swallow(g, d, "qi"), Furnace.FINER[3], "and is taken first")
	eq(Furnace.swallow(g, d, "qi"), 1.0, "then the plain ones")
	eq(g.pills.qi, 1, "and the count follows")
	Furnace.store(g, "qi", 2, 2)
	g.pills.qi = 1  # sold behind our back
	eq(Furnace.best(g, "qi"), 2, "selling takes the plain ones first")
	eq(g.finer.qi.size(), 1, "never more grades than pills")
	g.pills.foundation = 1
	g.finer.foundation = [3]
	d.stage = 2
	ok(Cultivation.odds(g, d, true).why.any(func(w: Array) -> bool: return w[0] == "Foundation pill" and w[1] == 30), "a finer pill helps more")

func test_pill_poison() -> void:
	var g := hearth(7)
	var d: Dictionary = g.disciples[0]
	var before := Cultivation.qi_reasons(g, d, {}).size()
	d.toxin = 60.0
	eq(Cultivation.qi_reasons(g, d, {}).size(), before + 1, "poison slows Qi and says so")
	ok(Furnace.wary(d), "and they stop taking more")
	for i in 30: Furnace.daily(g)
	eq(d.toxin, 0.0, "it fades")
	d.toxin = 100.0
	d.hp = 6.0
	for i in 6: Furnace.daily(g)
	ok(d.hp >= 4 and not d.get("dead", false), "it does not kill by itself")

func test_pill_lightning() -> void:
	var seen := {}
	for s in 30:
		var g := hearth(s % 6 + 1, 10)
		g.rng = g.rng + s * 53
		Furnace.light(g, plan(g))
		g.work.essence = 99.0
		g.work.breath = 5
		var had: int = g.pills.qi
		Furnace.act(g, "open")
		eq(g.work.stage, "storm", "heaven notices")
		eq(g.pills.qi, had, "nothing is in hand yet")
		var way: String = "strike" if s % 3 else "shelter"
		Furnace.act(g, way)
		eq(g.work.stage, "done", "and it is over")
		if way == "shelter": eq(g.work.grade, 2, "hiding costs a grade")
		elif g.work.won:
			seen.kept = true
			eq(Furnace.best(g, "qi"), 4, "marked by lightning")
		else:
			seen.lost = true
			ok(g.disciples[0].hp > 0 and g.pills.qi == had, "lost, and somebody is singed")
	eq(seen.size(), 2, "both happen")

func test_forge_by_hand() -> void:
	var g := hearth(8, 6)
	for e: String in Data.ELS:
		g.hearth = {}
		var n: int = g.vault.size()
		Furnace.light(g, plan(g, {"kind": "gear", "what": "weapon", "shape": "sword", "core": e, "star": 1}))
		g.work.essence = 60.0
		g.work.breath = 5
		Furnace.act(g, "open")
		eq(g.vault.size(), n + 1, "a blade is in the stores")
		var it: Dictionary = g.vault[-1]
		eq([it.core, Items.element(it)], [e, e], "with the core's element")
		var bare := it.duplicate()
		bare.erase("core")
		ok(Items.stats(it) != Items.stats(bare), "and its strength")
		Furnace.act(g, "take")
		var have: int = g.cores[e]
		Furnace.melt(g, it)
		eq(g.cores[e], have + 1, "melting gives the core back")
		ok(not g.vault.has(it), "and nothing else stays")
	# Setting one into a piece that is worn already.
	var d: Dictionary = g.disciples[0]
	var robe := Items.make(g, "armor", "robe", 2)
	d.gear.armor = robe
	var hp := Person.max_hp(d)
	Furnace.set_core(g, robe, "wood")
	ok(Person.max_hp(d) > hp, "it helps at once")
	eq(g.cores.wood, 2, "and is used up")
	Furnace.set_core(g, robe, "fire")
	eq(robe.core, "wood", "one core to a piece")
	var plain := Furnace.reach(g, d, 0)
	ok(Furnace.reach(g, d, 3) > plain + 1, "star iron lifts the work")
	g.flame = "metal"
	ok(Furnace.reach(g, d, 0) > plain, "and so does the White Edge")
	ok(not Furnace.can_melt({"slot": "weapon", "unique": "x", "tier": 4}), "nobody melts the things there are only one of")

func test_flames() -> void:
	var g := hearth(9)
	for f: String in Furnace.FLAMES: Furnace.catch_flame(g, f)
	eq(g.flames.size(), 6, "each once")
	g.flame = "earth"
	Furnace.light(g, plan(g))
	ok(Furnace.wide(g) > Furnace.WIDE, "the coal is patient")
	Furnace.act(g, "auto")
	if g.work.stage == "storm": Furnace.act(g, "shelter")
	Furnace.act(g, "take")
	g.hearth = {}
	g.flame = "water"
	Furnace.light(g, plan(g, {"kind": "try", "mix": ["dew", "orchid"]}))
	g.work.essence = 80.0
	g.work.breath = 5
	Furnace.act(g, "open")
	ok(g.elixirs[0].pure, "the Cold Lamp leaves no poison")
	var d: Dictionary = g.disciples[0]
	d.toxin = 0.0
	Furnace.give(g, d, g.elixirs[0])
	eq(d.toxin, 0.0, "none at all")

func test_furnace_kept() -> void:
	var g := hearth(10)
	Furnace.light(g, plan(g, {"kind": "try", "mix": ["dew", "crow"]}))
	Furnace.act(g, "feed")
	var back: Dictionary = str_to_var(var_to_str(g))
	Sim.upgrade(back)
	for x: Dictionary in [g, back]: Furnace.act(x, "auto")
	# A number written down may differ in its last digit, so they are compared as far as anyone could tell.
	for k: String in g.work:
		if g.work[k] is float: ok(is_equal_approx(back.work[k], g.work[k]), "a saved fire burns on the same way: %s" % k)
		elif k != "path": eq(var_to_str(back.work[k]), var_to_str(g.work[k]), "a saved fire burns on the same way: %s" % k)
	eq(back.work.path.size(), g.work.path.size(), "and for as long")
	var old := game(3)
	for k: String in ["simples", "cores", "star", "flames", "flame", "book", "elixirs", "finer", "hearth", "peddler", "struck", "work"]: old.erase(k)
	Sim.upgrade(old)
	ok(old.flames == ["plain"] and old.book == {} and old.work == {}, "old games learn about it")
	run_to(old, 2)

# --- spirit beasts ---

func stable(seed_: int, hard := 1) -> Dictionary:
	var g := staffed(seed_, 6, 5)
	g.hard = hard
	put(g, "den")
	for k: String in g.stock: g.stock[k] = 200
	return g

func beast(g: Dictionary, kind := "wolf", tier := 1, more := {}) -> Dictionary:
	var b := Beasts.make(g, kind, tier)
	b.merge({"temper": "gentle", "taste": "rice", "gift": 0, "trust": 60.0, "diet": "rice"}, true)
	b.merge(more, true)
	return b

func test_beast_grows_and_changes() -> void:
	for kind: String in Data.GEAR.beast:
		var g := stable(3)
		var b := beast(g, kind, 0)
		Beasts.join(g, b)
		for i in 20: Beasts.daily(g)
		eq(b.tier, 1, "%s stops before its first change" % kind)
		eq(Beasts.awaits(b), "form", "and waits for a word")
		eq(Beasts.roads(b).size(), 2, "with two roads")
		ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "beast%d" % b.id), "the desk says so")
		ok(not Beasts.change(g, b, "blood"), "the last change does not come first")
		var road: String = Beasts.roads(b)[g.seed % 2]
		ok(Beasts.change(g, b, road), "it changes")
		eq([b.tier, b.form, Beasts.kind_name(b)], [2, road, Beasts.FORMS[road].name], "and is something else")
		ok(b.name.ends_with(Beasts.FORMS[road].name), "in name too: " + b.name)
		for i in 60: Beasts.daily(g)
		eq([b.tier, Beasts.awaits(b)], [3, "rise"], "then it waits once more")
		ok(Beasts.change(g, b, "mind"), "and opens its mind")
		eq([b.tier, Beasts.awaits(b)], [4, ""], "fully grown")
		ok(is_finite(Beasts.might(b)) and Beasts.might(b) > Beasts.might(beast(g, kind, 0)), "stronger than it was")

func test_beast_food() -> void:
	var g := stable(4)
	var b := beast(g, "wolf", 2, {"form": "flame", "trust": 40.0})
	Beasts.join(g, b)
	g.cores = {"wood": 1, "fire": 1, "metal": 2, "water": 1}
	ok(Beasts.core_worth(b, "wood")[0] > Beasts.core_worth(b, "fire")[0], "what feeds an element is worth more than the element")
	ok(Beasts.core_worth(b, "water")[1] < 0, "what beats it makes it ill")
	ok(Beasts.feed_core(g, b, "wood"), "it eats")
	eq(g.cores.wood, 0, "the core is gone")
	ok(b.grown > 27, "it grows")
	ok(not Beasts.feed_core(g, b, "fire"), "once a day")
	g.time += Data.DAY
	Beasts.feed_core(g, b, "water")
	ok(not Beasts.well(g, b), "poorly for a day")
	g.time += Data.DAY
	g.elixirs = [{"id": 1, "kind": "marrow", "key": "x", "name": "x", "el": "", "grade": 2, "pure": false, "maker": ""}]
	ok(Beasts.feed_elixir(g, b, g.elixirs[0]) and g.elixirs.is_empty(), "pills of our own feed it too")
	var rice: int = g.stock.rice
	b.trust = 40.0
	Beasts._eat(g, b)
	ok(g.stock.rice == rice - 1 and b.trust > 40, "rice every day")
	g.stock.rice = 0
	var t: float = b.trust
	Beasts._eat(g, b)
	ok(b.trust < t and g.stock.rice == 0, "hunger costs trust, and the stores never go below nothing")

func test_blood_contract() -> void:
	var g := stable(5)
	var d: Dictionary = g.disciples[0]
	var b := beast(g, "lynx", 1, {"trust": 30.0})
	Beasts.join(g, b)
	ok(Beasts.pact_problem(g, b) != "", "not with a beast that is nobody's")
	ok(Beasts.entrust(g, b, d), "it goes to someone")
	ok(not g.den.has(b) and Beasts.owner(g, b).id == d.id, "it is in one place only")
	ok(not Beasts.bind(g, b), "not without trust")
	eq(Beasts.might(Beasts.beside(g, d)), 0.0, "an unbound beast does not fight")
	b.trust = 80.0
	ok(Beasts.bind(g, b), "bound")
	ok(not Beasts.fetch(g, b), "and cannot be taken away")
	ok(Beasts.beside(g, d) == b, "it fights beside them")
	b.duty = "guard"
	ok(Beasts.beside(g, d).is_empty() and b in Beasts.guards(g), "or stays with the garden")
	# The person dies.
	Person.remove(g, d, true)
	ok(g.den.has(b) and b.broken != "" and not b.pact, "it comes back to the garden alone")
	var o: Dictionary = g.disciples[0]
	ok(Beasts.entrust(g, b, o) and not Beasts.bind(g, b), "and will not be bound again")
	# The beast dies.
	var c := beast(g, "boar", 2, {"form": "iron"})
	var p: Dictionary = g.disciples[1]
	Beasts.join(g, c)
	Beasts.entrust(g, c, p)
	Beasts.bind(g, c)
	Beasts.dies(g, p, c)
	ok(not p.gear.has("beast") and p.severed != "", "a part of them went with it")
	ok(Cultivation.qi_reasons(g, p, {}).any(func(r: Array) -> bool: return r[0] == "A bond cut in two") and Person.mood_reasons(p).any(func(r: Array) -> bool: return r[0] == "Half of them is gone"), "for good")

func test_beast_in_a_fight() -> void:
	var with_ := 0.0
	var without := 0.0
	for s in 12:
		for bound in 2:
			var g := stable(s + 1)
			var d: Dictionary = g.disciples[0]
			if bound:
				var b := beast(g, Data.GEAR.beast.keys()[s % 5], 2, {"form": Beasts.FORMS.keys()[s % 5 * 2 + s / 5 % 2], "trust": 90.0})
				Beasts.join(g, b)
				Beasts.entrust(g, b, d)
				Beasts.bind(g, b)
			g.raiding = true
			g.band = {"kind": "beast", "seen": true, "next": 0, "waves": 0}
			var e := {"id": 900, "kind": "Stone boar", "el": "", "pos": d.pos + Vector2(1, 0), "hp": 100000.0, "max_hp": 100000.0, "atk": 6.0, "human": false, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}}
			g.enemies = [e]
			for i in 400:
				d.hp = maxf(d.hp, 50)
				Combat.fight(g, d)
				Combat._hurt(g, d, 1.0)
			if bound: with_ += 100000 - e.hp
			else: without += 100000 - e.hp
	ok(with_ > without * 1.1 and with_ < without * 2.2, "a beast is worth having, and does not fight alone: %.0f against %.0f" % [with_, without])

func test_garden_guard() -> void:
	var g := stable(6)
	var b := beast(g, "tortoise", 2, {"form": "chart"})
	Beasts.join(g, b)
	var r := Beasts.garden(g)
	g.band = {"kind": "thief", "seen": false, "next": 0, "waves": 0}
	g.raiding = true
	var e := {"id": 901, "kind": "Thief", "el": "", "pos": Vector2(r.x + 3, r.y + 3), "hp": 500.0, "max_hp": 500.0, "atk": 3.0, "human": true, "path": [], "cool": 0, "aim": "stores", "loot": {}, "item": {}}
	g.enemies = [e]
	Beasts.watch(g)
	ok(g.band.seen and e.hp < 500, "the garden smells a thief, and bites")
	e.pos = Vector2(1, 1)
	var hp: float = e.hp
	g.time += 100
	Beasts.watch(g)
	eq(e.hp, hp, "but only near by")

func test_eggs() -> void:
	for el: String in Data.ELS:
		var g := stable(7)
		var d: Dictionary = g.disciples[1]
		var x := Beasts.egg(g, el, "Under a coat")
		x.who = d.id
		var days := 0
		while g.eggs and days < 30:
			days += 1
			Beasts.daily(g)
		ok(days >= 3 and days <= 8, "an egg takes some days: %d" % days)
		var b: Dictionary = Beasts.all(g)[0]
		eq([b.kind, b.like, Beasts.owner(g, b).id], [Beasts.EL_KIND[el], d.id, d.id], "and follows whoever warmed it")

func test_beast_meetings() -> void:
	for s in 12:
		for i in 3:
			var g := stable(s + 1)
			g.event = {"id": "beast", "tale": "wounded", "kind": Beasts.BODY.values()[s % 3], "who": g.disciples[0].id}
			var v := Events.view(g)
			ok(v.options.size() == 3 and v.title != "", "a wounded beast is a choice")
			Events.choose(g, i)
			ok(g.event.is_empty(), "and it is settled")
			ok(g.den.size() <= 1 and g.disciples[0].hp > 0, "nobody is lost by it")
	for i in 3:
		var g := stable(9)
		var d: Dictionary = g.disciples[0]
		var b := beast(g, "crane", 4, {"form": "cloud", "rise": "mind", "trust": 95.0})
		if i < 2:
			Beasts.join(g, b)
			Beasts.entrust(g, b, d)
			b.trust = 95.0
			Beasts.bind(g, b)
		else: Beasts.join(g, b)
		var n: int = g.disciples.size()
		g.time += 40 * Data.DAY
		for _k in 60: if g.event.is_empty(): Beasts._asks(g)
		eq(g.event.get("tale", ""), "human", "an old friend asks to stay")
		Events.view(g)
		Events.choose(g, [0, 1, 0][i])
		eq(g.disciples.size(), n + (0 if i == 1 else 1), "a new disciple, or none")
		ok(Beasts.all(g).is_empty(), "and no beast")
		if i != 1:
			var p: Dictionary = g.disciples[-1]
			ok(p.traits.has("beastborn") and p.roots.metal == 96, "who was a crane")
			run_to(g, 2)
			ok(not g.lost, "life goes on")

func test_beast_scouts_a_realm() -> void:
	var seen := 0
	for s in 6:
		var g := stable(s + 1)
		g.realm = {}
		g.next_realm = g.time
		for i in Data.DAY * 4:
			Sim.step(g)
			if Realm.open(g): break
			g.event = {}
		if not Realm.open(g): continue
		var d: Dictionary = g.disciples[0]
		d.gear.erase("beast")
		var b := beast(g, "crane", 2, {"form": "cloud" if s % 2 else "blade", "trust": 90.0})
		Beasts.join(g, b)
		Beasts.entrust(g, b, d)
		Beasts.bind(g, b)
		for o: Dictionary in g.disciples: o.hp = Person.max_hp(o)
		Realm.send(g, g.disciples.slice(0, 3).map(func(o: Dictionary) -> int: return o.id))
		for i in Data.DAY * 3:
			Sim.step(g)
			if g.event.get("id", "") == "realm": break
			g.event = {}
		if not Realm.inside(g): continue
		g.realm.merge({"pick": [], "mode": "path"}, true)
		var air: int = g.realm.air
		if not Realm.options(g).any(func(o: Array) -> bool: return o[0] == "scout"):
			ok(false, "a bound beast can go ahead")
			continue
		seen += 1
		Realm.act(g, "scout")
		eq(g.realm.air, air - (0 if b.form == "cloud" else 1), "the crane in the clouds costs no air")
		ok(g.realm.rooms.all(func(c: Dictionary) -> bool: return c.row > 1 or c.sign == c.kind), "and the next two rows are known")
		var guard := 0
		while Realm.inside(g) and guard < 9000:
			guard += 1
			if g.event: Events.choose(g, Realm.sensible(g))
			else: Sim.step(g)
		ok(not Realm.inside(g), "they come out again")
	ok(seen >= 3, "tried in %d realms" % seen)

func test_old_beasts() -> void:
	var g := stable(8)
	var d: Dictionary = g.disciples[0]
	d.gear.beast = {"id": 5000, "slot": "beast", "kind": "wolf", "tier": 3, "grade": 1, "maker": "", "loan": false, "hidden": false, "name": "Pepper the ash wolf", "grown": 4.0}
	g.vault.append({"id": 5001, "slot": "beast", "kind": "crane", "tier": 0, "grade": 1, "maker": "", "loan": false, "hidden": false, "name": "Moss the snow crane"})
	for k: String in ["den", "eggs", "freed", "flags", "flag_auto"]: g.erase(k)
	Sim.upgrade(g)
	SaveGame.store(g, "user://beasts.save")
	var h := SaveGame.load_game("user://beasts.save")
	var b: Dictionary = h.disciples[0].gear.beast
	ok(b.has("temper") and Beasts.awaits(b) == "form", "a beast from before may choose its form at once")
	ok(Beasts.change(h, b, "moon"), "it does")
	eq(b.tier, 3, "without growing by it")
	Beasts.daily(h)
	ok(h.vault.all(func(it: Dictionary) -> bool: return it.slot != "beast") and h.den.size() == 1, "beasts do not live on shelves")

# --- formations ---

## Flags in a ring around the middle of the valley, each element on its own side as far as it goes.
func ring(g: Dictionary, els: Array, r := 5.0, mid := Vector2.ZERO) -> void:
	g.flags = []
	var c := mid if mid else Vector2(World.center(g))
	for i in els.size():
		var p := c + Vector2.from_angle(i * TAU / els.size()) * r
		Flags.plant(g, els[i], Flags._free(g, Vector2i(p.round())))

func test_formation_kinds() -> void:
	var g := staffed(3)
	for k: String in Flags.PATTERNS:
		var els := []
		for e: String in Flags.PATTERNS[k].need: for i in Flags.PATTERNS[k].need[e]: els.append(e)
		ring(g, els)
		var x: Array = Flags.figures(g)
		eq(x.size(), 1, "one figure")
		eq(x[0].kind, k, "%s is known by its elements" % k)
		ok(x[0].power > 0.14 and x[0].power < 1.3 and x[0].eye in x[0].ids, "with a strength and a weak flag: %.2f" % x[0].power)
	ring(g, ["fire", "fire"])
	eq(Flags.figures(g), [], "two flags are only two flags")
	ring(g, ["metal", "metal", "metal"])
	eq(Flags.figures(g)[0].kind, "", "and three of one element argue")
	ring(g, ["metal", "metal", "fire"], 14.0)
	eq(Flags.figures(g), [], "too far apart to hear one another")

func test_formation_places() -> void:
	var g := staffed(4)
	var c := World.center(g)
	var good := [["wood", 6, 0], ["water", 0, -6], ["water", -4, -4], ["earth", 0, 6]]
	var far := 0.0
	for turn in 2:
		g.flags = []
		for f: Array in good: Flags.plant(g, f[0], c + Vector2i(f[1], f[2]) * (1 if turn == 0 else -1))
		var x: Dictionary = Flags.figures(g)[0]
		if turn == 0: far = x.power
		else: ok(far > x.power, "elements want their own side of the sky: %.2f against %.2f" % [far, x.power])
	g.flags = []
	for p: Vector2i in [Vector2i(0, 0), Vector2i(4, 0), Vector2i(8, 0), Vector2i(12, 1)]: Flags.plant(g, ["water", "water", "wood", "wood"][p.x / 4], c + p)
	ok(Flags.figures(g)[0].power < far, "a line is a poor ring")

func test_flags_are_planted() -> void:
	var g := staffed(5)
	for k: String in g.stock: g.stock[k] = 100
	var c := World.center(g)
	var spot := Flags._free(g, c + Vector2i(0, 6))
	var plan_ := Sim.plan(g, "flag_fire", spot, spot, false)
	eq(plan_.size(), 1, "one flag at a time")
	ok(Sim.paint(g, "flag_fire", plan_), "it is planted")
	eq([g.stock.stone, g.stock.spirit, g.flags.size()], [94, 98, 1], "and paid for")
	ok(Sim.plan(g, "flag_wood", spot + Vector2i(1, 0), spot + Vector2i(1, 0), false).is_empty(), "not on top of one another")
	ok(Sim.plan(g, "wall", spot, spot, false).is_empty(), "nor under a wall")
	Sim.paint(g, "erase", Sim.plan(g, "erase", spot, spot, false))
	eq(g.flags.size(), 0, "and taken up")
	while g.flags.size() < 40:
		var p := Vector2i(Rng.i(g, 0, g.w - 1), Rng.i(g, 0, g.h - 1))
		if Flags.problem(g, p) == "": Flags.plant(g, "wood", p)
		elif g.flags.size() >= Flags.limit(g): break
	eq(g.flags.size(), Flags.limit(g), "there is an end to it")

func test_formation_burns() -> void:
	var g := staffed(6)
	ring(g, ["wood", "earth", "water", "water"])
	g.stock.spirit = 5
	var x: Dictionary = Flags.figures(g)[0]
	ok(Flags.light(g, x), "it is lit")
	eq(g.stock.spirit, 3, "for two stones")
	var mid: Vector2 = x.mid
	ok(Flags.flow(g, mid) > 0, "Qi gathers")
	for i in 30:
		g.time += Data.HOUR
		Flags.hourly(g)
	ok(g.stock.spirit >= 0 and not Flags.figures(g)[0].lit, "until the stones run out")
	eq(Flags.flow(g, mid), 0, "and then no more")

## The same raids on the same valley, with and without flags, which stand where the raid met us without them.
func test_formation_in_a_raid() -> void:
	var lost := {}
	var pulled := 0
	var knew := 0
	var meet := {}
	for way: String in ["none", "kill", "mist", "wall", "thunder"]:
		lost[way] = 0.0
		for s in 16:
			var g := staffed(s + 1, 5, 4)
			g.stock.spirit = 60
			g.time = 30 * Data.DAY
			g.raids = 1
			if way != "none": ring(g, {"kill": ["metal", "metal", "fire", "fire", "metal"], "mist": ["wood", "wood", "water", "water", "water"], "wall": ["earth", "earth", "metal", "metal", "earth"], "thunder": ["wood", "fire", "fire", "fire", "wood"]}[way], 5.0, meet[s])
			for d: Dictionary in g.disciples: Person.set_focus(d, "guard")
			g.raid_kind = "rival" if s % 2 else "beast"
			g.raid_sect = "iron"
			g.next_raid = g.time
			var start: Array = g.disciples.duplicate()
			for i in 700:
				Sim.step(g)
				g.event = {}
				if i > 5 and not g.raiding: break
			if way == "none":
				ok(g.met.size() == 1, "the place is remembered")
				meet[s] = Vector2(g.met[0].x, g.met[0].y)
			pulled += Flags.broken(g).size()
			knew += int(not g.sects.iron.get("flags", {}).is_empty())
			lost[way] += start.reduce(func(v: float, d: Dictionary) -> float: return v + 1.0 - (d.hp / Person.max_hp(d) if g.disciples.has(d) else 0.0), 0.0)
	print("  raid hurt: ", lost, " flags pulled ", pulled, " remembered ", knew)
	var ways: float = (lost.kill + lost.mist + lost.wall + lost.thunder) / 4.0
	ok(ways < lost.none * 0.985, "flags help: %.1f against %.1f" % [ways, lost.none])
	for k: String in lost: ok(lost[k] <= lost.none * 1.08 and lost[k] > lost.none * 0.3, "%s does no harm, and does not do it alone: %.1f against %.1f" % [k, lost[k], lost.none])
	ok(pulled > 0, "their captains pull flags down")
	ok(knew > 0, "and remember them")

func test_flags_are_remembered() -> void:
	var g := staffed(7)
	ring(g, ["metal", "metal", "fire", "earth"])
	g.raid_sect = "iron"
	g.raid_kind = "rival"
	eq(Flags.known(g, "iron"), 0.0, "strangers")
	for i in 3:
		g.battle.start = g.time + i + 1
		for f: Dictionary in g.flags: f.met = g.battle.start
		Flags.remember(g, "iron")
	ok(Flags.known(g, "iron") > 0.5, "after three raids they know the place: %.2f" % Flags.known(g, "iron"))
	eq(Flags.known(g, "reed"), 0.0, "others do not")
	for f: Dictionary in g.flags: f.x += 1
	eq(Flags.known(g, "iron"), 0.0, "until the flags move")

func test_flags_on_their_mountain() -> void:
	var broke := 0
	# The five neighbours: a game played before this one may have added far houses to the list.
	for id: String in Sects.fresh(game(1)):
		for on in 2:
			var g := staffed(4, 8, 5)
			g.sects[id].power = 90
			g.battle.flags = on == 1
			ring(g, ["wood", "water", "water"])
			var ours: Array = g.flags.map(func(f: Dictionary) -> int: return f.id)
			var t := {"id": 777, "party": g.disciples.slice(0, 5), "site": 0, "stage": "camp", "start": g.time, "at": g.time, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": false, "cargo": {}, "taking": 0.0, "foe": id, "line": {}, "watch": ""}
			g.region.trips.append(t)
			for d: Dictionary in t.party: g.disciples.erase(d)
			War.begin(g, t, "gate")
			var x: Array = Flags.figures(g)
			ok(x.size() == 1 and x[0].kind == Flags.THEIRS[Sects.ALL[id].el] and x[0].lit, "the %s has drawn a formation: %s" % [id, x.map(func(y: Dictionary) -> String: return y.kind)])
			var i := 0
			while War.on(g) and i < 4000:
				i += 1
				if i > 0 and g.away: if Flags.broken(g).size() and on: broke += 1
				Sim.step(g)
				g.fx.clear()
			eq(g.flags.map(func(f: Dictionary) -> int: return f.id), ours, "and ours stand at home as before")
	ok(broke > 0, "our people can pull flags down too")

## A paper asking for stones has to be one that somebody can finish, and the stones have to reach the stores.
func test_gather_missions_can_be_done() -> void:
	for x: Array in [["spirit", 6], ["spirit", 20], ["stone", 20], ["wood", 20]]:
		var done := 0
		for s in 3:
			var g := game(s + 1)
			var had: int = g.stock[x[0]]
			var m := Board.make(g, Board.BOSS, "gather", x[0], x[1], 2)
			ok(Board.post(g, m), "it goes up")
			Board._take(g, g.disciples[0], m)
			var i := 0
			while g.board.has(m) and i < 40 * Data.DAY:
				i += 1
				for d: Dictionary in g.disciples: d.food = maxf(d.food, 50)
				g.next_raid = g.time + 9 * Data.DAY
				g.event = {}
				Sim.step(g)
			done += int(m.have >= m.n - 0.01)
			if x[0] == "spirit" and m.have >= m.n: ok(g.stock.spirit >= had - 2 + x[1], "and the sect is richer by it: %d to %d" % [had, g.stock.spirit])
		ok(done >= 2, "%d %s can be found in time, %d of 3" % [x[1], x[0], done])

# --- the demonic way ---

func demonic(s := 5, n := 8) -> Dictionary:
	var g := staffed(s, n, 3)
	g.time = 30 * Data.DAY
	g.next_raid = g.time + 99 * Data.DAY
	g.next_event = g.time + 99 * Data.DAY
	g.goal = 9
	g.dark.book = "kept"
	g.dark.next = g.time + 99 * Data.DAY
	return g

func test_signs_lead_to_the_one() -> void:
	var found := 0
	var nights := 0.0
	for s in 12:
		var g := demonic(s + 1)
		var d: Dictionary = g.disciples[s % g.disciples.size()]
		Demonic.take(g, d, "voice")
		ok(Demonic.hidden(d) and Demonic.culprit(g) == d and not Demonic.astir(g), "it begins in secret")
		for i in 8:
			Demonic._sign(g, d)
			ok(d.id in g.dark.clues[-1].ids and g.dark.clues[-1].ids.size() in [3, 4], "every sign names the one who did it, among others")
			ok(Demonic.suspects(g).has(d), "who is never ruled out by one")
			if Demonic.suspects(g).size() == 1:
				found += 1
				nights += i + 1
				break
	ok(found >= 11, "in time only one name is left: %d of 12" % found)
	ok(nights / found > 1.8 and nights / found < 5.5, "after a few signs, not one: %.1f" % (nights / found))

func test_secret_is_kept() -> void:
	var g := demonic()
	var d: Dictionary = g.disciples[2]
	var was := Cultivation.qi_rate(g, d, {})
	var blow := Person.attack(d)
	Demonic.take(g, d, "voice")
	ok(Cultivation.qi_rate(g, d, {}) > was * 1.1 and Person.attack(d) > blow * 1.1, "faster and stronger")
	ok(not Cultivation.qi_reasons(g, d, {}).any(func(r: Array) -> bool: return r[0].contains("demonic")), "and nobody is told why")
	ok(not Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key.begins_with("dark") or a.key.begins_with("sign")), "nor is it on the desk")
	ok(not g.log.any(func(l: Dictionary) -> bool: return l.text.contains(d.name) and l.text.contains("demonic")), "nor in the chronicle")
	g.dark.book = "burnt"
	ok(not Demonic.stirring(g), "nor is there a page to give it away")
	g.dark.book = "kept"
	ok(Demonic.stirring(g), "though a book that was kept can always be found")
	Demonic._sign(g, d)
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key.begins_with("sign")), "until there is a sign")
	d.fell.known = true
	ok(Cultivation.qi_reasons(g, d, {}).any(func(r: Array) -> bool: return r[0] == "The demonic way"), "in the open it is listed")

func test_watch_and_ask() -> void:
	var caught := 0
	var cleared := 0
	var doubts := [0, 0]
	for s in 40:
		var g := demonic(s + 1)
		var d: Dictionary = g.disciples[0]
		Demonic.take(g, d, "voice")
		Demonic._sign(g, d)
		var other: Dictionary = Demonic.suspects(g).filter(func(o: Dictionary) -> bool: return o != d)[0]
		var who: Dictionary = d if s % 2 else other
		var by: Dictionary = g.disciples.filter(func(o: Dictionary) -> bool: return o != d and o != who)[0]
		by.rest = 90.0
		ok(Demonic.watch(g, who.id, by.id), "someone keeps watch")
		ok(not Demonic.watch(g, other.id, by.id), "one at a time")
		g.time = g.dark.watch.until
		Demonic._dawn(g)
		ok(by.rest <= 55, "and is tired after it")
		if s % 2:
			caught += int(g.dark.sure == d.id)
			ok(not d.id in g.dark.cleared, "the guilty are never cleared")
		else:
			ok(g.dark.sure == -1, "the innocent are never caught")
			cleared += int(other.id in g.dark.cleared)
		for o: Dictionary in [d, other]:
			if Demonic.ask(g, o.id) and g.dark.asked[o.id].doubt: doubts[int(o == d)] += 1
		eq(Demonic.ask(g, d.id), "", "friends are asked once")
	ok(caught in range(9, 20) and cleared in range(9, 20), "a night mostly settles it: %d and %d of 20" % [caught, cleared])
	ok(doubts[1] > doubts[0] * 2, "friends know more than they should: %s" % str(doubts))

func test_wrong_accusation() -> void:
	var g := demonic()
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	Demonic.take(g, d, "voice")
	Demonic._sign(g, d)
	o.loyal = 60.0
	ok(Demonic.confront(g, o.id) and g.event.is_empty(), "nothing to judge")
	eq(o.loyal, 40.0, "they will not forget it")
	ok(o.id in g.dark.cleared and Demonic.hidden(d) and g.dark.tell >= g.time + 2 * Data.DAY, "and the other one lies low")
	ok(Demonic.confront(g, d.id) and g.event.tale == "judge" and Demonic.openly(d) and not Demonic.astir(g), "the right one is judged")
	ok(Demonic.sect(g) == Demonic.SECT, "and the bell rings")

func test_judgement() -> void:
	for i in 4:
		var saved := 0
		for s in 10:
			var g := demonic(s + 1)
			var d: Dictionary = g.disciples[0]
			var o: Dictionary = g.disciples[1]
			d.stage = 5
			d.loyal = 60.0
			o.loyal = 50.0
			d.bonds[o.id] = 60.0
			o.bonds[d.id] = 60.0
			g.stock.herbs = 20
			g.stock.spirit = 20
			Demonic.take(g, d, "voice")
			d.fell.depth = 40.0
			Demonic.confront(g, d.id)
			var v := Events.view(g)
			eq(v.options.size(), 4, "four ways")
			var reed: float = g.sects.reed.rel
			Events.choose(g, i)
			match i:
				0:
					eq(int(g.stock.spirit), 14, "it costs something")
					saved += int(not Demonic.on(d))
					if Demonic.on(d): ok(d.fell.depth > 50 and Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "judge%d" % d.id), "failing, it waits on the desk")
				1: ok(not Demonic.on(d) and d.stage == 3 and d.scars.has("meridian") and g.disciples.has(d), "sealed for certain")
				2:
					ok(not g.disciples.has(d) and Saga.find(g, d.id).get("sect", "") == Demonic.SECT, "cast out, they go to the bell")
					ok(o.loyal <= 41 and g.sects.reed.rel > reed, "friends grieve, the upright approve")
				3:
					ok(Demonic.openly(d) and d.fell.allowed and g.virtue < 0 and g.sects.reed.rel < reed, "allowed, at a price")
					var had: float = g.virtue
					Demonic.confront(g, d.id)
					Events.choose(g, 3)
					eq(g.virtue, had, "leaving them be costs nothing more")
		if i == 0: ok(saved in range(3, 10), "many can be saved: %d of 10" % saved)

func test_outbreak() -> void:
	for i in 3:
		var gone := 0
		for s in 16:
			var g := demonic(s + 1)
			var d: Dictionary = g.disciples[0]
			Demonic.take(g, d, "voice")
			d.fell.depth = 99.95
			for n in Data.HOUR * 2: Sim.step(g)
			ok(g.event.get("tale", "") == "outbreak", "at a hundred it is no longer them")
			var n: int = g.disciples.size()
			Events.choose(g, i)
			if g.event: Events.choose(g, 1)
			gone += int(g.disciples.size() < n)
			ok(g.disciples.size() >= n - 1 and not g.lost, "nobody dies of it")
		if i == 1: eq(gone, 16, "behind barred doors they always leave")
		else: ok(gone < 16, "otherwise some stay: %d gone" % gone)

func test_exile_knows_us() -> void:
	var g := demonic(4)
	ring(g, ["metal", "metal", "fire"])
	var d: Dictionary = g.disciples[0]
	Demonic.take(g, d, "voice")
	Demonic.confront(g, d.id)
	Events.choose(g, 2)
	eq(Flags.known(g, Demonic.SECT), 0.0, "not yet")
	var x := Saga.find(g, d.id)
	ok(x.flags.size() == 3, "they counted the flags on the way out")
	Saga._lead(g, x)
	ok(g.raid_sect == Demonic.SECT and Flags.known(g, Demonic.SECT) > 0.5, "they lead the bell to us, and know our flags: %.2f" % Flags.known(g, Demonic.SECT))
	for f: Dictionary in g.flags: f.x += 1
	eq(Flags.known(g, Demonic.SECT), 0.0, "unless we moved them")
	g.next_raid = g.time
	for i in 4 * Data.DAY:
		Sim.step(g)
		g.event = {}
		if i > 5 and not g.raiding: break
	ok(not g.raiding, "the raid runs its course")

func test_the_sixth_sect() -> void:
	var g := demonic()
	var n: int = g.region.sites.size()
	Demonic.awaken(g)
	Demonic.awaken(g)
	eq(g.sects.size(), 6, "one more, once")
	eq(g.region.sites.size(), n + 1, "with one mountain")
	var s: Dictionary = g.region.sites[-1]
	ok(s.id == n and War.seat(g, Demonic.SECT) == s and Rect2(Vector2.ZERO, RegionMap.SIZE).grow(-30).has_point(Vector2(s.x, s.y)), "on the map")
	for o: Dictionary in g.region.sites: if o != s: ok(Vector2(o.x, o.y).distance_to(Vector2(s.x, s.y)) > 26, "and not on top of %s" % o.name)
	var back: Dictionary = bytes_to_var(var_to_bytes(g))
	Sim.upgrade(back)
	eq(Sects.ALL[Demonic.SECT].name, "Drowned Bell", "it is still there after loading")
	var other := game(3)
	ok(not Sects.ALL.has(Demonic.SECT) and other.sects.size() == 5, "and not in a new game")
	Sim.upgrade(g)
	run_to(g, 40)
	ok(g.market.now.hide > 0 and is_finite(g.sects.veil.rel), "the world goes on around it")
	Sects.fall(g, Demonic.SECT)
	ok(Demonic.sect(g) == "" and Sects.ALL.veil.name != "Drowned Bell", "when it falls, someone ordinary moves in")

func test_our_own_way() -> void:
	var g := demonic()
	g.dark.book = ""
	ok(Demonic.creed_problem(g) != "" and not Demonic.turn(g), "nobody here knows it")
	g.dark.book = "kept"
	var was := {}
	for id: String in g.sects: was[id] = g.sects[id].rel
	ok(Demonic.turn(g), "the whole sect turns")
	ok(g.sects.reed.rel <= was.reed - 30 and g.sects.cinder.rel > was.cinder and g.sects.veil.rel > 0 and g.virtue <= -20, "the world takes sides")
	var said := 0
	for d: Dictionary in g.disciples:
		d.loyal = 70.0
		if Demonic.show_way(g, d): said += 1
		eq(Demonic.show_way(g, d), "", "nobody is asked twice in a row")
	ok(said == g.disciples.size() and Demonic.walkers(g).size() > 0 and Demonic.walkers(g).size() < said, "some open the book: %d of %d" % [Demonic.walkers(g).size(), said])
	var w: Dictionary = Demonic.walkers(g)[0]
	w.fell.depth = 79.0
	for i in 200: Demonic.turns(g, w)
	eq(w.fell.depth, Demonic.CAP, "together they do not fall all the way")
	g.dark.crusade = g.time
	Demonic.daily(g)
	ok(g.raid_kind == "rival" and Sects.ALL[g.raid_sect].side == 1 and g.next_raid < g.time + 2 * Data.DAY, "the upright come")
	for i in 60: Sects.daily(g)
	ok(g.sects.reed.rel < -20, "and stay angry: %d" % g.sects.reed.rel)
	g.stock.spirit = 30
	ok(Demonic.recant(g) and g.creed == "" and not w.fell.allowed, "it can be undone")

func test_temptation_waits() -> void:
	var fell := 0
	var early := 0
	for s in 10:
		var g := staffed(s + 1, 8, 2)
		g.goal = 9
		g.time = 5 * Data.DAY
		for d: Dictionary in g.disciples:
			d.demon = 70.0
			d.loyal = 25.0
		for day in 40:
			g.time += Data.DAY
			Demonic.daily(g)
			if g.event:
				ok(g.event.tale == "book", "it comes as a book first")
				if g.time < Demonic.FIRST_DAY * Data.DAY: early += 1
				Events.choose(g, 1)
			if Demonic.culprit(g):
				fell += 1
				break
	eq(early, 0, "never in the first days")
	ok(fell >= 8, "sooner or later someone listens: %d of 10" % fell)
	var calm := staffed(3, 8, 2)
	for d: Dictionary in calm.disciples:
		d.demon = 0.0
		d.loyal = 75.0
		ok(Demonic.pull(d) < 40, "happy people do not")

# --- the first ten days ---

## Every kind of mission, posted by the master and done by someone able.
func test_every_mission_can_be_done() -> void:
	for kind: String in Board.KINDS:
		var done := 0
		var paid := true
		for s in 3:
			var g := staffed(s + 2, 6, 3)
			g.time = 30 * Data.DAY
			for t: String in ["alchemy", "forge", "loom", "library", "yard", "hall"]: if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == t and r.done): put(g, t)
			for res: String in g.stock: g.stock[res] = maxi(80, g.stock[res])
			var d: Dictionary = g.disciples[0]
			d.stage = 5
			d.qi = 0.0
			d.job = {}
			d.insight = 20.0
			d.hp = Person.max_hp(d)
			var o: Dictionary = g.disciples[1]
			o.stage = 1
			var what: Variant = ""
			match Board.KINDS[kind].ask:
				"res": what = "wood"
				"pill": what = "heal"
				"slot": what = "weapon"
				"person": what = o.id
				"site":
					var near: Array = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")
					what = near[0].id
					near[0].danger = 3
					if kind == "hold":
						near[0].owner = "us"
						g.sects.iron.power = 20.0
						near[0].threat = {"sect": "iron", "until": g.time + 4 * Data.DAY}
					if kind == "rescue":
						g.region.trips.append({"id": 9001, "party": [g.disciples.pop_back()], "site": what, "stage": "lost", "start": g.time, "at": g.time + 9 * Data.DAY, "loot": {}, "finds": [], "road": false, "aim": "journey", "own": false, "well": false, "cargo": {}, "taking": 0.0})
			var m := Board.make(g, Board.BOSS, kind, what, Board.KINDS[kind].n, 2, Lives.short(o))
			ok(Board.problem(g, d, m) == "", "%s can be asked for: %s" % [kind, Board.problem(g, d, m)])
			var had: int = d.purse
			ok(Board.post(g, m), "it goes up")
			m.order = true
			Board._take(g, d, m)
			var tasks: int = g.tasks_done
			var i := 0
			while Board.find(g, m.id) and i < 14 * Data.DAY:
				i += 1
				for x: Dictionary in g.disciples: x.food = maxf(x.food, 60)
				g.next_raid = g.time + 9 * Data.DAY
				g.event = {}
				Sim.step(g)
			if m.have >= m.n - 0.01:
				done += 1
				paid = paid and int(Person.any(g, d.id).get("purse", 0.0)) >= had + 1
				ok(g.tasks_done > tasks, "%s counts" % kind)
		ok(done >= 2, "%s can be finished in time: %d of 3" % [kind, done])
		ok(paid, "%s pays whoever did it" % kind)

## Every kind of order from outside, with the fee it names.
func test_every_order_can_be_filled() -> void:
	var seen := {}
	var again := {}  # one worker can lose a day to a journey: a miss is tried twice more, and both must come in
	for s in 120:
		if seen.size() >= 6 and again.values().all(func(n: int) -> bool: return n == 0): break
		var g := staffed(s % 6 + 2, 8, 4)
		for t: String in ["alchemy", "forge", "loom", "library"]: if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == t and r.done): put(g, t)
		var jobs := ["farmer", "alchemist", "guard", "smith", "scribe", "gatherer"]
		for i in jobs.size():
			g.disciples[i].job = {}
			g.disciples[i].hall = ""
			Halls.take_post(g, g.disciples[i], jobs[i])
		g.rng = (s + 1) * 7919
		g.market.orders = []
		for _i in 12: if g.market.orders.is_empty(): Market._ask(g)
		if g.market.orders.is_empty(): continue
		var o: Dictionary = g.market.orders[0]
		if seen.has(o.hall) and not again.get(o.hall, 0): continue
		for res: String in g.stock: g.stock[res] = 200
		Market.accept(g, o)
		var had := {"spirit": g.stock.spirit}
		var i := 0
		while g.market.orders.has(o) and not Market.order_ready(g, o) and i < 7 * Data.DAY:
			i += 1
			for x: Dictionary in g.disciples: x.food = maxf(x.food, 60)
			g.next_raid = g.time + 9 * Data.DAY
			g.event = {}
			Sim.step(g)
		var can := Market.order_ready(g, o)
		had.spirit = g.stock.spirit
		if can:
			ok(Market.deliver(g, o) and g.stock.spirit == had.spirit + o.fee, "%s pays what it said" % o.hall)
			if again.get(o.hall, 0): again[o.hall] -= 1
			seen[o.hall] = i / float(Data.DAY)
		elif again.has(o.hall):
			ok(false, "%s orders can be filled in a week, and this was the second miss" % o.hall)
			again[o.hall] = 0
		else:
			seen[o.hall] = -1.0
			again[o.hall] = 2
	print("  orders, days to fill: ", seen)
	ok(seen.size() >= 6, "every hall is asked: %s" % str(seen.keys()))
	for k: String in seen: ok(seen[k] >= 0, "%s orders can be filled in a week" % k)

func test_next_step() -> void:
	var g := game()
	var x := Goals.next(g)
	eq(x.to, "build:dorm", "it says where to begin")
	g.stock.wood = 0
	x = Goals.next(g)
	ok(x.to == "" and x.text.contains("short of"), "what is missing: %s" % x.text)
	g.targets.wood = 5
	eq(Goals.next(g).to, "stores:Goods", "and what stops us getting it")
	g.stock.wood = 60
	g.targets.wood = 60
	var spot := Sim.suggest(g, "dorm", "timber")
	ok(Sim.build(g, "dorm", "timber", spot.x, spot.y), "placed")
	ok(Goals.next(g).text.contains("being built"), "how far it is")
	for d: Dictionary in g.disciples: Person.set_prio(d, "build", 0)
	eq(Goals.next(g).to, "people", "and that nobody builds")
	for goal in Goals.LIST.size():
		g.goal = goal
		x = Goals.next(g)
		ok(x.is_empty() or x.has("text") and x.has("to"), "goal %d has a next step" % goal)
		if x and x.to.begins_with("build:"): ok(Data.ROOMS.has(x.to.get_slice(":", 1)) and Goals.unlocked(g, x.to.get_slice(":", 1)), "one that can be taken")

## The long way to the next realm has a measure, and one thing that helps.
func test_the_way_to_foundation() -> void:
	var g := game()
	g.goal = 9
	var d: Dictionary = g.disciples[0]
	for x: Dictionary in g.disciples: Person.set_focus(x, "balanced")
	d.stage = 2
	d.qi = 210.0
	var x := Goals.next(g)
	eq([x.who, x.to], [d.id, "work:%d" % d.id], "whoever is nearest, and what would help them")
	ok(absf(Goals.climbed(d, 4) - 570.0 / 1480.0) < 0.001 and x.text.contains("38%"), "how far they are: %s" % x.text)
	ok(Goals.waits(x), "and there is time for something else")
	_whole(x.text)
	Person.set_focus(d, "cultivate")
	g.orders.foundation = 0
	g.pills.foundation = 0
	eq(Goals.next(g).to, "person:%d" % d.id, "without a furnace there is only the way")
	g.rooms.append({"id": 9999, "type": "alchemy", "mat": "timber", "x": 5, "y": 5, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	x = Goals.next(g)
	eq(x.to, "stores:Pills", "with one, a pill")
	_whole(x.text)
	d.stage = 3
	d.qi = Cultivation.need(d)
	ok(Goals.next(g).text.contains("can try now"), "until the day has come")
	near_enough(Goals.climbed(d, 4), 1.0)
	d.stage = 5
	d.qi = 0
	ok(absf(Goals.climbed(d, 7) - 1000.0 / 4300.0) < 0.001, "and on to the core")

## Not one English word is left of it but the name.
func _whole(text: String) -> void:
	Zh.turn(true)
	var zh := Zh.of(text)
	Zh.turn(false)
	ok(zh != text and not Zh.missed.has(text), "in Chinese too: %s" % zh)

func near_enough(a: float, b: float) -> void: ok(absf(a - b) < 0.001, "%s is %s" % [a, b])

## Someone who only does what the goal's next step says gets through the opening by themselves.
func test_following_the_steps() -> void:
	for s in 3:
		var g := game(s + 1)
		while g.time < 14 * Data.DAY and g.goal < 7:
			Sim.step(g)
			if g.event: Events.choose(g, 0 if Events.view(g).options[0][2] else Events.view(g).options.size() - 1)
			fence(g)
			if int(g.time) % 40: continue
			var x := Goals.next(g)
			var what: String = x.get("to", "").get_slice(":", 1)
			if x.get("to", "").begins_with("build:"):
				var spot := Sim.suggest(g, what, "timber")
				Sim.build(g, what, "timber", spot.x, spot.y)
			elif x.get("text", "").contains("Choose a law"):
				var d := Person.find(g, int(what))
				Cultivation.choose_law(g, d, Steward.best_law(d))
			elif x.get("to", "") == "stores:Goods": for res: String in ["wood", "stone"]: g.targets[res] += 20
		ok(g.goal >= 7, "seed %d: the steps lead to goal %d by day %.1f" % [s + 1, g.goal, g.time / float(Data.DAY)])
		print("  goal %d on day %.1f" % [g.goal, g.time / float(Data.DAY)])

# --- 0.15.0: law trees, the body, the core, talismans, refining ---

func test_law_trees() -> void:
	for l: String in Data.LAWS:
		eq(Laws.TREE[l].keys(), Laws.ORDER, l + " has a whole tree")
		for k: String in Laws.TREE[l]: ok(Laws.text(Laws.TREE[l][k][1]).length() > 5 and not Laws.text(Laws.TREE[l][k][1]).contains("%d"), "%s %s says what it does" % [l, k])
	var g := game()
	var d := grown(g, 0, 1, "ember")
	Arts.tally(g, d)
	eq(Laws.points(d), 1, "one stage, one mark")
	ok(not Laws.set_mark(g, d, "a2") and not Laws.set_mark(g, d, "z"), "from the bottom up")
	var before := Person.attack(d)
	ok(Laws.set_mark(g, d, "a1") and Person.attack(d) > before, "a mark is felt at once")
	eq(Laws.points(d), 0, "and spent")
	d.stage = 7
	for k: String in ["a2", "a3"]: ok(Laws.set_mark(g, d, k), "up the branch: " + k)
	ok(Laws.set_mark(g, d, "z"), "a golden core can wear the crown")
	eq(Laws.points(d), 0, "with nothing left over")
	ok(not Laws.set_mark(g, d, "b1"), "so the other branch waits")
	Cultivation.choose_law(g, d, "tide")
	ok(d.tree.is_empty() and Laws.points(d) == 7, "another law starts from its root")
	Cultivation.choose_law(g, d, "crows")
	eq(d.law, "tide", "nobody learns what is lost")
	for i in Laws.WAIT + 1: Laws.daily(g)
	ok(d.tree.size() == 1, "left alone, they choose for themselves")

func test_lost_laws() -> void:
	var g := game()
	eq(g.laws.size(), 5, "five to begin with")
	for d: Dictionary in g.disciples: d.insight = 10
	g.pages = 3
	ok(not Laws.restore(g, "rain"), "nobody can read them")
	g.disciples[1].insight = 70
	ok(Laws.restore(g, "rain") and g.pages == 0 and g.disciples[1].insight == 50, "someone who can puts them together")
	var d := grown(g, 0, 4, "")
	Cultivation.choose_law(g, d, "rain")
	eq(d.law, "rain", "and then it can be learnt")
	ok(Person.sum(d, "flow") > 0, "it does what it says")
	ok(Arts.suits(d, {"type": "heart", "el": "metal"}), "heart methods of its element suit it")
	for l: String in Laws.lost(g): g.laws.append(l)
	Laws.page(g, 2)
	eq(g.pages, 0, "no more pages when nothing is lost")
	eq(Steward.best_law(d) in ["greenwood", "ember", "mountain", "blade", "tide"], true, "nobody is told to take a lost one")

func test_flesh() -> void:
	var g := rich()
	put(g, "yard")
	var d: Dictionary = g.disciples[0]
	for r: String in g.stock: g.stock[r] = 900
	ok(not Flesh.ripe(d), "not before they begin")
	Flesh.gain(d, 500)
	eq(d.flesh.xp, 0.0, "nothing gathers in someone who does not walk this road")
	Flesh.turn(d, true)
	ok(Cultivation.qi_reasons(g, d, {}).any(func(r: Array) -> bool: return r[1] == Flesh.BREATH), "Qi comes slower")
	ok(not Flesh.temper(g, d, "bone"), "it has to ripen")
	var hp := Person.max_hp(d)
	for el: String in Data.ELS: g.cores[el] = 99
	for i in 30:
		d.flesh.xp = Flesh.need(d)
		d.hp = Person.max_hp(d)
		var p := Flesh.fancy(g, d)
		ok(p != "" and Flesh.temper(g, d, p), "bath %d: %s" % [i, p])
	eq(Flesh.title(d), "Undying Body", "thirty baths to the end")
	ok(not Flesh.ripe(d) and Person.max_hp(d) > hp * 1.2, "and nothing left to do")
	ok(Person.sum(d, "rise") >= 1, "a golden body stands up again")
	# Marrow only opens behind everything else.
	var o: Dictionary = g.disciples[1]
	Flesh.turn(o, true)
	o.flesh.xp = 999.0
	o.hp = Person.max_hp(o)
	ok(Flesh.problem(g, o, "marrow") != "" and Flesh.problem(g, o, "skin") == "", "marrow last")

## A few days in the yard ripen a body, without anyone being told what to do each hour.
func test_flesh_by_training() -> void:
	# How often somebody goes to the yard is partly luck, so several sects are looked at together.
	var all := []
	for seed_ in [1, 2, 3, 5, 6]:
		var g := staffed(seed_, 4, 2)
		var d: Dictionary = g.disciples[0]
		d.path = ""
		Flesh.turn(d, true)
		for r: String in g.stock: g.stock[r] = 300
		run_to(g, 12)
		all.append(Flesh.ranks(d))
		ok(Flesh.ranks(d) >= 1 and Flesh.ranks(d) <= 12, "ranks: %d" % Flesh.ranks(d))
	print("  ranks after twelve days: ", all)
	ok(all.reduce(func(a: int, b: int) -> int: return a + b, 0) >= 9, "nearly two ranks in twelve days, on the whole")

func test_core_grades() -> void:
	eq(Data.CORES.size(), 9, "nine grades")
	eq(Golden.FROM.size(), 9, "nine thresholds")
	for old: String in ["Flawless", "Radiant", "Bright", "Clouded"]: ok(Data.CORES.has(old), "old cores keep their names")
	var last := 99.0
	for c: String in Data.CORES:
		ok(Data.CORES[c][2] + Data.CORES[c][3] < last, c + " is worth less than the one above it")
		last = Data.CORES[c][2] + Data.CORES[c][3]
	eq(Golden.grade_of(500), "Flawless", "the best")
	eq(Golden.grade_of(-50), "Clouded", "the worst")
	var g := rich()
	put(g, "altar")
	var d := grown(g, 0, 6, "ember")
	d.qi = Cultivation.need(d)
	d.roots.fire = 80
	Arts.tally(g, d)
	d.hp = Person.max_hp(d)
	var plain := Golden.points(g, d)
	for el: String in Data.ELS: g.cores[el] = 2
	ok(Golden.take(g, d, "fire"), "one essence")
	ok(not Golden.take(g, d, "water"), "and it has to settle")
	for el: String in ["water", "wood", "metal", "earth"]:
		g.time += Data.DAY
		ok(Golden.take(g, d, el), "then " + el)
	Golden.shut(d, true)
	for i in 24 * 8: Golden.hourly(g)
	ok(d.prep.still == Golden.STILL, "seven days of stillness, no more")
	ok(not Combat.wants_to_fight(g, d), "behind a closed door nobody fights")
	d.insight = 90
	# Wait for the season and the hour.
	g.time = 0
	while Cultivation.season(g)[1] != "fire" or Golden.hour_of(g) != "fire": g.time += Data.HOUR
	g.pills.gold = 1
	var ready := Golden.points(g, d, true)
	print("  points: %d unprepared, %d prepared" % [plain, ready])
	ok(Golden.number(Golden.grade_of(plain + 8)) >= 7, "unprepared: a low grade")
	ok(Golden.number(Golden.grade_of(ready + 14)) <= 3, "prepared: a high one")
	Trib.start(g, d, false, true)
	eq([g.trib.ready, g.pills.gold], [ready, 0], "the days before are counted when the first cloud comes")
	while not g.trib.result: Trib.strike(g, "guard" if g.trib.hp < g.trib.max_hp * 0.5 and g.trib.qi >= 20 else "endure")
	if g.trib.result == "core":
		eq(d.core, Golden.grade_of(ready + Golden.storm(g.trib)), "and the lightning finishes it")
		ok(not d.prep.shut and Person.sum(d, "attack") >= Data.CORES[d.core][3], "a fine core is felt in the arm")

func test_hours_and_seasons() -> void:
	var g := game()
	var seen := {}
	for h in 24:
		g.time = h * Data.HOUR
		seen[Golden.hour_of(g)] = seen.get(Golden.hour_of(g), 0) + 1
	eq(seen.size(), 5, "every element has its hours")
	eq(seen, {"water": 4, "earth": 8, "wood": 4, "fire": 4, "metal": 4}, "as the old clocks say")
	for el: String in Data.ELS:
		g.time = 3 * Data.DAY
		var n := Golden.season_in(g, el)
		g.time += n * Data.DAY
		eq(Cultivation.season(g)[1], el, "the season of %s is %d days off" % [el, n])

## A perfect hand, a shaky one, a backward one, and a scribble.
func test_talisman_judging() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for k: String in Talisman.KINDS:
		var lines: Array = Talisman.KINDS[k].strokes.map(func(s: Array) -> PackedVector2Array: return Talisman.line(s))
		for l: PackedVector2Array in lines: for p: Vector2 in l: ok(p.x > 0.1 and p.x < 0.9 and p.y > 0.1 and p.y < 1.4, k + " stays on the paper")
		eq(Talisman.score(k, lines).score, 100, k + ": traced exactly")
		var shaky := lines.map(func(l: PackedVector2Array) -> PackedVector2Array:
			var out := PackedVector2Array()
			var drift := Vector2(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.03, 0.03))
			for p: Vector2 in Talisman.even(l, 30): out.append(p + drift + Vector2(rng.randf_range(-0.006, 0.006), rng.randf_range(-0.006, 0.006)))
			return out)
		var s: int = Talisman.score(k, shaky).score
		ok(s >= 60 and s <= 99, "%s: a careful finger scores %d" % [k, s])
		var back := lines.map(func(l: PackedVector2Array) -> PackedVector2Array:
			var out := l.duplicate()
			out.reverse()
			return out)
		var closed: bool = Talisman.KINDS[k].strokes.all(func(x: Array) -> bool: return x[1] == x[-2])
		if not closed: ok(Talisman.score(k, back).score < 90, k + ": backwards is worse")
		var mess := lines.map(func(_l: PackedVector2Array) -> PackedVector2Array: return PackedVector2Array([Vector2(rng.randf(), rng.randf() * 1.5), Vector2(rng.randf(), rng.randf() * 1.5)]))
		ok(Talisman.grade(Talisman.score(k, mess).score) <= 0, k + ": a scribble is only ink")
		ok(Talisman.score(k, lines.slice(0, 1)).score < 60, k + ": half a figure is not one")
		ok(Talisman.score(k, lines, [9.0, 9.0]).score <= 80, k + ": the ink dries")
	eq([Talisman.grade(20), Talisman.grade(60), Talisman.grade(95)], [-1, 1, 3], "grades")
	eq(Talisman.grade(82, true), 3, "from memory counts for more")
	ok(Talisman.score("ward", []).score == 0 and Talisman.score("ward", [PackedVector2Array()]).score == 0, "an empty sheet is nothing")
	ok(Talisman.score("ward", [PackedVector2Array([Vector2.ONE, Vector2.ONE])]).score <= 10, "nor is a dot")

func perfect(k: String) -> Array: return Talisman.KINDS[k].strokes.map(func(s: Array) -> PackedVector2Array: return Talisman.line(s))

func test_talismans() -> void:
	var g := rich()
	eq(Talisman.known(g), ["ward", "flame", "calm"], "three to begin with")
	var wood: float = g.stock.wood
	for i in Talisman.DAILY: ok(Talisman.draw(g, "ward", perfect("ward")).grade == 3, "sheet %d" % i)
	ok(g.stock.wood == wood - Talisman.DAILY and Talisman.draw(g, "ward", perfect("ward")).is_empty(), "six a day")
	eq([Talisman.known(g).size(), Talisman.count(g, "ward")], [4, 6], "practice opens the next figure")
	ok(Talisman.throw(g, "ward") == false, "nobody to throw it at")
	g.time += Data.DAY
	var none := Talisman.draw(g, "calm", [])
	eq([none.grade, Talisman.count(g, "calm")], [-1, 0], "a spoiled sheet is only spent")
	var d: Dictionary = g.disciples[0]
	d.demon = 50.0
	Talisman.draw(g, "calm", perfect("calm"))
	ok(Talisman.use(g, "calm", d.id) and d.demon < 10, "it quiets a heart")
	ok(not Talisman.use(g, "calm", d.id), "once")
	for k: String in Talisman.KINDS: g.fu.have[k] = [1, 1, 1, 1]
	var f := put(g, "field")
	f.growth = 0.1
	ok(Talisman.use(g, "rain") and f.growth > 0.5, "rain")
	var t: int = g.next_thief
	ok(Talisman.use(g, "veil") and g.next_thief > t, "mist")
	ok(not Talisman.use(g, "swift", 77), "no road, no road talisman")
	ok(not Talisman.use(g, "flame"), "fire is for fights")

func test_talismans_in_battle() -> void:
	var g := staffed(9, 5, 4)
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.next_raid = g.time
	g.battle.auto = false
	for i in 20: Sim.step(g)
	ok(g.raiding, "a raid")
	for k: String in Talisman.KINDS: g.fu.have[k] = [0, 1, 0, 0]
	var sum := func() -> float: return g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
	var was: float = sum.call()
	ok(Talisman.throw(g, "flame") and sum.call() < was, "it burns them")
	ok(not Talisman.throw(g, "thunder"), "one at a time")
	g.time += Talisman.GAP
	ok(Talisman.throw(g, "ward") and g.disciples.any(func(d: Dictionary) -> bool: return d.ward > 0), "a shield")
	g.time += Talisman.GAP
	ok(Talisman.throw(g, "bind"), "held")
	g.time += Talisman.GAP
	ok(not Talisman.throw(g, "thunder"), "three in a battle")
	Combat._over(g)
	eq(g.fu.thrown, 0, "the next battle starts afresh")

func test_refining() -> void:
	var g := staffed(3, 5, 4)
	put(g, "forge")
	put(g, "kitchen")
	for r: String in g.stock: g.stock[r] = 500
	ok(Fabao.open(g), "with a forge and someone at Foundation")
	var keys: Array = Fabao.things(g).map(func(t: Dictionary) -> String: return t.key)
	ok(keys.has("brick") and keys.has("wok") and not keys.has("gong"), "what lies about the place")
	var sword := Items.make(g, "weapon", "sword", 3)
	g.vault = [sword]
	var d: Dictionary = g.disciples[0]
	ok(Fabao.begin(g, "item_%d" % sword.id, d.id), "a blade goes in")
	ok(g.vault.is_empty() and not Fabao.begin(g, "brick", d.id), "one at a time")
	var hours := 0
	while g.refine and hours < 500:
		hours += 1
		g.time += Data.HOUR
		Fabao.hourly(g)
		if g.refine and g.refine.offer: ok(g.refine.offer.size() == 3 and Fabao.choose(g, g.refine.offer[0]), "a rune")
	print("  hours to refine: ", hours)
	ok(hours > 24 and hours < 96, "it takes some days")
	var it: Dictionary = g.vault[0]
	eq([it.kind, it.slot, it.fab.runes.size()], ["fabao", "charm", 3], "a treasure with three runes")
	ok(it.tier >= 2 and Items.rank(it) > 0 and Items.describe(g, it).length() > 10 and Items.sale(g, it) > 0, "to every other rule it is an ordinary one")
	Items.give(g, d, it)
	eq(Fabao.of(d), it, "worn")
	ok(Fabao.bind(g, d, it) and Fabao.natal(d), "and bound")
	var f0 := Fabao.force(it, d)
	for i in 24 * 60:
		g.time += Data.HOUR
		Fabao.hourly(g)
	eq(it.fab.lv, Fabao.TOP, "it grows up")
	eq(it.fab.runes.size(), 6, "six runes in the end, though nobody was asked")
	ok(Fabao.force(it, d) > f0, "and grows stronger")
	# Every thing in the valley can become one, and each of them can be read, lent, stolen and sold.
	for t: String in Data.ROOMS: if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == t): g.rooms.append({"id": g.next_id + 900, "type": t, "mat": "timber", "x": 1, "y": 1, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	for el: String in Data.ELS: g.cores[el] = 3
	for k: String in Furnace.SIMPLES: g.simples[k] = 2
	for r: String in g.stock: g.stock[r] = 9000
	for slot: String in ["weapon", "armor", "charm"]: for k: String in Data.GEAR[slot]: g.vault.append(Items.make(g, slot, k, 2))
	for key: String in Fabao.things(g).map(func(t: Dictionary) -> String: return t.key):
		if not Fabao.begin(g, key, d.id): ok(false, "%s: %s" % [key, Fabao.problem(g, key, d.id)])
		while g.refine:
			g.refine.have = 100.0
			Fabao.hourly(g)
			Fabao.choose(g, g.refine.offer[2])
		var x: Dictionary = g.vault[-1]
		ok(Items.stats(x, d).size() > 0 and Fabao.text(x, d) != "", key + " does something")

func test_treasures_in_battle() -> void:
	for power: String in Fabao.POWERS:
		var g := staffed(4, 5, 5)
		var d: Dictionary = g.disciples[0]
		var it := {"id": 9000, "slot": "charm", "kind": "fabao", "tier": 3, "grade": 1, "maker": "", "loan": false, "hidden": false, "el": "fire", "name": "Test Wok", "fab": {"key": "wok", "stat": "attack", "power": power, "lv": 5, "xp": 0.0, "runes": ["swift", "echo", "heavy"], "offer": [], "since": 0, "natal": -1, "kills": 0}}
		Items.receive(g, d, it)
		for o: Dictionary in g.disciples: o.hp = Person.max_hp(o) * 0.6
		g.raid_kind = "beast"
		g.next_raid = g.time
		for i in 3: Sim.step(g)
		var e: Dictionary = g.enemies[0]
		e.hp = 9999.0
		d.lift = 500
		Fabao.act(g, d, e, 1.0)
		ok(d.lift == 0 and g.fx.any(func(f: Dictionary) -> bool: return f.get("text", "") == "Test Wok"), power + " gets up by itself")
		ok({"strike": e.hp < 9999, "stun": e.hp < 9999 and e.cool >= 14, "sweep": e.hp < 9999, "cover": d.ward > 0, "mend": g.disciples.any(func(o: Dictionary) -> bool: return o.hp > Person.max_hp(o) * 0.65)}[power], power + " does what it says")

## What the marks promise in a fight, one by one.
func test_deeds() -> void:
	var g := staffed(6, 4, 5)
	var d: Dictionary = g.disciples[0]
	for o: Dictionary in g.disciples: o.path = ""
	g.raid_kind = "beast"
	g.next_raid = g.time
	for i in 2: Sim.step(g)
	var e: Dictionary = g.enemies[0]
	d.sum = {"rise": 1}
	d.ward = 0.0
	for i in 40: if not d.downed and d.hp > 0 and not d.get("risen", false): Combat._hurt(g, d, 500.0)
	ok(d.get("risen", false) and not d.downed and d.hp > 0, "stands up again")
	for i in 40: if not d.downed and g.disciples.has(d): Combat._hurt(g, d, 9000.0)
	ok(d.downed or not g.disciples.has(d), "but only once")
	var o: Dictionary = g.disciples[-1]
	o.sum = {}
	var base := [Stats.crit(o), Stats.dodge(o), Lives.lifespan(o), Person.attack(o)]
	o.sum = {"crit": 5, "dodge": 4, "years": 30, "last": 0.3}
	o.hp = Person.max_hp(o) * 0.3
	ok(Stats.crit(o) > base[0] and Stats.dodge(o) > base[1] and Lives.lifespan(o) == base[2] + 30 and Person.attack(o) > base[3] * 1.2, "sharper, quicker, older, angrier")
	ok(e.has("hp"), "")

func test_old_save_6() -> void:
	var g := staffed(2, 5, 4)
	for d: Dictionary in g.disciples: for k: String in ["tree", "marks", "free", "flesh", "prep"]: d.erase(k)
	for k: String in ["laws", "pages", "fu", "refine"]: g.erase(k)
	g.pills.erase("gold")
	g.orders.erase("gold")
	g.disciples[0].stage = 7
	g.disciples[0].core = "Radiant"
	Sim.upgrade(g)
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.has("flesh") and d.has("tree") and d.has("prep")), "everyone has a body and a law to mark")
	eq([g.laws.size(), g.pills.gold, g.refine], [5, 0, {}], "and the sect what it needs")
	eq(Golden.number(g.disciples[0].core), 3, "old cores have a number")
	run_to(g, 6)
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.tree.size() > 0), "and goes on")

# --- after death ---

func buried(s := 5, n := 7) -> Array:
	var g := staffed(s, n, 5)
	g.time = 40 * Data.DAY
	for k: String in ["next_raid", "next_event", "next_leave", "next_dream", "next_folk", "next_dawn", "next_realm", "next_sky"]: g[k] = g.time + 999 * Data.DAY
	g.husk.next = g.next_raid
	g.dark.next = g.next_raid
	put(g, "ancestral")
	var d: Dictionary = g.disciples[0]
	d.skills.craft = 15.0
	d.roots.fire = 90
	for o: Dictionary in g.disciples: o.bonds.clear()
	Person.change_bond(g, d, g.disciples[1], 70)
	Person.change_bond(g, d, g.disciples[2], -50)
	Person.remove(g, d, true)
	return [g, d, Souls.find(g, d.id)]

func test_tablets() -> void:
	var b := buried()
	var g: Dictionary = b[0]
	var t: Dictionary = b[2]
	ok(t.name == b[1].name and t.state == "rest" and t.person.skills.craft == 15.0, "everyone who dies has a tablet")
	var was: float = t.peace
	g.stock.herbs = 5
	ok(Souls.offer(g, t.id, "incense") and t.peace > was and g.stock.herbs == 4, "incense brings peace")
	ok(not Souls.offer(g, t.id, "incense"), "once a day")
	t.peace = 90.0
	ok(Souls.steady(g) > 0.8 and Souls.ward(g) == 9, "the dead steady the living")
	var why: Array = Cultivation.odds(g, grown(g, 0, 3), false).why
	ok(why.any(func(w: Array) -> bool: return w[0] == "The ancestors stand behind them" and w[1] == 9), "also at a breakthrough")
	g.rooms = g.rooms.filter(func(r: Dictionary) -> bool: return r.type != "ancestral")
	eq(Souls.ward(g), 0, "not without a hall")
	ok(not Souls.offer(g, t.id, "supper"), "nor can anything be offered")
	var quiet: Dictionary = g.disciples[-1]
	Person.remove(g, quiet, false)
	ok(Souls.find(g, quiet.id).is_empty(), "whoever only leaves has none")

## The signs always include the right place, and together they lead to it.
func test_born_again() -> void:
	var found := 0
	for s in 12:
		var b := buried(s + 1)
		var g: Dictionary = b[0]
		var t: Dictionary = b[2]
		g.region.trips.clear()
		eq(Souls.chance(g, t), 0, "not at once")
		g.time += 8 * Data.DAY
		ok(Souls.chance(g, t) > 0, "but after a while")
		for o: Dictionary in g.disciples: o.partner = -1
		Souls._reborn(g, t)
		eq(t.state, "born", "born somewhere")
		ok(t.life.child.roots.fire >= 72, "with the old roots")
		for i in 5: Souls.sign_of(g, t)
		ok(t.life.signs.all(func(x: Dictionary) -> bool: return t.life.site in x.ids), "the right place is in every sign")
		ok(Souls.left(g, t).any(func(p: Dictionary) -> bool: return p.id == t.life.site), "and is never ruled out")
		if Souls.left(g, t).size() == 1: found += 1
		var who: Dictionary = g.disciples[0]
		g.time += 5 * Data.DAY
		who.hp = Person.max_hp(who)
		ok(Region.send(g, [who.id], t.life.site, "seek"), "someone goes to look")
		var n := 0
		while g.event.get("id", "") != "soul" and n < 60:
			n += 1
			if g.event: Events.choose(g, 0)
			g.time += Data.HOUR
			Region.hourly(g)
		ok(g.event.get("tale", "") in ["found", "robe"], "and finds them")
		g.stock.spirit = 50
		var kid: Dictionary = t.life.child
		Events.choose(g, 0 if g.event.tale == "found" else 1)
		ok(g.children.has(kid) and t.state == "home" and kid.past.id == t.id, "the child comes home")
	ok(found >= 9, "five signs are nearly always enough: %d of 12" % found)

func test_wrong_door() -> void:
	var b := buried()
	var g: Dictionary = b[0]
	var t: Dictionary = b[2]
	Souls._reborn(g, t)
	Souls.sign_of(g, t)
	var wrong: Dictionary = Souls.left(g, t).filter(func(s: Dictionary) -> bool: return s.id != t.life.site)[0]
	var trip := {"id": 1, "party": [g.disciples[0]], "well": true}
	Souls.arrive(g, trip, wrong)
	ok(not wrong in Souls.left(g, t) and g.event.is_empty() and not trip.well, "a wrong door is ruled out")
	# The child grows up elsewhere.
	t.life.promise = true
	g.time += 19 * Data.DAY
	t.life.site = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")[0].id
	Souls._growing(g, t)
	eq(g.event.get("tale", ""), "gate", "someone who was promised a place comes by themselves")
	Events.choose(g, 0)
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.has("past") and not d.past.raised), "and joins, grown")

func test_memories_come_back() -> void:
	var b := buried()
	var g: Dictionary = b[0]
	var t: Dictionary = b[2]
	Souls._reborn(g, t)
	g.time += 19 * Data.DAY
	Souls.fetch(g, t)
	var c: Dictionary = g.disciples[-1]
	c.skills.craft = 0.0
	ok(c.has("past") and Souls.qi(c) == 0, "nothing yet")
	Souls.stir(g, c, 26)
	ok(c.past.step == 1 and c.skills.craft >= 6.0 and Souls.qi(c) == 10, "old habits come first")
	var friend: Dictionary = g.disciples[0]
	Souls.stir(g, c, 25)
	ok(c.bonds.get(friend.id, 0.0) >= 30 and c.bonds.get(g.disciples[1].id, 0.0) <= -20, "then old friends and old quarrels")
	Souls.stir(g, c, 60)
	ok(c.past.step == 4 and c.past.due, "then all of it")
	Souls.turns(g, c)
	eq(g.event.get("tale", ""), "remember", "which is a moment of its own")
	var twin := g.duplicate(true)
	Events.choose(g, 0)
	ok(c.name == t.name and c.traits.has("twicelived") and c.skills.craft >= 15.0 and Souls.find(g, t.id).is_empty(), "they take the old name back")
	Events.choose(twin, 1)
	var c2 := Person.find(twin, c.id)
	ok(c2.name != t.name and not Souls.find(twin, t.id).is_empty(), "or keep the new one")
	ok(Souls.qi(c) == 40, "and climb faster to where they stood")
	c.stage = c.past.stage
	eq(Souls.qi(c), 0, "but no further")

## Whoever watched somebody grow up is family.
func test_no_love_across_lives() -> void:
	var b := buried()
	var g: Dictionary = b[0]
	var t: Dictionary = b[2]
	Souls._reborn(g, t)
	Souls.fetch(g, t)
	var c: Dictionary = g.children[-1]
	c.born = g.time - 22 * Data.YEAR
	var o: Dictionary = g.disciples[0]
	o.born = g.time - 30 * Data.YEAR
	ok(Souls.bars(g, c, o) and Souls.bars(g, o, c) and not Lives._drawn(g, c, o), "no romance with someone they grew up under")
	c.rank = 3
	c.parents = []
	ok(not Master.may_court(g, c), "nor with the master")

func test_soul_slips_out() -> void:
	var g: Dictionary = buried()[0]
	var d: Dictionary = g.disciples[0]
	d.stage = 8
	eq(Husk.slips(d), 100, "a nascent soul always gets out")
	Person.remove(g, d, true)
	Husk.hourly(g)
	eq(g.event.get("tale", ""), "slip", "and asks for shelter")
	g.stock.spirit = 100
	g.stock.herbs = 100
	Events.choose(g, 0)
	ok(g.jars.size() == 1 and g.stock.spirit == 94, "a jar costs a little")
	var j: Dictionary = g.jars[0]
	var pupil: Dictionary = g.disciples[0]
	Souls.find(g, d.id).person.skills.lore = 18.0
	pupil.skills.lore = 0.0
	j.teach = pupil.id
	Husk.daily(g)
	ok(pupil.skills.lore > 1 and j.power < 80, "it teaches, and fades")
	ok(Husk.feed(g, d.id) and j.power > 95, "and can be fed")
	ok(Husk.grow_body(g, d.id) and not Husk.grow_body(g, d.id), "a body takes herbs and time")
	g.time = j.ready
	Husk.hourly(g)
	var back := Person.find(g, d.id)
	ok(back and back.stage == 6 and back.traits.has("lotusborn") and g.jars.is_empty() and Souls.find(g, d.id).is_empty(), "they rise, younger and lower")
	eq(Lives.age(g, back), 20, "twenty again")
	ok(back.name not in g.fallen and Kin.entry(g, d.id).how == "", "and nobody calls them dead")
	run_to(g, 3)
	ok(true, "life goes on")
	# A bound treasure opens for its owner.
	var x: Dictionary = g.disciples[1]
	x.stage = 4
	eq(Husk.slips(x), 0, "at Foundation a soul goes")
	x.gear.charm = _wok(x.id, 5)
	eq(Husk.slips(x), 60, "unless there is a treasure to hide in")

func _wok(owner: int, lv: int) -> Dictionary:
	return {"id": 9000 + owner, "slot": "charm", "kind": "fabao", "tier": 3, "grade": 1, "maker": "", "loan": false, "hidden": false, "el": "fire", "name": "Test Wok", "fab": {"key": "wok", "stat": "attack", "power": "strike", "lv": lv, "xp": 0.0, "runes": ["swift", "echo", "heavy"], "offer": [], "since": 0, "natal": owner, "kills": 0}}

func test_forgotten_soul_takes_a_body() -> void:
	var stolen := 0
	for s in 6:
		var g: Dictionary = buried(s + 1)[0]
		var d: Dictionary = g.disciples[0]
		d.stage = 8
		Person.remove(g, d, true)
		g.husk.queue.clear()
		var t := Souls.find(g, d.id)
		Husk._keep(g, t, 80.0)
		for i in 28:
			g.time += Data.DAY
			Husk.daily(g)
			if Husk.culprit(g): break
		if Husk.culprit(g).is_empty(): continue
		stolen += 1
		ok(t.state == "thief" and g.jars.is_empty() and Husk.culprit(g).seized.own == d.id, "it is one of our own")
		var host := Husk.culprit(g)
		ok(Husk.confront(g, host.id) and g.event.tale == "caught", "found out")
		g.stock.herbs = 100
		g.stock.spirit = 100
		Events.choose(g, 1)
		ok(not Husk.on(host) and Person.find(g, d.id) and g.tablets.all(func(x: Dictionary) -> bool: return x.id != d.id), "a body for each settles it")
	ok(stolen >= 4, "most forgotten souls get desperate: %d of 6" % stolen)

func test_wrong_soul_leaves_signs() -> void:
	var found := 0
	for s in 10:
		var g: Dictionary = buried(s + 1, 9)[0]
		var host: Dictionary = g.disciples[3]
		Husk.seize(g, host, "Yin Jiuge")
		for i in 4: Husk._sign(g, host)
		ok(g.husk.clues.all(func(c: Dictionary) -> bool: return host.id in c.ids), "always among the names")
		ok(Husk.suspects(g).has(host), "never cleared by the signs")
		if Husk.suspects(g).size() == 1: found += 1
		g.stock.spirit = 20
		ok(Husk.mirror(g, host.id) and g.husk.sure == host.id, "the mirror knows")
		ok(not Husk.mirror(g, host.id), "and rests")
	ok(found >= 5, "four signs often suffice: %d of 10" % found)

func test_what_to_do_with_it() -> void:
	var out := 0
	for s in 16:
		var g: Dictionary = buried(s + 1)[0]
		var d: Dictionary = g.disciples[1]
		Husk.seize(g, d, "Gu Canyang", -1, 7, 2)
		Husk.confront(g, d.id)
		Events.choose(g, 0)
		if not Husk.on(d): out += 1
		else: ok(d.seized.hold > 20 and d.seized.known, "a failed night digs it in")
	ok(out >= 5 and out <= 14, "driving it out is a risk: %d of 16" % out)
	var g: Dictionary = buried(4)[0]
	var d: Dictionary = g.disciples[1]
	var might := Person.attack(d)
	Husk.seize(g, d, "Gu Canyang", -1, 7, 2)
	Husk.confront(g, d.id)
	Events.choose(g, 2)
	ok(d.seized.allowed and Person.attack(d) > might * 1.1, "sharing makes them stronger")
	for i in 400: Husk.turns(g, d)
	ok(g.disciples.has(d) and d.seized.hold < 20, "and holds")
	Husk.confront(g, d.id)
	ok(not Events.view(g).options[2][2], "it cannot be agreed twice")
	g.stock.herbs = 60
	g.stock.spirit = 60
	Events.choose(g, 1)
	ok(g.disciples.any(func(o: Dictionary) -> bool: return o.name == "Gu Canyang" and o.traits.has("lotusborn")) and not Husk.on(d), "an old ghost with new hands")
	# Left alone, it wins.
	var x: Dictionary = g.disciples[2]
	Husk.seize(g, x, "Mei Suhan", -1, 7, 4)
	for i in 700: if g.disciples.has(x): Husk.turns(g, x)
	ok(not g.disciples.has(x) and Souls.find(g, x.id).state == "rest" and g.husk.taken == 1, "too late")

func test_mistaken_for_a_ghost() -> void:
	var g: Dictionary = buried()[0]
	Husk.seize(g, g.disciples[1], "Yin Jiuge")
	Husk._sign(g, g.disciples[1])
	var o: Dictionary = g.disciples[2]
	var was: float = o.loyal
	ok(Husk.confront(g, o.id) and o.loyal < was and g.event.is_empty() and o.id in g.husk.cleared, "a wrong guess hurts, and rules them out")

func test_dreams() -> void:
	for kind: String in ["thief", "child", "page", "road", "insight"]:
		var b := buried()
		var g: Dictionary = b[0]
		var t: Dictionary = b[2]
		var d: Dictionary = g.disciples[0]
		if kind == "thief": Husk.seize(g, g.disciples[2], "Yin Jiuge")
		var lost := t.duplicate(true)
		if kind == "child":
			lost.id = 7777
			g.tablets.append(lost)
			Souls._reborn(g, lost)
			Souls.sign_of(g, lost)
		var known: int = g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size()
		var insight: float = d.insight
		g.event = {"id": "soul", "tale": "dream", "t": t.id, "who": d.id, "kind": kind, "face": t.face}
		var twin := g.duplicate(true)
		Events.choose(g, 0)
		ok({"thief": g.husk.clues.size() == 1 and g.husk.clues[0].ids.size() == 2 and g.disciples[2].id in g.husk.clues[0].ids if kind == "thief" else true, "child": lost.life.get("signs", []).size() == 2, "page": g.pages > twin.pages or g.laws.size() > twin.laws.size(),
			"road": g.region.sites.filter(func(s: Dictionary) -> bool: return s.known).size() == known + 1, "insight": d.insight >= insight + 17}[kind], "the dream keeps its word: " + kind)
		var was: float = Souls.find(twin, t.id).peace
		Events.choose(twin, 1)
		eq(Souls.find(twin, t.id).peace, was + 25, "or a talk")

func test_spirit_folk() -> void:
	var g: Dictionary = buried()[0]
	var r := put(g, "garden")
	r.old = 40
	Spirits._begin(g, {"id": "soul", "tale": "steps", "room": r.id})
	g.stock.meals = 3
	Events.choose(g, 0)
	Spirits._begin(g, {"id": "soul", "tale": "herbling"})
	var kid: Dictionary = g.event.recruit
	Events.choose(g, 0)
	ok(g.children.has(kid) and kid.traits.has("herbborn"), "the root is a child first")
	g.time += 12 * Data.DAY
	Lives._children(g)
	ok(g.disciples.has(kid), "and grows up")
	kid.prio.cook = 3
	ok(Spirits.refuses(kid, "cook") and not Spirits.refuses(kid, "gather"), "who never cooks")
	var had: int = g.simples.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	Spirits._nature(g, kid)
	ok(g.simples.values().reduce(func(a: int, b: int) -> int: return a + b, 0) == had + 1, "and leaves something on the sill")
	Spirits._begin(g, {"id": "soul", "tale": "treefolk"})
	Events.choose(g, 0)
	var tree: Dictionary = g.disciples[-1]
	ok(tree.traits.has("treeborn") and Region.can_go(tree) == "Rooted here" and Lives.lifespan(tree) > Lives.age(g, tree) + 50, "the elder tree stays, and has time")
	var d: Dictionary = g.disciples[0]
	d.gear.charm = _wok(d.id, 9)
	var it: Dictionary = d.gear.charm
	var e := {"id": "soul", "tale": "toolfolk", "who": d.id, "item": it.id}
	Spirits._begin(g, e)
	var twin := g.duplicate(true)
	Events.choose(g, 0)
	var tool: Dictionary = g.disciples[-1]
	ok(tool.traits.has("toolborn") and not d.gear.has("charm") and d.bonds[tool.id] >= 80, "a treasure steps out")
	var a: float = Items.stats(twin.disciples[0].gear.charm, twin.disciples[0]).attack
	Events.choose(twin, 1)
	ok(Items.stats(twin.disciples[0].gear.charm, twin.disciples[0]).attack > a * 1.1 and twin.disciples[0].gear.charm.fab.asked, "or stays, and gives more")
	# They cannot lie, and cannot keep quiet either.
	Husk.seize(g, g.disciples[2], "Yin Jiuge")
	Husk._sign(g, g.disciples[2])
	for i in 40: if g.husk.sure < 0: Spirits._truth(g, tool)
	eq(g.husk.sure, g.disciples[2].id, "a sword says who it is")

## Every page these events show has words and a way out, also for somebody who has gone.
func test_soul_events_render() -> void:
	for tale: String in ["slip", "caught", "steps", "herbling", "treefolk", "toolfolk", "found", "robe", "gate", "dream", "remember"]:
		var g: Dictionary = buried()[0]
		g.event = {"id": "soul", "tale": tale, "t": -5, "who": -5, "item": -5, "kind": "road", "recruit": g.disciples[0], "face": g.disciples[0]}
		g.event.recruit.was = "a teapot"
		var v := Events.view(g)
		ok(v.title != "" and v.options.size() > 0 and v.options.any(func(o: Array) -> bool: return o[2]), tale + " can be shown")
		for i in v.options.size(): if g.event and v.options[i][2]: Events.choose(g, i)
		ok(g.event.is_empty(), tale + " can be left")

func test_old_save_7() -> void:
	var g := staffed(2, 6, 4)
	Kin.daily(g)
	var d: Dictionary = g.disciples[0]
	Kin.gone(g, d, true)
	g.disciples.erase(d)
	for k: String in ["tablets", "jars", "reborn", "whole", "next_dream", "next_folk", "folk", "folk_said", "husk"]: g.erase(k)
	Sim.upgrade(g)
	ok(g.tablets.size() == 1 and g.tablets[0].name == d.name and Souls.chance(g, g.tablets[0]) == 0, "the dead of old saves have tablets too")
	put(g, "ancestral")
	run_to(g, 6)
	ok(g.time > 5 * Data.DAY, "and time goes on")

# --- 0.17.0: spells, prisoners, incense, undertakings, striking as one ---

func caster(k: String, seed_ := 3) -> Array:
	var g := staffed(seed_, 6, 5)
	rich_in(g)
	var d: Dictionary = g.disciples[0]
	d.spells = {k: 0}
	d.force = 100.0
	return [g, d]

func rich_in(g: Dictionary) -> void:
	for res: String in g.stock: g.stock[res] = 200

func foe_at(g: Dictionary, at: Vector2, captain := false) -> Dictionary:
	g.raid_sect = "iron"
	g.raid_kind = "rival"
	var old: Array = g.enemies
	g.enemies = []
	Combat._spawn(g, "rival")
	var e: Dictionary = g.enemies[-1]
	g.enemies = old + [e]
	e.pos = at
	e.hp = 5000.0
	e.max_hp = 5000.0
	e.erase("captain")
	if captain: e.captain = true
	return e

func test_learning_spells() -> void:
	var g := staffed(3, 4, 1)
	var d: Dictionary = g.disciples[0]
	ok(not Spells.can_learn(d), "a beginner has no room for a spell")
	d.stage = 2
	var three := Spells.offers(g, d)
	ok(Spells.can_learn(d) and three.size() == 3 and three == Spells.offers(g, d), "three to choose from, and the same three each time")
	ok(Spells.learn(g, d, three[1]) and d.spells.has(three[1]) and not Spells.can_learn(d), "one is learned")
	ok(not Spells.learn(g, d, "rain") or d.spells.size() == 1, "and no more than there is room for")
	d.stage = 4
	d.spell_at = 0
	for i in 4 * 24:
		g.time += Data.HOUR
		Spells.hourly(g)
	eq(d.spells.size(), 2, "whoever is not told chooses alone after a few days")

func test_every_spell_does_something() -> void:
	for k: String in Spells.KINDS:
		var x := caster(k)
		var g: Dictionary = x[0]
		var d: Dictionary = x[1]
		var o: Dictionary = g.disciples[1]
		var aim := {}
		var c := Vector2(World.center(g))
		match k:
			"rain":
				put(g, "field")
				var r: Dictionary = g.rooms[-1]
				r.growth = 0.2
				aim = {"pos": Vector2(r.x, r.y)}
			"spring":
				o.hp = 1.0
				o.downed = true
				aim = {"id": o.id}
			"unseen": aim = {"id": o.id}
			"fold": aim = {"pos": c}
			"bolt", "flame", "hold": aim = {"id": foe_at(g, d.pos + Vector2(2, 0)).id}
			"letter": aim = {"site": g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "seat" and s.known)[0].id}
			"eye": aim = {"site": g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known)[0].id}
			"soul":
				for i in 60: if g.cell.is_empty(): Captives.take(g, {"id": 1, "human": true, "captain": true, "pos": c}, d)
				aim = {"id": g.cell[0].id}
		eq(Spells.aim_problem(g, d, k, aim), "", k + " can be cast")
		ok(Spells.cast(g, d, k, aim) and d.force < 100 and d.spells[k] == 1 and g.casts == 1, k + " costs force and is practised")
		match k:
			"rain": ok(g.rooms[-1].growth > 0.25, "rain makes things grow")
			"spring": ok(not o.downed and o.hp > 10, "a hand on the back heals")
			"unseen": ok(Spells.hidden(g, o), "nobody sees them")
			"fold": ok(d.pos.distance_to(c) < 1.5, "the ground is folded")
			"bolt", "flame": ok(g.enemies[0].hp < 5000, k + " hurts")
			"hold": ok(g.enemies[0].still > g.time and g.enemies[0].cool > 0, "the enemy stands still")
			"eye": ok(Region.site(g, aim.site).known, "a far place is seen")
			"soul": ok(g.held.searched == 1 and g.virtue < 0 and d.demon > 0, "a soul is searched, at a price")
		d.force = 0.0
		ok(not Spells.cast(g, d, k, aim) and Spells.problem(d, k) != "", k + " needs force")

func test_held_enemies_do_not_walk() -> void:
	var g := staffed(3, 3, 3)
	var e := foe_at(g, Vector2(World.center(g)) + Vector2(9, 0))
	g.raiding = true
	e.still = g.time + 40
	var was: Vector2 = e.pos
	for i in 20: Sim.step(g)
	ok(e.pos.distance_to(was) < 0.3, "held in place")

func test_captives() -> void:
	var g := staffed(4, 6, 6)
	rich_in(g)
	put(g, "cell")
	eq(Captives.room_left(g), 3, "a cell holds three")
	g.raid_sect = "iron"
	var by: Dictionary = g.disciples[0]
	for i in 80: if g.cell.is_empty(): Captives.take(g, {"id": i, "human": true, "captain": false, "pos": by.pos}, by)
	ok(g.cell.size() == 1, "somebody is taken alive in the end")
	var p: Dictionary = g.cell[0]
	ok(p.person.name != "" and Person.any(g, p.person.id).is_empty(), "a prisoner has a name, and is not one of us")
	eq(Captives.problem(g, p, "ask"), "", "and can be asked")
	p.will = 0.0
	for i in 30:
		if p.told: break
		p.acted = -Data.DAY
		Captives.ask(g, p)
	ok(p.told.size() == 1 and p.said != "", "they talk in the end")
	ok(Captives.problem(g, p, "feed") != "", "one thing a day")
	p.acted = -Data.DAY
	var t: float = p.trust
	ok(Captives.feed(g, p) and p.trust > t, "a meal is remembered")
	p.trust = 100.0
	var n: int = g.disciples.size()
	for i in 40:
		if not p in g.cell: break
		p.acted = -Data.DAY
		p.trust = 100.0
		Captives.win(g, p)
	ok(g.disciples.size() == n + 1 and g.cell.is_empty() and g.held.won == 1, "and may come over to us")

func test_plan_weakens_the_raid() -> void:
	var a := staffed(5, 4, 4)
	a.raid_sect = "iron"
	a.raid_kind = "rival"
	var b := a.duplicate(true)
	b.trap = b.next_raid
	Combat._spawn(a, "rival")
	Combat._spawn(b, "rival")
	ok(b.enemies[-1].max_hp < a.enemies[-1].max_hp * 0.9, "whoever we expected is weaker")

func test_captives_go_home() -> void:
	for how: String in ["sell", "gift", "let"]:
		var g := staffed(4, 4, 5)
		g.raid_sect = "iron"
		for i in 80: if g.cell.is_empty(): Captives.take(g, {"id": i, "human": true, "captain": false, "pos": Vector2(World.center(g))}, g.disciples[0])
		var p: Dictionary = g.cell[0]
		var s: int = g.stock.spirit
		if how == "let": Captives.let_go(g, p)
		else: ok(Captives.hand_back(g, p, how), how + " works")
		ok(g.cell.is_empty() and (how != "sell" or g.stock.spirit == s + Captives.price(p)), how + " empties the cell")

func faithful() -> Dictionary:
	var g := staffed(6, 5, 5)
	rich_in(g)
	g.goal = 8
	for s: Dictionary in g.region.sites: if s.kind == "village":
		s.known = true
		s.visits = 1
		s.owner = ""
	return g

func test_faith() -> void:
	var g := faithful()
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0]
	ok(Faith.shelter(g, s) and s.wing and Faith.villages(g).size() == 1, "a village comes under our wing")
	var d: Dictionary = g.disciples[0]
	ok(Faith.choose(g, d.id) and not Faith.choose(g, d.id), "one of us is chosen, once")
	Faith.warm(g, s, 60)
	ok(s.shrine >= 2 and Faith.qi(g, d) > 5 and Faith.qi(g, g.disciples[1]) == 0, "faith is Qi for the one they pray to")
	for i in 20: Faith.warm(g, s, 60)
	ok(Faith.qi(g, d) <= Faith.TURN and s.faith == 100, "up to a point")
	var before: float = g.faith.incense
	Faith.daily(g)
	ok(g.faith.incense > before, "incense is saved")
	for k: String in Faith.PRAYERS:
		g.faith.prayers = [{"id": 7, "kind": k, "site": s.id, "until": g.time + 99}]
		var n: int = g.faith.answered
		ok(Faith.text(g, g.faith.prayers[0]) != "" and Faith.answer(g, 7, "give") and g.faith.answered == n + 1 and g.faith.prayers.is_empty(), k + " can be answered with goods")
	g.faith.prayers = [{"id": 8, "kind": "drought", "site": s.id, "until": g.time - 1}]
	var f: float = s.faith
	Faith.hourly(g)
	ok(g.faith.missed == 1 and s.faith < f, "a prayer left waiting costs faith")
	d.spells = {"rain": 0}
	d.force = 100.0
	g.faith.prayers = [{"id": 9, "kind": "drought", "site": s.id, "until": g.time + 99}]
	ok(Faith.answer(g, 9, "spell") and d.force < 100 and d.spells.rain == 1, "a spell answers it from here")

func test_miracles() -> void:
	for k: String in Faith.MIRACLES:
		var g := faithful()
		put(g, "field")
		g.rooms[-1].growth = 0.3
		put(g, "dorm")
		g.faith.who = g.disciples[0].id
		ok(not Faith.miracle(g, k), k + " needs incense")
		g.faith.incense = 100.0
		var raid: int = g.next_raid
		var n: int = g.disciples.size()
		g.disciples[1].hp = 1.0
		eq(Faith.miracle_problem(g, k), "", k + " is possible")
		ok(Faith.miracle(g, k) and g.faith.incense < 100, k + " happens")
		match k:
			"harvest": ok(g.rooms[-2].growth == 1.0, "the field is ripe")
			"mend": ok(g.disciples[1].hp > 1, "the hurt are well")
			"mist": eq(g.next_raid, raid + 2 * Data.DAY, "the enemy loses the way")
			"call": eq(g.disciples.size(), n + 1, "a pilgrim comes")

func test_undertakings() -> void:
	for k: String in Quest.KINDS:
		for gift: String in Quest.GIFTS:
			var g := staffed(2, 4, 4)
			g.goal = 9
			g.quest.offers = [{"kind": k, "n": 3, "gift": gift}]
			ok(Quest.text(g.quest.offers[0]) != "" and Quest.gift_text(g, g.quest.offers[0]) != "", k + " has words")
			ok(Quest.swear(g, 0) and not Quest.swear(g, 0), k + " is sworn once")
			g.quest.now.base -= 3
			Quest.hourly(g)
			ok(g.quest.done == 1 and g.quest.now.is_empty(), "%s is kept, and brings %s" % [k, gift])
	var g := staffed(2, 4, 4)
	g.goal = 9
	g.quest.next = 0
	Quest.hourly(g)
	eq(g.quest.offers.size(), 3, "three to choose from")
	Quest.swear(g, 0)
	g.time += Quest.DAYS * Data.DAY + 1
	g.quest.now.base += 999
	Quest.hourly(g)
	ok(g.quest.missed == 1 and g.quest.now.is_empty(), "a word that was not kept is remembered")

## Two lines facing each other, both in a formation.
func lines(form: String) -> Dictionary:
	var g := staffed(9, 16, 5)
	g.goal = 12
	g.raiding = true
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	Battle.begin(g)
	g.battle.form = form
	g.battle.auto = false
	var c := Vector2(World.center(g))
	for i in 5: foe_at(g, c + Vector2(4, i - 2), i == 2)
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		d.pos = c + Vector2(0, i - 2)
		d.hp = Person.max_hp(d)
		d.task = {"kind": "fight", "path": []}
	# Everybody in their place, on both sides.
	g.battle.foe = {"form": "sword", "order": "", "fled": false, "acted": true, "next": 1 << 40, "mark": -1, "sure": 100, "said": "sword"}
	Zhen.tick(g)
	for side: String in ["us", "them"]: for x: Dictionary in (g.disciples if side == "us" else g.enemies):
		var p: Variant = Zhen.seat(Zhen.mine(g, side, x.id), x.id)
		if p != null: x.pos = p
	g.battle.drawn = {}
	Zhen.tick(g)
	return g

func test_strike_as_one() -> void:
	for form: String in Battle.FORMS:
		var g := lines(form)
		var f := Zhen.of(g, "us")
		if f.is_empty() or f.form != form: continue
		var hp: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		for x: Dictionary in Zhen.all(g, "us") + Zhen.all(g, "them"): x.up = true
		for i in ceili(Battle.JOINT / maxf(1.0, Forms.gift(form, "gather"))) - 1: Battle._joint(g, "us", f)
		ok(not g.fx.any(func(x: Dictionary) -> bool: return x.kind == "joint"), form + " takes time to gather")
		Battle._joint(g, "us", f)
		var fx: Array = g.fx.filter(func(x: Dictionary) -> bool: return x.kind == "joint")
		ok(fx.size() == 1 and fx[0].to.size() <= Battle.FORMS[form].strike[1] and not fx[0].foe, form + " strikes as one")
		ok(g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) < hp and f.light == 0, "and it hurts")
		# The other side has the same.
		var ours: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp + d.ward, 0.0)
		for i in int(Battle.JOINT): Battle._joint(g, "them", Zhen.of(g, "them"))
		ok(g.fx.any(func(x: Dictionary) -> bool: return x.kind == "joint" and x.foe), "they can do it too: " + form)
		ok(g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp + d.ward, 0.0) < ours, "and that hurts as well")
		f.light = 40.0
		f.up = false
		for i in 30: Battle._joint(g, "us", f)
		eq(f.light, 0.0, "a broken line loses what it gathered")

## Somebody else can keep the desk: small things are answered and written down, great ones are not, and it stops when they go.
func test_aide() -> void:
	var g := game(5)
	g.goal = 12
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	d.stage = 1
	d.law = "greenwood"
	o.law = ""
	o.qi = 60.0
	ok(Steward.aides(g).has(d) and not Steward.aides(g).has(o), "only those who cultivate can keep the desk")
	Steward.hourly(g)
	ok(not o.law, "nothing is settled while nobody keeps it")
	Steward.set_aide(g, d.id)
	Steward.hourly(g)
	ok(o.law != "", "a law is chosen for them")
	ok(Steward.did(g).any(func(x: Dictionary) -> bool: return "law" in x.text), "and it is written down: %s" % [g.standing.did])
	o.stage = 4
	o.path = ""
	Steward.hourly(g)
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key == "fork%d" % o.id), "a fork in the way still waits for the master")
	d.downed = true
	ok(Steward.aide(g).is_empty(), "nobody keeps the desk from a sickbed")
	d.downed = false
	Person.remove(g, d, false)
	o.law = ""
	o.stage = 0
	Steward.hourly(g)
	ok(not o.law and Steward.aide(g).is_empty(), "it stops when they are gone")

## A tale of the first weeks can call another one some days later, and never comes twice.
func test_later_tales() -> void:
	var g := game(9)
	put(g, "dorm")
	Tales.begin(g, ["fox"], {})
	var who: int = g.event.who
	Tales.choose(g, 0)
	ok(g.later.size() == 1 and g.later[0].id == "fox2", "a bowl of rice is remembered")
	ok("fox" not in Tales.pool(g, "early"), "and it is not told twice")
	g.time = g.later[0].at + 1
	g.next_event = 0
	g.enemies = []
	Events.step(g)
	ok(g.event.get("id", "") == "fox2" and g.event.who == who and g.later.is_empty(), "the answer comes some days later: %s" % [g.event])
	var old := game(9)
	old.time = 40 * Data.DAY
	old.next_event = 0
	Events.step(old)
	ok(old.next_event - old.time >= 1.8 * Data.DAY, "later the days have their old pace")

func test_settle_simple() -> void:
	var g := staffed(3, 4, 2)
	for d: Dictionary in g.disciples: d.spells = {}
	var n := Steward.simple(g).size()
	ok(n > 0, "a spell to choose is a simple question")
	Steward.settle_simple(g)
	ok(Steward.simple(g).size() < n and g.disciples.any(func(d: Dictionary) -> bool: return not d.spells.is_empty()), "and can be settled at once")

func test_old_save_9() -> void:
	var g := staffed(2, 5, 4)
	for k: String in ["casts", "cell", "held", "trap", "faith", "quest"]: g.erase(k)
	g.battle.erase("teams")
	for s: Dictionary in g.region.sites: for k: String in ["wing", "faith", "shrine"]: s.erase(k)
	for d: Dictionary in g.disciples: for k: String in ["spells", "force", "unseen", "spell_at"]: d.erase(k)
	Sim.upgrade(g)
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.has("spells") and d.has("force")) and g.battle.has("teams") and g.quest.has("done"), "old saves get what is new")
	run_to(g, 5)
	ok(g.time > 4 * Data.DAY, "and time goes on")

# --- 0.18.0: heat and cold, the year, smarter people, weapons ---

## The second day of a season, 0 for spring, in the given year, at noon.
func season(g: Dictionary, n: int, year := 1) -> void:
	g.time = ((year * 5 + n) * Data.SEASON_DAYS + 1) * Data.DAY + 12 * Data.HOUR
	for r: Dictionary in g.rooms: r.erase("air")

func test_climate_rooms() -> void:
	var g := staffed(4, 4)
	season(g, 4)
	var out := Climate.outside(g)
	var dorm: Dictionary = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "dorm")[0]
	ok(out < 6, "winter is cold: %.0f" % out)
	ok(Climate.reading(g, dorm).at > out + 2, "walls keep some of it out")
	var x := Climate.reading(g, dorm)
	var sum := 0.0
	for w: Array in x.why: sum += w[1]
	ok(absf(sum - x.at) <= x.why.size(), "the reasons add up to the number: %s against %.1f" % [x.why, x.at])
	var frost := put(g, "frost")
	var kiln := put(g, "kiln")
	ok(Climate.reading(g, frost).at < Climate.reading(g, kiln).at - 20, "a chamber of frost and one of fire are worlds apart")
	season(g, 1)
	ok(Climate.outside(g) > 20, "summer is hot")
	ok(Climate.growth(22) > Climate.growth(2), "plants like it warm")
	ok(Climate.growth(-6) > 0, "and never quite stop")

func test_climate_people() -> void:
	var g := staffed(4, 4, 0)
	var d: Dictionary = g.disciples[0]
	d.traits = []
	d.law = ""
	d.gear = {}
	d.stage = 0
	ok(Climate.strain(d, 18) == 0 and Climate.strain(d, -8) < -8 and Climate.strain(d, 42) > 8, "people stand the middle")
	d.warm = -6.0
	ok(Climate.work(d) < 0.9, "frozen hands are slow")
	Climate.sicken(g, d, "chill")
	ok(d.ill.kind == "chill" and d.scare.cold > 0 and Climate.work(d) < 0.7, "and then they are ill, and remember it")
	d.stage = 9
	ok(Climate.strain(d, -8) == 0 or absf(Climate.strain(d, -8)) < 8, "cultivation helps")
	g.year.safe = g.time + 100
	var o: Dictionary = g.disciples[1]
	o.ill = {}
	Climate.sicken(g, o, "chill")
	ok(o.ill.is_empty(), "herbs over the door keep it out")

func test_winter_can_be_lived_through() -> void:
	for burn: bool in [true, false]:
		var g := staffed(6, 5, 1)
		season(g, 4)
		g.stock.wood = 200
		g.stock.rice = 300
		g.standing.stoves = burn
		var ill := {}
		for i in Data.DAY * 4:
			Sim.step(g)
			g.event = {}
			for d: Dictionary in g.disciples: if d.ill: ill[d.id] = true
		print("  winter, stoves ", burn, ": ill ", ill.size(), ", wood ", g.stock.wood, ", alive ", g.disciples.size())
		ok(g.fallen.is_empty() and Person.everyone(g).size() == 6, "nobody freezes to death")
		if burn: ok(g.stock.wood < 200, "the stoves eat timber")
		else: eq(ill.size() >= 0, true, "and without them we take our chances")

func test_herbs_know_the_weather() -> void:
	var g := game(3)
	var cold := {}
	var hot := {}
	for i in 400:
		var a := Furnace.herb(g, 0.5, -5.0)
		cold[a] = true
		var b := Furnace.herb(g, 0.5, 32.0)
		hot[b] = true
	ok(cold.has("orchid") and not cold.has("lotus"), "frost orchids under the snow")
	ok(hot.has("lotus") and not hot.has("orchid"), "fire lotus in the heat")

func test_year_every_answer() -> void:
	for id: String in Year.LIST:
		for i in 3:
			var g := staffed(9 + i, 6)
			for k: String in ["wood", "rice", "herbs", "spirit"]: g.stock[k] = 90
			g.time = Year.start(id, maxi(0, Year.LIST[id].alt))
			g.event = {"id": "year", "what": id}
			var v := Year.view(g)
			ok(v.options.size() >= 3, id + " has three answers")
			ok(v.options.all(func(o: Array) -> bool: return o[2] and not o[1].contains("%s") and not o[1].contains("%%")), id + ": all open to a rich sect, all readable")
			Events.choose(g, i)
			ok(g.event.is_empty(), id + " is over once answered")
			for n in 60: Sim.step(g)
		var poor := staffed(3, 3)
		for k: String in poor.stock: poor.stock[k] = 0
		poor.event = {"id": "year", "what": id}
		ok(Year.view(poor).options.any(func(o: Array) -> bool: return o[2]), id + ": the poor have an answer too")

func test_year_comes_round() -> void:
	var g := staffed(2, 5)
	g.time = 0
	g.goal = 20
	var seen := []
	for i in 24 * 50:
		g.time += Data.HOUR
		Year.hourly(g)
		if g.event:
			seen.append(g.event.what)
			g.event = {}
	eq(seen.size(), 7 * 2 + 0, "the same number each year: %s" % [seen])
	for id: String in Year.LIST: ok(id in seen, id + " comes round")
	var n := Year.next(g)
	ok(n and n.days >= 0 and Year.LIST.has(n.id), "and something is always next")

func test_long_night() -> void:
	var won := {}
	for how: String in ["fire", "food", "meet"]:
		won[how] = 0
		for s in 4:
			var g := staffed(s + 2, 7, 5)
			for k: String in ["wood", "rice", "herbs", "spirit"]: g.stock[k] = 60
			g.time = Year.start("night", 1)
			g.event = {"id": "year", "what": "night"}
			var fame: int = g.fame
			Events.choose(g, ["fire", "food", "meet"].find(how))
			var most := 0
			var nian := false
			for i in Data.DAY * 2:
				Sim.step(g)
				g.event = {}
				most = maxi(most, g.enemies.size())
				nian = nian or g.enemies.any(func(e: Dictionary) -> bool: return e.get("name", "") == "The Nian")
				if nian and g.enemies.is_empty(): break
			ok(nian, "it comes down that night")
			won[how] += int(g.fame > fame)
	print("  long night, won of 4: ", won)
	ok(won.fire + won.food >= 5, "a sect that prepares can win it")

func test_habit() -> void:
	var g := staffed(5, 3)
	var d: Dictionary = g.disciples[0]
	for i in 8:
		Habit.begin(g, d, "train")
		g.time += 40
		d.insight = minf(100, d.insight + 12)
		d.skills.combat += 0.6
		Habit.settle(g, d)
	ok(d.learnt.train > 0.16 and Habit.lean(d, "train")[1] > 1, "what does them good is done again: %s" % d.learnt)
	for i in 8:
		Habit.begin(g, d, "forage")
		g.time += 40
		d.hp = Person.max_hp(d)
		Habit.settle(g, d)
		Habit.begin(g, d, "forage")
		g.time += 40
		d.hp = Person.max_hp(d) * 0.4
		Habit.settle(g, d)
		d.hp = Person.max_hp(d)
	ok(d.learnt.forage < d.learnt.train, "what hurts them is not")
	Habit.lesson(d, "fight", 0.8)
	var was: float = d.scare.fight
	for i in 60: Habit.daily(g)
	ok(was > 0.5 and not d.scare.has("fight"), "fear fades")

func test_foresight() -> void:
	var g := staffed(5, 5)
	g.stock.rice = 1
	g.stock.meals = 0
	var s := Foresight.sense(g)
	ok(s.k.has("farm") and s.k.farm[1] > 1, "an empty store is seen by everyone")
	season(g, 3)
	g.time += Data.DAY * 2
	g.stock.wood = 0
	g.targets.wood = 5
	g.sense = {}
	ok(Foresight.winter_need(g) > 0 and Foresight.target(g, "wood") > 5, "in autumn they stack more timber than they were told to")
	season(g, 0)
	eq(Foresight.winter_need(g), 0, "in spring nobody thinks of it")
	g.raid_warned = true
	g.next_raid = g.time + 6 * Data.HOUR
	var d: Dictionary = g.disciples[0]
	d.prio.guard = 2
	d.food = 40.0
	g.stock.rice = 20
	eq(Foresight.ready_for(g, d), "eat", "they eat before the fight")
	d.food = 90.0
	d.rest = 30.0
	eq(Foresight.ready_for(g, d), "sleep", "and sleep before it")

func test_nurse() -> void:
	var g := staffed(5, 3)
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	Climate.sicken(g, o, "chill")
	Person.change_bond(g, d, o, 30)
	var opts := Foresight.options(g, d).filter(func(x: Dictionary) -> bool: return x.kind == "nurse")
	eq(opts.size(), 1, "somebody thinks of soup")
	var until: int = o.ill.until
	d.pos = o.pos
	var t := {"kind": "nurse", "with": o.id, "left": 1}
	Foresight.nurse(g, d, t)
	ok(o.ill.until < until and d.bonds[o.id] > 30, "soup helps, and is remembered")

func test_hearts_set() -> void:
	var done := 0
	var kinds := {}
	for s in 8:  # one game alone says little
		var g := staffed(s + 3, 6, 2)
		put(g, "library")
		g.stock.rice = 300
		g.stock.herbs = 60
		for i in Data.DAY * 12:
			Sim.step(g)
			g.event = {}
			for d: Dictionary in g.disciples: if d.plan: kinds[d.plan.kind] = true
		for d: Dictionary in g.disciples: done += d.plans_done
	print("  plans: ", kinds.keys(), " carried through ", done)
	ok(kinds.size() >= 3, "people want different things")
	ok(done >= 16, "and get some of them: %d" % done)
	var g := staffed(5, 4)
	for k: String in Plans.KINDS:
		var d: Dictionary = g.disciples[0]
		d.plan = {"kind": k, "with": g.disciples[1].id, "skill": "farm", "from": 0, "since": g.time, "step": 0, "best": 0.0, "moved": g.time}
		ok(Plans.name_of(g, d) != "" and Plans.part(g, d) >= 0 and not Plans.verbs(d).is_empty(), k + " can be told and worked at")

func test_teamwork() -> void:
	var g := staffed(5, 3)
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	var e := foe_at(g, o.pos + Vector2(1, 0))
	d.pos = o.pos + Vector2(6, 0)
	o.hp = Person.max_hp(o) * 0.15
	Combat._survey(g)
	ok(Combat.judge(d, e) > 1, "a friend going down is a reason to be there")
	o.hp = Person.max_hp(o)
	Combat._survey(g)
	eq(Combat.judge(d, e), 0.0, "a friend who is fine is not")
	e.el = "fire"
	Habit.lesson(d, "el_fire", 0.8)
	ok(Combat.judge(d, e) < 0, "once burnt, they leave fire to others")

func test_arms() -> void:
	var g := staffed(5, 5)
	var kinds := ["sword", "spear", "hammer", "fan", "flute"]
	for i in 5: g.disciples[i].gear.weapon = {"kind": kinds[i], "tier": 1, "id": 900 + i}
	for i in 5: eq(Combat.arm(g.disciples[i]), kinds[i], "their own weapon")
	for k: String in Combat.ARMS: ok(Combat.arm({"kind": k, "human": true}) == Combat.ARMS[k], k)
	eq(Combat.arm({"kind": "Stone boar", "human": false}), "claw", "beasts have claws")
	Combat._swing(g, g.disciples[1], Vector2(3, 3), "metal")
	ok(g.fx[-1].kind == "swing" and g.fx[-1].with == "spear" and g.fx[-1].big > 1, "a blow shows what it was struck with")

func test_old_save_10() -> void:
	var g := staffed(3, 4)
	for d: Dictionary in g.disciples: for k: String in ["warm", "ill", "plan", "plans_done", "learnt", "scare", "usual", "before"]: d.erase(k)
	for k: String in ["spoilt", "year", "sense"]: g.erase(k)
	g.standing.erase("stoves")
	Sim.upgrade(g)
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.has("warm") and d.has("plan") and d.has("learnt")), "people get what they lacked")
	ok(g.has("year") and g.standing.stoves, "and the year, and the stoves")
	for i in Data.DAY * 2:
		Sim.step(g)
		if g.event: Events.choose(g, 0)
	ok(not g.lost, "and it runs on")

## Lit flags that lose the one that gave them their pattern go dark without a name, and nothing breaks.
func test_flags_without_a_pattern() -> void:
	var g := staffed(3)
	ring(g, ["wood", "wood", "wood", "wood"])
	for f: Dictionary in g.flags:
		f.until = g.time + 5
		f.auto = false
	g.stock.spirit = 0
	eq(Flags.figures(g)[0].kind, "", "no pattern")
	Flags.hourly(g)
	ok(g.log[-1].text.begins_with("The Formation has gone dark"), "it goes dark: %s" % g.log[-1].text)

# --- walking the world 0.19 ---

func ready_to_walk(s: int, stage := 5, hard := 1) -> Dictionary:
	var g := staffed(s, 8, stage)
	g.hard = hard
	g.goal = 10
	g.time = 40 * Data.DAY
	for k: String in ["next_event", "next_raid", "next_thief", "next_dawn", "next_realm"]: g[k] = g.time + 9999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 100
	g.stock.rice = 900
	for d: Dictionary in g.disciples:
		d.hp = Person.max_hp(d)
		d.downed = false
	return g

func first_four(g: Dictionary) -> Array: return g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id)

## Walks out, and straight to the place.
func walk_to(g: Dictionary, kind: String) -> Dictionary:
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == kind)[0]
	Roam.set_out(g, first_four(g), s.id, 6, 40)
	var t := Roam.trip(g)
	t.road = false
	g.time = t.at
	Roam.hourly(g, t)
	return s

func roam_fight(g: Dictionary) -> int:
	var n := 0
	while Roam.here(g) and g.raiding and n < 4000:
		Sim.step(g)
		g.fx.clear()
		n += 1
	ok(n < 4000, "every fight on the road ends")
	return n

## Fights a duel to its end, when an answer has led to one.
func fence(g: Dictionary) -> void:
	for i in 40: if g.bout and g.bout.result == "": Cup.act(g, "press")
	g.bout = {}

func settle_event(g: Dictionary) -> void:
	match g.event.id:
		"roam": Events.choose(g, Roam.sensible(g))
		"town": Events.choose(g, Town.sensible(g))
		"upper": Events.choose(g, Upper.sensible(g))
		_:
			var v: Array = Events.view(g).options
			var open_: Array = range(v.size()).filter(func(i: int) -> bool: return v[i][2])
			Events.choose(g, open_[int(g.told.size()) % open_.size()])
	fence(g)

func test_roam_journeys() -> void:
	for s in (range(int(OS.get_environment("SEED")), int(OS.get_environment("SEED")) + 1) if OS.has_environment("SEED") else range(6)):
		var g := ready_to_walk(100 + s, 3 + s % 5, s % 3)
		var to: Array = g.region.sites.filter(func(x: Dictionary) -> bool: return x.known)
		var people: int = Person.everyone(g).size()
		var stock: Dictionary = g.stock.duplicate()
		ok(Roam.set_out(g, first_four(g), to[s % to.size()].id, 4, 20), "they set out")
		var tally := {"fights": 0, "lost": 0, "places": 0, "tales": 0}
		var n := 0
		var was := -5
		while Roam.on(g) and n < 40000:
			n += 1
			if g.event:
				settle_event(g)
				continue
			if Roam.here(g):
				if g.roam.site != was:
					was = g.roam.site
					tally.places += 1
				if g.raiding:
					tally.fights += 1
					roam_fight(g)
					continue
				Roam.wander(g)
			else:
				if OS.has_environment("LOG") and was != -5: print("  leaves ", was, " day ", g.time / 480.0, " till ", Roam.trip(g).get("at", 0) / 480.0, " purse ", Roam.trip(g).get("loot", {}), " packs ", g.roam.get("packs", 0))
				was = -5
			tally.lost = g.roam.lost if Roam.on(g) else tally.lost
			Sim.step(g)
			g.fx.clear()
		if Roam.on(g) and OS.has_environment("LOG"): print("STUCK ", g.event, g.trib, g.bout, " en ", g.enemies.size(), " lost ", g.lost, " trip ", Roam.trip(g).get("stage", "none"), " ", Roam.trip(g).get("at", 0), " now ", g.time, " party ", Roam.trip(g).get("party", []).size(), " home ", g.disciples.size(), " away ", War.on(g), " next ", g.roam.next, g.log.slice(-6).map(func(l: Dictionary) -> String: return l.text))
		ok(not Roam.on(g) and not War.on(g), "seed %d comes home (%s)" % [s, n])
		ok(g.walks == 1 or Person.everyone(g).size() < people, "and it counts")
		if OS.has_environment("LOG"): print("ROAM ", s, " steps ", n, " days ", (g.time - 40 * Data.DAY) / Data.DAY, " ", tally, " people ", people, ">", Person.everyone(g).size(), " gain ", g.stock.keys().map(func(k: String) -> int: return g.stock[k] - stock[k]), " told ", g.told.size(), " herm ", g.hermits.map(func(h: Dictionary) -> int: return h.trust))

func test_lands_can_be_walked() -> void:
	for s in 10:
		var g := game(500 + s)
		var seen := {}
		var line := [-1]
		while line:
			var id: int = line.pop_back()
			for to: int in Lands.roads(g, id):
				if to >= 0: ok(Lands.roads(g, to).has(id), "a road that goes there comes back")
				if to < 0 or seen.has(to): continue
				seen[to] = true
				line.append(to)
		eq(seen.size(), g.region.sites.size(), "every place can be walked to")
		# Every place in the first worlds, and the old ones in the rest.
		for x: Dictionary in g.region.sites.slice(0, 999 if s < 3 else 23):
			var land := Lands.ground(g, x.id)
			eq(land.terrain, Lands.ground(g, x.id).terrain, "the ground is the same every time")
			var ways := Lands.exits(g, x.id)
			ok(ways.size() > 0, "a place has a way out")
			for to: int in ways: ok(World.reachable(land, ways[to].x, ways[to].y), "%s: the road to %d can be walked" % [Lands.biome(x), to])
			if Lands.peak(x): ok(World.reachable(land, land.post.x, land.post.y), "one can read the board")
			elif Lands.biome(x) == "town": ok(World.reachable(land, 18, 17), "the square is open")

func test_roam_setting_out_and_coming_home() -> void:
	var g := ready_to_walk(3)
	eq(Roam.problem(g, []), "Choose who walks with you", "nobody chosen")
	ok(Roam.problem(g, g.disciples.map(func(d: Dictionary) -> int: return d.id)) != "", "not everybody")
	ok(Roam.problem(g, first_four(g), 8, 500) != "", "not more stones than there are")
	var rice: int = g.stock.rice
	var to: int = Lands.roads(g, -1).filter(func(id: int) -> bool: return id >= 0)[0]
	var stays: Dictionary = g.disciples[6]
	ok(Roam.set_out(g, first_four(g), to, 3, 20, stays.id), "out they go")
	eq(rice - g.stock.rice, 4 * 3 * Roam.PACK, "food is packed")
	eq(Roam.purse(g), 20, "and stones")
	eq(g.roam.deputy, stays.id, "the chosen one keeps the seal")
	eq(g.disciples.size(), 4, "four at home")
	ok(not Roam.set_out(g, [g.disciples[0].id], to, 0, 0), "one journey at a time")
	Roam.trip(g).road = false
	# A question comes up at home: the deputy answers and writes.
	g.event = {"id": "rain", "who": g.disciples[0].id}
	for i in 60: Sim.step(g)
	ok(g.event.is_empty() or not Roam.ordinary(g), "the deputy answers")
	if g.roam.letters: ok(g.roam.letters[0].did != "", "and says what they did")
	g.event = {}
	g.time = Roam.trip(g).at
	Roam.hourly(g, Roam.trip(g))
	ok(Roam.walking(g), "they have arrived")
	eq(Person.folk(g).size(), 4, "the four stand here, and the master with them")
	eq(g.away.disciples.size(), 4, "and four are at home")
	var saved: Dictionary = str_to_var(var_to_str(g))
	ok(Roam.walking(saved), "a save keeps the journey")
	eq(Roam.things(saved).size(), Roam.things(g).size(), "and everything on the ground")
	for i in 100: Sim.step(saved)
	var at: int = g.time
	for i in 300: Sim.step(g)
	eq(g.time, at, "no time goes by while they stand still")
	ok(Roam.leave_for(g, -1), "home")
	for i in 3000:
		if not Roam.here(g): break
		if g.event: settle_event(g)
		elif g.raiding: roam_fight(g)
		else: Sim.step(g)
	if Roam.here(g): Roam.depart(g, -1)
	ok(not Roam.here(g) and g.roam.next == -1, "on the way back")
	for i in 40 * Data.HOUR:
		if not Roam.on(g): break
		if g.event: settle_event(g)
		Sim.step(g)
	ok(not Roam.on(g), "home again")
	eq(g.walks, 1, "one journey more")

func test_roam_each_find() -> void:
	var met := {}
	for s in 14:
		var g := ready_to_walk(700 + s, 5)
		var kinds := ["ruin", "lair", "vale", "vein", "shrine", "rift"]
		walk_to(g, kinds[s % kinds.size()])
		g.event = {}
		for id: int in Roam.things(g).map(func(o: Dictionary) -> int: return o.id):
			var x := Roam.thing(g, id)
			if x.done: continue
			# Every choice, on a copy of the world.
			var here := var_to_str(g)
			Roam._show(g, x)
			Roam.meet(g, x)
			met[x.k] = true
			var n: int = Events.view(g).options.size() if g.event else 0
			for i in n:
				var w: Dictionary = str_to_var(here)
				var y := Roam.thing(w, x.id)
				Roam._show(w, y)
				Roam.meet(w, y)
				if w.event.is_empty(): continue
				var v := Events.view(w)
				ok(v.title != "" and v.text != "", "%s says something" % x.k)
				if i >= v.options.size() or not v.options[i][2]: continue
				Events.choose(w, i)
				var turns := 0
				while (w.event or w.raiding) and turns < 60:
					turns += 1
					if w.event: settle_event(w)
					elif w.raiding: roam_fight(w)
				ok(turns < 60, "%s, choice %d comes to an end" % [x.k, i])
				for k: String in w.stock: ok(w.stock[k] >= 0, "nobody owes %s" % k)
			g = str_to_var(here)
	for k: String in ["way", "herb", "ore", "chest", "cave", "traveller", "shrine", "den", "stele"]: ok(met.has(k), "met: %s" % k)

func test_roam_camp_and_senses() -> void:
	var g := ready_to_walk(9)
	walk_to(g, "vale")
	g.event = {}
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d) * 0.3
	var hid: Array = Roam.things(g).filter(func(x: Dictionary) -> bool: return not x.seen)
	ok(hid.size() > 0, "not everything is seen from the gate")
	var said := Roam.sense(g)
	ok("feels something" in said, said)
	eq(Roam.things(g).filter(func(x: Dictionary) -> bool: return x.get("told", false)).size(), 1, "one thing is felt")
	eq(Roam.camp_problem(g), "", "a camp is possible")
	var packs: int = g.roam.packs
	Roam.camp(g)
	eq(g.roam.packs, packs - 1, "food is eaten")
	ok(Roam.fit(g) > 0.6, "and everyone mends")
	ok(Roam.camp_problem(g) != "", "nobody sleeps twice")
	if g.raiding: roam_fight(g)
	ok(Roam.night_risk(g) >= 4 and Roam.night_risk(g) <= 45, "the night is never certain")

func test_roam_beaten_come_home() -> void:
	var lost := 0
	for s in 6:
		var g := ready_to_walk(40 + s, 2, 2)
		walk_to(g, "lair")
		g.event = {}
		Roam._brawl(g, "Ash wolf", 6, 3.0, Roam.lead(g).pos + Vector2(3, 0), {"why": "prowl"})
		roam_fight(g)
		ok(not g.lost, "a lost fight on the road is not the end of the sect")
		if Roam.on(g) and g.roam.lost: lost += 1
		for i in 60 * Data.HOUR:
			if not Roam.on(g): break
			if g.event: settle_event(g)
			if Roam.walking(g): Roam.depart(g, -1)
			elif Roam.here(g): roam_fight(g)
			Sim.step(g)
		ok(not Roam.on(g), "they get home somehow")
	ok(lost > 3, "such odds are lost: %d" % lost)

func test_hermit_can_be_won_over() -> void:
	var won := 0
	for s in 5:
		var g := ready_to_walk(60 + s, 5)
		eq(g.hermits.size(), 4, "four of them")
		var h: Dictionary = g.hermits[s % 4]
		Region.site(g, h.site).known = true
		for visit in 9:
			if h.state == "gone": break
			if not Roam.on(g): Roam.set_out(g, first_four(g) if g.disciples.size() > 4 else [g.disciples[0].id], h.site, 4, 0)
			if not Roam.on(g): break
			Roam.trip(g).road = false
			g.time = maxi(Roam.trip(g).at, h.at)
			Roam.trip(g).at = g.time
			if not Roam.here(g): Roam.enter(g, h.site)
			h = Roam.hermit(g, h.site) if Roam.hermit(g, h.site) else h
			g.event = {}
			for x: Dictionary in Roam.things(g):
				if x.k != "hermit" or x.done: continue
				Roam.meet(g, x)
				break
			for i in 12:
				if g.event.is_empty(): break
				ok(Events.view(g).options.size() > 0, "there is something to say")
				settle_event(g)
			if Roam.here(g): Roam.depart(g, h.site if false else -1)
			g.roam = {}
			for t: Dictionary in g.region.trips:
				for d: Dictionary in t.party: if not g.disciples.has(d): g.disciples.append(d)
			g.region.trips.clear()
		if h.trust >= 3 or h.state == "gone": won += 1
	ok(won >= 3, "patience pays: %d" % won)

func in_town(s: int, stones := 60) -> Dictionary:
	var g := ready_to_walk(s)
	g.stock.spirit = 100 + stones
	Roam.set_out(g, first_four(g), g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0].id, 4, stones)
	Roam.trip(g).road = false
	Roam.enter(g, g.roam.next)
	g.event = {}
	return g

func visit(g: Dictionary, role: String) -> Dictionary:
	for x: Dictionary in Roam.things(g):
		if x.get("role", "") == role or role == "board" and x.k == "board":
			Town.meet(g, x)
			return Town.here(g) if g.event else {}
	return {}

func test_town_has_everything() -> void:
	for s in 8:
		var g := in_town(80 + s)
		for r: String in Town.ROLES: ok(Roam.things(g).any(func(x: Dictionary) -> bool: return x.get("role", "") == r), "there is a %s" % r)
		for x: Dictionary in Roam.things(g):
			ok(World.reachable(g, x.x, x.y) or World.path(g, Roam.lead(g).pos, Vector2i(x.x, x.y)).size() > 0, "%s can be walked to" % x.get("role", x.k))
			ok(Roam.touch(g, x.id), "and touched")
		ok(g.guests.filter(func(u: Dictionary) -> bool: return u.stage == "folk").size() > 2, "people in the street")
		for u: Dictionary in g.guests: if u.stage == "folk": ok(Town.chat(g, u) != "", "they talk")

func test_shops_buy_and_sell() -> void:
	for s in 6:
		var g := in_town(90 + s, 400)
		for r: String in ["store", "herbs", "smith"]:
			var p := visit(g, r)
			ok(p.stock.size() > 1, "%s has something" % r)
			for turn in 9:
				var open_: Array = range(p.stock.size()).filter(func(i: int) -> bool: return Town.buy_problem(g, p, p.stock[i]) == "" and p.stock[i].k not in ["pack", "cure"])
				if open_.is_empty(): break
				var had := Roam.purse(g)
				var cost := Town.price(g, p, p.stock[open_[0]])
				ok(Town.good_name(p.stock[open_[0]]) != "" and Town.good_text(g, p.stock[open_[0]]) != "", "it has a name")
				ok(Town.buy(g, open_[0]), "bought")
				eq(had - Roam.purse(g), cost, "for the price it says")
			g.event = {}
		# Nobody grows rich by carrying the same thing across the street.
		var before := Roam.purse(g)
		for r: String in ["store", "smith", "herbs"]:
			visit(g, r)
			for i in 30: if not Town.sell(g, 0): break
			g.event = {}
		ok(Roam.purse(g) <= 400, "what is bought here does not sell here at a profit: %d, %d" % [before, Roam.purse(g)])

func test_haggling_is_remembered() -> void:
	var won := 0
	var shut := 0
	for s in 24:
		var g := in_town(120 + s)
		var p := visit(g, "store")
		var was: float = p.regard
		var full := Town.price(g, p, {"price": 100.0})
		if Town.haggle(g, s % 3):
			won += 1
			ok(Town.price(g, p, {"price": 100.0}) < full, "cheaper today")
		else: ok(p.regard < was, "they mind")
		if p.shut > g.time: shut += 1
		if g.event: ok(not Town.haggle(g, 0), "once a day")
		p.regard = 60.0
		ok(Town.rate(p) < 0.9, "friends pay less")
		p.regard = -39.0
		ok(Town.rate(p) > 1.05, "and others more")
	ok(won > 4 and won < 20, "sometimes it works: %d" % won)
	ok(shut > 0, "and sometimes the door closes")

func test_inn_auction_and_board() -> void:
	var sold := 0
	var done := 0
	for s in 10:
		var g := in_town(200 + s, 90)
		var here_: Dictionary = Town.at(g)
		for k: String in ["bed", "listen", "round", "pack", "hire", "pupil", "wait"]:
			visit(g, "inn")
			var all := Town.options(g)
			for o: Array in all: if o[0] == k and o[3]: Town.act(g, k)
			ok(g.event.get("said", "x") != "", "the inn answers")
			g.event = {}
		ok(Roam.purse(g) >= 0, "nobody drinks on credit")
		here_.sale.at = g.time
		Town._lots(g, Roam.place(g), here_)
		visit(g, "sale")
		var bids := 0
		while g.event and bids < 80:
			bids += 1
			ok(Events.view(g).options.size() > 1, "one can bid or not")
			var had: int = Roam.trip(g).finds.size()
			Events.choose(g, Town.sensible(g))
			if Roam.trip(g).finds.size() > had: sold += 1
		ok(bids < 80, "an auction ends")
		ok(Roam.purse(g) >= 0, "and nobody pays what they have not got")
		visit(g, "board")
		var n: int = here_.jobs.size()
		ok(n > 0, "there is work")
		for i in n:
			if g.event and Events.view(g).options[mini(i, n - 1)][2]: Events.choose(g, i)
		g.event = {}
		for j: Dictionary in Town.taken(g):
			ok(Town.job_title(g, j) != "", "it has a title")
			if j.kind == "letter":
				var had := Roam.purse(g)
				Roam.depart(g, j.to)
				Roam.trip(g).road = false
				Roam.enter(g, j.to)
				eq(j.state, "done", "a letter arrives with whoever carries it")
				eq(Roam.purse(g), had + j.pay, "and is paid")
				done += 1
				break
			if j.kind == "lost":
				Roam.depart(g, j.to)
				Roam.trip(g).road = false
				Roam.enter(g, j.to)
				ok(Roam.things(g).any(func(x: Dictionary) -> bool: return x.k == "lost" and not x.done), "whoever is looked for is there")
				done += 1
				break
	ok(sold > 0, "something was bought: %d" % sold)
	ok(done > 2, "errands: %d" % done)

func court(s: int, n := 8) -> Dictionary:
	var g := ready_to_walk(s, 4)
	put(g, "outer")
	put(g, "garden")
	for d: Dictionary in g.disciples: for j: String in d.prio: d.prio[j] = 0
	Outer.join(g, n)
	return g

func test_outer_court_works() -> void:
	var g := court(5, 3)
	eq(g.outer.n, 3, "three came")
	eq(Outer.idle(g), 0, "and were put to work")
	eq(Outer.join(g, 99), 5, "eight beds to a court")
	for j: String in Outer.JOBS: while Outer.set_job(g, j, -1): pass
	eq(Outer.idle(g), 8, "all idle")
	ok(not Outer.set_job(g, "farm", -1), "never fewer than nobody")
	for i in 8: ok(Outer.set_job(g, "wood", 1), "to the woods")
	ok(not Outer.set_job(g, "farm", 1), "never more than there are")
	g.stock.wood = 0
	g.stock.rice = 200
	for i in 48:
		g.time += Data.HOUR
		Outer.hourly(g)
	ok(g.outer.made.get("wood", 0) > 20, "timber: %s" % g.outer.made)
	ok(g.stock.rice < 200 and g.stock.rice > 175, "they eat: %d" % g.stock.rice)
	g.stock.wood = 500
	var made: int = g.outer.made.wood
	for i in 24:
		g.time += Data.HOUR
		Outer.hourly(g)
	eq(g.outer.made.wood, made, "full stores need no more")
	Outer.leave(g, 5)
	eq(g.outer.n, 3, "three stay")
	eq(Outer.idle(g), 0, "and nobody is counted twice")

func test_outer_mood_and_strike() -> void:
	var g := court(6)
	g.stock.rice = 900
	g.outer.pay = 2
	g.outer.head = g.disciples[0].id
	for i in 24 * 4:
		g.time += Data.HOUR
		Outer.hourly(g)
	var happy: float = g.outer.mood
	var quick := Outer.pace(g)
	g.outer.pay = 0
	g.outer.head = -1
	g.stock.rice = 0
	g.stock.meals = 0
	for i in 24 * 4:
		g.time += Data.HOUR
		Outer.hourly(g)
	ok(g.outer.mood < happy - 25, "hunger tells: %.0f, %.0f" % [happy, g.outer.mood])
	ok(Outer.pace(g) < quick, "and slows the work")
	g.event = {"id": "outer", "mode": "strike"}
	for o: Array in Events.view(g).options: ok(o[0] != "", "there is an answer")
	for i in Events.view(g).options.size():
		var w: Dictionary = str_to_var(var_to_str(g))
		w.stock.spirit = 50
		w.stock.rice = 50
		if Events.view(w).options[i][2]: Events.choose(w, i)
		ok(w.stock.spirit >= 0 and w.outer.n >= 0, "answer %d can be lived with" % i)

func test_outer_talent_and_calls() -> void:
	var g := court(7, 4)
	eq(Outer.call_problem(g), "", "a crier can go")
	ok(Outer.call_for(g), "and goes")
	ok(Outer.call_problem(g) != "", "once")
	g.time += Data.DAY + 1
	Outer.hourly(g)
	ok(g.outer.n > 4, "people come: %d" % g.outer.n)
	var saw := 0
	for s in 30:
		var w := court(300 + s, 8)
		w.goal = 20
		for i in 30:
			w.time += Data.DAY
			w.stock.rice = 200
			w.stock.spirit = 50
			w.event = {}
			Outer.daily(w)
			if not w.event: continue
			if w.event.mode == "talent":
				saw += 1
				var folk: int = w.disciples.size()
				var hands: int = w.outer.n
				ok(Events.view(w).text != "", "they are described")
				Events.choose(w, 0)
				ok(w.disciples.size() + w.outer.n >= folk + hands - 1, "nobody is lost")
				break
			else: Events.choose(w, 0)
	ok(saw > 10 and saw <= 30, "talent shows now and then: %d" % saw)

func test_old_saves_get_a_world_to_walk() -> void:
	var g := game(11)
	for k: String in ["roam", "lands", "walks", "hermits", "towns", "outer"]: g.erase(k)
	Sim.upgrade(g)
	eq(g.hermits.size(), 4, "hermits hide")
	eq(g.outer.n, 0, "no hands yet")
	ok(g.roam.is_empty() and g.towns.is_empty(), "and nobody is on the road")

# --- the long scroll ---

const SCROLL_DO := ["stones", "rice", "wood", "stone", "herbs", "clue", "hear", "heart", "seal", "foe", "mood", "loyal", "insight", "demon", "fame", "chart", "hurt", "flag", "pct"]

## Turns the pages without waiting for the days in between. `pick` answers an event with a number. Stops at the last gate.
func _pages(g: Dictionary, pick: Callable, most := 400) -> void:
	for _i in most:
		if g.story.ending or g.event.get("beat", "") == "last": return
		if g.event:
			var opts: Array = Events.view(g).options
			for o: Array in opts: ok(o[0] != "" and not o[0].contains("%s") and not o[1].contains("%s") and not o[1].contains("%d"), "a choice reads well: %s / %s" % [o[0], o[1]])
			ok(not Events.view(g).text.contains("%"), "a page reads well: %s" % Events.view(g).text)
			var i: int = pick.call(g, opts)
			if not opts[i][2]: i = range(opts.size()).filter(func(k: int) -> bool: return opts[k][2])[0]
			Events.choose(g, i)
			continue
		if g.story.march:
			g.story.march.led = true
			g.battle.held = "sword"
			Story.fell(g)
			Story.after(g, true)
		g.raid_warned = false
		g.next_raid = g.time + 9 * Data.DAY
		g.time = maxi(g.time + Data.HOUR, g.story.next)
		g.goal = 20
		Story.hourly(g)

func test_story_words() -> void:
	var sets := {}
	for k: String in Scroll.FOES:
		var f: Dictionary = Scroll.FOES[k]
		eq(f.marks.size(), 4, "%s has four marks" % k)
		var key: Array = f.marks.duplicate()
		key.sort()
		ok(not sets.has(str(key)), "%s cannot be taken for another once everything is known" % k)
		sets[str(key)] = k
		for m: String in f.marks: ok(Scroll.MARKS.has(m), "mark %s exists" % m)
		for a: String in f.acts: ok(Scroll.ACTS.has(a), "act %s exists" % a)
		ok(Battle.FORMS.has(f.form) and f.el in Data.ELS, "%s can fight" % k)
	var flags := {}
	for k: String in Scroll.SCENES:
		var v: Dictionary = Scroll.SCENES[k]
		for side: Dictionary in [v] + ([v.bad] if v.has("bad") else []):
			eq(side.options.size(), 3, "%s offers three ways" % k)
			for o: Dictionary in side.options:
				for part: Dictionary in [o.do, o.get("fail", {})]: for x: String in part: ok(x in SCROLL_DO, "%s: %s means something" % [k, x])
				eq(o.do.has("pct"), o.has("fail"), "%s: a gamble can go wrong" % k)
				if o.do.has("flag"): flags[o.do.flag] = v.ch
	for k: String in Scroll.SCENES:
		var need: String = Scroll.SCENES[k].get("need", "letter")
		ok(need == "letter" or flags.get(need, 9) < Scroll.SCENES[k].ch, "%s can come back" % k)
	for ch in range(1, 5): ok(Scroll.SCENES.values().filter(func(v: Dictionary) -> bool: return v.ch == ch and not v.has("need")).size() >= Story.BEATS[ch], "chapter %d never runs dry" % ch)
	for k: String in Scroll.FATES: ok(not Fate.text({"id": k, "great": true}).contains("%d"), "card %s reads well" % k)

func test_story_off() -> void:
	var g := staffed(5, 5, 3)
	g.next_event = g.time + 99 * Data.DAY
	run_to(g, 5)
	ok(not Story.on(g), "there is no story unless it is asked for")
	ok(g.event.get("id", "") != "story", "and nothing of it ever comes up")
	var old := game(3)
	old.erase("story")
	Sim.upgrade(old)
	ok(not Story.on(old) and not Story.open(old), "an older sect goes on without one")

func test_story_chapters() -> void:
	var told := {}
	for s in 7:
		var foe: String = Scroll.FOES.keys()[s]
		var g := staffed(20 + s, 6, 5)
		Story.begin(g, "plain", ["fight"] if foe == "echo" else [], {"master": "Old Name", "look": 77} if foe == "echo" else {}, foe)
		g.stock.spirit = 200
		_pages(g, func(_g: Dictionary, opts: Array) -> int: return Rng.i(g, 0, mini(2, opts.size() - 1)))
		eq(g.event.get("beat", ""), "last", "%s comes to the gate" % foe)
		eq(g.story.chapter, 5, "after five chapters")
		eq(g.story.fates.size(), 4, "with four cards of fate in our hands")
		ok(g.story.known, "and everybody knows who it is")
		eq(g.story.beaten, 2, "they were beaten twice on the way")
		if foe == "echo": eq(g.story.name, "Old Name", "the former master has the name of the last one")
		told[str(g.story.seen)] = true
		ok(Events.view(g).options.size() == 4, "four ways are laid out at the end")
	eq(told.size(), 7, "no two games tell the same story")
	# A sect with its golden core is not kept waiting for goals it never cared for.
	var g := staffed(33, 6, 5)
	Story.begin(g)
	g.goal = 0
	g.story.chapter = 4
	g.story.beats = Story.BEATS[4]
	g.story.closed = true
	g.story.known = true
	g.story.next = g.time
	g.next_raid = g.time + 9 * Data.DAY
	Story.hourly(g)
	eq(g.story.chapter, 4, "without a core the last chapter waits")
	g.won = true
	Story.hourly(g)
	eq(g.story.chapter, 5, "with one it opens, whatever the goals say")

func test_story_endings() -> void:
	for i in 5:
		var g := staffed(40 + i, 6, 5)
		Story.begin(g)
		g.stock.spirit = 400
		_pages(g, func(_g: Dictionary, _o: Array) -> int: return 0)
		var n := Person.everyone(g).size()
		g.story.heart = 14
		g.story.seal = 14
		g.stock.spirit = 100
		if i == 3:
			Admission.season(g.disciples[0], 7)
			g.disciples[0].core = "gold"
		var open_: Array = Events.view(g).options
		ok(open_[3][2] == (i == 3), "only a golden core can rise")
		match i:
			0, 4:
				Events.choose(g, 0)
				ok(g.story.march.final, "they come with everything")
				Sim.step(g)
				ok(g.raid_warned, "and the scouts know it at once")
				g.next_raid = g.time
				Combat.step(g)
				var head: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.get("story", false))
				eq(head.size(), 1, "one of them walks in front")
				ok(Story.final(g) and head[0].hp > strength_of(g) * 1.4, "and is stronger than the rest")
				if i == 0:
					for e: Dictionary in g.enemies.duplicate(): Combat._hit_enemy(g, e, 1e6, g.disciples[0])
					Combat.step(g)
				else: Combat._rob(g)
			1, 2: while not g.story.ending:
				if g.event.is_empty(): g.event = {"id": "story", "beat": "last"}
				g.stock.spirit = 100
				g.story.march = {}
				Events.choose(g, i)
			3: Events.choose(g, 3)
		var want: String = ["fight", "friend", "seal", "ascend", "fall"][i]
		eq(g.story.ending, want, "the story ends: %s" % want)
		eq(g.story.march, {}, "nobody is on the way any more")
		if i == 1: ok(Person.everyone(g).any(func(d: Dictionary) -> bool: return d.name == g.story.name), "the enemy has moved in")
		if i == 3: ok(g.risen == 1 and Person.everyone(g).size() == n - 1 and Story.weight(g) > 1.0, "one rose, and the world is harder")
		g.event = {}
		for _d in 40:
			g.time += Data.DAY
			Story.hourly(g)
			Story.daily(g)
		eq(g.event, {}, "nothing follows after the end")

func strength_of(g: Dictionary) -> float: return Combat.strength(g)[0]

func test_story_clues() -> void:
	var right := 0
	var hearsay := [0, 0]
	for s in 60:
		var g := staffed(100 + s, 4, 2)
		Story.begin(g)
		g.story.chapter = 1
		ok(Story.name_problem(g) != "", "nobody is accused out of nothing")
		eq(Story.left(g).size(), 6, "six people it might be")
		for _i in 2: Story._hear(g)
		for c: Dictionary in g.story.clues: hearsay[int(c.mark in Story.foe(g).marks)] += 1
		eq(Story.left(g).size(), 6, "hearsay clears nobody")
		for _i in 4: Story._clue(g)
		eq(Story.left(g), [g.story.foe], "four marks leave one name")
		eq(Story.sure(g).size(), 4, "and they are the right marks")
		var wrong: String = Story.suspects(g).filter(func(k: String) -> bool: return k != g.story.foe)[0]
		var might: float = g.story.foe_might
		ok(not Story.accuse(g, wrong) and g.story.foe_might > might, "a wrong name helps them")
		ok(not Story.accuse(g, g.story.foe), "and nobody listens for some days")
		g.time += 5 * Data.DAY
		might = g.story.foe_might
		if Story.accuse(g, g.story.foe): right += 1
		ok(g.story.known and g.story.foe_might < might and g.story.heart == 1, "the right one sets them back")
		eq(g.event.get("beat", ""), "told", "and they answer")
	eq(right, 60, "every enemy can be named")
	ok(hearsay[1] > hearsay[0] * 1.5 and hearsay[0] > 10, "hearsay is right more often than not %s" % [hearsay])

func test_story_acts() -> void:
	var caught := 0
	for k: String in Scroll.ACTS:
		var seen := [false, false]
		for s in 60:
			var g := staffed(200 + s, 6, 3)
			Story.begin(g)
			g.story.chapter = 2
			g.stock.spirit = 40
			g.stock.rice = 60
			Story.watch(g, Scroll.ACTS[k].at)
			if s % 2: Story.watch(g, "land" if Scroll.ACTS[k].at != "land" else "stores")
			g.story.clues = []
			Story._act(g)
			if g.story.acts.is_empty(): continue
			var a: Dictionary = g.story.acts[0]
			ok(not a.text.contains("%s") and not a.text.contains("%%"), "what happened reads well: %s" % a.text)
			if a.kind != k: continue
			seen[int(a.foiled)] = true
			eq(a.foiled, Scroll.ACTS[k].at == g.story.watch, "whoever is watched for is caught")
			if a.foiled:
				caught += 1
				eq(g.story.clues.filter(func(c: Dictionary) -> bool: return c.sure).size(), 1, "and leaves a clue")
			elif k == "steal": ok(g.stock.spirit < 40, "stones are gone")
			elif k == "poison": ok(g.stock.rice < 60, "rice is gone")
			elif k == "sap": ok(Story.sapped(g) and Cultivation.qi_reasons(g, g.disciples[0], {}).any(func(r: Array) -> bool: return r[0] == "Pegs in the ley line"), "the mountain breathes less")
		ok(seen[0] and seen[1], "%s can happen, and can be caught" % k)
	var g := staffed(9, 4, 2)
	Story.begin(g)
	eq(Story.hunch(g).values().reduce(func(a: int, b: int) -> int: return a + b, 0) / 10, 10, "where they may strike adds up")

func test_story_learns() -> void:
	var g := staffed(12, 6, 4)
	Story.begin(g)
	g.story.chapter = 2
	g.story.march = {"final": false, "led": true, "fell": false, "at": 0}
	g.battle.held = "sword"
	Story.after(g, true)
	eq(g.story.learnt.form, "sword", "they remember what beat them")
	g.hard = 1
	Story._march(g, false)
	eq(Story.form(g, "sword"), Battle.answer("sword"), "and come with the answer to it")
	Battle.prepare(g)
	eq(g.battle.foe.form, Battle.answer("sword"), "in the field as well")
	g.next_raid = g.time
	Combat.step(g)
	var e: Dictionary = g.enemies.filter(func(x: Dictionary) -> bool: return x.get("story", false))[0]
	eq(e.name, "The one in the mask", "nobody knows them yet")
	if g.story.learnt.el: ok(Elements.edge(g.story.learnt.el, e.el) < 1.0, "dressed against our blows")
	Combat._hit_enemy(g, e, 1e6, g.disciples[0])
	ok(g.story.ending == "" and g.cell.is_empty(), "they are neither dead nor taken")
	# A raid of beasts gets in first: they set out again.
	Story._march(g, false)
	g.enemies = []
	g.raiding = false
	g.event = {}
	g.raid_kind = "beast"
	g.next_raid = g.time + 9 * Data.DAY
	g.time += 3 * Data.DAY
	Story.hourly(g)
	ok(g.raid_kind == "rival" and g.next_raid - g.time < 2 * Data.DAY, "they are still on their way")
	# A battle that ends some other way does not leave the story waiting.
	g.story.march = {"final": true, "led": true, "fell": false, "at": g.time}
	g.raiding = false
	g.raid_warned = false
	g.event = {}
	Story.hourly(g)
	ok(g.story.march.is_empty() and g.story.ending == "", "nobody won, and they will be back")

func test_story_fates() -> void:
	var g := staffed(31, 5, 3)
	Story.begin(g, "plain", ["fall", "seal", "ascend", "friend", "fight"], {"master": "A", "look": 1, "foe": "elder"})
	ok(g.story.foe != "elder", "not the same enemy twice running")
	for k: String in Scroll.FATES:
		var before := g.duplicate(true)
		Fate.take(before, {"id": k, "great": Scroll.FATES[k].bright})
		eq(Fate.held(before).size(), 1, "%s is held" % k)
		before.time += Data.DAY
		Sim.upgrade(before)
		Fate.daily(before)
		for d: Dictionary in before.disciples: Fate.demon(before, d)
	var d: Dictionary = g.disciples[0]
	var plain: Array = [Cultivation.qi_rate(g, d, {}), Cultivation.odds(g, d, false).chance, Brain._pace(g, d, "craft")]
	for k: String in ["rivers", "doors", "hands", "debt", "ashes", "still"]: Fate.take(g, {"id": k, "great": false})
	ok(Cultivation.qi_rate(g, d, {}) > plain[0] and Cultivation.odds(g, d, false).chance > plain[1] and Brain._pace(g, d, "craft") > plain[2], "fate can be felt")
	var had: int = g.stock.spirit
	Fate.daily(g)
	eq(g.stock.spirit, had - 2, "a debt is paid every morning")
	g.stock.spirit = 0
	Fate.daily(g)
	eq(g.stock.spirit, 0, "as long as there is something to pay with")
	g.story.chapter = 2
	ok(Fate.spares(g, d) and not Fate.spares(g, d), "the ashes save one in a chapter")
	g.story.chapter = 3
	ok(Fate.spares(g, d), "and another in the next")
	d.demon = 90.0
	Fate.demon(g, d)
	eq(d.demon, 50.0, "still water")
	for _i in 40:
		var cards := Fate.deal(g)
		eq(cards.size(), 3, "three cards")
		ok(cards.all(func(c: Dictionary) -> bool: return not Fate.held(g).any(func(x: Dictionary) -> bool: return x.id == c.id)), "none we have")
		ok(cards.filter(func(c: Dictionary) -> bool: return Scroll.FATES[c.id].price > 0).size() <= 1, "one with a price at most")
	var shut := staffed(32, 3)
	Story.begin(shut)
	for _i in 40: ok(Fate.deal(shut).all(func(c: Dictionary) -> bool: return Scroll.FATES[c.id].lock == ""), "some cards wait for another life")

func test_story_cycle() -> void:
	var was := Cycle.path
	Cycle.path = "user://cycle_test.save"
	DirAccess.remove_absolute(Cycle.path)
	eq(Cycle.open(), [], "the first life opens nothing")
	var g := staffed(3, 4, 3)
	Story.begin(g)
	Story.finish(g, "fall")
	ok(Cycle.record(g) and not Cycle.record(g), "an ending is written down once")
	Cycle._read = ""
	eq(Cycle.open(), ["fall"], "and read again")
	eq(Cycle.book().last.sect, g.sect, "with the name of the sect")
	var f := FileAccess.open(Cycle.path, FileAccess.WRITE)
	f.store_string("not a book at all, only words")
	f.close()
	Cycle._read = ""
	eq(Cycle.open(), [], "a spoiled book is an empty one")
	DirAccess.remove_absolute(Cycle.path)
	Cycle.path = was
	Cycle._read = ""
	for k: String in Scroll.STARTS:
		var n := game(8)
		var had: int = n.disciples.size()
		var purse: int = n.stock.spirit
		Story.begin(n, k)
		match k:
			"ashes": ok(n.disciples[0].stage == 2 and n.disciples[0].insight == 40, "someone remembers")
			"pupil": ok(n.disciples.size() == had + 1 and n.disciples[-1].loyal >= 80, "a fourth")
			"five": eq(Fate.deal(n).size(), 5, "five cards")
			"above":
				eq(n.stock.spirit, purse + 10, "a gift from above")
				n.time = n.story.next
				Story.hourly(n)
				eq(n.event.get("beat", ""), "fate", "and a card at once")
				Events.choose(n, 0)
				ok(n.story.fates.size() == 1 and n.story.chapter == 0, "before the first chapter")

func test_story_kept() -> void:
	var g := staffed(77, 5, 4)
	Story.begin(g)
	_pages(g, func(_g: Dictionary, o: Array) -> int: return mini(1, o.size() - 1), 25)
	var path := "user://story_test.save"
	ok(SaveGame.store(g, path), "a story is saved")
	var back := SaveGame.load_game(path)
	eq(back.story, g.story, "and comes back as it was")
	eq(back.event, g.event, "at the same page")
	DirAccess.remove_absolute(path)
	# The last disciple becoming the master is not the end of the sect; everyone being gone is.
	g.event = {}
	for d: Dictionary in g.disciples.duplicate(): Person.remove(g, d, false)
	ok(g.story.ending == "", "nobody has said so yet")
	Sim.step(g)
	eq(g.story.ending, "fall", "an empty mountain is an ending")

func _words(v: Variant, key: String, out: Array) -> void:
	if v is Dictionary: for k: Variant in v: _words(v[k], str(k), out)
	elif v is Array: for x: Variant in v: _words(x, key, out)
	elif v is String and key in ["name", "names", "text", "label", "said", "lost", "clue", "alt", "who", "reveal", "heart", "fight", "friend", "seal", "ascend", "fall", "done", "caught", "how", "gift"]: out.append(v)

func test_story_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]{2}|(?<!\\d)%")
	# The master's children have the master's house name, and friends use the given one.
	for full: String in Master.NAMES:
		for w: String in full.split(" "): ok(latin.search(Zh.of(w)) == null, "%s has its Chinese" % w)
		ok(Zh.of(full).ends_with(Zh.of(full.get_slice(" ", 1))), "%s is one name" % full)
	var long := "Lanzhi, Minglu, Zhiyao, Haoran and Kesong lie in the grass below the Drowned Bell. We have the edge. The scouts say they are watching the main stair most closely, and are 70% sure of it.\nIn the yard they drill the Tortoise Formation 玄武阵.\nThey have not forgotten how we came the last time."
	ok(latin.search(Zh.of(long)) == null, "a long report is read to its end: " + Zh.of(long))
	var n := 0
	for book: Variant in [Scroll.CHAPTERS, Scroll.MARKS, Scroll.FOES, Scroll.ACTS, Scroll.WATCH, Scroll.SCENES, Scroll.HEART, Scroll.FATES, Scroll.ENDS, Scroll.STARTS]:
		var out := []
		_words(book, "", out)
		for t: String in out:
			var said := t.replace("%s", "Xueyi").replace("%d%%", "12%").replace("%d", "12").replace("%%", "%")
			var zh := Zh.of(said)
			n += 1
			ok(latin.search(zh) == null and zh != "", "said in Chinese: %s => %s" % [said, zh])
	ok(n > 400, "all of it (%d)" % n)
	var g := staffed(5, 6, 4)
	Story.begin(g)
	g.stock.spirit = 100
	for _i in 60:
		var t: String = ""
		if g.event:
			var v := Events.view(g)
			t = "\n".join([v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0] + "\n" + o[1]))
			for line: String in t.split("\n", false): ok(latin.search(Zh.of(line).replace("%", "")) == null, "read in Chinese: %s => %s" % [line, Zh.of(line)])
		_pages(g, func(_g: Dictionary, o: Array) -> int: return Rng.i(g, 0, mini(2, o.size() - 1)), 1)
	Zh.turn(false)

func test_guard() -> void:
	Guard.path = "user://trail_test.txt"
	Guard.logs = "user://no_logs"
	DirAccess.remove_absolute(Guard.path)
	Guard.begin()
	ok(not Guard.crashed and not Guard.careful, "the first start is an ordinary one")
	Guard.mark("page people")
	Guard.begin("A phone")
	ok(Guard.crashed and Guard.careful and Guard.times == 1, "one that never said goodbye is noticed")
	ok(Guard.report.contains("page people") and Guard.report.contains("A phone"), "and tells where it was")
	eq(Guard.full_report(), Guard.report, "away from Android there is nothing to add")
	eq(Guard.end_line(5, 11, 512, "crash\nin audio"), "Android: a crash in native code, status 11, 512 MB, crash in audio", "why Android says it ended")
	eq(Guard.end_line(99, 0, 0, "<null>"), "Android: reason 99, status 0, 0 MB", "even for a reason we do not know")
	Guard.begin()
	eq(Guard.times, 2, "twice in a row")
	for bye: String in ["away", "closed"]:
		Guard.mark(bye)
		Guard.begin()
		ok(not Guard.crashed and Guard.times == 0 and Guard.report == "", "%s is not a crash" % bye)
	var f := FileAccess.open(Guard.path, FileAccess.WRITE)
	f.store_string("crashes 0\n1 start\n4000 page world\n")
	f.close()
	Guard.begin()
	ok(Guard.crashed and not Guard.careful, "after an hour of play the next start leaves nothing out")
	Guard.begin()
	ok(Guard.careful, "but a second time it does")
	f = FileAccess.open(Guard.path, FileAccess.WRITE)
	f.store_buffer(PackedByteArray([255, 0, 7, 10, 200]))
	f.close()
	Guard.begin()
	ok(Guard.crashed, "a spoiled trail does no harm")
	var g := game()
	g.enemies = [{}, {}]
	Guard.beat(g)
	g.enemies = []
	Guard.beat(g)
	ok("fight of %d" % (g.disciples.size() + 2) in Guard.so_far(), "a fight is measured: %s" % Guard.so_far())
	Guard.mark("closed")

## Every label is first laid out in the engine's font. If that looks for Chinese in the system, each page opens 2 to 4 times slower.
func test_engine_font_does_not_search() -> void:
	ThemeDB.fallback_font.set("allow_system_fallback", true)
	Look.theme()
	for f: Font in [ThemeDB.fallback_font, ThemeDB.get_default_theme().default_font]: ok(not f.get("allow_system_fallback"), "the engine's own font does not search the phone for Chinese")

## The stores can be lent to everyone at once, for a purpose, and collected again. Nobody loses anything of their own.
func test_outfit() -> void:
	var g := game(8)
	var sword := Items.make(g, "weapon", "sword", 3)
	var flute := Items.make(g, "weapon", "flute", 1)
	var own := Items.make(g, "weapon", "spear", 0)
	Items.receive(g, g.disciples[0], own)
	g.vault.append_array([sword, flute, Items.make(g, "armor", "mail", 2), Items.make(g, "charm", "mirror", 2)])
	var all: int = g.vault.size() + 1
	var count := func() -> int: return g.vault.size() + g.disciples.reduce(func(v: int, d: Dictionary) -> int: return v + d.gear.size() + d.bag.size(), 0)
	ok(Items.outfit(g, "battle") >= 2, "battle gear is lent out")
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.gear.get("weapon", {}) == sword) and sword.loan, "the best sword among it")
	eq(count.call(), all, "nothing is lost")
	Items.outfit(g, "quiet")
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.gear.get("charm", {}).get("kind", d.gear.get("charm", {}).get("shape", "")) == "mirror"), "a mirror for those who sit")
	eq(count.call(), all, "still nothing is lost")
	Items.outfit(g)
	ok(g.vault.size() == all - 1 and g.disciples[0].gear.weapon == own, "all of it comes back, and their own spear is in their hand")

func test_call_all() -> void:
	var g := game(8)
	Person.set_focus(g.disciples[1], "alchemy")
	var was: Array = g.disciples.map(func(d: Dictionary) -> Array: return [d.focus, d.prio.duplicate()])
	Steward.call_all(g, "arms")
	ok(Person.folk(g).all(func(d: Dictionary) -> bool: return d.focus == "guard"), "to arms")
	Steward.call_all(g, "doors")
	ok(Person.folk(g).all(func(d: Dictionary) -> bool: return d.focus == "cultivate"), "closed doors")
	Steward.call_all(g, "")
	eq(g.disciples.map(func(d: Dictionary) -> Array: return [d.focus, d.prio]), was, "and back to what each was doing")
	Steward.call_all(g, "arms")
	Person.set_focus(g.disciples[0], "labor")
	Steward.call_all(g, "")
	eq(g.disciples[0].focus, "labor", "whoever was told something else keeps to it")

## Every page of the handbook can be read in both languages, the secret ones stay shut until met, and names are found in text.
func test_codex() -> void:
	Ledger.path = "user://ledger_test.save"
	DirAccess.remove_absolute(Ledger.path)
	var ids := {}
	var n := 0
	for s: String in Codex.SHELVES:
		ok(Codex.shelf(s).size() > 2, "%s has something on it" % s)
		for e: Dictionary in Codex.shelf(s):
			n += 1
			ok(not ids.has(e.id) and e.name and e.text and not e.text.any(func(t: String) -> bool: return "%" in t.replace("% ", "").replace("%.", "").replace("%,", "").replace("%;", "") or "{" in t), "%s reads well: %s" % [e.id, e.text])
			ids[e.id] = true
	print("  pages in the handbook: %d" % n)
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]{2,}")
	for s: String in Codex.SHELVES:
		for t: String in Codex.SHELVES[s]: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s" % Zh.of(t))
		for e: Dictionary in Codex.shelf(s): for t: String in [e.name] + e.text: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s" % Zh.of(t))
	for id: String in Ledger.DEEDS: for t: String in Ledger.DEEDS[id]: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s" % Zh.of(t))
	ok(Codex.named(Zh.of("Greenwood Breathing"), true).any(func(e: Dictionary) -> bool: return e.id == "law:greenwood"), "a law is found by its Chinese name")
	Zh.turn(false)
	var got := Codex.named("They sat in the Meditation hall with Greenwood Breathing")
	ok(got.any(func(e: Dictionary) -> bool: return e.id == "law:greenwood") and got.any(func(e: Dictionary) -> bool: return e.id == "room:hall"), "two names in one sentence")
	ok(Codex.named("nothing of note").is_empty(), "and none where there is none")
	var g := game(4)
	var secret := Codex.find("relic:snowless")
	ok(Codex.closed(secret) and Codex.named("Snowless").is_empty(), "a treasure nobody has met stays a blank page")
	g.treasures.list.snowless.at = "ours"
	put(g, "dorm")
	put(g, "kitchen")
	var new: Array = Ledger.look(g)
	ok("roof" in new and "legend" in new and "core" not in new, "deeds are noticed: %s" % [new])
	ok(not Codex.closed(secret), "and its page fills in")
	eq(Ledger.look(g), [], "each only once")
	Ledger._read = ""
	ok(Ledger.done("roof") and Ledger.met("relic:snowless"), "they are kept for the next game")
	for id: String in Ledger.DEEDS: Ledger._did(g, id)

func test_save_places() -> void:
	var was := SaveGame.spot
	SaveGame.spot = 1
	ok(SaveGame.at() == "user://sect2.save" and SaveGame.at(0) == "user://sect.save", "the first place is where the save always was")
	for x: String in ["", ".old", ".day1", ".day2", ".day3"]: DirAccess.remove_absolute(SaveGame.at() + x)
	eq(SaveGame.places()[1], {}, "nothing stands there")
	var g := game(3)
	g.sect = "Second"
	ok(SaveGame.store(g) and SaveGame.load_game().sect == "Second" and SaveGame.places()[1].sect == "Second", "a sect is kept in the place in use")
	ok(SaveGame.free_spot() != 1, "which is no longer free")
	var bytes := SaveGame.pack(g)
	ok(SaveGame.unpack(bytes) == g, "a copy is the same sect, in %d KB" % (bytes.size() / 1024))
	for bad: PackedByteArray in [PackedByteArray(), PackedByteArray([1, 2, 3]), bytes.slice(0, 200), "CLOUDROOT1".to_ascii_buffer(), SaveGame.pack({"v": 1})]: eq(SaveGame.unpack(bad), {}, "anything else is not opened")
	var huge := bytes.duplicate()
	huge.encode_u32(10, 0xffffffff)
	eq(SaveGame.unpack(huge), {}, "nor one that claims to be enormous")
	g.v = Data.SAVE_VERSION + 1
	eq(SaveGame.unpack(SaveGame.pack(g)), {}, "nor one from a newer game")
	DirAccess.remove_absolute(SaveGame.at())
	SaveGame.spot = was

func test_earlier_saves() -> void:
	var p := "user://days.save"
	for x: String in ["", ".old", ".day0", ".day1", ".day2", ".day3"]: DirAccess.remove_absolute(p + x)
	var g := game()
	eq(SaveGame.earlier(p).size(), 0, "nothing yet")
	for day in 6:
		g.time = day * Data.DAY + 5
		SaveGame.keep_day(g, p)
		g.time += 30
		SaveGame.store(g, p)
	var had: Array = SaveGame.earlier(p).map(func(x: Dictionary) -> int: return x.time)
	eq(had, [5 * Data.DAY + 5, 4 * Data.DAY + 35, 4 * Data.DAY + 5, 3 * Data.DAY + 5], "three mornings and the save before, newest first")
	SaveGame.forget_days(p)
	eq(SaveGame.earlier(p).size(), 1, "a new sect starts without them")

# --- signs and guardians ---

func _starred(s := 7) -> Dictionary:
	var g := staffed(s)
	g.goal = 8
	g.event = {}
	return g

func test_signs() -> void:
	var g := game()
	for d: Dictionary in g.disciples: ok(d.sign == Zodiac.sign_at(g, d.born) and Zodiac.SIGNS.has(d.sign), "everyone is born under the sign of their year")
	ok(Zodiac.sign_at(g, 0) != Zodiac.sign_at(g, Data.YEAR) and Zodiac.sign_at(g, 0) == Zodiac.sign_at(g, Data.YEAR * 12) and Zodiac.sign_at(g, -Data.YEAR * 12) == Zodiac.sign_at(g, 0), "the signs go round in twelve years")
	for k: String in Zodiac.ORDER:
		var all := Zodiac.ORDER.map(func(o: String) -> int: return Zodiac.fit(k, o))
		ok(all.count(2) == 1 and all.count(1) == 2 and all.count(-1) == 1, "%s has one pair, two of its three and one clash" % k)
		for o: String in Zodiac.ORDER: ok(Zodiac.fit(k, o) == Zodiac.fit(o, k), "and it goes both ways")
		for st: String in Zodiac.SIGNS[k].gift.keys() + Zodiac.SIGNS[k].jade.keys(): ok(Data.STAT.has(st) or Laws.DEEDS.has(st), "%s counts somewhere" % st)
		ok(Data.GEAR.charm.has(Zodiac.SIGNS[k].kind), "its jade is a kind of charm")
	ok(Zodiac.fit("rat", "ox") == 2 and Zodiac.fit("horse", "goat") == 2 and Zodiac.fit("tiger", "pig") == 2, "六合")
	ok(Zodiac.fit("monkey", "dragon") == 1 and Zodiac.fit("rat", "horse") == -1, "三合 and 六冲")
	var d: Dictionary = g.disciples[0]
	d.sign = "tiger"
	Arts.tally(g, d)
	ok(Person.sum(d, "attack") >= 0.05, "a tiger hits harder")
	var c := {"disciples": [], "zodiac": {"shift": 0, "whole": false}, "time": 0}
	for k: String in ["rat", "dragon", "monkey", "horse"]: c.disciples.append({"id": c.disciples.size(), "sign": k, "downed": false, "task": {"kind": "fight"}, "pos": Vector2.ZERO})
	var all: Array = c.disciples
	eq(Zodiac.beside(c, all[0]), 1.12, "three of a kind stand together")
	c.disciples = [all[0], all[3]]
	ok(Zodiac.beside(c, all[0]) < 1, "a clash weakens both")
	c.disciples = [all[0]]
	eq(Zodiac.beside(c, all[0]), 1.0, "alone nothing changes")

func test_wheel() -> void:
	var all := Zodiac.ORDER + ["@dragon", "@bird", "@tiger", "@tortoise", "@qilin"]
	for k: String in all: eq(SignWheel.at(SignWheel.place(k)), k, "a tap on the wheel finds what is there")
	for a: String in all: for b: String in all: ok(a == b or SignWheel.place(a).distance_to(SignWheel.place(b)) >= 60, "nothing on the wheel is in the way of anything else")

func test_own_year() -> void:
	var g := _starred()
	var d: Dictionary = g.disciples[0]
	for o: Dictionary in g.disciples: o.sign = Zodiac.ORDER[(Zodiac.ORDER.find(Zodiac.now(g)) + 1) % 12]
	var calm := Dawn.pull(g, d)
	ok(not Zodiac.tie(g), "no thread where nobody needs one")
	d.sign = Zodiac.now(g)
	ok(Zodiac.perilous(g, d) and Dawn.pull(g, d) > calm + 1, "their own year is dangerous and close to understanding")
	g.stock.spirit = 10
	ok(Zodiac.tie(g) and g.stock.spirit == 10 - Zodiac.THREAD, "a red thread has its price")
	ok(not Zodiac.perilous(g, d) and Dawn.pull(g, d) > calm + 1, "it takes the danger and leaves the understanding")
	g.time += 12 * Data.YEAR
	ok(Zodiac.perilous(g, d), "and holds for that one year only")

func test_jades() -> void:
	var g := _starred()
	var d: Dictionary = g.disciples[0]
	d.sign = "ox"
	var ox := Zodiac.make(g, "ox")
	eq(Items.stats(ox, d).work, Items.stats(ox, {}).work * 2, "a jade is twice as strong on its own sign")
	ok(Items.rank_for(d, ox) > Items.rank_for(d, Zodiac.make(g, "rat")), "and they would rather wear that one")
	ok(Items.describe(g, ox, d).contains("born under it") and Items.value(ox) > 60, "it has words and a price")
	g.vault.append(ox)
	eq(Zodiac.missing(g).size(), 11, "there is one of each")
	var got := {}
	for i in 4000:
		var it := Zodiac.luck(g, 100)
		if it.is_empty(): break
		got[it.jade] = got.get(it.jade, 0) + 1
		g.vault.append(it)
	ok(got.size() == 11 and got.values().max() == 1, "none is found twice")
	Zodiac.settle(g)
	ok(g.zodiac.whole and Person.sum(d, "work") >= 0.12, "all twelve wake, and every sign gives twice as much")
	ok(not Zodiac.perilous(g, d), "nobody's own year is dangerous then")
	g.vault.pop_back()
	Zodiac.settle(g)
	ok(not g.zodiac.whole and Zodiac.missing(g).size() == 1, "a lost one can be found again")

func test_pedlar() -> void:
	for real: bool in [true, false]:
		for i in 3:
			var g := _starred()
			g.stock.spirit = 100
			g.disciples[0].skills.craft = 20.0
			g.event = {"id": "jade", "item": Zodiac.make(g, "pig"), "real": real, "price": 30}
			eq(Events.view(g).options.size(), 3, "a pedlar can be answered three ways")
			Events.choose(g, i)
			ok(g.event.is_empty(), "the pedlar goes")
			if i == 0: ok(g.stock.spirit == 70 and Zodiac.ours(g).has("pig") == real, "what is bought is paid for, real or not")
			if i == 1 and real: ok(g.stock.spirit == 62 and Zodiac.ours(g).has("pig"), "a real one costs more once we have looked")
			if i == 2: ok(g.stock.spirit == 100, "nothing is spent")

	var poor := _starred()
	poor.stock.spirit = 0
	poor.event = {"id": "jade", "item": Zodiac.make(poor, "pig"), "real": true, "price": 30}
	ok(Events.view(poor).options[1][2] and Events.view(poor).options[-1][2], "nobody is stuck with him for want of money")

func test_guardians() -> void:
	var g := _starred()
	g.stock.rice = 20
	for k: String in Four.LIST:
		var n: int = Four.LIST.keys().find(k)
		var t := _starred()
		t.time = ([0, 1, 3, 4][n] * Data.SEASON_DAYS + 1) * Data.DAY
		eq(Four.of_season(t), k, "%s has its season" % k)
		for i in 3:
			var o := _starred(11 + i)
			o.stock.rice = 20
			o.vault.append(Items.make(o, "weapon", "sword", 3))
			Four.come(o, k)
			var v := Events.view(o)
			ok(v.options.size() >= 2 and v.title.contains(Four.LIST[k].han), "%s sets a trial" % k)
			var turns := 0
			while o.event and o.event.k == k and turns < 9:
				Events.choose(o, mini(i, Events.view(o).options.size() - 1))
				turns += 1
			ok(turns < 9, "%s ends" % k)
			for d: Dictionary in o.disciples: ok(d.hp > 0, "nobody dies of a trial")
	# The promise.
	Four.come(g, "dragon")
	Events.choose(g, 0)
	ok(Four.vowed(g) and not Four.has(g, "dragon"), "a promise has to be kept first")
	for d: Dictionary in g.disciples: d.loyal = 90.0
	g.time += Four.VOW * Data.DAY
	Four.hourly(g)
	ok(Four.has(g, "dragon") and not Four.vowed(g), "and then the seal is ours")
	for k: String in ["bird", "tiger", "tortoise"]: Four._seal(g, k, "")
	ok(g.four.qilin and g.event.k == "qilin", "four seals bring the Qilin")
	Events.choose(g, 0)
	ok(g.event.is_empty() and g.disciples.all(func(d: Dictionary) -> bool: return d.insight >= 30), "and it gives what was asked")

func _rich() -> Dictionary:
	var g := Sim.new_game(8, "Cloudroot")
	g.goal = 12
	g.event = {}
	for res: String in g.stock: g.stock[res] = 9999
	return g

func test_plans_hold_together() -> void:
	for k: String in Layout.PLANS:
		var p: Dictionary = Layout.PLANS[k]
		var kept := Layout._kept(k, Vector2i.ZERO)
		var clash := 0
		for i: int in kept.size(): for j: int in i: if kept[i].intersects(kept[j]): clash += 1
		eq(clash, 0, k + ": no two buildings share ground")
		ok(kept.all(func(r: Rect2i) -> bool: return not (r.position.x < 2 and r.end.x > -1 and r.position.y >= 0)), k + ": nothing stands in the great way")
		var stone := Layout.walls(k)
		var inside := func(r: Rect2i) -> bool: return range(r.position.y, r.end.y).all(func(y: int) -> bool: return maxi(absi(r.position.x), absi(r.end.x - 1)) < Layout.reach(p, y))
		var outside := func(r: Rect2i) -> bool: return range(r.position.y, r.end.y).all(func(y: int) -> bool: return mini(absi(r.position.x), absi(r.end.x - 1)) > Layout.reach(p, y))
		for r: Rect2i in kept: ok(inside.call(r) or outside.call(r), "%s: %s is inside or outside, not both" % [k, r])
		for r: Rect2i in kept: ok(not stone.any(func(t: Vector2i) -> bool: return r.has_point(t)), "%s: no wall through %s" % [k, r])
		# On foot from the gate to the front of every building, with every wall and every hall standing.
		var shut := {}
		for t: Vector2i in stone: shut[t] = true
		for r: Rect2i in kept: for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): shut[Vector2i(x, y)] = true
		var front: Array = [Vector2i(0, p.gate)]
		var been := {front[0]: true}
		while front:
			var at: Vector2i = front.pop_back()
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := at + d
				if been.has(n) or shut.has(n) or absi(n.x) > p.half + 6 or n.y < p.top - 2 or n.y > p.gate + 2: continue
				been[n] = true
				front.append(n)
		for r: Rect2i in kept: ok(range(r.position.x, r.end.x).any(func(x: int) -> bool: return been.has(Vector2i(x, r.end.y))), "%s: one can walk up to %s" % [k, r])
		var way := Layout.paths(k)
		ok(way.keys().all(func(t: Vector2i) -> bool: return been.has(t)), k + ": no path leads into a wall")
		for key: String in ["lamps", "lions", "basins", "trees"]: for v: Array in p.get(key, []): ok(not shut.has(Vector2i(v[0], v[1])) and absi(v[0]) > 1, "%s: %s %s stand free" % [k, key, v])
		for q: Array in p.pairs: ok(Data.ROOMS[q[2]].h == Data.ROOMS[q[3]].h, k + ": wings of one height %s" % str(q))

func test_layout() -> void:
	var g := _rich()
	eq(Layout.reckon(g), {}, "without a plan nothing is counted")
	var pull := Admission.pull(g).size()
	Layout.choose(g, "axis")
	eq(Layout.step(g), 0, "a plan alone is not order yet")
	eq(Admission.pull(g).size(), pull, "and brings nobody")
	var fame: int = g.fame
	for t: String in ["great", "library", "library", "hall", "hall", "dorm", "dorm", "yard", "yard", "long", "long", "field"]:
		var p := Sim.suggest(g, t, "timber")
		ok(Layout.empty(g).any(func(s: Dictionary) -> bool: return s.x == p.x and s.y == p.y), "%s is offered a place in the plan" % t)
		for res: String in g.stock: g.stock[res] = 9999
		ok(Sim.build(g, t, "timber", p.x, p.y), t + " is built there")
	for r: Dictionary in g.rooms: r.done = true
	var before: int = Layout.reckon(g).total
	ok(Layout.step(g) > 0, "halls that answer each other are order (%d)" % before)
	for part: String in ["ways", "wall", "dress"]:
		for res: String in g.stock: g.stock[res] = 9999
		ok(Layout.lay(g, part) > 0, part + " is laid")
		eq(Layout.missing(g, part).size(), 0, part + " is whole")
	ok(g.grounds.total > before + 30, "ways, walls and lamps count too (%d)" % g.grounds.total)
	ok(g.fame > fame, "people hear of it")
	fame = g.fame
	Layout.give_up(g)
	Layout.choose(g, "axis")
	eq(g.fame, fame, "but only once")
	var lib: Dictionary = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "library")[0]
	ok(FengShui.score(g, lib).why.any(func(w: Array) -> bool: return w[0] == "Stands where the plan has it"), "the library gains by its place")
	ok(Admission.pull(g).size() > pull, "and more people come")
	ok(World.path(g, Vector2(Layout.mid(g)) + Vector2(0, 2), Layout.mid(g) + Vector2i(0, 30)).size() > 0, "the gate is open")

func test_every_plan_finds_its_ground() -> void:
	for seed_: int in [8, 21, 40]:
		var g := Sim.new_game(seed_, "Cloudroot")
		g.goal = 12
		var good := 0
		for k: String in Layout.PLANS:
			var s := Layout.seat(g, k)
			if s[1] >= 0.6: good += 1
		ok(good >= 6, "most plans fit valley %d (%d)" % [seed_, good])

func test_our_own_design() -> void:
	var g := _rich()
	Layout.choose(g, "own")
	eq(Layout.empty(g).size(), 0, "no lines on the ground")
	eq(Layout.next_move(g), [], "and nobody moves a thing")
	eq(Layout.step(g), 0, "an empty valley is not a great sect")
	var hall := Sim.suggest(g, "great", "timber")
	Sim.build(g, "great", "timber", hall.x, hall.y)
	g.rooms[-1].done = true
	var lone: int = Layout.reckon(g).total
	# Set down by hand rather than built: what matters here is how it looks and not whether the ground is dry.
	for y in 5: for x: int in [-4, 6]:
		g.rooms.append({"id": g.next_id, "type": "dorm", "mat": "timber", "x": hall.x + x, "y": hall.y + 6 + y * 4, "done": true, "growth": -1.0, "progress": 1.0})
		g.next_id += 1
	var rows: int = Layout.reckon(g).total
	ok(rows > lone + 35, "two rows that match are order, whoever drew them (%d, then %d)" % [lone, rows])
	for r: Dictionary in g.rooms: g.floors[Vector2i(r.x, World.room_rect(r).end.y)] = "slate"
	ok(Layout.reckon(g).total >= rows + 15, "paved doorsteps too")
	ok(Layout.step(g) > 1, "so whoever builds freely loses nothing")
	for i: int in g.rooms.size(): if i: g.rooms[i].merge({"x": hall.x + i * 9, "y": hall.y + 5 + i * 7}, true)
	ok(Layout.reckon(g).total < rows, "and houses strewn about are not order")

func test_halls_move_into_the_plan() -> void:
	var g := _rich()
	for t: String in ["great", "dorm", "library"]:
		var p := Sim.suggest(g, t, "timber")
		for res: String in g.stock: g.stock[res] = 9999
		Sim.build(g, t, "timber", p.x, p.y)
	for r: Dictionary in g.rooms: r.done = true
	Layout.choose(g, "close")
	var n: int = g.rooms.size()
	g.layout.moving = true
	for i in 20:
		Layout.hourly(g)
		ok(g.rooms.filter(func(r: Dictionary) -> bool: return not r.done).size() < 2, "one at a time")
		for r: Dictionary in g.rooms: r.done = true
	Layout.hourly(g)
	ok(not g.layout.moving, "the builders stop when all is in place")
	eq(g.rooms.size(), n, "and nothing is lost")
	ok(Layout.reckon(g).stands.size() >= 3, "the halls stand in the plan (%d)" % g.grounds.stands.size())

## Walls, gates and paved lanes are lived in: people behind them are as well fed and rested as in a valley without a plan.
func test_life_behind_the_wall() -> void:
	var worn := []
	for planned: bool in [false, true]:
		var g := _rich()
		if planned: Layout.choose(g, "courts")
		for t: String in ["great", "long", "long", "long", "kitchen", "infirmary", "yard", "yard", "hall", "hall", "library", "field", "field", "garden"]:
			var p := Sim.suggest(g, t, "timber")
			ok(Sim.build(g, t, "timber", p.x, p.y), t + " is built")
			for res: String in g.stock: g.stock[res] = 9999
			g.rooms[-1].done = true
			g.rooms[-1].progress = 1.0
		if planned:
			for part: String in ["ways", "wall", "dress"]:
				for res: String in g.stock: g.stock[res] = 9999
				Layout.lay(g, part)
			for r: Dictionary in g.rooms: ok(World.path(g, Vector2(Layout.mid(g)) + Vector2(0, 2), World.room_rect(r).get_center()).size() > 0, "there is a way to the " + r.type)
		while g.disciples.size() < 24: Admission._enter(g, Admission.applicant(g))
		var tired := 0
		for i in Data.DAY * 3:
			g.event = {}
			g.next_raid = g.time + 9 * Data.DAY
			Sim.step(g)
			if i % 20 == 0: for d: Dictionary in g.disciples: if d.food < 10 or d.rest < 10: tired += 1
		worn.append(tired)
		eq(g.disciples.filter(func(d: Dictionary) -> bool: return d.food <= 0 and d.task.get("kind") != "eat").size(), 0, "nobody starves")
		if planned: ok(g.disciples.all(func(d: Dictionary) -> bool: return d.court.mood.any(func(m: Array) -> bool: return m[0] == "The grounds are a joy to walk")), "people like it there")
	# A wide plan means longer ways home, so a little more is fair: a tenth of everybody's hours at the very most.
	ok(worn[1] < 24 * 72 / 10, "the plan does not wear anybody out: %d hours without it, %d with it" % worn)

func test_a_paper_is_no_excuse() -> void:
	var g := _starred()
	var d: Dictionary = g.disciples[0]
	var m := Board.make(g, Board.BOSS, "gather", "wood", 4, 2)
	var tree := func(t: Dictionary) -> bool: return not t.is_empty() and g.nodes.any(func(n: Dictionary) -> bool: return n.id == t.extra.node and n.kind == "tree")
	ok(tree.call(Board.task(g, d, m)), "a paper asking for timber sends them to a tree")
	g.four.vow = {"until": g.time + Data.DAY}
	ok(not tree.call(Board.task(g, d, m)), "but not while the promise holds")

func test_promise_keeps_the_trees() -> void:
	var g := _starred()
	g.four.vow = {"until": g.time + Four.VOW * Data.DAY}
	g.stock.wood = 0
	var d: Dictionary = g.disciples[0]
	d.prio.gather = 4
	for x: Dictionary in g.disciples: x.loyal = 90.0
	for i in 2 * Data.DAY:
		Sim.step(g)
		if g.event: _answer(g)
		for o: Dictionary in g.disciples:
			if o.task.get("kind", "") != "gather" or i < Data.DAY / 2: continue
			for n: Dictionary in g.nodes: if n.id == o.task.node and n.kind == "tree": ok(false, "nobody fells a tree under a promise")
	ok(true, "two days without an axe")

func test_seals() -> void:
	var g := raid(5)
	g.four.seals = {}
	eq(Four.side(Vector2(9, 0), Vector2.ZERO), "dragon", "the dragon watches the east")
	eq(Four.side(Vector2(0, -9), Vector2.ZERO), "tortoise", "the tortoise the north")
	eq(Four.guard(g, Aegis.heart(g) + Vector2(9, 0)), 1.0, "no seal, no guard")
	g.four.seals = {"dragon": 0}
	ok(Four.guard(g, Aegis.heart(g) + Vector2(9, 0)) < 0.7 and Four.guard(g, Aegis.heart(g) - Vector2(9, 0)) == 1, "a seal guards its own side")
	ok(not Four.saves(g, g.disciples[0]), "only the bird gives a life back")
	g.four.seals.bird = 0
	ok(Four.saves(g, g.disciples[0]) and not Four.saves(g, g.disciples[0]), "and only once a year")

func test_call() -> void:
	for k: String in Four.LIST:
		var g := raid(5)
		for i in 400:
			if Battle.on(g) and g.enemies: break
			Sim.step(g)
		ok(Battle.on(g) and not g.enemies.is_empty(), "there is a battle")
		ok(not Four.call_down(g, k), "nobody comes without a seal")
		g.four.seals[k] = 0
		for d: Dictionary in g.disciples: d.hp = Person.max_hp(d) * 0.3
		var foes: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		var us: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0)
		ok(Four.call_down(g, k), "%s comes when called" % k)
		var after: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		if k in ["bird", "tiger"]: ok(after < foes, "%s hurts them" % k)
		if k == "dragon": ok(g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0) > us, "the dragon mends us")
		if k == "tortoise": ok(g.enemies.all(func(e: Dictionary) -> bool: return e.still > g.time), "the tortoise holds them")
		ok(not Four.call_down(g, k), "and only once in a battle")
		g.four.qilin = true
		ok(Four.call_down(g, k), "twice with the Qilin")

func test_signs_in_an_old_save() -> void:
	var g := game()
	run_to(g, 1.0)
	g.erase("zodiac")
	g.erase("four")
	for d: Dictionary in g.disciples: d.erase("sign")
	Sim.upgrade(g)
	ok(g.has("four") and g.disciples.all(func(d: Dictionary) -> bool: return d.sign == Zodiac.sign_at(g, d.born)), "an older sect gets its signs")

func test_signs_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := []
	for k: String in Zodiac.ORDER:
		var s: Dictionary = Zodiac.SIGNS[k]
		said += ["%s %s" % [s.name, s.han], s.text, "Jade of the %s" % s.name, "Born to it: " + Zodiac.gift_text(k), "Its jade: " + Items.stat_text(s.jade), "The year of the %s begins." % s.name, "The year of the %s" % s.name, "Clashes with the %s." % s.name]
		for o: String in Zodiac.ORDER: said.append(Zodiac.fit_text({"sign": k}, {"sign": o}))
	for k: String in Four.LIST:
		var x: Dictionary = Four.LIST[k]
		said += ["Its seal: %s." % x.gift, "Called in battle: %s." % x.call, "The %s %s" % [x.name, x.han], "%s. %s. %s." % [x.where, x.season, Data.EL_NAME[x.el]], "Call the %s" % x.name, "The %s comes down over the mountain. %s." % [x.name, x.call]]
	var g := _starred()
	g.vault.append(Items.make(g, "weapon", "sword", 3))
	g.stock.spirit = 100
	for k: String in Four.LIST.keys() + ["qilin"]:
		for step in (4 if k == "tortoise" else 1):
			g.event = {"id": "four", "k": k, "who": g.disciples[0].id, "step": step, "need": 4}
			var v := Four.view(g)
			said += [v.title, v.text]
			for o: Array in v.options: said += [o[0], o[1]]
	g.event = {"id": "jade", "item": Zodiac.make(g, "pig"), "real": true, "price": 30}
	var v := Zodiac.view(g)
	said += [v.title, v.text]
	for o: Array in v.options: said += [o[0], o[1]]
	g.event = {}
	g.log.clear()
	for d: Dictionary in g.disciples: d.sign = Zodiac.now(g)
	Zodiac.tie(g)
	Zodiac.turn_up(g, 100, "One of them dropped something green in the grass: %s.")
	Zodiac.turn_up(g, 100, "With the prize came a small box, and in it lay %s.")
	Zodiac.on_road(g, 100, {"party": [g.disciples[0]], "finds": []})
	var how := {"dragon": "Three days, and not one tree fell. In the morning there is dew on every leaf, and a scale on the altar stone.", "bird": "The fire went out, and in the ash lay a feather that is still warm.",
		"tiger": "%s came back with torn sleeves and a claw as long as a hand." % g.disciples[0].name, "tortoise": "It opened both eyes, looked at %s, and nodded. There is a black shell on the altar stone." % Lives.short(g.disciples[0])}
	for k: String in how: Four._seal(g, k, how[k])
	Four.saves(g, g.disciples[0])
	for l: Dictionary in g.log: said.append(l.text)
	for n: int in [5, 6]: said.append("We gave it our word: no tree falls for %d more hours." % n)
	for s: String in said: ok(latin.search(Zh.of(s)) == null, "in Chinese: %s => %s" % [s, Zh.of(s)])
	Zh.turn(false)

# --- the will of heaven ---

func test_heaven_paces() -> void:
	var usual := game()
	eq([Heaven.gap(usual), Heaven.size(usual), Heaven.news(usual), Heaven.hit(usual), Heaven.health(usual), Heaven.qi(usual)], [1.0, 1.0, 1.0, 1.0, 1.0, 0], "the constant heaven is the game as it always was")
	var idle := game()
	Heaven.begin(idle, {"way": "idle"})
	ok(Heaven.gap(idle) > 1.5 and Heaven.size(idle) > 1 and not Heaven.great(idle), "the resting one leaves time and sends more")
	var wild := game()
	Heaven.begin(wild, {"way": "fickle"})
	var gaps := []
	var sizes := []
	for i in 400:
		gaps.append(Heaven.gap(wild))
		sizes.append(Heaven.size(wild))
		if sizes[-1] >= Heaven.GREAT: ok(gaps[-1] >= 0.9, "what is terrible leaves time to get ready")
	ok(gaps.min() < 0.6 and gaps.max() > 1.7 and sizes.min() < 0.6 and sizes.max() > 1.5, "the changing one throws dice")
	ok(absf(sizes.reduce(func(a: float, b: float) -> float: return a + b) / 400 - 1.05) < 0.06, "and is no heavier than the others over time")

func test_danger_is_announced() -> void:
	var g := game()
	g.heaven.size = 1.5
	g.next_raid = g.time + 6 * Data.DAY
	Heaven.hourly(g)
	ok(g.heaven.told < 0, "not too early")
	g.time = g.next_raid - int(2.5 * Data.DAY)
	var n: int = g.log.size()
	Heaven.hourly(g)
	Heaven.hourly(g)
	ok(g.heaven.told == g.next_raid and g.log.size() == n + 1, "said once, before the scouts could")
	g.heaven.size = 1.0
	g.next_raid += 9
	Heaven.hourly(g)
	eq(g.log.size(), n + 1, "an ordinary attack is left to the scouts")
	g.heaven.size = 1.5
	g.next_raid = g.time + int(0.8 * Data.DAY)
	g.raid_warned = true
	Heaven.hourly(g)
	ok(not Heaven.great(g) and g.log.size() == n + 1, "what is brought forward is not a great danger any more")

func test_nine_heavens() -> void:
	var last := game()
	for i in 10:
		var g := game()
		Heaven.begin(g, {"step": i, "grow": 2, "foe": 0})
		if i: eq([g.heaven.grow, g.heaven.foe], [1, 1], "whoever climbs has the same difficulty as everyone")
		if i: eq(g.hard, 2 if i >= 6 else 1, "merciless from the sixth")
		var a := [Heaven.health(last), 1 / Heaven.sells(last), 1 / Heaven.heals(last), Heaven.hit(last), Heaven.more(last), Heaven.dies(last), 1 / Heaven.gap(last)]
		var b := [Heaven.health(g), 1 / Heaven.sells(g), 1 / Heaven.heals(g), Heaven.hit(g), Heaven.more(g), Heaven.dies(g), 1 / Heaven.gap(g)]
		if i > 1: for k in a.size(): ok(b[k] >= a[k], "heaven %d keeps the rules below it" % i)
		if i > 1: ok(a != b or g.hard != last.hard or Heaven.pity(g) != Heaven.pity(last), "heaven %d adds one" % i)
		last = g

func test_climbing() -> void:
	var was := Cycle.path
	Cycle.path = "user://climb_test.save"
	DirAccess.remove_absolute(Cycle.path)
	eq(Cycle.reach(), 0, "nothing is open before a win")
	var g := game()
	ok(not Cycle.climb(g), "and a game under way opens nothing")
	g.won = true
	ok(Cycle.climb(g) and Cycle.reach() == 1, "a first win opens the first heaven")
	ok(not Cycle.climb(g), "once for each game")
	for i in range(1, 10):
		var n := game()
		Heaven.begin(n, {"step": i})
		n.won = true
		Cycle.climb(n)
		eq(Cycle.reach(), mini(9, i + 1), "heaven %d opens the next" % i)
	Cycle._read = ""
	eq(Cycle.reach(), 9, "it is written down")
	DirAccess.remove_absolute(Cycle.path)
	Cycle.path = "user://climb_none.save"
	eq(Cycle.reach(), 0, "each book by itself")
	Cycle.path = was

func test_word() -> void:
	for s: int in [0, 1, 7, 4242, 999999]:
		for way: String in Heaven.WAYS:
			for step in 10:
				var how := {"way": way, "step": step, "grow": step % 3, "foe": (step + 1) % 3}
				var w := Heaven.word(s, step % 3, how)
				ok(w.length() == 9, "eight letters and a dash")
				var r := Heaven.read(w.to_lower().replace("-", " "))
				ok(r and r.seed == s and r.hard == Heaven.hardness(how, step % 3) and r.way == way and r.step == step and r.grow == how.grow and r.foe == how.foe, "%s says what it was made of" % w)
	var bad := 0
	var good := Heaven.word(4242, 1, {"way": "idle"})
	for i in 8:
		for c: String in "0123456789ABCDEF":
			var w := good.replace("-", "")
			if w[i] == c: continue
			w[i] = c
			bad += int(not Heaven.read(w).is_empty())
	ok(bad <= 2, "a wrong letter is noticed (%d were not)" % bad)
	for t: String in ["", "hello", "ZZZZ-ZZZZ-Z", "????-????"]: ok(Heaven.read(t).is_empty(), "'%s' is no word" % t)
	var a := game(4242)
	var b := Sim.new_game(Heaven.read(Heaven.word_of(a)).seed, "Elsewhere", 1)
	ok(a.terrain == b.terrain and a.disciples[0].name == b.disciples[0].name and a.disciples[2].roots == b.disciples[2].roots, "the same valley, the same people")

func test_old_saves_have_a_heaven() -> void:
	var g := game()
	g.erase("heaven")
	Sim.upgrade(g)
	ok(g.heaven.way == "steady" and g.heaven.step == 0, "nothing changes for an older sect")

func test_heaven_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["The will of heaven", "Copied.", "Any valley", "None", "Difficulty: True", "Difficulty: Merciless", "The birds have left the lower woods. Something large is coming, in about 3 days. Heal the wounded and call people home."]
	for k: String in Heaven.WAYS:
		said += ["%s %s" % [Heaven.WAYS[k].name, Heaven.WAYS[k].han], Heaven.WAYS[k].text]
		for i in 10: for j in 3: said.append(HeavenPage.summary({"way": k, "step": i, "grow": j, "foe": 2 - j}))
	for i in 9: said += [Heaven.NINE[i][0] + ".", "Heaven %d %s" % [i + 1, Heaven.NINE[i][1]], "Heaven %d is open to the next sect you found." % (i + 1)]
	for x: Array in Heaven.GROW + Heaven.FOE: said.append(x[0])
	for s: String in said: ok(latin.search(Zh.of(s)) == null, "in Chinese: %s => %s" % [s, Zh.of(s)])
	Zh.turn(false)

## A ruined sect, one person and empty stores, can still answer whatever comes to its gate.
func test_nobody_is_trapped() -> void:
	var g := game()
	while g.disciples.size() > 1: g.disciples.pop_back()
	for k: String in g.stock: g.stock[k] = 0
	var opens := func(what: String) -> void: ok(Events.view(g).options.any(func(o: Array) -> bool: return o[2]), "%s can be answered with nothing" % what)
	for k: String in Year.LIST:
		g.event = {"id": "year", "what": k}
		opens.call(k)
	for k: String in Events.IDS:
		if not Events._can(g, k): continue
		g.event = {"id": k, "who": g.disciples[0].id, "other": g.disciples[0].id}
		opens.call(k)
	g.event = {"id": "year", "what": "boats"}
	var v := Events.view(g)
	Events.choose(g, v.options.size() - 1)
	ok(g.event.is_empty(), "and it goes by")

# --- teacher and pupil ---

## Six people who can teach and be taught: 0 leads, 1 and 2 are half way, the rest are young.
func school(s := 7) -> Dictionary:
	var g := staffed(s, 6, 1)
	g.time = 20 * Data.DAY + 9 * Data.HOUR
	for i in 6:
		var d: Dictionary = g.disciples[i]
		d.stage = [9, 5, 5, 2, 2, 1][i]
		d.partner = -1
		d.feud = -1
		d.parents = []
		d.master = -1
		d.erase("line")
		Lineage.fresh(d)
	return g

## A hall people can walk to.
func school_hall(g: Dictionary, grade := 1) -> Dictionary:
	var r := near(g, "teach")
	r.grade = grade
	for d: Dictionary in g.disciples:
		d.food = 100.0
		d.rest = 100.0
		d.mood = 70.0
		d.hp = Person.max_hp(d)
		d.pos = Vector2(World.center(g))
		d.task = {}
	return r

func test_a_manner_is_handed_down() -> void:
	var g := school()
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[3]
	var before := Person.sum(b, Lineage.MANNERS[Lineage.manner(g, a.id)].plus.keys()[0])
	eq(Lineage.problem(g, a.id, b), "", "they may be taught")
	Lineage.take(g, a.id, b)
	eq(b.master, a.id, "a teacher")
	eq(a.gen, 1, "the teacher founds a line")
	eq(b.gen, 2, "and the pupil is the second of it")
	eq(a.line, b.line, "of one line")
	var m := Lineage.manner(g, a.id)
	eq(b.ways[m], 1.0, "the whole manner")
	b.steep = 1.0
	Arts.tally(g, b)
	var k: String = Lineage.MANNERS[m].plus.keys()[0]
	ok(absf(Person.sum(b, k) - before - Lineage.MANNERS[m].plus[k]) < 0.001, "and it does what it says")
	# The manner does not change, whatever the teacher learns later.
	for s: String in a.skills: a.skills[s] = 20.0 if s == "craft" else 0.0
	eq(Lineage.manner(g, a.id), m, "a manner is for life")
	# Three generations, and the fighter still shows it after both are gone.
	b.stage = 5
	var c: Dictionary = g.disciples[4]
	Lineage.take(g, b.id, c)
	eq(c.gen, 3, "third generation")
	eq(Lineage.signs(g, c).size(), 2, "one can tell who taught them, and who taught their teacher")
	ok(Lineage.signs(g, c)[1].contains(a.name), "by name")
	Person.remove(g, a, true)
	Person.remove(g, b, true)
	ok(Lineage.signs(g, c).size() == 2 and Lineage.signs(g, c)[1].contains(a.name), "even when both are gone")
	ok(g.lineage.book[a.id].end > 0, "the book remembers them")
	g.time += 60 * Data.DAY
	Lineage._prune(g)
	ok(g.lineage.book.has(a.id) and g.lineage.book.has(b.id), "whoever has taught is never forgotten")

func test_who_may_teach_whom() -> void:
	var g := school()
	var a: Dictionary = g.disciples[0]
	ok(Lineage.problem(g, a.id, g.disciples[1]) != "", "too far along")
	ok(Lineage.problem(g, g.disciples[3].id, g.disciples[5]) != "", "too young to teach")
	Lineage.take(g, a.id, g.disciples[3])
	ok(Lineage.problem(g, g.disciples[1].id, g.disciples[3]) != "", "one teacher only")
	a.rank = 0
	eq(Lineage.problem(g, a.id, g.disciples[4]), "Has no room for another pupil", "one pupil without a hall")
	school_hall(g, 2)
	eq(Lineage.problem(g, a.id, g.disciples[4]), "", "more with one")
	var yes := 0
	for i in 60:
		var h := school(100 + i)
		var o := Lineage.odds(h, h.disciples[0].id, h.disciples[3])
		ok(o.chance >= 5 and o.chance <= 95, "odds stay odds")
		if Lineage.ask(h, h.disciples[0].id, h.disciples[3]): yes += 1
		else: ok(not Lineage.may_ask(h, h.disciples[3]), "a refusal stands for a while")
	ok(yes > 5 and yes < 58, "it is a matter of chance: %d" % yes)
	# The master teaches too, and an heir begins a line of their own.
	g.lineage.manner = "wind"
	var me := Lineage.me(g)
	Lineage.take(g, me, g.disciples[5])
	eq(g.disciples[5].ways.get("wind", 0), 1.0, "the manner the master chose")
	ok(Lineage.name_of(g, me) == g.me.name, "the master by name")

func test_a_lesson() -> void:
	var g := school()
	eq(Lecture.problem(g, Lineage.me(g)), "Needs a teaching hall", "it needs a hall")
	school_hall(g)
	var a: Dictionary = g.disciples[0]
	g.raid_warned = true
	for topic: String in ["way", "craft", "art"]:
		if topic == "art":
			var f := -1
			for x: int in g.arts: if g.arts[x].type == "form": f = x
			if f < 0: f = Arts.invent(g, "form", "metal", 1, "Test")
			a.forms[f] = 80.0
		g.lecture.next = 0
		g.time = (g.time / Data.DAY + 1) * Data.DAY + 9 * Data.HOUR
		school_ready(g)
		eq(Lecture.problem(g, a.id), "", "ready for " + topic)
		var forms := 0
		for d: Dictionary in g.disciples: forms += d.forms.size()
		ok(Lecture.begin(g, a.id, topic), "it begins: " + topic)
		ok(not Lecture.begin(g, a.id, topic), "one at a time")
		for i in (Lecture.LONG + Lecture.LATE + 1) * Data.HOUR:
			g.event = {}
			Sim.step(g)
			if not g.lecture.on: break
		ok(g.lecture.on.is_empty(), "it ends")
		eq(g.lecture.last.get("topic", ""), topic, "and is written down")
		ok(g.lecture.last.rows.size() >= 3, "most were there: %d" % g.lecture.last.rows.size())
	eq(g.lecture.held, 3, "three lessons")
	# What is heard depends on the hearer.
	var d: Dictionary = g.disciples[3]
	d.rest = 100.0
	var fresh := Lecture.ear(g, d, a.id, "way").chance as int
	d.rest = 10.0
	ok(Lecture.ear(g, d, a.id, "way").chance < fresh, "a tired hearer hears less")
	d.rest = 100.0
	Lineage.take(g, a.id, d)
	ok(Lecture.ear(g, d, a.id, "way").chance > fresh, "one's own teacher is easier to follow")

func school_ready(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		d.food = 100.0
		d.rest = 100.0
		d.mood = 70.0
		d.hp = Person.max_hp(d)
		d.pos = Vector2(World.center(g))
		d.downed = false
		d.task = {}

func test_peaks_and_quarrels() -> void:
	var g := school()
	school_hall(g, 3)
	for res: String in g.stock: g.stock[res] = 200
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	a.rank = 3
	b.rank = 3
	Lineage.take(g, a.id, g.disciples[3])
	var la := Lineage.line(g, a.line)
	ok(Lineage.peak_problem(g, la) != "", "two are not enough")
	Lineage.take(g, a.id, g.disciples[4])
	eq(Lineage.peak_problem(g, la), "", "three are")
	g.event = {"id": "line", "k": "peak", "a": la.id, "bent": "sword", "who": a.id}
	Events.choose(g, 0)
	ok(la.peak and g.event.is_empty(), "the peak is open")
	eq(g.disciples[3].bent, "sword", "and helps those who live on it")
	Lineage.content(g, la, -50)
	eq(g.disciples[3].bent, "", "but not while they sulk")
	Lineage.content(g, la, 50)
	# Wishes.
	la.peak.wish = {"kind": "gift", "until": g.time + 99, "had": 3}
	var was: float = la.peak.content
	ok(Lineage.grant(g, la) and la.peak.wish.is_empty() and la.peak.content > was, "a wish granted")
	la.peak.wish = {"kind": "gift", "until": g.time - 1, "had": 3}
	was = la.peak.content
	Lineage._wishes(g)
	ok(la.peak.content < was, "a wish forgotten")
	# A second line, and what is between them.
	Lineage.take(g, b.id, g.disciples[5])
	var lb := Lineage.line(g, b.line)
	ok(la.id != lb.id and la.word != lb.word, "two lines with two names")
	Lineage.open(g, lb, "pill")
	lb.peak = {"bent": "pill", "since": 0, "content": 60.0, "wish": {}, "next": g.time + 99999}
	for i in 4:
		g.lineage.rift = {}
		Lineage.push(g, la.id, lb.id, 60)
		g.event = {"id": "line", "k": "rift", "a": la.id, "b": lb.id, "why": i}
		eq(Events.view(g).options.size(), 4, "four ways")
		Events.choose(g, i)
		ok(g.event.is_empty() and Lineage.rift(g, la.id, lb.id) != 60, "it moves: %d" % i)
	for i in 3:
		g.event = {"id": "line", "k": "contest"}
		Events.choose(g, i)
		ok(g.event.is_empty() and g.lineage.cup > g.time, "a contest: %d" % i)
	g.event = {"id": "line", "k": "kneel", "who": g.disciples[2].id}
	g.disciples[2].stage = 1
	Events.choose(g, 0)
	ok(Lineage.is_me(g, g.disciples[2].master), "the master drinks the tea")

func test_lines_leave_no_one_stuck() -> void:
	for who in 3:
		var g := school(20 + who)
		for res: String in g.stock: g.stock[res] = 0
		school_hall(g)
		for x: int in [3, 4]: Lineage.take(g, g.disciples[0].id, g.disciples[x])
		Lineage.take(g, g.disciples[1].id, g.disciples[5])
		var a: int = g.disciples[0].line
		var b: int = g.disciples[1].line
		for l: int in [a, b]: Lineage.line(g, l).peak = {"bent": "book", "since": 0, "content": 60.0, "wish": {}, "next": g.time}
		for e: Dictionary in [{"k": "kneel", "who": g.disciples[2].id}, {"k": "peak", "a": a, "bent": "book", "who": g.disciples[0].id}, {"k": "contest"}, {"k": "rift", "a": a, "b": b, "why": 0}]:
			g.event = {"id": "line"}
			g.event.merge(e)
			var o: Array = Events.view(g).options
			ok(o[1][2] and o[-1][2], "the second and the last can always be chosen: " + e.k)
	# Whoever a matter was about may be gone by the time it is answered.
	var g := school(3)
	Lineage.take(g, g.disciples[0].id, g.disciples[3])
	for k: String in ["kneel", "peak", "rift"]:
		var who: int = g.disciples[0].id if k == "peak" else g.disciples[5].id
		g.event = {"id": "line", "k": k, "who": who, "a": g.disciples[0].line, "b": g.disciples[3].line, "bent": "book", "why": 1}
		var d := Person.find(g, who)
		Person.remove(g, d, true)
		if g.event:
			var v := Events.view(g)
			ok(v.options[-1][2], "still a way out: " + k)
			Events.choose(g, v.options.size() - 1)
		ok(g.event.is_empty(), "answered: " + k)
		if g.disciples.size() < 6: g.disciples.append(d)

func test_old_saves_have_lines() -> void:
	var n := Person.create(game(), Vector2.ZERO)
	for k: String in ["line", "gen", "steep", "ways", "bent", "asked"]: ok(n.has(k), "whoever comes later has it too: " + k)
	var g := school()
	g.disciples[3].master = g.disciples[0].id
	g.disciples[0].student = g.disciples[3].id
	g.erase("lineage")
	g.erase("lecture")
	for d: Dictionary in g.disciples: for k: String in ["line", "gen", "steep", "ways", "bent", "asked"]: d.erase(k)
	Sim.upgrade(g)
	eq(g.disciples[3].line, g.disciples[0].line, "teacher and pupil keep each other")
	ok(g.disciples[3].ways.size() > 0 and g.disciples[3].steep > 0, "and it shows")
	ok(g.lecture.auto == false, "nobody teaches unasked")
	for i in 2 * Data.DAY:
		g.event = {}
		Sim.step(g)

func test_every_old_save_has_lines() -> void:
	for f: String in DirAccess.get_files_at("res://tests"):
		if not f.ends_with(".save"): continue
		var g := SaveGame.load_game("res://tests/" + f)
		if g.is_empty(): continue
		ok(g.get("lineage", {}).has("next"), "%s has lines" % f)
		for d: Dictionary in Person.everyone(g): ok(d.line >= 0 and d.gen > 1 if Person.any(g, d.master) else d.line >= -1, "%s: %s stands in the line of their teacher" % [f, d.name])

func test_lines_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := []
	var g := school()
	for res: String in g.stock: g.stock[res] = 200
	school_hall(g, 3)
	for k: String in Lineage.MANNERS:
		var m: Dictionary = Lineage.MANNERS[k]
		said += [m.name, "%s: %s." % [m.name, Items.stat_text(m.plus).to_lower()]]
		for w: String in m.words: said += ["%s line" % w, "%s Peak" % w, "Side with the %s line" % w, "Side with %s Peak" % w, "The banner of %s Peak is up again." % w, "%s Peak: %s" % [w, "They want one more pupil"]]
	for k: String in Lineage.BENTS:
		said += [Lineage.BENTS[k].name, Lineage.BENTS[k].text + ".", "A peak of %s" % Lineage.BENTS[k].name.to_lower()]
		said.append(Lineage.wish_text({"peak": {"wish": {"kind": "gift"}, "bent": k}}) + ".")
	for k: String in Lineage.WISHES: said += [Lineage.WISHES[k].name, Lineage.WISHES[k].act]
	for t: Dictionary in Lecture.TOPICS.values(): said += ["%s %s" % [t.name, t.han], t.text + "."]
	for t: Array in Lecture.HEARD: said.append("%s %s" % t)
	for v: float in [0.0, 30.0, 50.0, 80.0]: said += [Lineage.rift_text(v), Lineage.content_text(v) + ".", Lineage.depth({"steep": v / 80.0})]
	var a: Dictionary = g.disciples[0]
	var b: Dictionary = g.disciples[1]
	a.rank = 3
	for w: Array in Lineage.odds(g, a.id, g.disciples[3]).why + Lecture.ear(g, g.disciples[3], a.id, "way").why: said.append(w[0])
	Lineage.take(g, a.id, g.disciples[3])
	Lineage.take(g, a.id, g.disciples[4])
	Lineage.take(g, g.disciples[3].id, g.disciples[5])
	said += Lineage.signs(g, g.disciples[5]) + ["%s before them." % Lineage.signs(g, g.disciples[5])[1]]
	Lineage.take(g, Lineage.me(g), b)
	b.master = -1
	b.line = -1
	Lineage.take(g, b.id, g.disciples[2])
	for e: Dictionary in [{"k": "kneel", "who": g.disciples[2].id}, {"k": "peak", "a": a.line, "bent": "book", "who": a.id}, {"k": "contest"}] + range(5).map(func(i: int) -> Dictionary: return {"k": "rift", "a": a.line, "b": b.line, "why": i}):
		if e.k == "contest": for l: int in [a.line, b.line]: Lineage.line(g, l).peak = {"bent": "book", "since": 0, "content": 60.0, "wish": {}, "next": g.time}
		g.event = {"id": "line"}
		g.event.merge(e)
		var v := Events.view(g)
		said += [v.title, v.text]
		for i: int in v.options.size(): said += [v.options[i][0], v.options[i][1]]
		for i: int in v.options.size():
			g.event = {"id": "line"}
			g.event.merge(e)
			if e.k in ["rift", "contest"]: Events.choose(g, i)
	for t: String in Works.gains("teach", 2): said.append(t)
	for t: Dictionary in g.log: said.append(t.text)
	for t: String in said:
		var z := Zh.of(t)
		ok(not latin.search(z), "%s -> %s" % [t, z])
	Zh.turn(false)

# --- rooms rebuilt with one element, and the legendary anchors ---

func _stuff(g: Dictionary, key: String, tier: int) -> void:
	var need := Refit.recipe(key)
	for el: String in need: for i: int in need[el]: g.vault.append(Essence.make(g, el, tier))

func test_a_room_is_rebuilt() -> void:
	for key: String in Refit.LIST:
		var g := staffed()
		g.goal = 20
		g.stock.spirit = 900
		var x: Dictionary = Refit.LIST[key]
		var r := put(g, x.type)
		var before := FengShui.power(g, r)
		ok(Refit.reach(g, key) == -1 and not Refit.begin(g, r.id, key, 0), "nothing to build %s with" % key)
		_stuff(g, key, 2)
		eq(Refit.reach(g, key), 2, "enough for %s" % key)
		var stones: float = g.stock.spirit
		ok(Refit.begin(g, r.id, key, 2), "begun: %s" % key)
		eq(Essence.goods(g).size(), 0, "they are used")
		ok(g.stock.spirit < stones and Works.wanted(r), "paid, and builders are wanted")
		Refit.stop(g, r)
		ok(g.stock.spirit == stones and Refit.reach(g, key) == 2 and not r.has("remake"), "all of it comes back")
		Refit.begin(g, r.id, key, 2)
		var n := 0
		while r.has("remake") and n < 9999:
			Works.work(g, r, 1.0)
			n += 1
		ok(r.has("spec") and n > 50, "built in %d steps" % n)
		eq(Refit.name_of(r), x.name, "it has its own name")
		if x.el: eq(Essence.element(r), x.el, "and its element")
		if x.has("force"): ok(FengShui.power(g, r) > before * 1.1, "%s does its work better: %.2f to %.2f" % [key, before, FengShui.power(g, r)])
		if x.has("best"): ok(Refit.best(g, x.type) > 1.3, "%s does more for everyone" % key)
		if x.has("sums"): ok(not Essence.sums(g).is_empty(), "%s is felt everywhere" % key)
		ok(Refit.problem(g, r, key, 2) != "", "not twice")
		Sim.demolish(g, r.id)
		eq(Essence.goods(g).size(), 1, "one of them is left when it is taken down")

func _oath_game(kind := "plain", goal := 12) -> Dictionary:
	var g := staffed()
	g.goal = goal
	g.next_raid = 9e9
	g.next_event = 9e9
	Tenets.begin(g, kind)
	return g

func _swear(g: Dictionary, k: String) -> void:
	g.oath.offer = [[k, ""]]
	g.oath.rest = 0
	ok(Tenets.swear(g, k), "sworn: " + k)

func test_an_oath_is_sworn() -> void:
	var g := _oath_game("plain", 4)
	ok(not Tenets.room(g), "nothing can be sworn before the fifth goal")
	g.goal = 5
	ok(Tenets.room(g), "then one can")
	ok(Tenets.swear_problem(g, "sword") != "", "but only what was laid out")
	Tenets.daily(g)
	eq(g.oath.offer.size(), 3, "three are laid out")
	var k: String = g.oath.offer[0][0]
	ok(Tenets.swear(g, k), "one is sworn")
	ok(Tenets.has(g, k) and g.oath.offer.is_empty() and not Tenets.room(g), "it is held, and there is no room for a second")
	g.goal = 10
	g.oath.offer = [["sword", ""], ["mercy", ""], ["fang", ""]]
	ok(Tenets.swear_problem(g, "sword" if k != "sword" else "mercy") != "", "the next has to wait")
	g = _oath_game()
	_swear(g, "mercy")
	g.oath.offer = [["fang", ""]]
	g.oath.rest = 0
	ok(Tenets.swear_problem(g, "fang") != "", "teeth and mercy do not go together")
	for i in 40:
		Tenets.lay(g)
		ok(not g.oath.offer.any(func(o: Array) -> bool: return o[0] in ["fang", "mercy"]), "neither is it laid out")

func test_beliefs_live_by_deeds() -> void:
	var g := _oath_game()
	_swear(g, "letters")
	var z: float = Tenets.of(g, "letters").zeal
	g.written += 1
	Tenets.daily(g)
	ok(Tenets.of(g, "letters").zeal > z, "a new art feeds it")
	z = Tenets.of(g, "letters").zeal
	Tenets.daily(g)
	ok(Tenets.of(g, "letters").zeal <= z, "once")
	Tenets.of(g, "letters").zeal = 100.0
	for i in 10: Tenets.daily(g)
	ok(Tenets.of(g, "letters").zeal < 90, "and what burns high has to be fed")
	Tenets.of(g, "letters").zeal = z
	_swear(g, "mercy")
	z = Tenets.of(g, "mercy").zeal
	g.held.searched += 1
	Tenets.daily(g)
	ok(Tenets.of(g, "mercy").zeal < z - 20, "a torn memory hurts it")
	g.held.searched += 3
	Tenets.daily(g)
	ok(not Tenets.has(g, "mercy"), "and in the end it breaks")
	eq(g.oath.broken, 1, "which is counted")
	z = Tenets.of(g, "letters").zeal
	g.time += 12 * Data.DAY
	Tenets.daily(g)
	ok(Tenets.of(g, "letters").zeal < z, "what nobody does fades")

func test_beliefs_change_rules() -> void:
	var g := _oath_game("plain", 16)
	var d: Dictionary = g.disciples[0]
	Arts.tally(g, d)
	var hit := Person.attack(d)
	var qi: float = d.sum.get("qi", 0.0)
	_swear(g, "sword")
	ok(Person.attack(d) > hit * 1.04, "swords hit harder")
	_swear(g, "fang")
	ok(d.sum.get("qi", 0.0) > qi, "teeth gather Qi")
	eq(Tenets.accords(g).size(), 1, "the two carry each other")
	ok(Tenets.tilt(g, "iron") > 0 and Tenets.tilt(g, "reed") < 0, "dark sects like it, and upright ones do not")
	g = _oath_game("plain", 16)
	eq(Tenets.sells(g), 1.0, "no belief, no change")
	var s: Dictionary = g.region.sites[0]
	d = g.disciples[0]
	var far := Region.road(s, [d], g)
	_swear(g, "coin")
	ok(Tenets.sells(g) > 1.1, "merchants sell for more")
	_swear(g, "road")
	ok(Region.road(s, [d], g) < far or far < 5, "the road is shorter")
	eq(Region.road(s, [d]), far, "for us")
	_swear(g, "cauldron")
	ok(Tenets.pace(g, "alchemy") > 1.2 and Tenets.pace(g, "build") == 1.0, "pills go faster, and nothing else does")
	ok(not Tenets.room(g), "three are enough")
	ok(Tenets.give_up(g, "cauldron") and Tenets.room(g), "one can be taken back")

func test_beliefs_are_tested() -> void:
	for k: String in Tenets.LIST:
		for i in 3:
			for luck in 4:
				var g := _oath_game()
				g.oath.rng = 11 + luck * 977
				for res: String in g.stock: g.stock[res] = 99
				_swear(g, k)
				g.event = {"id": "oath", "tenet": k, "who": Tenets._best(g, Tenets._skill(k)).id}
				var v := Events.view(g)
				eq(v.options.size(), 3, "three ways")
				ok(v.options[2][2], "the last can always be taken")
				var z: float = Tenets.of(g, k).zeal
				Events.choose(g, i)
				ok(g.event.is_empty() and Tenets.of(g, k).zeal != z, "%s %d changes it" % [k, i])
	# Even with empty stores and nobody fit to go.
	for k: String in Tenets.LIST:
		var g := _oath_game()
		_swear(g, k)
		for res: String in g.stock: g.stock[res] = 0
		for d: Dictionary in g.disciples: d.downed = true
		g.event = {"id": "oath", "tenet": k, "who": -1}
		var v := Events.view(g)
		ok(v.options[2][2], "something can be done")
		Events.choose(g, 2)
		ok(g.event.is_empty(), "and is")
		ok(g.stock.spirit >= 0, "nobody goes into debt over it")

func test_challengers_come() -> void:
	var g := _oath_game("sword")
	g.time += 6 * Data.DAY - int(Brain.hour(g) * Data.HOUR) + 10 * Data.HOUR
	Tenets.hourly(g)
	ok(g.event.get("tenet", "") == "duel", "somebody comes to the gate")
	var won := 0
	for i in 60:
		var c := g.duplicate(true)
		c.oath.rng = i * 7919
		Events.choose(c, 0)
		won += c.oath.duels
	ok(won > 5 and won < 60, "it can go either way: %d" % won)
	var z: float = Tenets.of(g, "sword").zeal
	Events.choose(g, 2)
	Tenets.daily(g)
	ok(Tenets.of(g, "sword").zeal < z - 10, "bowing costs belief")

func test_kinds_of_sect() -> void:
	for k: String in Tenets.KINDS:
		var g := game(31)
		Tenets.begin(g, k)
		eq(g.oath.held.size(), 0 if k == "plain" else 1, k + " believes what it was founded on")
		for t: String in Tenets.KINDS[k].get("opens", []): ok(Goals.unlocked(g, t), k + " can build " + t)
		match k:
			"sword": ok(g.disciples[0].traits.has("swordheart") and g.disciples[0].gear.has("weapon"), "one is born to it")
			"yao": ok(g.disciples.all(func(d: Dictionary) -> bool: return Spirits.folk(d) == "beastborn") and g.den.size() == 2, "all of them were beasts")
			"temple": ok(Faith.open(g) and Faith.villages(g).size() == 1, "one village prays")
			"dark": ok(g.creed == "demonic" and Demonic.walkers(g).size() == 1 and Tenets.called(g) == "Demonic sect", "the other road")
		for i in Data.DAY * 9:
			Sim.step(g)
			if g.event: last_answer(g)
		ok(not g.lost and g.disciples.size() >= 2, k + " lives through nine days")

func test_the_gate_hears_what_we_are() -> void:
	var g := _oath_game("yao")
	var beasts := 0
	for i in 200: beasts += int(Admission.applicant(g).traits.has("beastborn"))
	ok(beasts > 12, "beasts come to a sect of beasts: %d" % beasts)
	g = _oath_game()
	var before: int = g.rng
	Tenets.draw(g, g.disciples[0])
	eq(g.rng, before, "a sect without a belief draws nobody in particular")
	_swear(g, "coin")
	before = g.rng
	for i in 30: Tenets.draw(g, g.disciples[0])
	Tenets.daily(g)
	Tenets.lay(g)
	eq(g.rng, before, "and beliefs have dice of their own")

func test_old_saves_have_no_oath_yet() -> void:
	for f: String in ["v0.4", "v0.5"]:
		var g: Dictionary = SaveGame.load_game("res://tests/%s.save" % f)
		if g.is_empty(): continue
		ok(g.has("oath") and g.oath.held.is_empty(), "an old sect has not sworn")
	var g := game()
	g.erase("oath")
	eq(Tenets.sums(g), {}, "and nothing breaks before it can")
	Sim.upgrade(g)
	ok(g.oath.kind == "plain", "it is given room for one")

func test_beliefs_in_chinese() -> void:
	Zh.on = true
	Zh.missed = {}
	Zh.leave(["Test"])
	var say := func(t: String) -> void: if t: Zh.of(t)
	for k: String in Tenets.LIST:
		var x: Dictionary = Tenets.LIST[k]
		for t: String in [x.name, x.sect, x.rule + ".", "It grows: %s." % x.keep.to_lower(), "It suffers: %s." % x.breaks_text.to_lower() if x.breaks_text else "", "Everyone: %s." % Tenets.sums_text(x.plus) if x.plus else "", x.name + "."]: say.call(t)
		var g := _oath_game()
		_swear(g, k)
		for i in 3:
			for who: int in [g.disciples[0].id, -1]:
				g.event = {"id": "oath", "tenet": k, "who": who}
				var v := Events.view(g)
				say.call(v.title)
				say.call(v.text)
				for o: Array in v.options:
					say.call(o[0])
					say.call(o[1])
			g.event.who = g.disciples[0].id
			for res: String in g.stock: g.stock[res] = 99
			Events.choose(g, i)
		for l: Dictionary in g.log: say.call(l.text)
		Tenets.give_up(g, k)
		say.call(g.log[-1].text)
	for k: String in Tenets.LIST: ok(TenetsPage.SEAL.has(k), k + " has a character of its own")
	for k: String in Tenets.WHY: say.call(Tenets.WHY[k] % 3 + ".")
	for k: String in Tenets.SAYS: say.call(Tenets.SAYS[k])
	for a: Dictionary in Tenets.ACCORDS: for t: String in [a.name, "These two carry each other. Everyone: %s." % Tenets.sums_text(a.plus), "Two of our beliefs carry each other: %s." % a.name]: say.call(t)
	for k: String in Tenets.KINDS: for t: String in [Tenets.KINDS[k].name, Tenets.KINDS[k].text + "."]: say.call(t)
	var g := _oath_game("sword")
	Tenets._challenge(g)
	for o: Array in Events.view(g).options + [[Events.view(g).title, Events.view(g).text]]: for i in 2: say.call(o[i])
	for i in 3:
		for r in 6:
			var c := g.duplicate(true)
			c.oath.rng = r * 7919
			if Events.view(c).options[i][2]: Events.choose(c, i)
			for l: Dictionary in c.log: say.call(l.text)
	for t: String in ["The sect could swear to something", "What we stand for", "What this sect believes", "Won a duel", "Lost a duel at our own gate", "Nothing comes of it", "Incense", "Duels", "Taken in battle",
		Tenets.give_up_text("sword") + ". No new oath for 6 days.", "I did not come here to swear that", "I would have sworn it alone", "They took it down as if it had been a curtain", "Nobody asks me to believe that any more", "Test keeps thinking about it.", "Heyu would live by it gladly.", "Our training yard was built for it.", "They ran, and their purses did not: 5 spirit stones.", "Three are enough for any sect.", "Nobody has thought of it.", "The last oath is still in the air. Wait 3 days.", "It cannot stand beside this: One pot, one roof.", "We have sworn that already."]: say.call(t)
	if OS.has_environment("ALLOF"): for t: String in Zh.missed: print("ZZ ", t)
	eq(Zh.missed.size(), 0, "all of it can be said in Chinese: %s" % [Zh.missed.keys().slice(0, 6)])
	Zh.on = false

func test_work_that_waits_calls_louder() -> void:
	var g := staffed()
	var r := put(g, "hall")
	r.remake = {"key": "pool", "tier": 0, "p": 0.0, "used": [], "fee": 0, "since": g.time}
	var now := Works.call_for(g, r)
	g.time += 3 * Data.DAY
	ok(Works.call_for(g, r) > now * 1.5, "three days later it calls louder")
	g.time += 90 * Data.DAY
	ok(Works.call_for(g, r) <= now * 2.0, "but not without end")
	r = {"done": false}
	eq(Works.call_for(g, r), 1.6, "ordinary building calls as it always did")
	eq(Works.call_for(g, {"done": true, "up": 0.2}), 1.1, "and so does raising")
	# People at home do build it.
	g = staffed()
	g.goal = 12
	g.next_raid = 9e9
	for res: String in g.stock: g.stock[res] = 200
	r = put(g, "hall")
	_stuff(g, "pool", 0)
	ok(Refit.begin(g, r.id, "pool", 0), "begun")
	for i in Data.DAY * 6:
		Sim.step(g)
		if g.event: Events.choose(g, 0 if Events.view(g).options[0][2] else 1)
		fence(g)
		if r.has("spec"): break
	ok(r.has("spec"), "done within six days")

func test_a_better_rank_builds_a_better_room() -> void:
	var g := staffed()
	var r := put(g, "hall")
	var last := 0
	for t in 5:
		r.spec = {"key": "pool", "tier": t, "fine": false}
		ok(Refit.qi(r) > last, "rank %d gives more" % t)
		last = Refit.qi(r)
	r.spec.fine = true
	ok(Refit.qi(r) > last, "and a fine one more still")
	# The hall of five suits every law.
	r.spec = {"key": "five", "tier": 2, "fine": false}
	var d: Dictionary = g.disciples[0]
	for l: String in ["greenwood", "ember", "mountain", "blade", "tide"]:
		d.law = l
		ok(Cultivation.qi_reasons(g, d, r).any(func(w: Array) -> bool: return w[0] == "Hall element and law" and w[1] == 30), "the hall of five suits %s" % l)
	# Lower things are spent before higher ones.
	r.erase("spec")
	g.goal = 20
	g.stock.spirit = 900
	_stuff(g, "pool", 1)
	_stuff(g, "pool", 3)
	ok(Refit.begin(g, r.id, "pool", 1), "begun")
	ok(Essence.goods(g).all(func(it: Dictionary) -> bool: return it.tier == 3), "the good ones are kept")

func test_things_set_in_a_room() -> void:
	var g := staffed()
	g.goal = 12
	var r := put(g, "forge")
	var plain := Essence.make(g, "water", 4)
	g.vault = [plain]
	ok(Essence.place(g, r, plain.id) and Essence.element(r) == "water", "a material turns the room too")
	eq(Essence.strength(r), 2.5, "but half as strongly as a rebuilt one")
	ok(Essence.LOOSE.max() < Essence.STEADY and Essence.LOOSE[4] < Refit.STEADY[4], "and steadies it less")
	Essence.take_out(g, r)
	eq(g.vault, [plain], "and back it goes")
	# It makes way when the room is rebuilt.
	_stuff(g, "star", 0)
	g.stock.spirit = 900
	Essence.place(g, r, plain.id)
	ok(Refit.begin(g, r.id, "star", 0), "begun around it")
	while r.has("remake"): Works.work(g, r, 1.0)
	ok(not r.has("anchor") and g.vault == [plain] and Essence.element(r) == "fire", "and it is in the stores again")
	ok(not Essence.place(g, r, plain.id), "nothing weaker goes into a rebuilt room")
	r.erase("spec")
	for k: String in Essence.LEGENDS:
		var it := Essence.legend(g, k)
		g.vault = [it]
		var el := "metal" if k == "stone" else Essence.LEGENDS[k].el as String
		var would := Essence.would(g, r, it, el)
		ok(Essence.place(g, r, it.id, el), "set: %s" % k)
		eq(Essence.element(r), el, "a room of %s" % el)
		eq(int(FengShui.score(g, r).score), would, "as the page said")
		ok(g.vault.is_empty() and Essence.ours(g).has(k), "it is in the room")
		if Essence.awake(g, r): ok(k in g.anchors.awake, "and awake")
		Essence.take_out(g, r)
		ok(g.vault.size() == 1 and g.anchors.awake.is_empty() and Essence.element(r) == "fire", "and out again")
	# In a rebuilt room only one of the same element.
	r.spec = {"key": "star", "tier": 1, "fine": false}
	g.vault = [Essence.legend(g, "eye"), Essence.legend(g, "crow"), Essence.legend(g, "stone")]
	ok(not Essence.place(g, r, g.vault[0].id), "water does not go into the forge of fire")
	ok(Essence.place(g, r, g.vault[1].id), "the feather does")
	ok(Essence.place(g, r, g.vault[1].id) and r.anchor.el == "fire", "and the stone, as fire")
	eq(g.vault.size(), 2, "one at a time")
	Sim.demolish(g, r.id)
	ok(Essence.ours(g).size() == 3, "none is lost when the room goes")

func test_what_the_legends_do() -> void:
	var g := staffed()
	var d: Dictionary = g.disciples[0]
	var r := put(g, "yard")
	var field := put(g, "field")
	var set_one := func(k: String) -> void:
		Essence.take_out(g, r)
		g.vault = [Essence.legend(g, k)]
		Essence.place(g, r, g.vault[0].id, "earth")
		g.anchors.awake = [k]
		for o: Dictionary in g.disciples: Arts.tally(g, o)
	var was := Essence.force(g, field)
	set_one.call("ladder")
	ok(is_equal_approx(Essence.force(g, field) - was, 0.2), "the fields grow")
	set_one.call("seal")
	eq(Essence.firm(g), 2.0, "the walls stand")
	for x: Array in [["dawn", "attack"], ["eye", "insight"], ["stone", "mood"], ["seal", "armor"]]:
		g.anchors.awake = []
		Arts.tally(g, d)
		var low := Person.sum(d, x[1])
		set_one.call(x[0])
		ok(Person.sum(d, x[1]) > low, "%s gives everyone %s" % x)
	set_one.call("crow")
	var dorm: Dictionary = g.rooms.filter(func(o: Dictionary) -> bool: return o.type == "dorm")[0]
	g.time = Data.DAY * Data.SEASON_DAYS * 4 + 10
	ok(Climate.reading(g, dorm).at > 8, "no room is cold")
	# Proud: asleep in a bad place.
	g.vein.fill(-3.0)
	ok(not Essence.awake(g, r) or FengShui.score(g, r).score >= 0, "it sleeps where it is bad")

func test_what_a_turned_room_does_for_people() -> void:
	var g := staffed()
	var r := put(g, "yard")
	var d: Dictionary = g.disciples[0]
	for o: Dictionary in g.disciples: o.pos = Vector2(-9, -9)
	d.pos = Vector2(r.x + 1, r.y + 1)
	d.hp = 10.0
	d.demon = 50.0
	d.insight = 10.0
	var by := {"wood": "grove", "fire": "flame", "earth": "soil", "metal": "edge", "water": "pool"}
	for el: String in Data.ELS:
		r.spec = {"key": by[el], "tier": 2, "fine": false}
		var was := [d.hp, d.demon, d.insight, d.skills.combat]
		Essence.hourly(g)
		var now := [d.hp, d.demon, d.insight, d.skills.combat]
		var i: int = {"wood": 0, "earth": 1, "water": 2, "metal": 3}.get(el, -1)
		for k in 4: ok((now[k] != was[k]) == (k == i), "%s changes only what it says: %d" % [el, k])

func test_the_circle_of_five() -> void:
	var g := staffed()
	put(g, "field")
	var d: Dictionary = g.disciples[0]
	Essence.settle(g)
	var mood := Person.sum(d, "mood")
	var by := ["grove", "flame", "soil", "edge", "pool"]
	var rooms: Array = g.rooms.slice(0, 5)
	eq(rooms.size(), 5, "five rooms")
	for i in 5:
		eq(g.anchors.ring, -1, "not yet")
		rooms[i].spec = {"key": by[i], "tier": 3 if i else 1, "fine": false}
		Essence.settle(g)
	eq(g.anchors.ring, 1, "closed, as strong as the weakest")
	ok(Person.sum(d, "mood") > mood, "and everyone feels it")
	rooms[2].erase("spec")
	Essence.settle(g)
	eq(g.anchors.ring, -1, "broken")
	eq(Person.sum(d, "mood"), mood, "and gone again")
	rooms[2].spec = {"key": "five", "tier": 2, "fine": false}
	Essence.settle(g)
	eq(g.anchors.ring, 1, "the hall of five stands for the missing one")

func test_materials_are_ordinary_goods() -> void:
	var g := staffed()
	var d: Dictionary = g.disciples[0]
	for el: String in Data.ELS:
		var last := 0.0
		for t in 5:
			var it := Essence.make(g, el, t)
			var v: float = Items.stats(it, d).values()[0]
			ok(v > last, "%s of rank %d gives its wearer more" % [el, t])
			last = v
			ok(Items.describe(g, it, d) != "" and Items.tier_text(it) != "" and Items.stamp(it) != "", "it can be described")
	var it := Essence.make(g, "metal", 3)
	g.vault = [it]
	Items.give(g, d, it)
	ok(Items.all_of(d).has(it), "given")
	Items.take_off(g, d, "charm")
	g.vault = [Essence.make(g, "fire", 2), Essence.legend(g, "crow")]
	Items.outfit(g, "battle")
	eq(g.vault.size(), 2, "they are not lent out as charms")
	var had: float = g.stock.spirit
	Items.sell(g, g.vault[0])
	ok(g.stock.spirit > had and g.vault.size() == 1, "sold")

func test_materials_are_found_joined_and_turned() -> void:
	var won := 0
	var g := staffed()
	g.goal = 20
	for i in 200:
		g.stock.spirit = 500
		g.vault = []
		for k in 3: g.vault.append(Essence.make(g, "wood", 1))
		var how := Essence.fuse(g, g.vault[0].id)
		won += how
		eq(g.vault.size(), 1 if how else 2, "three become one, or one is lost")
		if how: eq(g.vault[0].tier, 2, "a rank higher")
	ok(won > 60 and won < 190, "a matter of chance: %d" % won)
	g.vault = [Essence.make(g, "wood", 4)]
	for el: String in ["fire", "earth", "metal", "water", "wood"]:
		ok(Essence.turn(g, g.vault[0].id), "turned")
		ok(g.vault[0].el == el and g.vault[0].essence == el and Essence.KINDS[el].name in g.vault[0].name, "along the circle")
	# Three primal ones may become the one there is.
	for i in 200:
		g.stock.spirit = 500
		g.vault = g.vault.filter(func(it: Dictionary) -> bool: return it.has("legend"))
		if g.vault: break
		for k in 3: g.vault.append(Essence.make(g, "wood", 4))
		Essence.fuse(g, g.vault[0].id)
	ok(g.vault.size() == 1 and g.vault[0].legend == "ladder", "the branch")
	for k in 3: g.vault.append(Essence.make(g, "wood", 4))
	eq(Essence.fuse(g, g.vault[1].id), -1, "there is only one")
	g.vault = []
	g.cores["fire"] = 3
	ok(Essence.press(g, "fire") and not Essence.press(g, "fire"), "three cores, one ember")
	g.vault = []
	var tiers := {}
	for i in 600: Essence.hook(g, "realm")
	for a: Dictionary in Essence.goods(g): tiers[a.tier] = tiers.get(a.tier, 0) + 1
	ok(tiers.size() == 5 and tiers[0] > tiers[3] and tiers[4] < 60, "the great ones are rare: %s" % tiers)
	eq(Essence.ours(g).size(), 6, "all six turn up in the end")
	eq(g.vault.filter(func(it: Dictionary) -> bool: return it.has("legend")).size(), 6, "and none of them twice")
	g.goal = 5
	g.vault = []
	for i in 200: Essence.hook(g, "war")
	ok(g.vault.all(func(a: Dictionary) -> bool: return a.tier <= 1 and not a.has("legend")), "and not early")
	g.goal = 20
	var lies := 0
	for i in 200:
		g.anchors.offer = {}
		g.anchors.next = 0
		Essence._offers(g)
		var o: Dictionary = g.anchors.offer
		ok(o.price > 0 and o.what.tier <= o.says, "an offer")
		lies += int(o.what.tier < o.says)
		g.stock.spirit = 9999
		ok(Essence.buy(g) and g.anchors.offer.is_empty(), "bought")
	ok(lies > 5 and lies < 60, "some lie: %d" % lies)

func test_old_saves_have_anchors() -> void:
	var g := game()
	g.erase("anchors")
	Sim.upgrade(g)
	ok(g.anchors.ring == -1 and g.anchors.awake.is_empty(), "nothing yet")
	for i in Data.DAY: Sim.step(g)

func test_specialty_rooms_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := []
	var g := staffed()
	g.goal = 20
	for res: String in g.stock: g.stock[res] = 900
	for k: String in Refit.LIST:
		var x: Dictionary = Refit.LIST[k]
		var need := Refit.recipe(k)
		said += [x.name, x.text, "Built out of %s, with %s." % [Data.a_room(x.type), ", ".join(need.keys().map(func(el: String) -> String: return "%s × %d" % [Essence.KINDS[el].name, need[el]]))], "Built out of %s." % Data.a_room(x.type),
			"We have %s." % ", ".join(need.keys().map(func(el: String) -> String: return "%s %d/%d" % [Essence.KINDS[el].name, 0, need[el]])), "Being rebuilt as the %s. It stays in use meanwhile." % x.name.to_lower(), "Rebuild the %s here, feng shui %+d: %d spirit stones" % [Data.ROOMS[x.type].name.to_lower(), 8, 12], "Rebuild the %s here, feng shui %+d: %d spirit stones" % [x.name.to_lower(), 8, 12],
			"Something for the %s" % x.name.to_lower(), "In the %s" % x.name.to_lower(), "Asleep in the %s: the feng shui there is bad" % x.name.to_lower()]
		for t in 5:
			said.append("%s, %s" % [x.name, Essence.TIERS[t][0]])
			for s: String in Refit.gives(k, {"tier": t, "fine": t == 2}): said.append(s + ".")
		var r := put(g, x.type)
		r.spec = {"key": k, "tier": 1, "fine": false}
		for w: Array in FengShui.score(g, r).why: said.append(w[0])
		for w: Array in Climate.reading(g, r).why: said.append(w[0])
		if x.type == "hall": for w: Array in Cultivation.qi_reasons(g, g.disciples[0], r): said.append(w[0])
		g.rooms.erase(r)
	for t in 5: said.append("%s %s" % ["With things of this rank:", Essence.TIERS[t][0]])
	for el: String in Data.ELS:
		said += [Essence.KINDS[el].text, "Turn it into %s (%d spirit stones)" % [Data.EL_NAME[el].to_lower(), 7], "This room was rebuilt for %s." % Data.EL_NAME[el].to_lower()]
		var into := Refit.LIST.keys().filter(func(k: String) -> bool: return Refit.recipe(k).has(el)).map(func(k: String) -> String: return Refit.LIST[k].name)
		said.append(", ".join(into) + ".")
		for t in 5:
			var it := Essence.make(g, el, t)
			said.append(Essence.aura_text(el, (t + 1) * 0.5) + ".")
			said += [it.name, Items.describe(g, it), Items.cap(Items.tier_text(it)), "Worn: %s." % Items.stat_text(Items.stats(it)).to_lower(), "%s. %s" % [Items.cap(Items.tier_text(it)), Items.describe(g, it)], "%s. %s." % [Items.cap(Items.tier_text(it)), Items.describe(g, it)]]
	for k: String in Essence.LEGENDS:
		var it := Essence.legend(g, k)
		said += [it.name, Essence.LEGENDS[k].text, Essence.LEGENDS[k].more + ".", "%s. %s" % [Items.cap(Items.tier_text(it)), Items.describe(g, it)], "%s. %s." % [Items.cap(Items.tier_text(it)), Items.describe(g, it)], "The %s is being carried by one of ours." % it.name]
		for r: Dictionary in g.rooms:
			g.vault = [it]
			if not Essence.place(g, r, it.id, "water"): continue
			for w: Array in FengShui.score(g, r).why: said.append(w[0])
			for w: Array in Climate.reading(g, r).why: said.append(w[0])
			Essence.take_out(g, r)
	for n in 5: said.append(Items.stat_text(Essence.ring_plus(n)) + ".")
	for r: Dictionary in g.rooms: for el: String in Data.ELS: said.append(AnchorPage._turns(r, el))
	for el: String in Data.ELS: said.append(AnchorPage._turns({"type": "forge", "mat": "jade", "anchor": Essence.legend(g, "crow")}, el))
	for way: String in Essence.WAYS: for i in 40: Essence.hook(g, way)
	for i in 6:
		g.anchors.offer = {}
		g.anchors.next = 0
		Essence._offers(g)
		said.append(Essence.says(g.anchors.offer))
		Essence.buy(g)
	for i in 8:
		var three := [Essence.make(g, "wood", i % 5), Essence.make(g, "wood", i % 5), Essence.make(g, "wood", i % 5)]
		g.vault += three
		g.stock.spirit = 900
		Essence.fuse(g, three[0].id)
	Essence.turn(g, Essence.goods(g)[0].id)
	g.cores.fire = 3
	Essence.press(g, "fire")
	for t: Dictionary in g.log: said.append(t.text)
	for t: String in said:
		var z := Zh.of(t)
		ok(not latin.search(z), "%s -> %s" % [t, z])
	Zh.turn(false)

# --- the wide world ---

func _wide(goal := 12, s := 7) -> Dictionary:
	var g := game(s)
	g.goal = goal
	g.fame = 40
	for res: String in g.stock: g.stock[res] = 300
	return g

func test_the_world_is_laid_out() -> void:
	var g := _wide()
	eq(g.concord.veins.size(), 3, "three great veins")
	ok(g.concord.veins.keys().all(func(id: int) -> bool: return Region.LAND.has(Region.site(g, id).kind)), "all of them on land that can be held")
	ok(Concord.serving(g, "").size() >= 2, "two small sects serve nobody at first")
	g = _wide(5)
	Concord.daily(g)
	eq(g.throne.tax, 0, "nobody taxes a sect that nobody knows")
	var a := game(3)
	var b := game(3)
	Throne.daily(b)
	eq(a.rng, b.rng, "the wide world has its own dice")

func test_veins_are_held_and_shared() -> void:
	var g := _wide()
	var id: int = g.concord.veins.keys()[0]
	var d: Dictionary = g.disciples[0]
	Arts.tally(g, d)
	var before: float = d.sum.get("qi", 0.0)
	Concord._give(g, id, "us")
	ok(d.sum.get("qi", 0.0) >= before + 5, "a vein of ours lets everyone breathe better")
	var alone: float = d.sum.qi
	g.concord.veins[id].share = "reed"
	Concord.settle(g)
	ok(d.sum.qi < alone, "half of it is less")
	Concord._give(g, id, "moss")
	eq(Concord.part(g, id), 0.0, "what is theirs is not ours")
	g.sects.moss.rel = 100.0
	for i in 12:
		g.concord.veins[id].erase("asked")
		if Concord.ask_share(g, id): break
	eq(Concord.part(g, id), 0.5, "friends share when they are asked")
	Region.site(g, id).owner = "iron"
	Concord._veins(g)
	eq(Concord.part(g, id), 0.0, "and the next to hold it has promised nothing")

func test_a_vein_is_asked_for() -> void:
	for i in 3:
		var g := _wide()
		var id: int = g.concord.veins.keys()[0]
		Concord._give(g, id, "us")
		g.event = {"id": "concord", "what": "vein", "vein": id, "sect": "cinder", "who": g.disciples[0].id}
		eq(Events.view(g).options.size(), 3, "three answers")
		Events.choose(g, i)
		ok(g.event.is_empty(), "it is answered")
		if i == 0: eq(g.concord.veins[id].share, "cinder", "half is theirs")


func test_leagues_and_dues() -> void:
	var g := _wide()
	ok(Concord.found_problem(g) != "", "a league needs friends")
	for id: String in ["reed", "moss"]: g.sects[id].rel = 60.0
	ok(Concord.found(g), "with two of them it is founded")
	ok(Concord.sworn(g, "reed") and Concord.helps(g, "reed") and not Concord.helps(g, "moss"), "one of them sends fighters")
	Guests.call_allies(g)
	eq(g.guests.size(), 2, "two of them")
	Concord.leave(g)
	ok(Concord.league_of(g, "us").is_empty() and g.concord.leagues.is_empty(), "a league without its head is no league")
	var l := Concord._league(g, "reed", ["moss"])
	ok(Concord.join(g, l), "a seat in somebody else's")
	g.stock.spirit = 100
	g.time = l.due
	Concord._leagues(g)
	ok(g.stock.spirit <= 100 - Concord.DUES, "costs its dues")
	Sects.fall(g, "reed")
	ok(Concord.league_of(g, "us").is_empty(), "it falls with its head")

func test_small_sects_serve() -> void:
	var g := _wide()
	var k: String = Concord.serving(g, "")[0]
	ok(Concord.take_problem(g, k) != "", "they want to know us first")
	for i in 4:
		g.concord.small[k].gift = -99999
		Concord.gift(g, k)
	ok(Concord.take(g, k), "then they come")
	var res: String = Concord.SMALL[k].gives.keys()[0]
	var had: int = g.stock[res]
	g.time = g.concord.small[k].pay
	Concord._small(g)
	ok(g.stock[res] > had, "and send tribute")
	for n in Concord.TROUBLES.size():
		for i in 3:
			g.event = {"id": "concord", "what": "small", "small": k, "n": n, "who": g.disciples[0].id}
			Events.choose(g, i)
			ok(g.event.is_empty(), "their trouble %d is answered with %d" % [n, i])
	g.concord.small[k].trust = 5.0
	Concord._small(g)
	ok(g.concord.small[k].lord not in ["us", ""], "who is let down finds somebody better")

func test_the_assembly_votes() -> void:
	for s in 6:
		var g := _wide(12, s)
		g.fame = 60
		g.concord.blame = 40.0 if s % 2 else 0.0
		g.wars = [{"a": "iron", "b": "reed", "until": g.time + 5 * Data.DAY}]
		Concord.begin(g)
		eq(g.event.list.size(), 4, "three matters and a chair")
		if s % 2: eq(g.event.list[0].k, "blame", "whoever is talked about is talked about first")
		var steps := 0
		while g.event and steps < 60:
			var v := Events.view(g)
			ok(v.options[-1][2], "the last answer can always be given")
			ok(v.title != "" and not v.text.contains("%s"), "and it reads well")
			Events.choose(g, (steps + s) % v.options.size() if steps < 40 else v.options.size() - 1)
			steps += 1
		ok(steps < 60, "an assembly ends")
		ok(g.concord.next > g.time, "and another comes")

func test_every_motion_does_something() -> void:
	var g := _wide()
	var id: int = g.concord.veins.keys()[0]
	Concord._pass(g, {"k": "truce"})
	ok(g.sects.keys().all(func(x: String) -> bool: return War.quiet(g, x)) and War.barred(g, "iron") != "", "nobody strikes first")
	Concord._pass(g, {"k": "vein", "vein": id, "a": "kite"})
	eq(Region.site(g, id).owner, "kite", "a vein changes hands")
	Concord._pass(g, {"k": "ourvein", "vein": id})
	eq(Region.site(g, id).owner, "us", "or becomes ours")
	g.wars = [{"a": "iron", "b": "reed", "until": 0}]
	Concord._pass(g, {"k": "peace", "a": "iron", "b": "reed"})
	ok(g.wars.is_empty(), "a war ends")
	var had: float = g.sects.iron.power
	Concord._pass(g, {"k": "censure", "a": "iron"})
	ok(g.sects.iron.power < had, "the proud are made smaller")
	Concord._pass(g, {"k": "roads"})
	ok(Concord.sells(g) > 1.05, "roads are good for trade")

func test_a_victory_without_a_war() -> void:
	var g := _wide()
	for i in 3:
		ok(not g.concord.crowned, "not yet")
		Concord._pass(g, {"k": "chair", "a": "us"})
	ok(g.concord.crowned and g.concord.crown == "new", "three times head of all sects")
	eq(Concord.voices(g, "us"), 3, "with a great name and a chair we have three voices")
	for id: String in g.sects: g.sects[id].rel = 80.0
	g.concord.chair = ""
	Concord.begin(g)
	g.event.at = 3
	Concord._table(g)
	Events.choose(g, 1)
	ok(Concord.count(g)[0] > Concord.count(g)[1], "friends vote for us")

func test_a_sect_can_be_dissolved_without_a_raid() -> void:
	var g := _wide()
	for i in 3: Concord.condemn(g, "a test")
	eq(g.concord.marks, 3, "three condemnations")
	ok(g.concord.doom > g.time, "and a last date")
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.key.begins_with("doom")), "which the desk does not hide")
	var saved := g.duplicate(true)
	ok(Concord.kneel(g) and g.concord.doom == 0 and g.concord.marks == 2, "one can kneel")
	g = saved.duplicate(true)
	g.raids += 1
	Concord._doom(g)
	eq(g.concord.doom, 0, "one can beat them back")
	g = saved
	g.time = g.concord.doom
	Concord._doom(g)
	ok(g.lost and g.concord.sealed, "or one can lose everything without a raid")

func test_the_throne_taxes_begs_and_falls() -> void:
	var g := _wide()
	var who: int = g.disciples[0].id
	for k: String in Throne.ASKS:
		for i in 3:
			g.event = {"id": "concord", "what": "beg", "k": k, "who": who}
			ok(Events.view(g).options.size() == 3, "%s can be answered in three ways" % k)
			Events.choose(g, i)
			ok(g.event.is_empty(), "and is")
	g.throne.favour = 0.0
	g.event = {"id": "concord", "what": "tax", "n": 5, "who": who}
	Events.choose(g, 2)
	ok(g.throne.favour < 0, "a throne does not like to be shown clouds")
	Throne.please(g, 100)
	ok(g.throne.title and Throne.sells(g) > 1, "a friend of the throne is named its teacher")
	Throne.please(g, -200)
	g.throne.tax = g.time
	Throne.daily(g)
	eq(g.concord.marks, 1, "and an enemy is condemned")
	var was: String = Throne.house(g)
	g.concord.ask = []
	g.throne.mandate = 5.0
	Throne.daily(g)
	eq(g.concord.ask[0].what, "fall", "a house without a mandate falls")
	g.event = g.concord.ask.pop_front()
	Events.choose(g, 3)
	ok(Throne.house(g) != was and g.throne.mandate > 50, "and another sits down")

func test_guests_of_other_sects() -> void:
	var g := _wide()
	ok(Envoys.treaty_problem(g, "kite") != "", "without a guest court nobody comes")
	put(g, "guest")
	eq(Envoys.places(g), 2, "two rooms")
	ok(Envoys.treaty(g, "kite"), "a hostage")
	ok(War.quiet(g, "kite") and War.barred(g, "kite") != "", "keeps the peace both ways")
	var x := Envoys.add(g, "cinder", "spy")
	eq(Envoys.word(x), "Envoy", "a spy looks like an envoy")
	for i in 3:
		var t := g.duplicate(true)
		t.event = {"id": "concord", "what": "spy", "guest": x.id, "sect": "cinder", "who": t.disciples[0].id}
		Events.choose(t, i)
		ok(t.envoys.caught == 1 and not Envoys.from(t, "cinder").any(func(y: Dictionary) -> bool: return y.kind == "spy"), "a spy who was seen is no longer one")
	var n: int = g.disciples.size()
	g.event = {"id": "concord", "what": "stay", "guest": Envoys.from(g, "kite")[0].id, "sect": "kite"}
	Events.choose(g, 0)
	ok(g.disciples.size() == n + 1 and not Envoys.hostage(g, "kite"), "a hostage can become one of us")

func test_old_saves_meet_the_wide_world() -> void:
	var g := _wide()
	for k: String in ["concord", "throne", "envoys"]: g.erase(k)
	Sim.upgrade(g)
	ok(g.has("concord") and g.has("throne") and g.has("envoys"), "an old sect finds the world where it was")
	for i in Data.DAY * 2: Sim.step(g)
	ok(g.time > 0, "and lives on")

func test_the_wide_world_in_chinese() -> void:
	Zh.turn(true)
	Zh.missed = {}
	var latin := RegEx.create_from_string("[A-Za-z]{2}")
	var said := {}
	var see := func(g: Dictionary) -> void:
		var v := Events.view(g)
		said[v.title] = true
		said[v.text] = true
		for o: Array in v.options: for x: Variant in [o[0], o[1]] + o.slice(3): said[x] = true
	for s in 8:
		var g := _wide(12, s)
		put(g, "guest")
		var who: int = g.disciples[0].id
		for k: String in Throne.ASKS:
			g.event = {"id": "concord", "what": "beg", "k": k, "who": who}
			see.call(g)
		for w: String in ["tax", "fall"]:
			g.event = {"id": "concord", "what": w, "n": 6, "who": who}
			see.call(g)
		for n in Concord.TROUBLES.size():
			g.event = {"id": "concord", "what": "small", "small": Concord.SMALL.keys()[s % 6], "n": n, "who": who}
			see.call(g)
		g.concord.doom = g.time + Data.DAY * 5
		g.event = {"id": "concord", "what": "doom"}
		see.call(g)
		g.concord.doom = 0
		Concord._league(g, "reed", ["us", "moss"])
		g.event = {"id": "concord", "what": "call", "sect": "reed", "foe": "iron", "who": who}
		see.call(g)
		g.event = {"id": "concord", "what": "vein", "vein": g.concord.veins.keys()[0], "sect": "iron", "who": who}
		see.call(g)
		var x := Envoys.add(g, "kite", "spy")
		for w: String in ["spy", "stay"]:
			g.event = {"id": "concord", "what": w, "guest": x.id, "sect": "kite", "who": who}
			see.call(g)
		g.wars = [{"a": "iron", "b": "reed", "until": g.time + 5 * Data.DAY}]
		g.concord.blame = 40.0 if s % 2 else 0.0
		g.concord.marks = int(s % 2 == 0)
		g.event = {}
		Concord.begin(g)
		for i in 40:
			if not g.event: break
			see.call(g)
			Events.choose(g, (i + s) % Events.view(g).options.size())
		for i in 40:
			g.time += Data.DAY
			Concord.daily(g)
			g.concord.ask = []
		for l: Dictionary in g.log: said[l.text] = true
		for t: Variant in [Concord.blame_text(g), Throne.word(g), Throne.mandate_word(g), Throne.house(g)]: said[t] = true
	for t: String in said:
		var zh := Zh.of(t).replace("Test", "")
		ok(latin.search(zh) == null, "in Chinese: %s" % zh)
	Zh.turn(false)

func test_a_third_term_needs_friends() -> void:
	var g := _wide(Concord.MEET_GOAL)
	Concord.begin(g)
	eq(g.event.list[-1].k, "chair", "somebody is chosen at every assembly, from the first")
	var us := {"k": "chair", "a": "us"}
	g.fame = 1000
	g.creed = ""
	var id: String = g.sects.keys()[0]
	g.sects[id].rel = 0.0
	ok(Concord.lean(g, id, us) > 0, "a great name is enough the first time")
	g.concord.chairs = 2
	ok(Concord.lean(g, id, us) < 0, "but not the third")
	g.sects[id].rel = 60.0
	ok(Concord.lean(g, id, us) > 0, "that takes a friend")

# --- a sect of a hundred ---

func test_wide_land() -> void:
	for s in 8:
		var g := game(s * 3 + 2)
		eq([g.w, g.h, World.center(g)], [Wide.SIZE, Wide.SIZE, Vector2i(96, 96)], "the valley lies in the middle of a larger land")
		eq(Wide.peaks(g).size(), 5, "five peaks, seed %d" % s)
		var sides := {}
		for k: Dictionary in Wide.peaks(g):
			sides[k.land] = true
			eq(k.land, Wide.land(g, Vector2(k.x, k.y)), "a peak knows which land it is in")
			ok(World.path(g, Vector2(World.center(g)), Vector2i(k.x, k.y)).size() > 30, "there is a way to %s, seed %d" % [k.name, s])
			var fits := 0
			for y in range(k.y - 7, k.y + 6): for x in range(k.x - 9, k.x + 7): fits += int(World.place_problem(g, "hall", x, y) == "")
			ok(fits > 60, "%s has room to build: %d" % [k.name, fits])
			ok(FengShui.score(g, {"type": "hall", "mat": "timber", "x": k.x - 1, "y": k.y - 3}).score > 0, "and good ground for it")
		eq(sides.size(), 4, "every land has a peak")
		ok(g.nodes.all(func(n: Dictionary) -> bool: return World.reachable(g, n.x, n.y)), "every tree can be reached")
		var ids := {}
		for n: Dictionary in g.nodes: ids[n.id] = true
		eq(ids.size(), g.nodes.size(), "no two have the same number")
		var land := 0
		var lost := 0
		for i: int in g.w * g.h:
			if g.terrain[i] != World.GRASS: continue
			if World.reachable(g, i % g.w, i / g.w): land += 1
			else: lost += 1
		ok(land > 18000 and lost < 700, "wide open land, and little of it cut off: %d, %d" % [land, lost])

## The valley of an older save, as it was before the land around it opened.
func _narrow(s: int) -> Dictionary:
	var g := game(s)
	var home := Wide.home(g)
	var land := PackedByteArray()
	var vein := PackedFloat32Array()
	for y in range(home.position.y, home.end.y): for x in range(home.position.x, home.end.x):
		land.append(g.terrain[y * g.w + x])
		vein.append(g.vein[y * g.w + x])
	var off := home.position
	g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return n.id < 10_000_000)
	for k: String in ["nodes", "wonders"]:
		for n: Dictionary in g[k]:
			n.x -= off.x
			n.y -= off.y
	g.post -= off
	for d: Dictionary in g.disciples: d.pos -= Vector2(off)
	g.merge({"w": 96, "h": 96, "terrain": land, "vein": vein}, true)
	g.erase("heart")
	g.erase("peaks")
	World.forget()
	return g

func test_old_valley_opens() -> void:
	for s in 4:
		var g := _narrow(s + 3)
		var c := World.center(g)
		eq(c, Vector2i(48, 48), "the old middle")
		var r := put(g, "hall")
		var spot := Sim.suggest(g, "dorm", "timber")
		Sim.build(g, "dorm", "timber", spot.x, spot.y)
		var before := [c, FengShui.score(g, r).score, FengShui.score(g, g.rooms[-1]).score, g.rooms.map(func(x: Dictionary) -> Vector2i: return Vector2i(x.x, x.y)), g.disciples.map(func(d: Dictionary) -> Vector2: return d.pos), g.post]
		var next: int = g.next_id
		var luck: int = g.rng
		Sim.upgrade(g)
		eq([g.w, g.h, g.heart], [Wide.SIZE, Wide.SIZE, Vector2i.ZERO], "the land around it opens")
		eq([World.center(g), FengShui.score(g, r).score, FengShui.score(g, g.rooms[1]).score, g.rooms.map(func(x: Dictionary) -> Vector2i: return Vector2i(x.x, x.y)), g.disciples.map(func(d: Dictionary) -> Vector2: return d.pos), g.post], before, "and nothing that was there has moved, or stands worse")
		eq([g.next_id, g.rng], [next, luck], "nobody's fate is touched")
		ok(Wide.peaks(g).size() >= 4 and Wide.peaks(g).all(func(k: Dictionary) -> bool: return World.path(g, Vector2(World.center(g)), Vector2i(k.x, k.y)).size() > 20), "with peaks one can walk to")
		var was := var_to_str(g.terrain)
		Sim.upgrade(g)
		eq(var_to_str(g.terrain), was, "it opens once")
	var away := _narrow(9)
	away.away = {"roam": true}
	Sim.upgrade(away)
	eq(away.w, 96, "not while they are somewhere else")

func test_crowd_answers() -> void:
	# What is looked up quickly has to be what a slow search finds.
	var g := game(5)
	for i in 40:
		var p := Vector2(World.center(g)) + Vector2.from_angle(i) * i
		for res: String in Crowd.goods(g):
			var best := {}
			for n: Dictionary in g.nodes:
				if Data.NODES[n.kind].res != res or n.id % 7 == 0: continue
				var far := p.distance_squared_to(Vector2(n.x, n.y))
				if far <= Wide.FAR * Wide.FAR and (best.is_empty() or far < best.far): best = {"far": far, "id": n.id}
			var got := Crowd.nearest(g, p, res, func(n: Dictionary) -> bool: return n.id % 7 != 0)
			eq(got.get("id", -1), best.get("id", -1), "the nearest %s" % res)
	while g.disciples.size() < 60: g.disciples.append(Person.create(g, Vector2(World.center(g)) + Vector2(Rng.between(g, -9, 9), Rng.between(g, -9, 9))))
	var slow := {}
	for a: Dictionary in g.disciples: for b: Dictionary in g.disciples: if a.id < b.id and a.pos.distance_to(b.pos) <= 3.0: slow[[a.id, b.id]] = true
	var fast := {}
	for p: Array in Crowd.pairs(g, 3.0): fast[[p[0].id, p[1].id]] = true
	eq(fast.size(), slow.size(), "everybody who stands together")
	ok(slow.keys().all(func(k: Array) -> bool: return fast.has(k)), "and nobody else")

func test_people_come() -> void:
	var g := game(4)
	g.goal = 8
	g.fame = 60
	put(g, "long")
	eq(Events.beds(g), 12, "a long house sleeps twelve")
	g.rooms[-1].grade = 2
	eq(Events.beds(g), 16, "and four more with a grade")
	for k: String in g.stock: g.stock[k] = 300
	g.time = 5 * Data.DAY
	Admission.daily(g)
	var n: int = g.disciples.size()
	ok(n > 3, "people turn up between the great days: %d" % n)
	var names := {}
	for d: Dictionary in g.disciples: names[d.name] = true
	eq(names.size(), n, "each with a name of their own")
	g.standing.doors = "none"
	g.time = 10 * Data.DAY
	Admission.daily(g)
	eq(g.disciples.size(), n, "nobody, if the master says so")
	g.standing.doors = "gift"
	for i in 12:
		g.time = (10 + i * 5) * Data.DAY
		g.gate = {}
		Admission._drift(g)
	ok(g.disciples.slice(n).all(func(d: Dictionary) -> bool: return d.traits.has("prodigy") or d.roots[Admission.best_root(d)] >= 70), "only the gifted")
	ok(g.disciples.size() <= Events.beds(g), "never more than there are beds")
	g.standing.doors = "fed"
	g.stock.rice = 0
	g.stock.meals = 0
	n = g.disciples.size()
	Admission._drift(g)
	eq(g.disciples.size(), n, "nobody comes to an empty pot")
	g.standing.doors = "all"
	put(g, "long")
	for i in 6: Admission._drift(g)
	ok(g.disciples.size() > n, "unless the master opens the gate to everybody: then it is on the master")

## Sixty people for two days: everybody eats and sleeps, and the raid that comes is worth their while.
func test_sixty_live_together() -> void:
	var g := game(6)
	g.goal = 12
	for k: String in g.stock: g.stock[k] = 9000
	for t: String in ["long", "long", "long", "long", "long", "kitchen", "kitchen", "kitchen", "yard", "hall", "library", "field", "field", "field"]:
		# Where the game itself would put them.
		var p := Sim.suggest(g, t, "timber")
		Sim.build(g, t, "timber", p.x, p.y)
		g.rooms[-1].done = true
		g.rooms[-1].progress = 1.0
	for k: String in g.stock: g.stock[k] = 400
	while g.disciples.size() < 60: Admission._enter(g, Admission.applicant(g))
	g.next_raid = g.time + 99 * Data.DAY
	var slept := {}
	for i in 2 * Data.DAY:
		g.event = {}
		Sim.step(g)
		for d: Dictionary in g.disciples: if d.task.get("kind", "") == "sleep" and d.task.room >= 0 and d.task.path.is_empty(): slept[d.id] = true
	ok(Person.everyone(g).size() >= 60 and g.fallen.is_empty(), "nobody is lost: %d" % Person.everyone(g).size())
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.food > 0 and d.rest > 0), "nobody starves or drops")
	ok(slept.size() > 50, "nearly all slept in a bed: %d" % slept.size())
	ok(g.disciples.filter(func(d: Dictionary) -> bool: return d.bonds.size() > 3).size() > 40, "and they know each other")
	var few := game(6)
	few.time = g.time
	ok(Combat.size(g) > Combat.size(few), "a large sect draws a larger raid")

func test_long_ways() -> void:
	eq([Brain.stride(3), Brain.stride(8), Brain.stride(24), Brain.stride(90)], [1.0, 1.0, 1.8, 1.8], "short ways are walked, long ones leapt")
	var g := game(6)
	var d: Dictionary = g.disciples[0]
	var to := Vector2i(Wide.peaks(g)[0].x, Wide.peaks(g)[0].y)
	d.task = {"kind": "visit", "pos": to, "left": 1.0, "path": World.path(g, d.pos, to), "room": -1}
	var far: int = d.task.path.size()
	var n := 0
	while not Brain.walk(g, d) and n < 999: n += 1
	ok(far > 30 and n < Data.DAY, "a peak %d tiles away is less than a day off: %d steps" % [far, n])

func test_elders_seats() -> void:
	var g := staffed(3, 8, 5)
	eq(Elders.seats(g), 2, "a small sect has two seats")
	for d: Dictionary in g.disciples: Lives.promote(g, d)
	eq(Elders.count(g), 2, "and no more elders than that")
	ok(not Lives.may_rise(g, g.disciples[5]), "the rest wait")
	while g.disciples.size() < 60: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	eq(Elders.seats(g), 7, "more people, more seats")
	ok(Lives.may_rise(g, g.disciples[5]), "and somebody can sit down")

func test_new_hands_find_a_hall() -> void:
	var g := staffed(4, 6, 1)
	for t: String in ["alchemy", "forge", "library", "field", "market"]: put(g, t)
	for d: Dictionary in g.disciples: d.hall = ""
	for k: Array in [["alchemy", "cauldron"], ["craft", "anvil"], ["lore", "scripture"], ["heal", "cauldron"]]:
		var right := 0
		for i in 20:
			var d := Admission.applicant(g)
			for s: String in d.skills: d.skills[s] = 0.0
			for s: String in d.flair: d.flair[s] = 0
			d.skills[k[0]] = 9.0
			d.flair[k[0]] = 2
			right += int(Elders.fit(g, d) == k[1])
		ok(right >= 15, "a gift for %s leads to the right hall: %d of 20" % [k[0], right])
	while g.disciples.size() < 60: Admission._enter(g, Admission.applicant(g))
	ok(Person.folk(g).slice(6).all(func(d: Dictionary) -> bool: return d.hall != ""), "nobody stands about without a hall")
	var n := {}
	for h: String in Halls.HALLS: n[h] = Halls.members(g, h).size()
	ok(n.values().min() >= 1 and n.hearth >= 6 and n.works >= 6, "every hall gets some, and most go where most are needed: %s" % str(n))

func test_leaders_hand_out_work() -> void:
	var g := staffed(4, 6, 2)
	for t: String in ["field", "field", "field", "alchemy", "forge"]: put(g, t)
	while g.disciples.size() < 40: Admission._enter(g, Admission.applicant(g))
	for d: Dictionary in g.disciples:
		d.loyal = 60.0
		d.mood = 70.0
	g.stock.rice = 40
	g.stock.meals = 5
	g.stock.wood = 10
	Elders.daily(g)
	var plan := Elders.plan(g, "hearth")
	ok(plan.has("cook") and plan.has("farmer"), "the hearth cooks and farms: %s" % str(plan.keys()))
	ok(Elders.plan(g, "works").has("gatherer"), "the works fetch timber")
	for h: String in Halls.HALLS:
		var by := Elders.leader(g, h)
		var hands: int = g.disciples.filter(func(d: Dictionary) -> bool: return d.hall == h and d.shift).size()
		ok(by.is_empty() and hands == 0 or hands <= Elders.reach(by), "nobody directs more than they can: %s %d" % [h, hands])
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.rank < 2 or d.shift.is_empty()), "nobody orders the high ranks about")
	var chest: float = g.stock.spirit
	var cook: Dictionary = plan.cook[0]
	var merit: float = cook.merit.get("hearth", 0.0)
	var did := false
	for i in Data.DAY:
		g.event = {}
		Sim.step(g)
		if i < Data.DAY - 2: did = did or cook.shift.get("today", 0.0) >= 3
		if int(g.time) % Data.DAY == 0: break
	# A crowd's day is settled within the hour after midnight.
	while g.get("due", -1) >= 0:
		g.event = {}
		Sim.step(g)
	ok(did, "and the work is done")
	ok(cook.merit.get("hearth", 0.0) > merit, "it earns merit")
	eq(Halls.bill(g), 0, "and costs no wages")
	g.standing.halls = false
	Elders.daily(g)
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.shift.is_empty()), "the master can take it all back")

## What the page says about rice is what happens.
func test_larder_tells_the_truth() -> void:
	for cooked: bool in [true, false]:
		var g := game(5)
		g.goal = 12
		var list := ["long", "long", "long"] + (["kitchen", "kitchen"] if cooked else [])
		for k: String in g.stock: g.stock[k] = 5000
		for t: String in list:
			var p := Sim.suggest(g, t, "timber")
			Sim.build(g, t, "timber", p.x, p.y)
			g.rooms[-1].done = true
		while g.disciples.size() < 30: Admission._enter(g, Admission.applicant(g))
		g.stock.meals = 0
		var worth := func() -> float: return g.stock.rice + g.stock.meals * Larder.POT
		for i in Data.DAY * 2:  # until everyone eats in turn
			g.event = {}
			Sim.step(g)
		var had: float = worth.call()
		var said := 0.0
		for i in Data.DAY * 4:
			g.event = {}
			g.next_raid = g.time + 9 * Data.DAY
			var before: float = worth.call()
			Sim.step(g)
			if before - worth.call() > 9: had -= before - worth.call()  # a hot night spoiled some, which the log tells
			if i % Data.DAY == 0: said += Larder.eats(g, cooked)
		var ate: float = had - worth.call()
		ok(ate > said * 0.75 and ate < said * 1.25, "thirty people, %s: said %.0f, ate %.0f" % ["cooked" if cooked else "raw", said, ate])
	var g := game(5)
	g.goal = 12
	for k: String in g.stock: g.stock[k] = 500
	eq(Larder.feeds(g), 0, "no fields feed nobody")
	for i in 3:
		var f := Sim.suggest(g, "field", "timber")
		Sim.build(g, "field", "timber", f.x, f.y)
		g.rooms[-1].done = true
	var raw := Larder.feeds(g)
	var p := Sim.suggest(g, "kitchen", "timber")
	Sim.build(g, "kitchen", "timber", p.x, p.y)
	g.rooms[-1].done = true
	ok(raw > 5 and Larder.feeds(g) > raw * 2, "a kitchen doubles what land can feed: %d, then %d" % [raw, Larder.feeds(g)])

func test_small_sect_is_one_crew() -> void:
	var g := staffed(4, 7, 4)
	put(g, "field")
	for d: Dictionary in g.disciples:
		d.loyal = 60.0
		d.mood = 70.0
	var r := put(g, "hall")
	r.done = false
	r.progress = 0.0
	g.stock.rice = 20
	g.stock.meals = 2
	Elders.daily(g)
	var on := {}
	for d: Dictionary in g.disciples: if d.shift: on[d.shift.id] = on.get(d.shift.id, 0) + 1
	ok(on.has("cook") and on.has("farmer") and on.get("builder", 0) >= 2, "the pot, the field and the roof, whatever hall they are in: %s" % str(on))
	for i in 3 * Data.DAY:
		g.event = {}
		Sim.step(g)
		if r.done: break
	ok(r.done, "a hall stands within three days")

# --- the master as a person ---

func test_master_has_a_body() -> void:
	var g := Sim.new_game(28, "Cloudroot")
	var m := Myself.here(g)
	ok(not m.is_empty() and m.name == g.me.name and m.look == g.me.look, "the master stands among their people")
	ok(Person.folk(g).size() == 3 and g.disciples.size() == 4, "and is not counted as one of the disciples")
	ok(m.stage == Myself.LEAD and Person.folk(g).all(func(d: Dictionary) -> bool: return Person.might(d) < Person.might(m)), "at first they are ahead of everyone")
	ok(not Lives.may_rise(g, m) and Elders.count(g) == 0 and not Heir.fits(g, m), "no seat, no rank and no heir's place for them")
	m.loyal = 3.0
	Lives.loyalty(g, m, -50, "Nothing")
	for i in Data.DAY * 2:
		g.event = {}
		Sim.step(g)
	ok(m.loyal == 100.0 and not m.hall and m.job.is_empty() and Myself.here(g).id == m.id, "they cannot fall out with themselves")
	# One tap, and they do as they are told, once fed and awake.
	m.food = 90.0
	m.rest = 100.0
	m.task = {}  # awake: whoever is on the way to bed goes to bed first
	g.time = int(g.time / Data.DAY) * Data.DAY + 10 * Data.HOUR
	Myself.order(g, "meditate")
	for i in 40: Brain.step(g, m)
	ok(m.task.get("kind", "") == "meditate", "they sit down to gather Qi when told to (%s)" % m.task.get("kind", ""))
	Myself.order(g, "")

func test_master_lends_a_hand() -> void:
	var g := Sim.new_game(29, "Cloudroot")
	var m := Myself.here(g)
	var d: Dictionary = Person.folk(g)[0]
	d.hp = 8.0
	g.me.acted = -999999
	ok(Myself.lend(g, "heal", d) and Myself.lend(g, "spar", d) == false, "one deed, and the day is given away")
	for i in 400:
		g.event = {}
		Sim.step(g)
		if m.task.get("kind", "") != "hand": break
	ok(d.hp > Person.max_hp(d) * 0.4, "wounds close under the master's hand")
	g.me.acted = -999999
	var was: float = d.insight
	ok(Myself.lend(g, "guide", d), "they can guide someone below them")
	for i in 400:
		g.event = {}
		Sim.step(g)
		if m.task.get("kind", "") != "hand": break
	ok(d.insight >= was + 6, "and the pupil understands more")
	d.stage = m.stage
	g.me.acted = -999999
	ok(Myself.hand_problem(g, "guide", d) != "", "but not someone who stands as high")

func test_closed_doors() -> void:
	var g := Sim.new_game(30, "Cloudroot")
	var m := Myself.here(g)
	Person.folk(g)[0].stage = 1
	ok(Myself.close_doors(g, 3), "the doors close")
	ok(Cultivation.qi_reasons(g, m, {}).any(func(r: Array) -> bool: return r[0] == "Behind closed doors"), "Qi comes faster behind them")
	g.event = {"id": "quarrel", "who": Person.folk(g)[0].id, "other": Person.folk(g)[1].id}
	Sim.step(g)
	ok(g.event.is_empty() and g.me.shut.letters.size() == 1, "whoever holds the seal answers for the master")
	for i in Data.DAY * 3 + Data.HOUR:
		if g.event: g.event = {}
		Sim.step(g)
	ok(not Myself.shut(g) and not m.get("shut", false), "and they open again on the day")

func test_master_falls() -> void:
	var g := Sim.new_game(31, "Cloudroot")
	var m := Myself.here(g)
	var heir: Dictionary = Person.folk(g)[0]
	heir.rank = 2
	heir.born = g.time - 30 * Data.YEAR
	g.me.heir = heir.id
	Person.remove(g, m, true)
	ok(not g.lost and g.me.name == heir.name and Myself.here(g).id == heir.id, "the heir takes the seal")
	ok(g.line.size() == 1 and g.line[0].how == "fell" and g.event.id == "seat", "and the one before is remembered")
	ok(Person.folk(g).size() == 2 and not g.disciples.has(m), "one fewer to feed")
	Events.choose(g, 0)
	for d: Dictionary in Person.folk(g).duplicate(): Person.remove(g, d, true)
	ok(g.lost, "a master without anybody has no sect")

func test_a_name_called_at_the_gate() -> void:
	var g := Sim.new_game(32, "Cloudroot")
	for i in 3:
		var m := Myself.here(g)
		m.hp = Person.max_hp(m)
		m.downed = false
		g.event = {"id": "dare", "sect": "iron", "might": Person.might(m), "name": "Bo"}
		ok(Events.view(g).options.size() == 3, "three ways to answer")
		var fame: int = g.fame
		g.fame += 10
		Events.choose(g, i)
		ok(g.event.is_empty() and g.fame != fame + 10, "every answer is talked about")

func test_old_masters_get_a_body() -> void:
	var g := Sim.new_game(33, "Cloudroot")
	g.disciples.erase(Myself.here(g))
	g.erase("own")
	for k: String in ["id", "order", "shut", "stage"]: g.me.erase(k)
	Person.folk(g)[0].stage = 4
	Sim.upgrade(g)
	ok(Myself.here(g).stage == 4 and Person.folk(g).size() == 3, "a sect from before finds its master sitting there, no weaker than the best of them")
	Sim.upgrade(g)
	ok(g.disciples.size() == 4, "and only one of them")



## Nine provinces: each has its places, its people and its own great sect, and no two places hide each other.
func test_nine_provinces() -> void:
	for seed_: int in [3, 77, 4021]:
		var g := game(seed_)
		var names := {}
		for s: Dictionary in g.region.sites:
			ok(not names.has(s.name), "%s has its own name" % s.name)
			names[s.name] = true
			var p := Vector2(s.x, s.y)
			ok(Rect2(Vector2.ZERO, RegionMap.SIZE).grow(-20).has_point(p), "%s is on the map" % s.name)
			ok(p.distance_to(Region.HOME) > 24, "and not in our yard")
			for o: Dictionary in g.region.sites: if o.id > s.id: ok(p.distance_to(Vector2(o.x, o.y)) > 17, "%s and %s stand apart, %d" % [s.name, o.name, p.distance_to(Vector2(o.x, o.y))])
			ok(Region.hours(s) <= 48 and Region.word(s) != "" and Region.about(s) != "" and Region.KIND.has(s.kind), "%s can be reached in two days" % s.name)
		for k: String in Nine.LANDS:
			ok(Nine.sites(g, k).size() >= 5, "%s has places, %d" % [k, Nine.sites(g, k).size()])
			ok(Nine.sites(g, k).any(func(s: Dictionary) -> bool: return s.get("sort", "") == "city"), "and a city")
			eq(Nine.at(Nine.LANDS[k].heart), k, "its heart is its own")
		for id: String in g.sects: ok(Nine.LANDS[Nine.of(Region.site(g, Afoot.seat(g, id)))].seats.has(id), "the %s sits at home" % id)
		for id: String in Far.SECTS: Far.meet(g, id)
		Demonic.awaken(g)
		eq(g.sects.size(), 12, "twelve great sects")
		eq(Concord.SMALL.size(), 8, "and eight small ones")
		var sides := {-1: 0, 0: 0, 1: 0}
		for id: String in g.sects: sides[Sects.ALL[id].side] += 1
		ok(sides[1] == 5 and sides[-1] == 6 and sides[0] == 1, "in balance: %s" % [sides])
		for id: String in g.sects:
			ok(Mounts.has(id) and Battle.HABIT.has(id) and Captain.TEMPER.has(id) and Market.MAKES.has(id) and War.LEAN.has(id), "%s is a whole sect" % id)
			eq(Rivals.faces(g, id).size(), Rivals.ROLES.size(), "with people in it")
			var seat := Region.site(g, Afoot.seat(g, id))
			for o: Dictionary in g.region.sites: if o != seat: ok(Vector2(o.x - seat.x, o.y - seat.y).length() > 17, "%s has room beside %s" % [id, o.name])
		var h: Dictionary = JSON.parse_string(JSON.stringify(g.region.nine))
		ok(h.size() == g.region.nine.size(), "it can be written down")

## A valley saved before the provinces: everything known stays where it was, seen from home.
func test_old_map_grows() -> void:
	var g := game(9)
	var bare := g.duplicate(true)
	bare.region.sites = bare.region.sites.slice(0, 23)
	bare.region.erase("nine")
	for s: Dictionary in bare.region.sites:
		s.x -= Nine.SHIFT.x
		s.y -= Nine.SHIFT.y
	bare.concord.small.erase("crow")
	var was: Array = bare.region.sites.duplicate(true)
	Sim.upgrade(bare)
	for i in 23: ok(bare.region.sites[i].x == was[i].x + Nine.SHIFT.x and bare.region.sites[i].y == was[i].y + Nine.SHIFT.y and bare.region.sites[i].name == was[i].name, "%s has not moved" % was[i].name)
	eq(bare.region.sites.size(), 23 + Nine.PLACES.size() + Nine.LODGES.size(), "and the world is wider")
	ok(bare.concord.small.has("crow"), "with every small sect in it")
	var n: int = bare.region.sites.size()
	Sim.upgrade(bare)
	eq(bare.region.sites.size(), n, "only once")

func test_affairs_of_the_provinces() -> void:
	var g := game(12)
	g.goal = 12
	for s: Dictionary in g.region.sites: s.known = true
	for id: String in Nine.AFFAIRS:
		var def: Dictionary = Nine.AFFAIRS[id]
		var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind in def.where and not x.has("small"))[0]
		var k := Nine.of(s)
		for luck: int in [100, 0]:
			g.region.nine.affairs = [{"id": id, "site": s.id, "until": g.time + 5 * Data.DAY}]
			g.region.nine.mood[k] = 50.0
			var t := {"party": [g.disciples[0]], "loot": {}, "finds": [], "well": true}
			var fame: int = g.fame
			Nine.settle(g, t, s, luck)
			if luck:
				ok(g.region.nine.affairs.is_empty() and t.well and g.fame >= fame, "%s can be settled" % id)
				ok(Nine.mood(g, k) >= 50, "and the province is no worse")
			else: ok(g.region.nine.affairs.size() == 1 and not t.well, "%s can go wrong, and goes on" % id)
			g.disciples[0].hp = Person.max_hp(g.disciples[0])
		g.region.nine.affairs = [{"id": id, "site": s.id, "until": g.time - 1}]
		g.region.nine.next = g.time + 99 * Data.DAY
		Nine.daily(g)
		ok(g.region.nine.affairs.is_empty(), "%s ends by itself" % id)
	g.region.nine.next = 0
	Nine.daily(g)
	eq(g.region.nine.affairs.size(), 1, "and another begins")
	var a: Dictionary = g.region.nine.affairs[0]
	eq(Region.problem(g, [g.disciples[0].id], Region.site(g, a.site), "affair"), "", "somebody can go")
	ok(Region.send(g, [g.disciples[0].id], a.site, "affair"), "and goes")
	var gate: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.get("sort", "") == "gate" and Nine.of(x) == "brine")[0]
	var far := Nine.sites(g, "brine").map(func(x: Dictionary) -> int: return Region.hours(x))
	Nine.came(g, gate)
	var near := Nine.sites(g, "brine").map(func(x: Dictionary) -> int: return Region.hours(x))
	ok(far.max() > near.max() + 8 and near.max() <= 30, "a far gate shortens the way: %d, %d" % [far.max(), near.max()])

## A hundred and fifty days of the wide world: sects are met, build, and change their masters, and nobody runs away with it.
func test_sects_live_on() -> void:
	var g := game(31)
	g.goal = 21
	var heads := {}
	for day in 150:
		g.time += Data.DAY
		g.event = {}
		Sects.daily(g)
		Market.daily(g)
		Far.daily(g)
		Rivals.daily(g)
		Nine.daily(g)
		for id: String in g.sects: heads[id + Sects.ALL[id].leader] = true
	ok(Far.unmet(g).is_empty(), "all of them have been met, but %s" % [Far.unmet(g)])
	ok(heads.size() > g.sects.size(), "some high seat has changed hands")
	for id: String in g.sects:
		ok(g.sects[id].built >= 0.05 and g.sects[id].built <= 1 and g.sects[id].power >= 20 and g.sects[id].power < 420, "%s is in bounds: %d, %.2f" % [id, g.sects[id].power, g.sects[id].built])
		ok(Sects.ALL[id].leader != "" and Rivals.heads(g, id) > 20, "and led by somebody")

func test_provinces_in_chinese() -> void:
	Zh.on = true
	Zh.missed = {}
	Zh.leave(["Test"])
	var g := game(5)
	g.goal = 21
	for s: Dictionary in g.region.sites: s.known = true
	for id: String in Far.SECTS: Far.meet(g, id)
	var all: Array = []
	for k: String in Nine.LANDS: all.append_array([Nine.LANDS[k].name, "%s %s" % [Nine.LANDS[k].name, Nine.LANDS[k].han], Nine.LANDS[k].text])
	for s: Dictionary in g.region.sites: all.append_array([s.name, Region.word(s), Region.about(s), Region.word(s) + ". " + Region.about(s)])
	for v: int in [80, 60, 40, 20, 5]: all.append_array([Nine.word(v), "%s %s, %s" % [Nine.LANDS.frost.name, Nine.LANDS.frost.han, Nine.word(v).to_lower()]])
	for k: String in Nine.AFFAIRS: all.append_array(["%s %s" % [Nine.AFFAIRS[k].name, Nine.AFFAIRS[k].han], Nine.AFFAIRS[k].text])
	for id: String in Mounts.PEAKS: all.append_array(["%s %s" % [Mounts.PEAKS[id].style, Mounts.PEAKS[id].han], Mounts.PEAKS[id].text])
	for k: String in Concord.SMALL: all.append_array(["%s %s" % [Concord.SMALL[k].name, Concord.SMALL[k].han], Concord.SMALL[k].text])
	for id: String in g.sects:
		all.append_array([Sects.ALL[id].name, Sects.ALL[id].desc, Sects.ALL[id].leader, Sects.ALL[id].fighter, "Those one hears of"] + Rivals.faces(g, id).map(func(f: Dictionary) -> String: return f.role))
	for k: String in ["frost", "cloud"]: all.append("%d of %d places known." % [3, 9] + (" Short of %s." % Market.good_name(Nine.LANDS[k].wants).to_lower() if k != "cloud" else ""))
	all.append_array(["%s, %s. %d days left, %d hours away." % ["Hoarfrost City", "Frost Province", 4, 22], "%d days left. Choose \"Settle it\" below to help." % 4, "Led by the %s. Seats here: %s." % ["Hungry Mountain", "Mossback Grotto, Hungry Mountain"], "About %d people, %d%% of the mountain built." % [120, 40],
		"Provinces in flower pay more for a cart, and pay best for what they lack. Settle what troubles them, and the sect that leads there will remember it.", "A great sect is said to live here. Nobody we know has met it.", "Nothing is happening there now", "Settle it"])
	for t: String in all: Zh.of(t)
	var hear := func() -> void:
		for l: Dictionary in g.log: Zh.of(l.text)
		g.log.clear()
	hear.call()
	for id: String in Nine.AFFAIRS:
		var def: Dictionary = Nine.AFFAIRS[id]
		var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind in def.where and not x.has("small"))[0]
		for luck: int in [0, 100, 50]:
			if luck == 0:
				g.region.nine.past = Nine.AFFAIRS.keys().filter(func(k: String) -> bool: return k != id)
				g.region.nine.affairs = []
				ok(not Nine.begin(g).is_empty(), "%s can begin somewhere" % id)
				g.region.nine.affairs = [{"id": id, "site": s.id, "until": g.time - 1}]
			Nine.settle(g, {"party": [g.disciples[0]], "loot": {}, "finds": []}, s, luck)
			g.disciples[0].hp = 50.0
		g.region.nine.affairs = [{"id": id, "site": s.id, "until": g.time - 1}]
		g.region.nine.next = g.time + 9999
		Nine.daily(g)
		hear.call()
	for i in 12: Rivals.pass_on(g, g.sects.keys()[i % g.sects.size()])
	for s: Dictionary in g.region.sites: Nine.came(g, s)
	for m: Dictionary in g.disciples[0].mem: Zh.of(m.text)
	for id: String in g.sects: for n: Array in g.sects[id].notes: Zh.of(n[0])
	hear.call()
	eq(Zh.missed.size(), 0, "all of it can be said in Chinese: %s" % [Zh.missed.keys().slice(0, 12)])
	Zh.on = false

## With empty stores and tired people there must still be something to say to every feast of the year.
func test_no_feast_is_a_dead_end() -> void:
	for what: String in Year.LIST:
		var g := game(4)
		g.goal = 20
		for r: String in g.stock: g.stock[r] = 0
		for d: Dictionary in g.disciples: d.hp = 1.0
		g.event = {"id": "year", "what": what}
		var o: Array = Year.view(g).options
		ok(o.any(func(x: Array) -> bool: return x[2]), "%s has a way out" % what)
		if o[-1][2]:
			Events.choose(g, o.size() - 1)
			ok(g.event.get("id", "") != "year", "and the last one is one")
			for r: String in g.stock: ok(g.stock[r] >= 0, "nobody pays with %s that is not there" % r)

# --- a hundred arms (0.31.0) ---

func test_the_book_of_arts() -> void:
	ok(Canon.HEARTS.size() >= 30 and Canon.FORMS.size() == 40 and Canon.SCHOOLS.size() == 10, "enough to read")
	var kinds := {}
	for k: String in Canon.SCHOOLS:
		var s: Dictionary = Canon.SCHOOLS[k]
		for w: String in s.weapons: kinds[w] = true
		ok(s.powers.all(func(p: String) -> bool: return Data.POWERS.has(p)) and Arts.WEIGHT.has(s.powers[0]), k + " has powers")
		eq(Canon.FORMS.values().filter(func(f: Array) -> bool: return f[2] == k).size(), 4, k + " has four named forms")
	ok(Arms.MANNER.keys().all(func(w: String) -> bool: return kinds.has(w)), "every weapon has a school")
	for f: Array in Canon.FORMS.values(): ok(f[4] in Canon.SCHOOLS[f[2]].powers, f[0] + " belongs where it stands")
	var g := game()
	var d := grown(g, 0, 5)
	for k: String in Canon.HEARTS:
		ok(Data.EL_NAME.has(Canon.HEARTS[k][2]) and not Canon.price(k).contains("%") or Canon.price(k).contains("% "), k + " names its price")
		for s: String in Canon.HEARTS[k][6]: ok(Canon.PRICE.has(s) and Canon.HEARTS[k][6][s] < 0, k + " costs something real")
		Canon.meets(g, d, k)
		ok(Canon.HEARTS[k][5].is_empty() or Canon.asks(k) != "", k + " says what it asks")
		if Canon.HEARTS[k][3] == 0: ok(Canon.meets(g, d, k), k + " is for everybody")
	for t: String in Canon.TWINS: for k: String in t.split("+"): ok(Canon.HEARTS.has(k), t + " exists")
	for el: String in Data.ELS: for i in 14: Arts.invent(g, "heart", el, i % 5, "")
	var seen: Array = g.arts.values().filter(func(a: Dictionary) -> bool: return a.canon != "").map(func(a: Dictionary) -> String: return a.canon)
	var once := {}
	for k: String in seen: once[k] = true
	ok(seen.size() > 30 and once.size() == seen.size(), "each is found once")
	for id: String in Sects.ALL: ok(Canon.OF_SECT.has(id), id + " is known for something")
	for id: String in Far.SECTS: ok(Canon.OF_SECT.has(id), id + " is known for something")
	ok(Canon.OF_SECT.has(Demonic.SECT), "and the hidden one")

## A method out of the book, on nobody's shelf.
func _heart(g: Dictionary, k: String) -> int:
	var b: Array = Canon.HEARTS[k]
	var id := Arts.invent(g, "heart", b[2], b[3], "", "plain", 1)
	g.arts[id].merge({"canon": k, "name": b[0]}, true)
	return id

func test_two_methods() -> void:
	var g := game()
	var d := grown(g, 0, 7, "blade")
	d.traits = ["warm", "serene"]
	d.partner = -1
	var main := _heart(g, "whet")
	ok(Arts.learn(g, d, main) and d.heart == main and Lore.layer(d, main) == 1, "one begins at the first layer")
	var low := Cultivation.qi_rate(g, d, {})
	d.layers[main] = 9.0
	Arts.tally(g, d)
	ok(Cultivation.qi_rate(g, d, {}) > low, "and it deepens")
	var water := _heart(g, "dew")
	var wood := _heart(g, "sprout")
	eq(Lore.bond(g, main, water), "feed", "metal carries water")
	eq(Lore.bond(g, main, wood), "clash", "metal cuts wood")
	ok(not Arts.learn(g, d, wood), "nobody sensible begins one that fights")
	ok(Arts.learn(g, d, water) and d.lesser == water and d.heart == main, "a second method goes beside the first")
	eq(Lore.risk(g, d), 0.0, "and nothing happens")
	ok(Lore.take_up(g, d, wood, "lesser") and Lore.risk(g, d) > 0, "one can be told to")
	var before: Array = [d.qi, d.demon, d.layers[main]]
	d.qi = 100.0
	Lore.astray(g, d)
	ok(d.qi < 100 and d.demon > before[1] and d.layers[main] < before[2], "it costs something")
	d.layers[main] = 9.0
	d.layers[wood] = 8.0
	for i in 200: Lore._strife(g, d)
	ok(d.balanced == "" or Lore.bond(g, main, wood, d) == "made", "peace is peace")
	d.layers[main] = 9.0
	d.layers[wood] = 9.0
	for i in 200:
		d.layers[main] = 9.0
		d.layers[wood] = 9.0
		Lore._strife(g, d)
	ok(Lore.bond(g, main, wood, d) == "made" and Lore.risk(g, d) == 0.0, "whoever lasts makes them friends")
	# conditions, prices, twins
	var alone := _heart(g, "scabbard")
	d.partner = g.disciples[1].id
	ok(Lore.problem(g, d, alone) != "" and not Lore.take_up(g, d, alone, "heart"), "it asks for somebody alone")
	d.partner = -1
	ok(Lore.take_up(g, d, alone, "heart") and Lore.hearts(g, d).armor < 0, "and has its price")
	var cotton := _heart(g, "cotton")
	d.six.sense = 20
	ok(Lore.take_up(g, d, cotton, "lesser") and Lore.bond(g, d.heart, d.lesser, d) == "twin", "two that were written for each other")
	d.demon = 10.0
	for id: int in d.layers: d.layers[id] = 1.0
	for i in 400: Lore._deepen(g, d)
	eq([Lore.layer(d, alone), Lore.layer(d, cotton)], [8, 8], "a golden core carries eight layers")
	Cultivation.choose_law(g, d, "tide")
	ok(d.heart == -1 and d.lesser == cotton, "another law, another method")
	Arts.tally(g, d)
	ok(not Cultivation.qi_reasons(g, d, {}).is_empty(), "and nothing breaks")
	# old games
	var old := grown(g, 1, 4, "ember")
	old.heart = _heart(g, "stove")
	for k: String in ["layers", "lesser", "seen", "balanced"]: old.erase(k)
	Lore.person(old)
	eq([Lore.layer(old, old.heart), Lore.depth(5)], [5, 1.0], "what they knew is worth what it was")

func test_books_of_others() -> void:
	var g := rich()
	g.goal = 12
	Lore.daily(g)
	eq(g.lore.of.size(), g.sects.size(), "every sect keeps its own")
	var sect := "reed"
	var id: int = Lore.theirs(g, sect)[0]
	eq(Arts.school(g.arts[id]), "sword", "Reed Court is known for swords")
	g.sects[sect].rel = 50.0
	g.stock.spirit = 500
	ok(Lore.deal(g, sect, id, "buy") and g.shelf.has(id) and not Lore.deal(g, sect, id, "buy"), "a friend sells a copy, once")
	var other: int = Lore.theirs(g, sect)[1]
	var mine := Arts.invent(g, "form", "fire", 2, "", "sweep", 2)
	Arts.shelve(g, mine)
	ok(Lore.deal(g, sect, other, "swap") and Lore.theirs(g, sect).size() == 4, "or trades")
	# by night
	var seat: Dictionary = Nine.seat(g, "iron") if false else g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect == "iron" and s.kind == "seat")[0]
	var d := grown(g, 0, 5)
	d.hp = Person.max_hp(d)
	eq(Region.problem(g, [d.id], seat, "steal"), "", "a road by night")
	var t := {"party": [d], "well": true, "aim": "steal"}
	Lore.arrive(g, t, seat, 100)
	var got: Array = g.shelf.filter(func(x: int) -> bool: return g.arts[x].get("copy", -1) >= 0)
	ok(got.size() == 1 and g.arts[got[0]].gap > 0 and g.arts[got[0]].hot, "copied in a hurry, with holes")
	var rel: float = g.sects.iron.rel
	Lore.arrive(g, t, seat, 0)
	ok(g.sects.iron.rel < rel and not t.well, "or caught")
	for i in 3:
		g.event = {"id": "lore", "art": got[0], "sect": "iron"}
		g.arts[got[0]].hot = true
		if not g.shelf.has(got[0]): g.shelf.append(got[0])
		ok(Events.view(g).options.size() == 3, "they want it back")
		Events.choose(g, i)
		ok(g.event.is_empty() and not g.arts[got[0]].hot, "and that is settled")
	# mending
	put(g, "library")
	var a: Dictionary = g.arts[got[0]]
	d.insight = 100.0
	d.skills.lore = 20.0
	d.six.wit = 30
	ok(Lore.begin(g, d, a.id) and not Lore.begin(g, d, a.id), "one work at a time")
	var tries := 0
	while a.gap > 0 and tries < 60:
		g.time += 10 * Data.DAY
		Lore._works(g)
		if a.gap > 0: Lore.begin(g, d, a.id)
		tries += 1
	ok(a.gap == 0, "patience fills the holes")
	# watching
	g.lore.work = []
	var far: int = Lore.theirs(g, "kite")[0]
	d.forms = {}
	for i in 40: Lore.watch(g, d, far, 5.0)
	var c := Lore.copy_of(g, far)
	ok(not c.is_empty() and c.gap >= 15 and d.forms.has(c.id), "a careful eye learns from an enemy")
	Arts.deepen(g, d, c.id, 500.0)
	eq(d.forms[c.id], 100.0 - c.gap, "but not what is missing")
	# a lock, a thief
	var low := grown(g, 1, 1)
	low.rank = 0
	g.lore.shut = true
	ok(not Lore.may_read(g, low, id) and Lore.guard(g) > 25, "the good shelves can be locked")
	for i in 600: Lore._thief(g)

func test_two_arts_become_one() -> void:
	var g := rich()
	put(g, "library")
	var d := grown(g, 0, 7)
	d.insight = 100.0
	d.skills.arts = 20.0
	var a := Arts.invent(g, "form", "wood", 2, "", "strike")
	var b := Arts.invent(g, "form", "fire", 2, "", "drain")
	d.forms = {a: 70.0, b: 40.0}
	ok(Lore.work_problem(g, d, a, b) != "", "both must be known well")
	var made := {}
	for i in 30:
		d.forms = {a: 70.0, b: 70.0}
		d.insight = 100.0
		ok(Lore.begin(g, d, a, b, "Autumn Kitchen"), "it can be begun")
		g.time += 20 * Data.DAY
		Lore._works(g)
		for c: Dictionary in g.arts.values(): if c.get("two", ""): made = c
		if made: break
	ok(made.get("name", "") == "Autumn Kitchen" and made.power == "strike" and made.two == "drain" and g.shelf.has(made.id), "two arts become one, with our name on it")
	ok(Arts.describe(made).count("%") >= 2, "and it says both things it does")
	g.enemies = [{"id": 1, "pos": d.pos + Vector2(1, 0), "hp": 1e6, "max_hp": 1e6, "atk": 5.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}, "kind": "Ash wolf"}]
	for k: String in Canon.SCHOOLS:
		var one := Arts.invent(g, "form", "wood", 4, "", "", 2, {}, k)
		for m: float in [10.0, 100.0]:
			d.forms = {one: m}
			d.charge = 999
			d.demon = 10.0
			Arts.loose(g, d, g.enemies[0], 1.0)
			ok(d.charge < 30, k + " is loosed")
	var sword := Arts.invent(g, "form", "metal", 2, "", "flurry")
	d.gear.weapon = Items.make(g, "weapon", "sword", 1)
	var fits := Arts.power(g.arts[sword], 100.0, d)
	d.gear.weapon = Items.make(g, "weapon", "zither", 1)
	ok(fits > Arts.power(g.arts[sword], 100.0, d), "a sword art wants a sword")

func test_a_wall_in_a_cave() -> void:
	var g := game()
	var d := grown(g, 0, 5)
	d.insight = 90.0
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "ruin")[0]
	var n: int = g.shelf.size()
	for i in 120: Lore.wall(g, {"party": [d]}, s)
	ok(g.lore.walls > 3 and g.shelf.size() == n + g.lore.walls, "now and then there are words on a wall")

func test_books_in_chinese() -> void:
	Zh.turn(true)
	Zh.missed.clear()
	var g := rich()
	g.goal = 12
	put(g, "library")
	Lore.daily(g)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var a := grown(g, 0, 7)
	a.insight = 90.0
	a.traits = ["reckless"]
	var ids := []
	for t in 5: for e: String in Data.ELS:
		ids.append(Arts.invent(g, "heart", e, t, ""))
		ids.append(Arts.invent(g, "form", e, t, ""))
	for s: String in g.sects: ids.append_array(Lore.theirs(g, s))
	for id: int in ids: for x: String in [g.arts[id].name, Arts.describe(g.arts[id], a)]: ok(latin.search(Zh.of(x)) == null, "in Chinese: %s => %s" % [x, Zh.of(x)])
	for k: String in Canon.HEARTS: for x: String in [Canon.HEARTS[k][7], Canon.price(k), Canon.asks(k), Items.stat_text(Canon.HEARTS[k][4])]: ok(latin.search(Zh.of(x)) == null, "in Chinese: %s => %s" % [x, Zh.of(x)])
	for k: String in Canon.SCHOOLS: ok(latin.search(Zh.of("Perfected: %s." % (Canon.SCHOOLS[k].deep[0].to_lower() + Canon.SCHOOLS[k].deep.substr(1)))) == null, k + " in Chinese")
	# everything that can be said, said often
	g.log = []
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "ruin")[0]
	var seat: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.sect == "iron" and x.kind == "seat")[0]
	g.sects.iron.rel = -30.0
	for i in 40:
		Lore.wall(g, {"party": [a]}, s)
		Lore.arrive(g, {"party": [a], "well": true}, seat, 50)
		for j in 8: Lore._thief(g)
	for id: int in g.shelf.duplicate().slice(0, 30):
		if g.arts[id].type != "form": continue
		for i in 6:
			g.arts[id].gap = 30
			Lore._mended(g, a, g.arts[id])
			a.insight = 40.0
	for i in 12:
		a.forms = {ids[1]: 70.0, ids[3]: 70.0}
		Lore._joined(g, a, {"a": ids[1], "b": ids[3], "name": ""})
	for id: int in Lore.theirs(g, "reed"): for i in 30: Lore.watch(g, a, id, 9.0)
	a.heart = ids[0]
	a.lesser = ids[2]
	for i in 6: Lore.astray(g, a)
	g.event = {"id": "lore", "art": ids[1], "sect": "iron"}
	var v := Events.view(g)
	for x: String in [v.title, v.text]: ok(latin.search(Zh.of(x)) == null, "in Chinese: " + Zh.of(x))
	for o: Array in v.options: for x: String in [o[0], o[1]]: ok(latin.search(Zh.of(x)) == null, "in Chinese: " + Zh.of(x))
	var said := {}
	for l: Dictionary in g.log: if not said.has(l.text):
		said[l.text] = true
		ok(latin.search(Zh.of(l.text)) == null, "in Chinese: %s => %s" % [l.text, Zh.of(l.text)])
	ok(said.size() > 20, "and there was much to say")
	Zh.turn(false)

func test_what_the_map_is_told() -> void:
	var g := game()
	g.goal = 40
	var m := RegionMap.new()
	m.g = g
	for s: Dictionary in g.region.sites: s.known = true
	if not Concord.open(g): g.time = 400 * Data.DAY
	ok(Concord.open(g), "late enough for leagues")
	var ks: Array = g.sects.keys()
	g.concord.leagues = [{"head": ks[0], "of": [ks[0], ks[1]]}]
	var f := m.facts()
	ok(f.leagues.size() == 1 and f.leagues[0].head == ks[0] and f.leagues[0].el == Sects.ALL[ks[0]].el, "who follows whom")
	ok(f.has("capital"), "the capital stands")
	for s: Dictionary in g.region.sites: ok(Vector2(s.x, s.y).distance_to(Nine.CAPITAL) > 30 and Vector2(s.x, s.y).distance_to(Nine.ASSEMBLY) > 30, "nothing stands on the court")
	m.free()

func test_a_hundred_in_battle() -> void:
	var g := staffed(5, 12, 5)
	while g.disciples.size() < 110: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.prio.guard = 3
		d.hp = Person.max_hp(d)
	g.battle.stations = {}
	var line := Battle.line(g)
	ok(line.size() > 80, "a great many fight: %d" % line.size())
	for d: Dictionary in line: d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
	for i in 5: foe_at(g, Vector2(World.center(g)) + Vector2(9, i - 2), i == 2)
	g.raiding = true
	for form: String in ["sword", "crane", "tortoise"]:
		g.battle.known[form] = 40.0
		g.battle.form = form
		Zhen.tick(g)
		var figs := Zhen.all(g, "us")
		ok(figs[0].form == form and figs.size() > 5 and figs.size() <= Teams.MOST, "%s stands first of %d teams" % [form, figs.size()])
		var placed := {}
		for f: Dictionary in figs:
			ok(f.who.size() >= 3 and f.who.size() <= Forms.LIST[f.form].squad, "a team of %d in %s" % [f.who.size(), f.form])
			for id: int in f.who: placed[id] = placed.get(id, 0) + 1
		ok(placed.values().max() == 1 and placed.size() >= Zhen.ours(g).size() - 3 or figs.size() == Teams.MOST, "nobody stands in two, and hardly anybody is left over: %d of %d" % [placed.size(), Zhen.ours(g).size()])
		for a: Dictionary in figs: for b: Dictionary in figs: if a.who[0] < b.who[0]: ok(a.at.distance_to(b.at) > 2.5, "two teams have ground of their own: %.1f" % a.at.distance_to(b.at))

func test_a_hundred_arms() -> void:
	var g := game(11)
	ok(Arms.total() >= 100, "a hundred pages at least: %d" % Arms.total())
	for k: String in Data.GEAR.weapon: ok(Arms.MANNER.has(k), "%s has a way to fight" % k)
	eq(Arms.MANNER.size(), Data.GEAR.weapon.size(), "and no way without a weapon")
	for slot: String in Arms.WORN + ["beast"]: ok(Data.SLOTS.has(slot) and Data.GEAR[slot].size() >= 3, "%s can wear something" % slot)
	for k: String in Arms.FAMED:
		var f: Array = Arms.FAMED[k]
		ok(Data.GEAR[f[2]].has(f[3]) and f[4] in Data.ELS and f[5] in range(5), "%s is a real thing" % f[0])
		ok(f[6].size() <= Arms.room_for(f[5]) and f[6].all(func(w: String) -> bool: return Arms.WORDS.has(w) and (Arms.WORDS[w].slots.is_empty() or f[2] in Arms.WORDS[w].slots)), "%s says what it can say" % f[0])
	for k: String in Arms.STUFF: ok(Arms.STUFF[k].for.all(func(s: String) -> bool: return s in Arms.WORN), "%s has a use" % k)
	for t: Dictionary in [Arms.WORDS, Arms.STUFF]: for k: String in t: for x: String in t[k].plus: ok(Data.STAT.has(x) or Laws.DEEDS.has(x), "%s does something real" % k)
	for k: String in Arms.SETS: for n: String in ["two", "three", "five"]: for x: String in Arms.SETS[k][n]: ok(Data.STAT.has(x) or Laws.DEEDS.has(x), "%s wakes" % k)
	for slot: String in ["weapon"] + Arms.BODY: ok(Arms.WORDS.keys().filter(func(k: String) -> bool: return Arms.WORDS[k].slots.is_empty() or slot in Arms.WORDS[k].slots).size() >= 6, "%s has something to choose from" % slot)
	var seen := {}
	var famed := {}
	for i in 1500:
		var it := Arms.roll(g, "weapon" if i % 2 else "armor", i % 5)
		seen[it.kind] = true
		ok(it.words.size() <= Arms.room_for(it.tier) and it.words.all(func(w: String) -> bool: return it.words.count(w) == 1), "written once each")
		if it.has("famed"):
			ok(not famed.has(it.famed), "%s is found once" % it.name)
			famed[it.famed] = true
		if it.tier == 0: ok(it.words.is_empty() and not it.has("stuff") and not it.has("set"), "a plain tool is plain")
	for slot: String in ["weapon"] + Arms.BODY: for k: String in Data.GEAR[slot]: ok(seen.has(k), "%s turns up in the world" % k)
	ok(famed.size() > 25, "and many of the fifty: %d" % famed.size())
	var h: Dictionary = game(11)
	eq(h.rng, game(11).rng, "same world, same luck")

func test_tempering() -> void:
	var g := game(12)
	for t: String in ["forge", "loom"]: put(g, t)
	var d: Dictionary = g.disciples[0]
	d.skills.craft = 10.0
	var it := Items.make(g, "weapon", "saber", 2, "", 1, "fire")
	g.vault.append(it)
	var was: float = Items.stats(it).attack
	eq(Arms.temper_problem(g, it) != "", not Sim.can_afford(g, Arms.temper_cost(it)), "it costs something")
	var steps := {}
	for i in 120:
		g.stock.ore = 90
		g.stock.spirit = 90
		var n: int = it.get("forged", 0)
		if Arms.temper_problem(g, it): break
		var r := Arms.temper(g, it)
		steps[r] = true
		ok(it.get("forged", 0) == n + r and (n >= 5 or r >= 0), "nothing is lost below the fifth step")
	eq(it.forged, Arms.TEMPER[2], "in the end it is done")
	ok(Items.stats(it).attack > was * 1.2, "and hits harder")
	ok(steps.has(1) and steps.has(-1), "the fire gives and takes")
	ok(Items.value(it) > Items.value(Items.make(g, "weapon", "saber", 2, "", 1, "fire")), "and it is worth more")
	# Writing.
	g.stock.spirit = 90
	ok(Arms.draft(g, it) and it.offer.size() == 3, "three to choose from")
	var paid: float = g.stock.spirit
	ok(not Arms.draft(g, it) and g.stock.spirit == paid, "nobody pays twice")
	var w: String = it.offer[1]
	Arms.write(g, it, w)
	ok(it.words == [w] and not it.has("offer"), "one stays")
	for i in 5:
		g.stock.spirit = 90
		Arms.draft(g, it)
		Arms.write(g, it, it.offer[0], 0)
	eq(it.words.size(), Arms.room_for(2), "never more than it holds")
	it.nick = 3
	ok(Items.stats(it).attack < was * 1.25, "dents hold it back")
	g.stock.ore = 9
	for i in 3: Arms.daily(g)
	eq(it.nick, 0, "the forge takes them out")
	var robe := Items.make(g, "head", "helm", 0)
	ok(Arms.write_problem(g, robe) != "" and Furnace.can_melt(robe), "mortal work holds no words, and melts")

func test_sets_wake() -> void:
	var g := game(13)
	var d: Dictionary = g.disciples[1]
	d.gear = {}
	for i in Arms.BODY.size():
		var slot: String = Arms.BODY[i]
		var it := Items.make(g, slot, Data.GEAR[slot].keys()[0], 1, "", 1, "water")
		Arms._mark(g, it, "crane")
		Items.wear(g, d, it)
		eq(Arms.worn_sets(d).crane, i + 1, "one more")
		eq(Arms.sums(d).get("dodge", 0.0), [0.0, 2.0, 2.0, 2.0, 7.0][i], "and what they wake")
	ok(Arms.set_text("crane", 3)[1][0] and not Arms.set_text("crane", 3)[2][0], "three of five")
	eq(d.gear.size(), 5, "five places on one body")
	# People finish a set they have begun.
	var other: Dictionary = g.disciples[2]
	other.gear = {}
	var a := Items.make(g, "head", "hood", 1, "", 1, "water")
	var b := Items.make(g, "feet", "boots", 1, "", 1, "water")
	Arms._mark(g, a, "tide")
	Items.wear(g, other, a)
	Items.wear(g, other, b)
	var c := Items.make(g, "feet", "boots", 1, "", 1, "water")
	Arms._mark(g, c, "tide")
	ok(Items.better(other, c), "the shoes that go with the hat")

func test_every_weapon_fights() -> void:
	var worth := {}
	for k: String in Data.GEAR.weapon:
		var g := game(14)
		g.disciples = g.disciples.slice(0, 2)
		var d: Dictionary = g.disciples[1]
		d.gear = {}
		Items.wear(g, d, Items.make(g, "weapon", k, 2, "", 1, "wood"))
		var dealt := 0.0
		var blows := 0
		g.raiding = true
		for i in 600:
			g.time += 1
			d.cool -= 1
			if d.cool > 0: continue
			var foe := {"id": 9000 + i, "hp": 1000.0, "max_hp": 1000.0, "cool": 0, "pos": Vector2(5, 5)}
			g.enemies = [foe, {"id": 1, "hp": 1000.0, "max_hp": 1000.0, "cool": 0, "pos": Vector2(5.5, 5)}]
			var m := Arms.manner(d)
			d.cool = m.cool
			var blow: float = Person.attack(d) * Arms.weight(d, foe) * (1.0 + (Stats.crit(d) + m.get("crit", 0.0)) / 100.0 * (Stats.CRIT - 1))
			dealt += blow + Arms.struck(g, d, foe, blow).size() * blow * 0.45
			if foe.has("bleed"): dealt += foe.bleed.by * foe.bleed.left
			blows += 1
		worth[k] = dealt / 600.0
		ok(blows > 30 and Combat.reach(d) >= 1.6 and Combat.arm(d) == k, "%s lands" % k)
		ok(Arms.skill(d, k) > 0, "and the hand learns")
	var fair: float = worth.sword
	for k: String in worth: ok(worth[k] > fair * 0.62 and worth[k] < fair * 1.35, "%s is neither useless nor all one needs: %.2f of a sword" % [k, worth[k] / fair])

func test_a_weapon_wakes() -> void:
	var g := game(15)
	var d: Dictionary = g.disciples[0]
	var o: Dictionary = g.disciples[1]
	d.gear = {}
	o.gear = {}
	var it := Items.make(g, "weapon", "spear", 3, "", 1, "metal")
	Items.wear(g, d, it)
	for i in 200: Arms.daily(g)
	ok(it.get("soul", "") != "" and Arms.awake(it, d), "it has a voice")
	Items.take_off(g, d, "weapon")
	d.bag.erase(it)
	Items.wear(g, o, it)
	Arms.daily(g)
	ok(not Arms.awake(it, o), "and will not speak to a stranger")
	for i in 40: Arms.daily(g)
	ok(Arms.awake(it, o), "at first")
	ok(Arms.skill(o, "spear") > 5, "a hand learns what it holds")

func test_the_loom_sews_what_is_missing() -> void:
	var g := game(16)
	put(g, "loom")
	for d: Dictionary in g.disciples: d.gear = {"armor": Items.make(g, "armor", "robe", 1), "head": Items.make(g, "head", "crown", 1), "hands": Items.make(g, "hands", "wraps", 1), "belt": Items.make(g, "belt", "sash", 1)}
	g.vault = []
	eq(Arms.next_place(g, "armor"), "feet", "shoes")
	g.smith.part = "belt"
	g.arms.stuff = {"icesilk": 2}
	g.arms.sets = ["tide"]
	g.arms.set = "tide"
	g.disciples[0].skills.craft = 12.0
	var made := {}
	for i in 12:
		g.stock.hide = 50
		g.stock.wood = 50
		made = Items.craft(g, g.disciples[0], "armor")
		eq(made.slot, "belt", "what was asked for")
		if made.tier >= 1: ok(made.set == "tide", "by the pattern")
	eq(g.arms.stuff.icesilk, 0, "the good silk was used")

func test_old_gear_keeps_its_worth() -> void:
	var g := game(17)
	g.erase("arms")
	g.smith.erase("part")
	for d: Dictionary in g.disciples: d.erase("arms")
	var it := {"id": 1, "slot": "weapon", "kind": "sword", "tier": 2, "grade": 1, "maker": "", "loan": false, "hidden": false, "name": "Frost sword"}
	g.vault.append(it)
	SaveGame.store(g, "user://arms.save")
	var h := SaveGame.load_game("user://arms.save")
	ok(h.has("arms") and h.smith.part == "any" and h.disciples[0].has("arms"), "an old sect opens the book")
	ok(absf(Items.stats(h.vault[-1]).attack - 0.12 * 2.1) < 0.001, "a sword is what it was")
	for i in Data.DAY * 2: Sim.step(h)
	ok(Arms.known(h) >= 0, "and lives on")

func test_arms_in_chinese() -> void:
	Zh.on = true
	Zh.missed.clear()
	var g := game(18)
	for t: Dictionary in [Arms.MANNER, Arms.STUFF, Arms.WORDS, Arms.SETS]: for k: String in t:
		if t[k].has("text"): Zh.of(t[k].text + ".")
		if t[k].has("name"): Zh.of(Items.cap(t[k].name))
	for k: String in Arms.FAMED:
		Zh.of(Arms.FAMED[k][0])
		Zh.of(Arms.FAMED[k][7])
	for slot: String in Arms.WORN: for k: String in Data.GEAR[slot]: Zh.of(Items.cap(Data.GEAR[slot][k].name))
	for i in 400:
		var it := Arms.roll(g, ["weapon", "armor", "charm"][i % 3], i % 5)
		it.forged = i % 4
		it.nick = i % 4 if i % 3 != 2 else 0
		Zh.of(it.name)
		for n: String in Arms.notes(it): Zh.of(n + ".")
		if it.get("set", ""): for x: Array in Arms.set_text(it.set, 2): Zh.of("%d pieces: %s." % [x[1], x[2]])
	ok(Zh.missed.is_empty(), "all in Chinese: %s" % str(Zh.missed.keys().slice(0, 400)))
	Zh.on = false

## What a Chinese reader stumbles over: amounts without their measure word, commas in a row of names, doubled names,
## and effects that lean into one another.
func test_plain_chinese() -> void:
	Zh.turn(true)
	Zh.missed.clear()
	for x: Array in [["Gain 18 rice, the party's insight +4", "获得18斗灵米，队伍悟性+4"],
			["Relations with the Iron Lotus +8, everyone's mood -7", "与铁莲门关系+8，全宗心情-7"],
			["The Well of Stars 星渊 has opened at The Mirror Lake.", "星渊开了，就在镜湖。"],
			["The year of the Pig begins. It is the own year of Dongli, Mingzhu.", "猪年到来。今年是东篱、明珠的本命年。"],
			["Dressing wounds for a friend (on the way)", "正为一个朋友包扎（途中）"],
			["Ahead: the heart of the realm", "前方：秘境之心"],
			["White Banner Assembly. Minglu was still standing when the drum stopped. The prize: a copy of Needle in the Cotton, for our shelves.", "白旗正道会。鼓声停下时，鸣鹿仍站着。奖品是一本绵里针心法，已收入藏经阁。"],
			["The gate is shut for another year. We took in 7.", "山门关闭，明年再开。本次收下7人。"],
			["Head of the Forging Hall 器堂", "器堂堂主"],
			["Apprentice of the Works Hall 工堂", "工堂学徒"],
			["Autumn, of the Broken Fan", "破扇秋"],
			["A letter from Yinshan. The sour well. We chose: climb down and look, and it went well. Gain 18 rice, the party's insight +4.", "隐山来信：酸苦的井水。本宗的决定：「下井查看，结果顺利。获得18斗灵米，队伍悟性+4」。"],
			["Scouts report ash wolves a day away: about 2. They are fire 火. Water beats it, and metal loses to it.", "斥候来报：灰狼距此只有一日路程，数量约为2。来敌属火，水克之，金为其所克。"],
			["Bones by the door, and breathing inside: 2 of them. Mist lynxes.", "洞口有白骨，里面传来呼吸声：2只雾猞。"],
			["In the bottom of the sack: Ember Lotus, Swordheart Grass, Silver Frond ×2, Greenthread, Moon Dew, Frost Orchid, Earth beast core, Metal beast core, Fire beast core, 2 torn pages of a lost law, star iron.",
				"口袋最底下：赤焰莲、剑心草、银叶草 ×2、青丝藤、月华露、寒霜兰、土属妖丹、金属妖丹、火属妖丹、失传功法的残页2张、星铁。"],
			["Talking with Zhiyao (on the way) because I promised myself I would and it did me good before", "正与知遥交谈（途中），因为答应过自己，又因为上回做完挺舒坦"],
			["Praise someone 嘉奖", "嘉奖"], ["The river has left its bed 大水", "大水：河换了道"], ["Thimble 小雷龙", "顶针 小雷龙"],
			["Jade of the Pig (peerless grade dharma treasure)", "猪佩（极品法宝）"]]:
		eq(Zh.of(x[0]), x[1], "plain Chinese")
	ok(Zh.missed.is_empty(), str(Zh.missed.keys()))
	Zh.turn(false)

func test_long_lines_in_chinese() -> void:
	Zh.on = true
	Zh.missed.clear()
	var a := Zh.of("In the bottom of the sack: Frost Orchid ×2, Ember Lotus ×3, Old Man Root ×2, Yellow Essence ×2, Earth beast core, Metal beast core, Water beast core, 3 torn pages of a lost law, cold iron, star iron.")
	ok(a.begins_with("口袋最底下：寒霜兰") and a.contains("×2") and a.contains("寒铁"), a)
	a = Zh.of("At the assembly: 云根宗 leads all sects until the next assembly: 13 for it, 10 against. It is settled so.")
	ok(a.begins_with("万宗大会：下一届之前由云根宗"), a)
	for t: String in ["the Unbeaten", "Master of the Quiet Step", "of the Broken Fan"]: a = Zh.of("I met Fuling%s%s at our gate, and they bowed first" % [" " if t.begins_with("of") else ", ", t])
	Zh.of("sealed")
	print("  ", a)
	ok(Zh.missed.is_empty(), str(Zh.missed.keys()))
	Zh.on = false

# --- life in the sect (0.33.0) ---

## A sect of n people that has halls and wages, on the evening of a payday.
func _living(n := 14, seed_ := 7) -> Dictionary:
	var g := staffed(seed_, n, 3)
	g.goal = 20
	g.time = 5 * Data.DAY + 16 * Data.HOUR
	g.stock.merge({"spirit": 200, "herbs": 200, "rice": 900, "ore": 100}, true)
	g.next_raid = g.time + 90 * Data.DAY
	for d: Dictionary in Person.folk(g):
		d.purse = 10.0
		d.bonds = {}
	return g

func test_the_disciples_market() -> void:
	var g := _living()
	ok(Bazaar.open(g) and Bazaar.today(g) and not Bazaar.on(g), "it is the day")
	var a: Dictionary = Person.folk(g)[0]
	var b: Dictionary = Person.folk(g)[1]
	a.gear = {}
	var it := Items.make(g, "weapon", "sword", 1, "", 1)
	b.gear.weapon = Items.make(g, "weapon", "sword", 3, "", 3)
	b.bag = [it]
	a.skills.alchemy = 0.0
	b.skills.alchemy = 0.0
	var goods := Bazaar._wares(g, b)
	eq(goods.filter(func(w: Dictionary) -> bool: return w.kind == "gear").size(), 1, "what is not worn is for sale")
	it.hidden = true
	ok(not Bazaar._wares(g, b).any(func(w: Dictionary) -> bool: return w.kind == "gear"), "what is hidden is not")
	it.hidden = false
	var s := {"who": b.id, "name": b.name, "goods": [{"kind": "gear", "it": it, "ask": 4}], "pos": Vector2i(b.pos)}
	g.life.stalls = [s]
	g.life.tax = 1
	var before: float = a.purse + b.purse
	Bazaar.browse(g, a, {"stall": b.id})
	ok(a.gear.get("weapon", {}) == it and b.bag.is_empty() and s.goods.is_empty(), "sold, and worn at once")
	ok(a.purse < 10 and b.purse > 10 and before - a.purse - b.purse > 0.0 and before - a.purse - b.purse < 1.0, "the money went the other way, less a tenth")
	eq(g.life.deals.size(), 1, "and it is talked about")
	# What is no longer there cannot be bought.
	b.bag = []
	s.goods = [{"kind": "gear", "it": Items.make(g, "weapon", "bow", 2), "ask": 1}]
	a.gear = {}
	Bazaar.browse(g, a, {"stall": b.id})
	ok(a.gear.is_empty() and Bazaar.can_buy(g, s, s.goods[0]) != "", "a thing that was given away meanwhile is not sold")
	# Medicine is carried, and taken when it is needed.
	a.hp = Person.max_hp(a) * 0.5
	s.goods = [{"kind": "pill", "id": "heal", "n": 2, "ask": 1, "fake": false}]
	Bazaar.browse(g, a, {"stall": b.id})
	eq(a.pack.get("heal", 0), 1, "one for the pocket")
	var hp: float = a.hp
	Bazaar.turns(g, a)
	ok(a.hp > hp and not a.pack.has("heal"), "and taken when hurt")

func test_a_fake_at_the_market() -> void:
	var g := _living()
	var a: Dictionary = Person.folk(g)[0]
	var b: Dictionary = Person.folk(g)[1]
	a.hp = Person.max_hp(a) * 0.5
	var s := {"who": b.id, "name": b.name, "goods": [{"kind": "pill", "id": "heal", "n": 3, "ask": 3, "fake": true}], "pos": Vector2i(b.pos)}
	g.life.stalls = [s]
	Bazaar.browse(g, a, {"stall": b.id})
	ok(a.get("pack", {}).is_empty() and g.life.duped.size() == 1, "chalk")
	g.time += 4 * Data.DAY
	Bazaar.daily(g)
	ok(a.bonds.get(b.id, 0.0) < -10 and g.life.duped.is_empty(), "it comes out")
	eq(Debts.owes(g, b.id), 3.0, "and is owed back where nobody judges")
	put(g, "law")
	g.life.debts = []
	g.life.duped = [{"who": a.id, "by": b.id, "what": "Mending pill", "paid": 3, "at": g.time}]
	Bazaar.daily(g)
	ok(g.justice.cases.any(func(c: Dictionary) -> bool: return c.kind == "cheat" and c.who == b.id), "a discipline hall hears it")
	var c: Dictionary = g.justice.cases[0]
	c.real = c.who
	ok(Justice.story(g, c).contains("fake"), "and says what it is about")
	var purse: float = a.purse
	ok(Justice.judge(g, c, "fine"), "judged")
	ok(a.purse > purse, "the money comes back")
	# The master has better teeth.
	g.life.stalls = [s]
	s.goods = [{"kind": "pill", "id": "heal", "n": 3, "ask": 3, "fake": true}]
	ok(Bazaar.buy(g, s, s.goods[0]).contains("chalk") and not s.goods[0].fake, "caught at once, and nobody else is cheated")

func test_market_evenings_run_by_themselves() -> void:
	var g := _living(16)
	for d: Dictionary in Person.folk(g).slice(0, 5):
		d.skills.alchemy = 10.0
		d.loyal = 90.0
	put(g, "alchemy")
	for d: Dictionary in Person.folk(g).slice(5): d.hp = Person.max_hp(d) * 0.6
	var had: int = g.stock.herbs
	var seen := false
	for i in 7 * Data.HOUR:
		if g.event: g.event = {}
		Sim.step(g)
		if Bazaar.on(g) and not seen:
			for x: Dictionary in g.life.stalls: ok(not World.room_at(g, x.pos), "under no roof")
		seen = seen or Bazaar.on(g)
	ok(seen and not Bazaar.on(g), "opened and closed")
	ok(g.stock.herbs < had, "the materials came from the stores")
	ok(g.life.turn > 0, "something was sold: %d" % g.life.turn)
	g.life.ban = true
	for d: Dictionary in Person.folk(g): d.loyal = 95.0
	Bazaar.begin(g)
	ok(g.life.stalls.is_empty(), "loyal people keep to a ban")

func test_debts_and_favours() -> void:
	var g := _living()
	var a: Dictionary = Person.folk(g)[0]
	var b: Dictionary = Person.folk(g)[1]
	a.purse = 0.0
	for d: Dictionary in Person.folk(g): if d.id not in [a.id, b.id]: d.purse = 0.0
	b.purse = 9.0
	b.traits = []
	ok(not Debts.borrow(g, a, 5, "to try"), "a stranger with little does not lend")
	b.bonds[a.id] = 60.0
	ok(Debts.borrow(g, a, 5, "to try"), "a friend does")
	eq([a.purse, b.purse, Debts.owes(g, a.id)], [5.0, 4.0, 5.0], "and it is written down")
	a.purse = 8.0
	a.loyal = 90.0
	Debts.daily(g)
	ok(g.life.debts.is_empty() and b.purse == 9.0, "paid as soon as possible")
	# Not paid at all.
	Debts.add(g, a, b, 20.0, "to try")
	a.purse = 0.0
	a.loyal = 0.0
	a.traits = ["dreamer"]
	g.time += (Debts.DAYS + 1) * Data.DAY
	for i in Debts.COURT: Debts.daily(g)
	var x: Dictionary = g.life.debts[0]
	ok(x.late == Debts.COURT and Debts.sour(g).size() == 1, "it has come to a quarrel")
	ok(Steward.asks(g).any(func(q: Dictionary) -> bool: return q.key == "owed%d" % x.id), "and lies on the desk")
	ok(Debts.settle(g, x, "work") and x.work and Debts.sour(g).is_empty(), "worked off")
	for i in 20: if g.life.debts: Debts.daily(g)
	ok(g.life.debts.is_empty(), "until it is even")
	Debts.add(g, a, b, 6.0, "to try")
	var had: int = g.stock.spirit
	var purse: float = b.purse
	ok(Debts.settle(g, g.life.debts[0], "pay") and g.stock.spirit == had - 6 and b.purse == purse + 6, "or paid by the sect")
	# Favours: one for one is even.
	Debts.thank(g, a.id, b.id)
	eq([Debts.favour(g, a.id, b.id), Debts.favours_of(g, b.id).size()], [1, 1], "owed")
	Debts.thank(g, b.id, a.id)
	eq(g.life.favours.size(), 0, "even")
	# The dead owe nothing.
	Debts.add(g, a, b, 6.0, "to try")
	Person.remove(g, a, true)
	Debts.daily(g)
	ok(g.life.debts.is_empty(), "nobody to ask")

func test_healing_each_other() -> void:
	var g := _living()
	var a: Dictionary = Person.folk(g)[0]
	var b: Dictionary = Person.folk(g)[1]
	b.pos = a.pos
	a.hp = Person.max_hp(a) * 0.4
	b.skills.heal = 1.0
	ok(Debts.care(g, b, a).is_empty(), "who cannot, does not")
	b.skills.heal = 9.0
	ok(Mind.options(g, b).any(func(o: Dictionary) -> bool: return o.kind == "treat"), "who can, thinks of it")
	b.bonds[a.id] = -60.0
	ok(Debts.care(g, b, a).is_empty(), "but not for an enemy")
	b.bonds[a.id] = 40.0
	var o := Debts.care(g, b, a)
	Brain._start(g, b, "treat", o.pos, o.left, o.extra)
	var was: float = a.hp
	for i in 120: if b.task.get("kind", "") == "treat": Brain._work(g, b)
	ok(a.hp > was + 6, "it helps")
	eq(Debts.favour(g, a.id, b.id), 1, "and is not forgotten")
	eq(Titles.count(g, b, "treat"), 1, "a deed")
	var c: Dictionary = Person.folk(g)[2]
	b.bonds.erase(c.id)
	Debts.cared(g, b, c, c.hp - 20)
	eq(c.purse, 9.0, "a stranger gives a coin")

func test_circles() -> void:
	var g := _living(16)
	var folk := Person.folk(g)
	var six := folk.slice(0, 6)
	for x: Dictionary in six: for y: Dictionary in six: if x.id != y.id: x.bonds[y.id] = 45.0
	Circles._found(g, folk)
	eq(g.life.circles.size(), 1, "they begin to sit together")
	var c: Dictionary = g.life.circles[0]
	ok(c.who.size() >= 3 and c.lead in c.who and Circles.same(g, c.who[0], c.who[1]), "with somebody who speaks for them")
	g.life.circles = []
	c = Circles.start(g, "cup", 0, six)
	Circles.daily(g)
	ok(six[0].moodlets.any(func(m: Dictionary) -> bool: return m.text == "Among my own people"), "it is good to belong")
	for k: String in Circles.WANTS:
		if k in ["head", "tax", "shelf", "free"]: continue
		c.want = {"kind": k, "until": g.time + Data.DAY}
		six[0].loyal = 50.0
		ok(Steward.asks(g).any(func(q: Dictionary) -> bool: return q.key == "circle%d" % c.id and q.acts.size() == 2), k + " lies on the desk")
		ok(Circles.answer(g, c, "grant") != "" and c.want.is_empty() and six[0].loyal > 50, k + " is granted")
	ok(Circles.off(g) == false and g.life.rest == int(g.time / Data.DAY) + 1, "the day off is tomorrow")
	g.life.tax = 2
	c.want = {"kind": "tax", "until": g.time + Data.DAY}
	Circles.answer(g, c, "grant")
	eq(g.life.tax, 0, "no more tax")
	c.want = {"kind": "rest", "until": g.time - 1}
	six[1].loyal = 50.0
	Circles._heat(g, c, six)
	ok(c.want.is_empty() and six[1].loyal < 50, "silence is an answer")
	ok(Circles.cover(g, six[0].id) > 0 and Circles.cover(g, folk[10].id) == 0, "they cover for their own")
	c.purse = 10.0
	ok(Circles.purse_for(g, six[2], 4) and c.purse == 6, "and pay for them")
	six[3].loyal = 50.0
	Circles.answer(g, c, "end")
	ok(g.life.circles.is_empty() and six[3].loyal < 50, "broken up, and not forgotten")
	c = Circles.start(g, "cup", 0, six.slice(0, 3))
	Person.remove(g, six[0], true)
	Circles.daily(g)
	ok(not g.life.circles.has(c), "two are no circle")

func test_the_small_contest() -> void:
	var g := _living(12)
	for d: Dictionary in Person.folk(g): d.rank = 0
	g.time = (Contest.EVERY + Contest.AT - 2) * Data.DAY
	Contest.daily(g)
	var c: Dictionary = g.life.contest
	ok(c.state == "called" and Contest.days_left(g) == 2, "two days' notice")
	g.time = c.day * Data.DAY + Contest.FINAL * Data.HOUR
	Contest.hourly(g)
	ok(Contest.now(g) and c.a != c.b and c.who.size() == 12, "two are left")
	ok(Steward.asks(g).any(func(q: Dictionary) -> bool: return q.to == -29), "the master hears of it")
	var o := Contest.odds(g)
	ok(Contest.whisper(g, c.a) and Contest.odds(g) >= o and not Contest.whisper(g, c.b), "one word, to one of them")
	var had: int = g.stock.spirit
	ok(Contest.bet(g, c.a) and g.stock.spirit == had - Contest.BET and Contest.pays(g, c.a) > Contest.BET, "a wager")
	g.time = c.day * Data.DAY + Contest.OVER * Data.HOUR
	Contest.hourly(g)
	ok(g.life.contest.is_empty() and g.life.bouts == 1 and g.life.last.n == 12, "over")
	var top: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.name == g.life.last.top)
	eq(Titles.count(g, top[0], "contest"), 1, "somebody won")
	ok(top[0].rank == 1 or top[0].get("placed_for", false), "and has a place in the inner court")

func test_those_who_lead() -> void:
	var g := _living(14)
	var folk := Person.folk(g)
	var some := folk.slice(0, 5)
	for d: Dictionary in some:
		Halls.join(g, d, "works")
		d.merit.works = 500.0
		d.loyal = 90.0
	g.halls.works.head = some[0].id
	some[0].traits = ["diligent", "proud"]
	for m: String in ["strict", "kind", "bold", "easy", "greedy"]: ok(Heads.MANNERS.has(m), m)
	some[0].loyal = 0.0
	eq(Heads.manner(some[0]), "greedy", "the bitter take what they can")
	some[0].loyal = 95.0
	ok(Heads.manner(some[0]) != "greedy", "the loyal do not")
	var x: Dictionary = g.life.heads.works
	x.aim = "goods"
	Heads.daily(g)
	var plain := Person.work_speed(folk[9], "build")
	ok(some[1].crew > 0.0 and folk[9].get("crew", 0.0) == 0.0 and plain > 0, "a hall that is told to hurry does")
	x.pay = 10
	var had: int = g.stock.spirit
	Heads._payday(g, "works")
	ok(g.stock.spirit == had - 10 and x.report != "", "the purse is filled and accounted for: " + x.report)
	some[0].loyal = 0.0
	some[0].purse = 0.0
	Heads._payday(g, "works")
	ok(some[0].purse > 0, "mostly")
	# Two for one chair.
	some[1].rank = 3
	g.life.aims[some[1].id] = {"kind": "chair", "what": "works", "from": 0, "since": g.time - 3 * Data.DAY}
	Heads._chairs(g)
	eq(Heads.rivals(g, "works").size(), 2, "two want it")
	var a: Array = Steward.asks(g).filter(func(q: Dictionary) -> bool: return q.to == -30)
	ok(a.size() == 1 and Steward.settle(g, a[0], "second"), "the master says who")
	ok(g.halls.works.head == some[1].id and Heads.rivals(g, "works").is_empty(), "and so it is")
	# Every wish can be measured.
	for k: String in Heads.WISHES:
		g.life.aims[some[1].id] = {"kind": k, "what": "works" if k in ["hall", "chair"] else some[2].id, "from": 0, "since": g.time}
		ok(Heads.part(g, some[1]) >= 0 and Heads.wish_text(g, some[1]) != "", k)

func test_life_goes_on() -> void:
	# An old save has none of this, and gets it.
	var g := _living(26)
	g.erase("life")
	Sim.upgrade(g)
	ok(g.has("life") and g.life.heads.size() == Halls.HALLS.size(), "an old sect begins to live")
	for i in 900:
		if g.event: g.event = {}
		Sim.step(g)
		g.fx.clear()
	var back: Dictionary = bytes_to_var(var_to_bytes(g))
	eq(back.life.hash(), g.life.hash(), "and all of it can be saved")

func test_a_bed_for_everyone() -> void:
	var g := game(6)
	g.goal = 12
	for k: String in g.stock: g.stock[k] = 9000
	for t: String in ["dorm", "long"]:
		for grade in [1, 2, 3]:
			var n := Works.seats({"type": t, "grade": grade})
			var room := Rect2(0, 0, Data.ROOMS[t].w * 32, Data.ROOMS[t].h * 32)
			for i in n:
				ok(room.encloses(Beds.place(t, n, i)), "bed %d of %d stands in the %s" % [i, n, t])
				for j in i: ok(not Beds.place(t, n, i).intersects(Beds.place(t, n, j)), "and beside the others")
	while g.disciples.size() < 6: Admission._enter(g, Admission.applicant(g))
	var folk: Array = g.disciples
	for d: Dictionary in folk:
		d.task = {}
		d.rest = 10
		d.food = 100
	g.rooms = g.rooms.filter(func(r: Dictionary) -> bool: return r.type not in ["dorm", "long"])
	Beds.go(g, folk[5])
	eq(folk[5].task.room, -1, "without a bed one lies on the ground")
	put(g, "dorm")
	var r: Dictionary = g.rooms[-1]
	for i in 4: Beds.go(g, folk[i])
	var beds := folk.slice(0, 4).map(func(d: Dictionary) -> int: return d.task.bed)
	beds.sort()
	eq(beds, [0, 1, 2, 3], "four people, four beds")
	Beds.go(g, folk[4])
	eq(folk[4].task.room, -1, "the fifth finds none")
	folk[0].task = {}
	Beds.better(g, folk[5])
	eq([folk[5].task.room, folk[5].task.bed], [r.id, 0], "and gets up when one is free")
	folk[1].task.erase("bed")
	Beds.fresh(g)
	ok(folk[1].task.is_empty() and folk[2].task.bed >= 0, "sleepers of an older save choose anew")

# --- the star terrace and the upper realm ---

func ready_to_rise(s: int, stage := 9, hard := 1) -> Dictionary:
	var g := ready_to_walk(s, stage, hard)
	g.goal = 20
	put(g, "stars", "stone")
	for i in 4: g.disciples[i].stage = maxi(g.disciples[i].stage, stage)
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	return g

func test_stars_come_up() -> void:
	var g := ready_to_rise(41)
	g.rooms = g.rooms.filter(func(r: Dictionary) -> bool: return r.type != "stars")
	Stars.hourly(g)
	ok(g.stars.list.is_empty() and g.stars.on.is_empty(), "no terrace, no signs")
	var r := put(g, "stars")
	Stars.hourly(g)
	eq(g.stars.list.size(), 2, "a plain terrace looks two signs ahead")
	r.grade = 3
	Stars.hourly(g)
	eq(g.stars.list.size(), 4, "the best one four")
	var seen := {}
	var read := 0
	for i in 24 * 260:
		g.time += Data.HOUR
		for d: Dictionary in g.disciples: d.downed = false
		var was: String = g.stars.on.get("id", "")
		Stars.hourly(g)
		for j in g.stars.list.size() - 1: ok(g.stars.list[j].at < g.stars.list[j + 1].at, "one after another") if i % 40 == 0 else null
		if g.stars.on and g.stars.on.id != was: seen[g.stars.on.id] = seen.get(g.stars.on.id, 0) + 1
		read += g.stars.list.filter(func(x: Dictionary) -> bool: return x.known).size()
	ok(seen.size() >= 12, "nearly every sign comes up in a year or two: %s" % seen)
	ok(read > 0, "and they are read before they come")
	for k: String in Stars.SIGNS:
		g.stars.on = {"id": k, "until": g.time + 99}
		for what: String in ["qi", "coin", "take", "work", "hit", "break", "ward"]: eq(Fate.sum(g, what), float(Stars.SIGNS[k].get(what, 0)), "%s gives %s" % [k, what])
		ok(Endless.mod(g, "raid", 1.0) == Stars.SIGNS[k].get("raid", 1.0), "%s and attacks" % k)
	g.stars.on = {}
	eq(Endless.mod(g, "raid", 1.0), 1.0, "a plain sky changes nothing")
	eq(str_to_var(var_to_str(g)).stars, g.stars, "a save keeps the sky")

func test_stars_can_be_turned() -> void:
	var tally := {}
	for s in 60:
		var g := ready_to_rise(300 + s, 4)
		Stars.hourly(g)
		var x: Dictionary = g.stars.list[0]
		eq(Stars.problem(g, x), "Nobody has made it out yet", "what nobody read, nobody turns")
		x.known = true
		eq(Stars.problem(g, x), "", "a known one can be tried")
		var way: String = Stars.ways(x)[s % Stars.ways(x).size()]
		var d := Stars.reader(g)
		var had := [d.hp, d.born, x.at, x.days, x.id_, g.stock.spirit]
		var how := Stars.turn(g, x.id, way)
		tally[way + " " + how] = tally.get(way + " " + how, 0) + 1
		eq(g.stock.spirit, had[5] - Stars.COST, "it costs stones")
		if how == "bad":
			ok(d.hp < had[0] and d.born < had[1], "the sky pushes back")
			ok(x.days != had[3], "and the sign changes for the worse")
			eq(Stars.turn(g, x.id, way), "", "nobody tries twice")
			continue
		match way:
			"away": ok(Stars.find(g, x.id).is_empty() and g.stars.on.is_empty(), "it is gone")
			"late": eq(x.at, had[2] + 5 * Data.DAY, "five days later")
			"call": eq(g.stars.on.id, had[4], "it is here now")
			"long": eq(x.days, had[3] * 2, "twice as long")
			"swap": ok(g.stars.list.all(func(o: Dictionary) -> bool: return o.id != x.id) and g.stars.list.any(func(o: Dictionary) -> bool: return o.known and o.tried), "another one instead")
	ok(tally.size() >= 8, "all kinds of ends: %s" % tally)

func test_upper_gate() -> void:
	var g := ready_to_rise(5, 5)
	for d: Dictionary in g.disciples: d.stage = mini(d.stage, 7)
	ok(Upper.gate_problem(g) == "It opens only for somebody past the golden core", "a golden core is not enough")
	for i in 3: g.disciples[i].stage = 8
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	eq(Upper.gate_problem(g), "", "a nascent soul is")
	var up: Array = Upper.able(g).map(func(d: Dictionary) -> int: return d.id)
	eq(up.size(), 3, "three can go")
	ok(Upper.problem(g, up + [g.disciples[3].id]) != "", "the others cannot")
	var stones: int = g.stock.spirit
	ok(Upper.set_out(g, up, 3, 10), "through the gate")
	eq(g.stock.spirit, stones - Upper.TOLL - 10, "the gate wants its stones")
	eq(g.upper.folk.size(), Upper.ANCIENTS.size(), "people live up there")
	var t := Roam.trip(g)
	ok(not t.road, "nothing waits on the way through a gate")
	g.time = t.at
	Roam.hourly(g, t)
	ok(Upper.here(g) and Roam.walking(g), "we are above")
	eq(Sim.weather(g), "clear", "and above the weather")
	# Every road there leads back, and all of a heaven can be reached.
	for h in [1, 2, 3]:
		g.upper.heaven = h
		var seen := {}
		var line := [Upper.FIRST]
		while line:
			var id: int = line.pop_back()
			if seen.has(id): continue
			seen[id] = true
			for to: int in Lands.roads(g, id):
				if to < 0: continue
				ok(Lands.roads(g, to).has(id), "a road that goes there comes back, %d %d" % [id, to])
				ok(Lands.hours(g, id, to) > 0 and Lands.hours(g, id, to) == Lands.hours(g, to, id), "as long both ways")
				line.append(to)
		eq(seen.size(), [0, 5, 10, 13][h], "heaven %d can be walked" % h)
	g.upper.heaven = 1
	# Every ground can be stood on, and every gate reached from every other.
	for s: Dictionary in g.upper.sites:
		var land := Lands.ground(g, s.id)
		var ways := Lands.exits(g, s.id)
		eq(ways.size(), Lands.roads(g, s.id).size(), "a gate for each road of %s" % s.name)
		var first: Vector2i = ways.values()[0]
		for w: Vector2i in ways.values(): ok(w == first or not World.path(land, Vector2(first), w).is_empty(), "%s can be crossed" % s.name)
	var saved: Dictionary = str_to_var(var_to_str(g))
	ok(Upper.here(saved) and saved.upper.sites.size() == g.upper.sites.size() and saved.upper.folk.size() == g.upper.folk.size(), "a save keeps all of it")
	Roam.depart(g, -1)
	t = Roam.trip(g)
	t.jade = 3
	g.time = t.at
	Region.hourly(g)
	ok(not Roam.on(g), "home again")
	eq(g.upper.jade, 3, "with jade")
	ok("rests" in Upper.gate_problem(g), "and the gate rests")

func test_upper_people() -> void:
	var g := ready_to_rise(6)
	# Somebody who rose before is up there.
	var gone: Dictionary = g.disciples[5]
	gone.stage = Endless.TOP
	Endless.ascend(g, gone)
	var up: Array = Upper.able(g).slice(0, 3).map(func(d: Dictionary) -> int: return d.id)
	ok(Upper.set_out(g, up, 3, 0), "they set out")
	var t := Roam.trip(g)
	t.loot.rice = 40
	var ours := Upper.folk(g, gone.id)
	ok(not ours.is_empty(), "whoever rose lives there")
	ours.at = Upper.FIRST
	g.time = t.at
	Roam.hourly(g, t)
	var it: Array = Roam.things(g).filter(func(x: Dictionary) -> bool: return x.k == "risen" and x.who == gone.id)
	eq(it.size(), 1, "and stands on the landing")
	var do_ := func(k: String, x: Dictionary) -> bool:
		if g.event.is_empty(): Upper.meet(g, x)
		var all := Upper.options(g)
		for i in all.size():
			if all[i][0] == k and all[i][3]:
				Events.choose(g, i)
				return true
		return false
	var trust: float = ours.trust
	ok(do_.call("talk", it[0]) and ours.trust > trust, "talk warms them")
	ok(not do_.call("talk", it[0]), "once a day")
	ok(do_.call("give", it[0]) and Roam.trip(g).jade == 2 and Roam.trip(g).loot.rice == 30, "ten rice for two pieces of jade")
	ours.trust = 90.0
	ok(do_.call("learn", it[0]), "they teach")
	ok(do_.call("gift", it[0]) and Roam.trip(g).finds.size() == 1, "and give")
	for r: Dictionary in g.away.rooms: if r.type == "stars": r.grade = 3
	eq(Upper.seats(g), 3, "a good terrace holds the gate for three")
	ok(do_.call("down", it[0]), "and come along")
	ok(not do_.call("down", it[0]), "and promise it only once")
	ok(not do_.call("back", it[0]), "but those who truly rose do not come home for good")
	do_.call("stay", it[0])
	g.roam.wish = true
	Roam.depart(g, -1)
	g.time = Roam.trip(g).at
	Region.hourly(g)
	eq(g.upper.home.size(), 1, "somebody from above is with us")
	eq(Stars.sum(g, "qi"), 8.0, "and Qi comes easier")
	ok(g.guests.any(func(u: Dictionary) -> bool: return u.get("above", -1) == gone.id), "they can be seen")
	for i in 24 * (Upper.STAY + 1):
		g.time += Data.HOUR
		Upper.hourly(g)
	ok(g.upper.home.is_empty() and not ours.down and not g.guests.any(func(u: Dictionary) -> bool: return u.get("above", -1) == gone.id), "and go back up")
	# One of us stays above, sends jade, and comes home again.
	g.upper.next = 0
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	var n: int = Person.everyone(g).size()
	ok(Upper.set_out(g, up, 3, 0), "a second time")
	g.time = Roam.trip(g).at
	Roam.hourly(g, Roam.trip(g))
	g.event = {"id": "upper", "mode": "wish", "thing": -1, "who": up[0], "face": Person.find(g, up[0]), "said": ""}
	Events.choose(g, 0)
	eq(Person.everyone(g).size(), n - 1, "one of us lives above now")
	ok(Upper.folk(g, up[0]).person.stayed, "with a house of their own")
	g.time = Roam.trip(g).at
	Region.hourly(g)
	var jade: int = g.upper.jade
	for i in 22:
		g.time += Data.DAY
		Upper.daily(g)
	ok(g.upper.jade > jade, "and sends jade")
	g.upper.next = 0
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	g.event = {}
	eq(Upper.problem(g, up.slice(1), 3, 0), "", "nothing stands in the way")
	Upper.set_out(g, up.slice(1), 3, 0)
	g.time = Roam.trip(g).at
	Upper.folk(g, up[0]).at = Upper.FIRST
	Upper.folk(g, up[0]).trust = 90.0
	Roam.hourly(g, Roam.trip(g))
	it = Roam.things(g).filter(func(x: Dictionary) -> bool: return x.k == "risen" and x.who == up[0])
	ok(do_.call("back", it[0]), "they can be asked home")
	ok(not Person.find(g, up[0]).is_empty() and Upper.folk(g, up[0]).is_empty(), "and come")
	ok(not g.sky.any(func(s: Dictionary) -> bool: return s.person.id == up[0]), "nobody is in two places")

func test_upper_stairs_market_and_throne() -> void:
	for how: String in ["sit", "take", "leave"]:
		var g := ready_to_rise(8)
		var up: Array = Upper.able(g).slice(0, 4).map(func(d: Dictionary) -> int: return d.id)
		Upper.set_out(g, up, 5, 10)
		var t := Roam.trip(g)
		g.time = t.at
		var stand := func(role: String, h: int) -> Dictionary:
			var s: Dictionary = g.upper.sites.filter(func(x: Dictionary) -> bool: return x.role == role and x.heaven == h)[0]
			if Roam.here(g):
				g.roam.wish = true
				t.party = War.restore(g)
			Roam.enter(g, s.id)
			for x: Dictionary in Roam.things(g): if x.k in ["warden", "throne", "trove"]: return x
			return {}
		for h in [1, 2]:
			var x: Dictionary = stand.call("warden", h)
			ok(not x.is_empty() and not x.done, "somebody keeps the stair")
			var ways: int = Lands.roads(g, g.roam.site).size()
			Upper.meet(g, x)
			if h == 1:
				Upper.act(g, "fight")
				ok(g.enemies.size() == 4 and g.enemies[0].name == "The keeper of the stair", "a fight at the stair")
				for e: Dictionary in g.enemies: e.hp = 1.0
				roam_fight(g)
			else: Upper._open_stair(g, x, "Go up.")
			eq(g.upper.heaven, h + 1, "the way up is open")
			eq(Roam.things(g).filter(func(y: Dictionary) -> bool: return y.k == "way").size(), ways + 1, "and to be seen")
		ok(t.jade >= 9, "jade lay on the steps")
		var m: Dictionary = stand.call("city", 1)
		t.jade = 200
		for k: String in Upper.GIFTS:
			Upper.meet(g, m)
			ok(Upper.options(g).any(func(o: Array) -> bool: return o[0] == "buy_" + k and o[3]), "%s is for sale" % k)
			Upper.act(g, "buy_" + k)
		eq(t.jade, 200 - Upper.GIFTS.keys().reduce(func(v: int, k: String) -> int: return v + Upper.price(g, k), 0), "jade pays for it")
		eq(Upper.options(g).size(), 1, "nothing is sold twice")
		g.event = {}
		eq(Fate.sum(g, "coin"), 12.0, "the scale works")
		eq(Upper.toll(g), 0, "the step pays the gate")
		var x: Dictionary = stand.call("throne", 3)
		Upper.meet(g, x)
		Upper.act(g, how)
		eq(g.upper.throne, how, "one of three")
		ok(x.done, "and only once")
		if how == "take": ok(Endless.mod(g, "raid", 1.0) > 1.1, "somebody wants it back")
		for i in 24 * 120:
			g.time += Data.HOUR
			Stars.hourly(g)
			if how == "leave" and g.stars.on: ok(Stars.SIGNS[g.stars.on.id].good, "no bad sign any more")
			if how == "sit": ok(g.stars.list.all(func(s: Dictionary) -> bool: return s.known), "every sign is known")

func test_upper_islands_drift() -> void:
	var g := ready_to_rise(9)
	Upper._build(g)
	var seen := {}
	var maps := {}
	for i in 200:
		g.time += Data.DAY
		Upper.daily(g)
		seen[g.upper.air] = true
		maps[str(Lands.roads(g, Upper.FIRST))] = true
		for f: Dictionary in g.upper.folk: ok(Upper.site(g, f.at).role in ["", "land"], "everyone has a house") if i % 20 == 0 else null
	eq(g.upper.turn, 10, "every twenty days")
	ok(seen.size() >= 4 and maps.size() >= 3, "and nothing stays as it was: %s %s" % [seen.keys(), maps.keys()])

func test_upper_journeys() -> void:
	for s in 6:
		var g := ready_to_rise(700 + s, 8 + s % 4, s % 3)
		if s > 2: g.upper.heaven = 3
		var people: int = Person.everyone(g).size()
		ok(Upper.set_out(g, Upper.able(g).slice(0, 4).map(func(d: Dictionary) -> int: return d.id), 5, 30), "they set out")
		var n := 0
		var places := {}
		while Roam.on(g) and n < 40000:
			n += 1
			if g.event: settle_event(g)
			elif Roam.here(g) and g.raiding: roam_fight(g)
			else:
				if Roam.here(g):
					places[g.roam.site] = true
					Roam.wander(g)
				Sim.step(g)
				g.fx.clear()
		ok(not Roam.on(g) and not War.on(g), "seed %d comes home (%s)" % [s, n])
		if OS.has_environment("LOG"): print("UPPER ", s, " steps ", n, " places ", places.size(), " jade ", g.upper.jade, " heaven ", g.upper.heaven, " people ", people, ">", Person.everyone(g).size(), " gifts ", g.upper.gifts.keys())

## Finished pictures: there is room for a hundred people in a fight, the oldest go first, and what is on screen stays.
func test_picture_store() -> void:
	var st := Studio.new()
	var pose := Studio.FIGURE * 2
	for i in 900: st._keep("p%d" % i, ImageTexture.create_from_image(Image.create_empty(pose.x, pose.y, false, Image.FORMAT_RGBA8)), pose)
	ok(st._pictures.size() == 900, "nine hundred poses fit")
	st._again("p0")
	var big := Vector2i(1024, 1024)
	for i in 24: st._keep("big%d" % i, ImageTexture.create_from_image(Image.create_empty(big.x, big.y, false, Image.FORMAT_RGBA8)), big)
	ok(st._bytes <= Studio.ROOM, "there is an end to it")
	ok(st._pictures.has("p0") and not st._pictures.has("p1"), "what was asked for lately stays, the oldest goes")
	ok(st._pictures.size() > 400, "and never everything at once")
	Studio.holding = []
	st._again("p0")
	eq(Studio.holding.size(), 1, "a figure holds on to what it shows")
	Studio.holding = null
	st.free()

## A crowd's day begins over the first hour, and nothing of it is left out or done twice.
func test_crowded_day() -> void:
	var g := game()
	for k: String in ["next_event", "next_raid", "next_thief", "next_dawn", "next_realm"]: g[k] = 999 * Data.DAY
	g.goal = 12
	while g.disciples.size() < 40: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for k: String in g.stock: g.stock[k] = 900
	g.time = Data.DAY * 3 - 1
	g.due = -1
	Sim.step(g)
	eq(g.due, 0, "the day has come")
	var last := 0
	var steps := 0
	while g.due >= 0 and steps < 40:
		g.event = {}
		Sim.step(g)
		ok(g.due == -1 or g.due >= last and g.due <= last + 4, "four goes at a time")  # looking after the lives of a crowd takes several
		last = g.due
		steps += 1
	ok(steps <= Data.HOUR, "done within the hour (%d)" % steps)
	g.disciples.resize(5)
	g.due = 10
	g.event = {}
	Sim.step(g)
	eq(g.due, -1, "a sect that shrank finishes it at once")
	eq(Sim.dailies().size(), 74, "every daily rule is in the list")
	# Full health is only remembered inside one step.
	var d: Dictionary = g.disciples[0]
	var was := Person.max_hp(d)
	d.stage += 2
	ok(Person.max_hp(d) > was, "nothing old is kept outside a step")
	ok(Person.find(g, d.id) == d and Person.find(g, -5).is_empty(), "people are found")
	var o: Dictionary = g.disciples[3]
	Person.find(g, o.id)
	g.disciples.reverse()
	ok(Person.find(g, o.id) == o, "also after the list has changed")

## In the first weeks a question is not followed by the next at once.
func test_breath() -> void:
	var g := game()
	g.time = 2 * Data.DAY
	g.next_event = 0
	g.event = {"id": "wanderer", "who": g.disciples[0].id, "recruit": Person.create(g, Vector2.ZERO)}
	Events.choose(g, 1)
	g.event = {}
	g.next_event = 0
	Events.step(g)
	ok(g.event.is_empty() and Saga._busy(g), "quiet after an answer")
	g.time += 8 * Data.HOUR
	Events.step(g)
	ok(not g.event.is_empty(), "then life goes on")
	g.event = {}
	g.time = 30 * Data.DAY
	g.heard = g.time
	ok(not Events.breath(g), "later it can come thick and fast")

## Joys and sorrows wear thin: a long run of either still leaves room for the next thing to matter.
func test_mood_wears_thin() -> void:
	var g := game()
	var d: Dictionary = g.disciples[0]
	d.traits = []
	d.moodlets = []
	var sum := func() -> float: return Person.mood_reasons(d).reduce(func(v: float, r: Array) -> float: return v + r[1], 0.0)
	var add := func(v: int, n: int) -> void: for i in n: d.moodlets.append({"text": "x%d" % i, "val": v, "until": g.time + 9999})
	var plain: float = sum.call()
	add.call(6, 2)
	ok(absf(sum.call() - plain - 12) < 1.1, "a few good things count in full")
	add.call(6, 14)
	ok(sum.call() < 99 and sum.call() > 85, "a hundred good things do not make a saint: %s" % sum.call())
	var high: float = sum.call()
	add.call(-12, 1)
	ok(sum.call() <= high - 11, "and a loss still hurts the happiest")
	d.moodlets = []
	add.call(-12, 11)
	ok(sum.call() < 5 and sum.call() > -10, "eleven graves break the heart, not a hundred times over: %s" % sum.call())
	ok(is_equal_approx(Person.mood_target(d), clampf(sum.call(), 0, 100)), "and the page shows the whole sum")

## Somebody comes back to a mountain where only the master is left.
func test_back_to_an_empty_house() -> void:
	var g := staffed(9)
	var x: Dictionary = Person.folk(g)[0]
	g.disciples = g.disciples.filter(func(d: Dictionary) -> bool: return Myself.is_me(d))
	ok(g.disciples.size() == 1, "only the master is there")
	eq(Saga._friend(g, {"person": x}).get("id", -1), g.disciples[0].id, "who goes down in person")

## A look at the other saves leaves the world of the open one alone.
func test_other_saves_keep_their_names() -> void:
	var there := game(11)
	there.rivals_seed = 1
	var bytes := SaveGame.pack(there)
	var p := "user://names.save"
	ok(SaveGame.store(there, p), "one sect lies on the shelf")
	Sects.wake(game(12))
	var ours := Sects.ALL
	SaveGame.unpack(bytes)
	ok(is_same(Sects.ALL, ours), "a copy that is looked into")
	SaveGame.earlier(p)
	ok(is_same(Sects.ALL, ours), "its earlier days")
	SaveGame.places()
	ok(is_same(Sects.ALL, ours), "and every place")
	DirAccess.remove_absolute(p)

func test_one_of_a_thing() -> void:
	eq(Sim.plain("Home in 1 days, with 1 spirit stones."), "Home in 1 day, with 1 spirit stone.", "one is one")
	eq(Sim.plain("Home in 11 days, 2.1 days, -1 days"), "Home in 11 days, 2.1 days, -1 days", "and only one")
	eq(Sim.plural("Beat back 1 attack in 11 days."), "Beat back 1 attacks in 11 days.", "the sentence as it was written down")
	eq(Sim.plural("1 day left"), "1 days left", "and back again")
	Zh.turn(true)
	for t: String in ["We let Tingfeng walk the demonic way -6", "Beat back 1 attack", "Boyan and Suwen set out for Anvil City to look for a child who knows us."]:
		Zh.missed.erase(t)
		Zh.of(t)
		ok(not Zh.missed.has(t), "said in Chinese: %s" % Zh.of(t))
	Zh.turn(false)

## Everyone has left. What happens by chance still finds somebody, or waits.
func test_the_master_alone() -> void:
	var g := staffed(13)
	g.disciples = g.disciples.filter(func(d: Dictionary) -> bool: return Myself.is_me(d))
	ok(Myself.is_me(Person.someone(g)), "the master stands in for them all")
	for id: String in Tales.LIST:
		if Tales.LIST[id].at != "home" or Tales.LIST[id].has("sect"): continue
		g.event = {}
		Tales.begin(g, [id], {})
		if g.event: ok(Events.view(g).options.size() > 0, "%s can be told" % id)
	g.event = {}
	g.disciples = []
	Tales.begin(g, ["fox" if Tales.LIST.has("fox") else Tales.LIST.keys()[0]], {})
	eq(g.event, {}, "with nobody at home nothing happens")

## A new master takes the seat while a party of ours stands in a battle: the party is still on the road.
func test_seat_changes_during_a_battle() -> void:
	var g := besieging(41)
	eq(g.event.get("tale", ""), "foot", "they wait below the mountain")
	Events.choose(g, 0)
	ok(War.on(g), "and go up")
	var n: int = g.region.trips.size()
	ok(Heir.aside_problem(g) != "" and Heir.sky_problem(g) != "", "nobody steps aside in the middle of it")
	ok(Heir.succeed(g, "fell"), "but the seat may fall empty")
	eq(g.region.trips.size(), n, "the journey goes on")
	Events.choose(g, 0)
	fought(g)
	ok(not War.on(g), "and comes to its end")

func test_old_age_waits_for_the_way_home() -> void:
	var g := staffed(42)
	for s: Dictionary in g.region.sites: s.known = true
	g.region.on = true
	for res: String in g.stock: g.stock[res] = 100
	var ids: Array = Person.folk(g).slice(0, 2).map(func(d: Dictionary) -> int: return d.id)
	ok(Roam.set_out(g, ids, g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0].id, 3, 10), "out they go")
	g.me.born = g.time - 400 * Data.YEAR
	g.event = {}
	var was: String = g.me.name
	for i in 60: Heir.daily(g)
	eq(g.me.name, was, "nobody dies of old age on the road")
	g.roam = {}
	g.region.trips = []
	g.event = {}
	for i in 60: Heir.daily(g)
	ok(g.me.name != was, "at home they do")

func test_karma_choices_have_a_price() -> void:
	# On every side of a matter, somebody pays: no option is simply the best one.
	var costly := func(o: Dictionary, f: Callable) -> bool:
		if o.has("chance"): return true
		if o.get("gain", {}).values().any(func(n: int) -> bool: return n < 0): return true
		if ["then", "hurt", "demon", "gone", "depart", "wreck", "raid", "storm", "betray", "scar"].any(func(k: String) -> bool: return o.has(k) and (k != "demon" or o[k] > 0)): return true
		if ["loyal", "loyal1", "virtue", "fame", "rel"].any(func(k: String) -> bool: return o.get(k, 0) < 0): return true
		if ["mood", "mine"].any(func(k: String) -> bool: return o.has(k) and o[k][1] < 0): return true
		return o.get("yoke", []).any(func(y: Array) -> bool: return (y[1] < 1) != (y[0] == "raid"))
	var n := 0
	for id: String in Tales.LIST:
		var t: Dictionary = Tales.LIST[id]
		if t.at == "matter":
			n += 1
			for o: Dictionary in t.options: ok(costly.call(o, costly), "%s, %s has a price" % [id, o.label])
			ok(t.options.any(func(o: Dictionary) -> bool: return str(o).contains("then")) or t.options.any(func(o: Dictionary) -> bool: return o.has("yoke") or o.has("depart")), "%s leaves something behind" % id)
		if t.at == "due": ok(t.get("omen", "") != "", "%s is announced" % id)
		for o: Dictionary in t.options:
			for part: Dictionary in [o, o.get("win", {}), o.get("fail", {})]: if part.has("then"): ok(Tales.LIST.has(part.then[0]) , "%s leads somewhere" % id)
	ok(n >= 16, "there are enough of them")

func test_karma_comes_back() -> void:
	var g := rich()
	Karma.begin(g)
	g.next_raid = g.time + 99 * Data.DAY
	Tales.begin(g, ["seedrice"], {})
	eq(g.event.id, "seedrice", "the question is asked")
	ok(not Karma.small(g), "and nobody else answers it")
	Tales.choose(g, 0)
	ok(Karma.mod(g, "work") < 1, "thin soup slows everybody down")
	eq(Karma.threads(g).size(), 1, "and the desk knows that more will come")
	g.later[0].at = g.time
	g.karma.next = g.time + 99 * Data.DAY
	for h in 30:
		g.time += Data.HOUR
		Karma.hourly(g)
		if g.event: break
	eq(g.event.get("id", ""), "seedrice2", "it comes back by itself")
	ok(Karma.threads(g).is_empty(), "once")
	g.time += 20 * Data.DAY
	Karma.hourly(g)
	eq(Karma.mod(g, "work"), 1.0, "nothing hangs over us for ever")
	ok(g.disciples.all(func(d: Dictionary) -> bool: return d.get("yoke", 1.0) == 1.0), "and everybody works as before")

func test_karma_small_things() -> void:
	for on in 2:
		var g := rich()
		if on: Karma.begin(g)
		g.next_raid = g.time + 99 * Data.DAY
		Tales.begin(g, ["snore"], {})
		Sim.step(g)
		eq(g.event.is_empty(), on == 1, "a small matter settles itself where the new rules hold")
		if on:
			ok(g.standing.did.size() == 1, "and stands on the desk")
			g.karma.ask = true
			Tales.begin(g, ["kite"], {})
			Sim.step(g)
			eq(g.event.get("id", ""), "kite", "unless the master wants to be asked")
	var g := rich()
	Karma.begin(g)
	put(g, "dorm")
	put(g, "dorm")
	for id: String in ["lamp2", "courting", "protege"]:
		g.event = {}
		Tales.begin(g, [id], {})
		if id != "courting": ok(not Karma.small(g), "%s is not small" % id)

func test_karma_gate() -> void:
	for hard in 3:
		var g: Dictionary = Sim.new_game(11, "Test", hard)
		var rice: int = g.stock.rice
		Karma.begin(g)
		ok(g.stock.rice < rice, "a new sect has little")
		ok(g.next_raid <= 8 * Data.DAY, "and not much time")
		for n in 6: g.disciples.append(Person.create(g, Vector2(World.center(g))))
		for n in 4: put(g, "field")
		for n: int in Karma.STAND[hard]:
			ok(not g.lost, "fall %d can still be borne" % n)
			Karma.fell(g)
			ok(g.lost or g.next_raid >= g.time + Karma.REST * Data.DAY, "nobody comes back at once")
		ok(g.lost, "the last fall ends it")
	var g := rich()
	Karma.fell(g)
	ok(g.karma.falls == 0 and not g.lost, "a sect from before is spared all this")
	var hurt := rich()
	Karma.begin(hurt)
	Karma.fell(hurt)
	hurt.next_raid = hurt.time
	Combat.step(hurt)
	ok(hurt.enemies.is_empty() and hurt.next_raid > hurt.time + 5 * Data.DAY, "nobody kicks a sect that lies on the ground")
	Karma.begin(g)
	Karma.fell(g)
	Karma.held(g)
	eq(g.karma.falls, 0, "a fight won mends a fall")

func test_karma_old_saves() -> void:
	var g := game()
	g.erase("karma")
	var back := SaveGame._check(g)
	ok(back.karma.on and not back.karma.toll, "an old sect gets the choices and keeps its peace")

func test_karma_in_chinese() -> void:
	Zh.turn(true)
	Zh.missed.clear()
	var g := rich()
	Karma.begin(g)
	put(g, "dorm")
	put(g, "dorm")
	for id: String in Tales.LIST:
		if Tales.LIST[id].at not in ["matter", "due"]: continue
		g.later = []
		g.guests = []
		g.event = {}
		if Tales.LIST[id].has("sect"): for s: String in g.sects: g.sects[s].rel = clampf(g.sects[s].rel, Tales.LIST[id].sect[0], Tales.LIST[id].sect[1])
		Tales.begin(g, [id], {})
		var v := Tales.view(g)
		for t: String in [v.title, v.text, Tales.LIST[id].get("omen", "").replace("{sect}", Sects.ALL.values()[0].name)]: if t: Zh.of(t)
		for o: Array in v.options:
			Zh.of(o[0])
			Zh.of(o[1])
	for falls in 3:
		g.karma.falls = falls
		for hard in 3:
			g.hard = hard
			if Karma.left(g) > 0:
				Zh.of(Karma.warning(g))
				Zh.of(Karma.standing(g))
	for k: String in Karma.YOKES: for v: float in [0.5, 1.5]: Zh.of(Karma.yoke_text(k, v, 3))
	for d in [0, 3, 9]: Zh.of(Karma.when(d))
	for x: Array in Data.HARD: Zh.of(x[1])
	for t: String in Steward.LESSONS.karma: if t: Zh.of(t)
	ok(Zh.missed.is_empty(), "matters in Chinese: %s" % str(Zh.missed.keys()))
	Zh.turn(false)

func test_renown_strangers() -> void:
	var best := []
	for fame: int in [0, 50, 250]:
		var g := rich()
		g.fame = fame
		g.renown.grade = Renown.grade(g)
		var sum := 0.0
		var gifted := 0
		var heard := 0
		for i in 200:
			var d := Renown.stranger(g)
			sum += d.roots[Admission.best_root(d)]
			gifted += int(d.traits.has("prodigy"))
			heard += int(d.came.k == "name")
			ok(Renown.why(d) != "", "everybody has a reason")
			if fame == 0: ok(d.came.k == "need", "nobody comes for a name nobody knows")
			if d.has("bloom"): ok(d.roots[Admission.best_root(d)] < 50, "a late bloomer looks like nothing much")
		best.append(sum / 200.0)
		if fame == 0: ok(gifted < 12, "the gifted do not knock at a gate without a name: %d" % gifted)
		if fame == 250: ok(gifted > 15 and heard > 150, "they do knock at a famous one: %d" % gifted)
	ok(best[0] + 8 < best[1] and best[1] + 5 < best[2], "a name brings better people: %s" % str(best))

func test_renown_thanks() -> void:
	for k: String in ["saved", "kin", "family"]:
		var g := rich()
		g.next_event = g.time + 99 * Data.DAY
		put(g, "dorm")
		put(g, "dorm")
		var who: Dictionary = Person.folk(g)[0]
		Renown._owe(g, k, who, "The Ford")
		var n: int = g.disciples.size()
		Renown.daily(g)
		eq(g.disciples.size(), n, "it takes some days")
		g.renown.thanks[0].at = g.time
		g.renown.thanks[0].until = g.time + Data.DAY
		Renown.daily(g)
		eq(g.disciples.size(), n + 1, "then they stand at the gate")
		var d: Dictionary = g.disciples[-1]
		ok(Lives.short(who) in Renown.why(d), "and say whom they came for: %s" % Renown.why(d))
		ok(who.bonds.get(d.id, 0.0) >= 30 and d.loyal >= 58, "they already belong to somebody")
		if k == "family": eq(d.name.get_slice(" ", 0), who.name.get_slice(" ", 0), "family has one name")
	var g := rich()
	Renown._owe(g, "saved", Person.folk(g)[0], "")
	g.standing.doors = "none"
	g.renown.thanks[0].at = g.time
	Renown.daily(g)
	eq(g.renown.thanks.size(), 1, "with the gate shut they wait")
	g.time += 20 * Data.DAY
	Renown.daily(g)
	ok(not g.renown.thanks.any(func(t: Dictionary) -> bool: return t.k == "saved"), "and in the end go home")

func test_renown_late_bloomers() -> void:
	var days := []
	for kind in 2:
		var g := rich()
		var d: Dictionary = Person.folk(g)[0]
		Renown.late(g, d)
		d.bloom.need = 40
		var fame: int = g.fame
		var n := 0
		while not d.bloom.done and n < 400:
			d.mood = 75 if kind == 0 else 45
			d.insight = 60 if kind == 0 else 0
			d.master = Person.folk(g)[1].id if kind == 0 else -1
			Renown._bloom(g)
			n += 1
			if n == 1: eq(Renown.hint(d), "", "nobody can tell at first")
		days.append(n)
		ok(d.bloom.done and d.roots[Admission.best_root(d)] >= 88 and g.fame > fame, "what was asleep wakes")
	ok(days[0] <= 14 and days[1] >= days[0] * 3, "care brings it nearer: %s" % str(days))

func test_renown_scouts() -> void:
	var found := 0
	for s in 12:
		var g := rich(s + 5)
		g.goal = 10
		put(g, "dorm")
		put(g, "dorm")
		g.next_event = g.time + 99 * Data.DAY
		var at: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village" and not x.sect)[0]
		at.known = true
		var who: int = Person.folk(g)[0].id
		ok(Region.send(g, [who], at.id, "scout"), "a scout sets out: %s" % Region.problem(g, [who], at, "scout"))
		var t: Dictionary = g.region.trips[-1]
		t.road = false
		Renown.look(g, t, at)
		ok(Renown.look_problem(g, at) != "", "nobody looks twice in a week")
		if not g.event: continue
		found += 1
		ok(not Karma.small(g), "the master decides")
		var e: Dictionary = g.event
		var v := Tales.view(g)
		ok("{" not in v.text + v.title + str(v.options) and "  " not in v.text, "it reads well: %s" % v.text)
		Tales.choose(g, 0)
		for d: Dictionary in t.party: if d.id == e.recruit.id: ok(d.came.k == "scout", "they remember who found them")
	ok(found > 3, "scouts find people: %d" % found)

func test_renown_in_chinese() -> void:
	Zh.turn(true)
	Zh.missed.clear()
	var g := rich()
	var who: Dictionary = Person.folk(g)[0]
	for n in Renown.GRADES.size():
		g.fame = Renown.GRADES[n][1]
		for t: String in [Renown.title(g), Renown.text(g), Renown.next_text(g), "Our name has grown: %s." % Renown.title(g), "Our name has shrunk: %s." % Renown.title(g)]: if t: Zh.of(t)
	for k: String in Renown.WORTH:
		for n in Renown.NEED.size():
			for place: String in ["", g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0].name]:
				Renown.mark(who, k, who, LIST_TITLE if k == "tale" else place, n)
				Zh.of(Renown.why(who) + ".")
				Zh.of("%s knocked at the gate, and stayed. %s." % [who.name, Renown.why(who)])
				Zh.of("%s has come up the stair and wants to stay. %s." % [who.name, Renown.why(who)])
	who.bloom = {"n": 30.0, "need": 40, "done": false}
	for mood in [20, 90]:
		who.mood = mood
		who.insight = mood
		Zh.of(Renown.hint(who) + ".")
	who.bloom.done = true
	Zh.of(Renown.hint(who) + ".")
	for id: String in Renown.TALENTS:
		g.event = {}
		Tales.begin(g, [id], {"who": who.id, "sect": g.sects.keys()[0], "recruit": Admission.applicant(g)})
		var v := Tales.view(g)
		for t: String in [v.title, v.text]: Zh.of(t)
		for o: Array in v.options:
			Zh.of(o[0])
			Zh.of(o[1])
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0]
	s.known = true
	s.looked = g.time
	g.goal = 10
	for n in 2: put(g, "dorm")
	for t: String in [Renown.look_problem(g, s), "This is not the sect they told me about", "They waited for me", "It opened late, and it opened here", "We kept the one they sent away",
			"%s has done the same form nine hundred times, and never well. This morning it looked different." % Lives.short(who), "%s sat down a slow learner and stood up somebody else. The fire root rings like a bell." % who.name,
			"The %s once sent them home. It is said that somebody there has been shouted at." % Sects.ALL.values()[0].name, "Somebody waited 6 days at the gate to thank %s, and there was no place for them." % Lives.short(who),
			"%s looked at every child in %s. Two can whistle. Nobody can hold Qi." % [Lives.short(who), s.name], "%s was there when nobody else was" % Lives.short(who), "%s set out for %s to look for talent." % [Lives.short(who), s.name],
			"Look for talent 访才", "Our name 名望", "People with nowhere else to go", "Whoever speaks well and looks closely finds more. The gifted want something before they come along. Chance to find somebody: 55%.",
			"Whoever speaks well and looks closely finds more. The gifted want something before they come along. Who has an eye for people?",
			"Help places in trouble, and people come to say thank you. Happy disciples write to their families. On the World map a party can look for talent."]: Zh.of(t)
	ok(Zh.missed.is_empty(), "the name in Chinese: %s" % str(Zh.missed.keys()))
	Zh.turn(false)

const LIST_TITLE := "Two at the gate, one mat"


# --- 1.2: roads and travel ---

func test_travel_ways() -> void:
	var g := Sim.new_game(31, "T")
	eq(g.stable, {"horses": 0, "carts": 0}, "nobody starts with a horse")
	var two: Array = g.disciples.slice(0, 2)
	eq(Travel.ways(g, two), ["foot"], "without anything they walk")
	g.stable = {"horses": 2, "carts": 1}
	eq(Travel.ways(g, two), ["foot", "carriage", "horse"], "a carriage or two horses")
	eq(Travel.best(g, two), "horse", "the fastest is taken")
	eq(Travel.best(g, two, "trade"), "carriage", "a trader wants room for goods")
	eq(Travel.pick(g, two, "journey", false, "foot"), "foot", "the master's wish counts")
	eq(Travel.pick(g, two, "journey", false, "sword"), "horse", "but not for what they cannot do")
	two[0].stage = 4
	two[0].gear.weapon = {"slot": "weapon", "name": "x", "tier": 1, "grade": 1, "kind": "sword"}
	ok("pair" in Travel.ways(g, two), "one who flies takes one along")
	two[1].stage = 4
	two[1].gear.weapon = two[0].gear.weapon.duplicate()
	eq(Travel.best(g, two), "sword", "both on their own blades")
	ok(Travel.hours(40, "sword") < Travel.hours(40, "horse") and Travel.hours(40, "horse") < Travel.hours(40, "foot"), "faster ways are faster")
	g.region.trips.append({"ride": "horse", "party": two})
	eq(Travel.spare(g, "horses"), 0, "horses on the road are not in the stable")
	g.region.trips.clear()
	g.stock.spirit = 6
	g.stock.rice = 10
	ok(Travel.buy(g, "horses") and g.stable.horses == 3 and g.stock.spirit == 0, "a horse costs what it says")
	ok(not Travel.buy(g, "horses"), "and nobody gives them away")

func test_travel_trip() -> void:
	var g := Sim.new_game(32, "T")
	g.goal = 4
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind != "seat" and x.known)[0]
	g.stable = {"horses": 3, "carts": 1}
	var id: int = g.disciples[0].id
	ok(Region.send(g, [id], s.id, "journey", false, "foot"), "sent on foot")
	var t: Dictionary = g.region.trips[-1]
	eq(t.ride, "foot", "on foot as told")
	var slow: int = t.at - t.start
	var h := Sim.new_game(32, "T")
	h.goal = 4
	h.stable = {"horses": 3, "carts": 1}
	Region.send(h, [id], s.id, "journey")
	eq(h.region.trips[-1].ride, "horse", "on horseback without being told")
	ok(h.region.trips[-1].at - h.region.trips[-1].start < slow, "and there sooner")

func test_travel_in_the_air() -> void:
	var g := Sim.new_game(33, "T")
	var d: Dictionary = g.disciples[0]
	d.stage = 4
	d.gear.weapon = {"slot": "weapon", "name": "x", "tier": 1, "grade": 1, "kind": "sword"}
	var way := range(20).map(func(i: int) -> Vector2i: return Vector2i(d.pos) + Vector2i(i, 0))
	d.task = {"kind": "eat", "path": way, "room": -1, "left": 5}
	Travel.start(d)
	ok(Travel.aloft(d), "a long way is flown")
	var feet: int = g.ways.feet.size()
	Brain.walk(g, d)
	eq(g.ways.feet.size(), feet, "whoever flies leaves no trail")
	d.task = {"kind": "eat", "path": way.slice(0, 5), "room": -1, "left": 5}
	Travel.start(d)
	ok(not Travel.aloft(d), "a short one is walked")

func test_roads_gate() -> void:
	var g := Sim.new_game(41, "T")
	g.goal = 3
	var wood: int = g.stock.wood
	ok(Roads.raise(g), "there is always room for a gate")
	eq(g.stock.wood, wood - 12, "it costs its timber")
	var q: Dictionary = g.ways.gate
	eq(Roads.root(g), Vector2i(q.x, q.y), "all ways lead to it")
	ok(World.place_problem(g, "dorm", q.x, q.y) != "", "nobody builds on it")
	g.stock.stone = 900
	g.stock.wood = 900
	g.stock.spirit = 900
	ok(Roads.raise(g) and Roads.raise(g) and not Roads.raise(g), "three grades and no more")
	ok(Roads.main_way(g).size() > 6, "there is a main way to lay")
	ok(Roads._pave(g, Roads.main_way(g), "slate"), "and it can be laid")
	g.rooms.clear()
	ok(not Roads.net(g).is_empty(), "with no buildings at all nothing breaks")

func test_roads_join() -> void:
	var g := Sim.new_game(42, "T")
	g.goal = 3
	g.stock.stone = 900
	g.stock.wood = 900
	Roads.raise(g)
	for type: String in ["dorm", "kitchen", "field", "dorm", "kitchen", "dorm"]:
		var p := Sim.suggest(g, type, "timber")
		Sim.build(g, type, "timber", p.x, p.y)
	ok(g.rooms.size() >= 4, "some buildings stand (%d)" % g.rooms.size())
	eq(Roads.loose(g).size(), 0, "every one of them has a path to its door")
	ok(g.floors.values().has("gravel"), "of gravel")
	var r: Dictionary = g.rooms[0]
	var k := Roads.steps(g, r)
	ok(k.size() >= 2 and k.all(func(q: Array) -> bool: return q[1] < 999), "and it knows how far everything is: %s" % str(k))
	g.ways.auto = false
	var n: int = g.floors.size()
	var p := Sim.suggest(g, "dorm", "timber")
	Sim.build(g, "dorm", "timber", p.x, p.y)
	ok(g.floors.size() <= n, "free building stays free when the paths are turned off")

func test_roads_trails() -> void:
	var g := Sim.new_game(43, "T")
	var c := World.center(g)
	var way := range(6).map(func(i: int) -> Vector2i: return c + Vector2i(i - 3, 3))
	way = way.filter(func(p: Vector2i) -> bool: return World.reachable(g, p.x, p.y))
	for i in 40: for p: Vector2i in way: Roads.tread(g, p)
	Roads.daily(g)
	eq(g.ways.trail.size(), way.size(), "forty people a day wear the grass down")
	ok(World.pace(g, Vector2(way[0])) > 1.0, "a trail is faster than grass")
	for i in 3: Roads.daily(g)
	eq(g.ways.trail.size(), 0, "and it grows back")
	for i in 40: for p: Vector2i in way: Roads.tread(g, p)
	Roads.daily(g)
	g.stock.stone = 50
	ok(Roads.pave_trails(g), "it can be paved at one go")
	ok(World.pace(g, Vector2(way[0])) >= 1.25, "gravel is faster still")

func test_roads_snap() -> void:
	var g := Sim.new_game(44, "T")
	var c := World.center(g)
	for x in range(-6, 7): g.floors[c + Vector2i(x, 5)] = "slate"
	g.edit_n += 1
	var at := c + Vector2i(-1, 5 - Data.ROOMS.dorm.h - 1)
	var p := Roads.snap(g, "dorm", at)
	if World.place_problem(g, "dorm", at.x, at.y + 1) == "":
		ok(g.floors.has(Roads.door({"type": "dorm", "x": p.x, "y": p.y})), "its door clicks onto the way")
	eq(Roads.snap(g, "dorm", at - Vector2i(0, 9)), at - Vector2i(0, 9), "far from any way it stays where it is put")

func test_roads_old_saves() -> void:
	var g := Sim.new_game(45, "T")
	g.erase("ways")
	g.erase("stable")
	Sim.upgrade(g)
	ok(g.has("ways") and g.has("stable"), "older games get gate, trails and stable")
	run_to(g, 1.1)
	ok(true, "and go on")

func test_work_is_shown() -> void:
	var g := Sim.new_game(46, "T")
	var d: Dictionary = g.disciples[0]
	for n: Dictionary in g.nodes.slice(0, 200):
		d.task = {"kind": "gather", "path": [], "node": n.id, "room": -1}
		eq(WorkArt.act(g, d), {"tree": "chop", "boulder": "mine", "crystal": "gem"}[n.kind], "%s is worked with its own tool" % n.kind)
	d.task = {"kind": "gather", "path": [Vector2i(1, 1)], "node": g.nodes[0].id, "room": -1}
	eq(WorkArt.act(g, d), "", "nobody swings an axe on the way there")
	for k: String in WorkArt.ACTS: ok(Brain.DOING.has(k) or Callings.KINDS.has(k), "%s is something people do" % k)
	for a: String in WorkArt.SECONDS.keys() + WorkArt.ACTS.values():
		for i in WorkArt.FRAMES: ok(WorkArt.body(a, i / float(WorkArt.FRAMES)).is_finite(), "%s moves" % a)
		var f := WorkArt.frame(a, 7, 123456)
		ok(f >= 0 and f < WorkArt.FRAMES, "%s has a frame" % a)

## Whoever wrote home about us goes on counting the arts they wrote.
func test_renown_letter_home() -> void:
	var g := staffed(62)
	g.time = 40 * Data.DAY
	for d: Dictionary in g.disciples: d.merge({"mood": 95.0, "loyal": 95.0, "made": 0}, true)
	for i in 400: Renown.daily(g)
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.has("homely")), "somebody wrote home")
	for d: Dictionary in g.disciples:
		ok(d.get("wrote", 0) is int, "arts are still counted in numbers")
		d.merge({"stage": 5, "insight": 60.0, "law": Data.LAWS.keys()[0], "mused": 0}, true)
		ok(Arts.may_write(g, d), "and they may write one")


## A sect on open ground with everything in store, and a free rectangle to build a court on.
func court_game(n: int) -> Array:
	var g := Sim.new_game(n, "T")
	g.goal = 20
	for k: String in g.stock: g.stock[k] = 9000
	var size := Vector2i(14, 12)
	var bad := {}
	for y in g.h: for x in g.w: if not World.reachable(g, x, y) or g.post == Vector2i(x, y): bad[Vector2i(x, y)] = true
	for o: Dictionary in g.decor + g.wonders: bad[Vector2i(o.x, o.y)] = true
	for r: Dictionary in g.rooms: for p: Vector2i in Precinct.ring(World.room_rect(r)): bad[p] = true
	# The nearest one to the middle of the valley.
	var c := Vector2(World.center(g))
	var all := []
	for y in range(2, g.h - size.y - 2): for x in range(2, g.w - size.x - 2): all.append(Rect2i(x, y, size.x, size.y))
	all.sort_custom(func(a: Rect2i, b: Rect2i) -> bool: return c.distance_to(Vector2(a.get_center())) < c.distance_to(Vector2(b.get_center())))
	for s: Rect2i in all:
		var firm := true
		for y in range(s.position.y, s.end.y):
			for x in range(s.position.x, s.end.x): if bad.has(Vector2i(x, y)): firm = false; break
			if not firm: break
		if firm: return [g, s]
	return [g, Rect2i()]

func stand(g: Dictionary, type: String, p: Vector2i) -> Dictionary:
	if not Sim.build(g, type, "timber", p.x, p.y): return {}
	g.rooms[-1].done = true
	g.rooms[-1].progress = 1.0
	g.edit_n += 1
	return g.rooms[-1]

func test_court_made() -> void:
	var x := court_game(61)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	ok(s.has_area(), "there is room for a court")
	ok(Precinct.problem(g, Rect2i(s.position, Vector2i(4, 9))) != "", "too small is refused")
	var stone: int = g.stock.stone
	var c := Precinct.make(g, "study", s)
	ok(not c.is_empty(), "a court can be drawn on open ground")
	ok(g.stock.stone < stone and Precinct.closed(g, c), "its wall costs stone and stands at once")
	ok(not g.walls.has(c.gate), "with a gate left open")
	ok(Precinct.facing(c) != Vector2i.ZERO, "that is not in a corner")
	var mid := Vector2(Precinct.inner(c).get_center())
	var way := World.path(g, Vector2(World.center(g)), Vector2i(mid))
	ok(way.size() > 0 and way.all(func(p: Vector2i) -> bool: return not g.walls.has(p)), "people go in through the gate, not over the wall")
	ok(Precinct.make(g, "craft", Rect2i(s.position + Vector2i(3, 3), Vector2i(8, 8))).is_empty(), "no court is cut out of another")
	var p := Sim.suggest(g, "hall", "timber")
	ok(Precinct.inner(c).encloses(Rect2i(p, Vector2i(3, 3))), "a hall looks for its place in the study court")
	var q := Sim.suggest(g, "forge", "timber")
	ok(not Precinct.inner(c).has_point(q), "a forge does not")
	var back: Dictionary = SaveGame._check(bytes_to_var(var_to_bytes(g)))
	eq(back.courts.size(), 1, "it is there after saving")
	var walls: int = g.walls.size()
	Precinct.take_down(g, c)
	ok(g.courts.is_empty() and g.walls.size() < walls, "and it can be taken down again")
	g.erase("courts")
	eq(SaveGame._check(g).courts, [], "an old save has none, and nothing else changes")

func test_court_worth() -> void:
	var x := court_game(62)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	var c := Precinct.make(g, "study", s)
	var made := []
	for t: String in ["hall", "library", "hall"]:
		var p := Sim.suggest(g, t, "timber")
		ok(Precinct.inner(c).encloses(Rect2i(p, Vector2i(3, 3))), "the %s goes inside" % t)
		made.append(stand(g, t, p))
	var worth := func(r: Dictionary) -> int: return Precinct.why(g, r).reduce(func(n: int, w: Array) -> int: return n + w[1], 0)
	eq(worth.call(made[0]), 10, "two neighbours of its kind strengthen a hall")
	ok(Precinct.rise(g, c), "with three halls a court can be raised: %s" % Precinct.rise_problem(g, c))
	eq(worth.call(made[0]), 16, "a finer court is worth more")
	ok(not Precinct.rise(g, c), "the finest needs more than that")
	ok(FengShui.score(g, made[0]).why.any(func(w: Array) -> bool: return w[1] == 16 and "own kind" in w[0]), "and the reason is written on the hall")
	Precinct.turn(g, c, "guard")
	eq(worth.call(made[0]), 0, "in a court for something else it is only a guest")
	eq(c.grade, 1, "which begins at the bottom again")

func test_court_noise() -> void:
	var x := court_game(63)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	var hall := stand(g, "hall", s.position + Vector2i(2, 2))
	var forge := stand(g, "forge", Vector2i(s.position.x + 6, s.position.y + 2))
	ok(hall and forge, "a hall and a forge stand side by side")
	eq(Precinct.quarrels(g).size(), 1, "and that is bad")
	ok(Precinct.why(g, hall).any(func(w: Array) -> bool: return w[1] == Precinct.HURT), "the hall suffers")
	var c := Precinct.make(g, "study", Rect2i(s.position + Vector2i(0, 0), Vector2i(6, 7)))
	ok(c and Precinct.quarrels(g).is_empty(), "a wall between them ends it")
	var cut: Vector2i = Precinct.ring(Precinct.rect(c)).filter(func(p: Vector2i) -> bool: return g.walls.has(p))[0]
	for i in 4: g.walls.erase(Precinct.ring(Precinct.rect(c)).filter(func(p: Vector2i) -> bool: return g.walls.has(p))[0])
	ok(not Precinct.closed(g, c) and Precinct.quarrels(g).size() == 1, "through a broken wall one hears it again")
	g.stock.stone = 9000
	ok(Precinct.mend(g, c) == 4 and g.walls.has(cut) and Precinct.closed(g, c), "until it is mended")

func test_court_cleared() -> void:
	var x := court_game(65)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	for i in 3: g.nodes.append({"id": g.next_id + i, "kind": "tree", "x": s.position.x + 3 + i * 3, "y": s.position.y + 4, "regrow": 0})
	g.next_id += 3
	var c := Precinct.make(g, "living", s)
	var n := Precinct.to_clear(g, c)
	ok(n >= 3 and Precinct.littered(g, "wood"), "trees stand in the new court (%d)" % n)
	var t: Dictionary = Crowd.nearest(g, Vector2(World.center(g)), "wood", func(_n: Dictionary) -> bool: return true)
	ok(Vector2(World.center(g)).distance_to(Vector2(s.get_center())) > 38 or Precinct.inner(c).has_point(Vector2i(t.x, t.y)), "they are cut before all others")
	for o: Dictionary in g.nodes: if Precinct.inner(c).has_point(Vector2i(o.x, o.y)): o.regrow = Precinct.again(g, o)
	ok(not Precinct.littered(g, "wood") and Precinct.to_clear(g, c) == 0, "and then the ground is clear")
	g.time += 90 * Data.DAY
	eq(Precinct.to_clear(g, c), 0, "for good")
	Precinct.set_clear(g, c, false)
	g.time += 20 * Data.DAY
	ok(Precinct.to_clear(g, c) >= 3, "unless one lets them grow again")
	var out: Dictionary = g.nodes.filter(func(o: Dictionary) -> bool: return o.kind == "tree" and Precinct.at(g, Vector2i(o.x, o.y)).is_empty())[0]
	eq(Precinct.again(g, out), g.time + Data.NODES.tree.regrow * Data.DAY, "a tree outside grows as before")

## A sect that has more than enough of everything still clears its court.
func test_court_life() -> void:
	var x := court_game(66)
	var g: Dictionary = x[0]
	var c := Precinct.make(g, "living", x[1])
	for i in 4:
		var q: Vector2i = c.gate - Precinct.facing(c) * (2 + i)
		g.nodes.append({"id": g.next_id, "kind": "tree", "x": q.x, "y": q.y, "regrow": 0})
		g.next_id += 1
	var n := Precinct.to_clear(g, c)
	for i in 2 * Data.DAY:
		g.event = {}
		for k: String in ["wood", "stone", "meals", "rice"]: g.stock[k] = 9000
		Sim.step(g)
		if Precinct.to_clear(g, c) < n: break
	ok(Precinct.to_clear(g, c) < n, "somebody goes and cuts them (%d of %d left)" % [Precinct.to_clear(g, c), n])

func test_court_moves_in() -> void:
	var x := court_game(67)
	var g: Dictionary = x[0]
	var a := World.center(g)
	var made := []
	for t: String in ["dorm", "kitchen", "forge"]:
		var p := Sim.suggest(g, t, "timber")
		made.append(stand(g, t, p))
	var s := Precinct.site(g)
	ok(s.has_area() and Precinct.problem(g, s) == "", "open ground is found by itself")
	var c := Precinct.make(g, "living", s)
	ok(Precinct.strays(g, c).size() >= 2, "beds and pots stand elsewhere")
	c.moving = true
	for i in 12:
		for r: Dictionary in g.rooms: r.done = true
		Precinct.hourly(g)
	ok(Precinct.of(g, made[0]).get("id", -1) == c.id and Precinct.of(g, made[1]).get("id", -1) == c.id, "both were carried in, one at a time")
	ok(Precinct.of(g, made[2]).is_empty(), "the forge stays where it is")
	ok(not c.moving, "and then the builders are done")
	eq(Precinct.gaps(g, c).size(), 0, "with the wall still whole")

func test_court_around() -> void:
	var x := court_game(64)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	eq(Precinct.propose(g, "craft"), Rect2i(), "nothing to wall in yet")
	stand(g, "forge", s.position + Vector2i(2, 2))
	stand(g, "alchemy", s.position + Vector2i(7, 2))
	var r := Precinct.propose(g, "craft")
	ok(r.has_area() and Precinct.problem(g, r) == "", "two workshops side by side can be walled in")
	var c := Precinct.make(g, "craft", r)
	eq(Precinct.own(g, c).size(), 2, "with both of them inside")
	eq(Precinct.propose(g, "craft"), Rect2i(), "and that is that")
	ok(Precinct.problem(g, Rect2i(r.position + Vector2i(3, -4), Vector2i(8, 9))) != "", "a wall never runs through a building")

func test_draft_drawn() -> void:
	var x := court_game(71)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	Draft.forget()
	var stock: Dictionary = g.stock.duplicate()
	var rooms: int = g.rooms.size()
	var c := Draft.add_court(g, "study", s)
	ok(not c.is_empty(), "a court can be drawn")
	for t: String in ["hall", "library", "hall"]:
		var it := Draft.add_in(g, Draft.number(c), t, "timber")
		ok(not it.is_empty() and Draft.rect(c).grow(-1).encloses(Draft.rect(it)), "the %s finds its place in it" % t)
	eq(g.stock, stock, "and it costs nothing")
	ok(g.rooms.size() == rooms and g.courts.is_empty() and g.walls.is_empty(), "the ground is as it was")
	ok(Draft.sound(g), "everything drawn could be built")
	var v := Draft.seen(g)
	eq(Draft.worth(v).rooms, rooms + 3, "but one sees the sect as it will be")
	eq(Precinct.own(v, v.courts[0]).size(), 3, "with the halls in their court")
	ok(Draft.room_problem(g, "dorm", s.position.x, s.position.y + 3) != "", "no building is drawn into the wall")
	var lib: Dictionary = Draft.items(g)[2]
	ok(Draft.room_problem(g, "dorm", lib.x, lib.y) != "", "nor on top of another")
	ok(Draft.cost(g).stone > 0 and Draft.cost(g).wood > 0, "the cost is added up")
	var cheap: Dictionary = Draft.cost(g)
	Draft.shift(g, lib.id, lib.x, lib.y, "jade")
	ok(Draft.cost(g) != cheap and Draft.seen(g).rooms[-2].mat == "jade", "drawn in jade it costs something else")
	Draft.undo(g)
	eq(Draft.cost(g), cheap, "and undone it does not")
	lib = Draft.find(g, lib.id)
	c = Draft.find(g, c.id)
	ok(Draft.shift(g, c.id, c.x + 1, c.y) or Draft.shift(g, c.id, c.x - 1, c.y) or Draft.shift(g, c.id, c.x, c.y + 1), "a court moves on the paper")
	ok(Draft.rect(Draft.find(g, c.id)).grow(-1).encloses(Draft.rect(Draft.find(g, lib.id))), "and takes along what is in it")
	for i in 5: ok(Draft.undo(g), "undo %d" % i)
	ok(Draft.items(g).is_empty() and not Draft.undo(g), "until the paper is empty again")

func test_draft_built() -> void:
	var x := court_game(72)
	var g: Dictionary = x[0]
	Draft.forget()
	var c := Draft.add_court(g, "study", x[1])
	for t: String in ["hall", "library", "hall"]: Draft.add_in(g, Draft.number(c), t, "timber")
	var gate := Precinct._gate(Draft.seen(g), x[1])
	Draft.add_way(g, "gravel", range(3).map(func(i: int) -> Vector2i: return gate + Precinct._out(x[1], gate) * (i + 1)))
	eq(Draft.items(g).size(), 5, "a court, three halls and a way")
	g.stock.stone = 0
	Draft.start(g, true)
	eq(g.courts.size(), 0, "without stone nothing begins")
	ok(Foresight.target(g, "stone") >= Draft.cost_of(g, Draft.items(g)[0]).stone, "but it is gathered")
	g.stock.stone = 9000
	Draft.hourly(g)
	ok(g.courts.size() == 1 and g.rooms.filter(func(r: Dictionary) -> bool: return not r.done).size() == Draft.AHEAD, "then the court and the first two halls are begun, and no more")
	for i in 6:
		for r: Dictionary in g.rooms: r.done = true
		Draft.hourly(g)
	ok(Draft.items(g).is_empty() and not g.draft.on, "until all of it stands")
	eq(Precinct.own(g, g.courts[0]).size(), 3, "where it was drawn")
	var back: Dictionary = SaveGame._check(bytes_to_var(var_to_bytes(g)))
	ok(back.has("draft"), "the paper is saved")
	back.erase("draft")
	eq(SaveGame._check(back).draft.sheets.size(), 2, "an old save gets two empty sheets")

func test_draft_moves() -> void:
	var x := court_game(73)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	Draft.forget()
	var a := stand(g, "dorm", s.position + Vector2i(1, 1))
	var b := stand(g, "hall", s.position + Vector2i(6, 1))
	ok(Draft.add_move(g, a.id, s.position.x + 1, s.position.y + 6), "a building that stands can be drawn elsewhere")
	ok(Draft.add_move(g, b.id, s.position.x + 1, s.position.y + 1), "and another into its old place")
	eq(Vector2i(a.x, a.y), s.position + Vector2i(1, 1), "so far on paper only")
	Draft.first(g, Draft.items(g)[1].id)
	eq(Draft.blocked(g, Draft.items(g)[0]) != "", true, "the second has to wait for the first")
	Draft.start(g, true)
	for i in 4:
		for r: Dictionary in g.rooms: r.done = true
		Draft.hourly(g)
	eq([Vector2i(a.x, a.y), Vector2i(b.x, b.y)], [s.position + Vector2i(1, 6), s.position + Vector2i(1, 1)], "and does")
	g.draft.at = 1
	Draft.forget()
	Draft.add_move(g, a.id, s.position.x + 8, s.position.y + 6)
	Draft.add_move(g, a.id, a.x, a.y)
	ok(Draft.items(g).is_empty(), "drawn back to where it stands, the wish is gone")
	Draft.add_move(g, a.id, s.position.x + 8, s.position.y + 6)
	g.rooms.erase(a)
	g.edit_n += 1
	Draft.seen(g)
	Draft.start(g, true)
	ok(not g.draft.on and Draft.items(g).is_empty(), "a building that is gone is not carried anywhere")

func test_court_wall_stays() -> void:
	var x := court_game(76)
	var g: Dictionary = x[0]
	Precinct.make(g, "study", x[1])
	for t: String in ["dorm", "forge", "field", "kitchen"]:
		var p := Sim.suggest(g, t, "timber")
		ok(not Precinct.in_wall(g, Rect2i(p, Vector2i(Data.ROOMS[t].w, Data.ROOMS[t].h))), "no %s is suggested in the wall" % t)
		ok(not Precinct.rect(g.courts[0]).has_point(p), "nor in a court for study")

func test_draft_one_roof() -> void:
	var x := court_game(77)
	var g: Dictionary = x[0]
	var s: Rect2i = x[1]
	Draft.forget()
	var a := stand(g, "dorm", s.position + Vector2i(1, 1))
	var b := stand(g, "dorm", s.position + Vector2i(5, 1))
	var c := stand(g, "library", s.position + Vector2i(9, 1))
	for r: Dictionary in [a, b, c]: Draft.add_move(g, r.id, r.x, r.y + 5)
	var beds := Events.beds(g)
	Draft.start(g, true)
	eq(Events.beds(g), beds, "a house on its way keeps its beds, so newcomers are not turned away")
	eq([a.done, b.done, c.done], [false, true, false], "one sleeping house at a time, but the library need not wait")
	a.done = true
	Draft.hourly(g)
	ok(not b.done, "the second follows when the first stands")

func test_draft_kept() -> void:
	var x := court_game(74)
	var g: Dictionary = x[0]
	Draft.forget()
	var c := Draft.add_court(g, "living", Rect2i(x[1].position, Vector2i(12, 10)))
	Draft.add_in(g, Draft.number(c), "dorm", "timber")
	Draft.add_in(g, Draft.number(c), "kitchen", "timber")
	ok(Draft.keep(g, Draft.number(c)), "a court can be kept")
	var s := Precinct.site(Draft.seen(g), [Vector2i(12, 10)])
	ok(s.has_area(), "there is ground for another")
	ok(Draft.keep_problem(g, g.draft.kept[0], Vector2i(c.x, c.y)) != "", "not in the same place")
	var n: int = Draft.items(g).size()
	if Draft.keep_problem(g, g.draft.kept[0], s.position) == "":
		ok(Draft.set_down(g, g.draft.kept[0], s.position), "and set down again")
		eq(Draft.items(g).size(), 2 * n, "with everything in it")
		Draft.remove(g, Draft.items(g)[n].id, true)
		eq(Draft.items(g).size(), n, "and rubbed out with everything in it")
	Draft.turn(g, 1)
	ok(Draft.items(g).is_empty(), "the other sheet is still empty")
	eq(Draft.worth(Draft.seen(g, 0)).courts, 1, "and the first can be looked at beside it")

func test_draft_tidy() -> void:
	var x := court_game(75)
	var g: Dictionary = x[0]
	Draft.forget()
	var a: Vector2i = x[1].position + Vector2i(1, 1)
	# Beds, a forge and a furnace all in one heap, as people built it before there were courts.
	for q: Array in [["dorm", 0, 0], ["forge", 3, 0], ["dorm", 6, 0], ["alchemy", 9, 0], ["dorm", 0, 4], ["kitchen", 3, 4], ["dorm", 6, 4]]: stand(g, q[0], a + Vector2i(q[1], q[2]))
	var was := Draft.worth(g)
	ok(was.quarrels > 0, "it is a loud heap (%d)" % was.quarrels)
	var stock: Dictionary = g.stock.duplicate()
	var c := Draft.tidy(g)
	ok(not c.is_empty() and c.kind == "living", "the beds get a court of their own")
	var now := Draft.worth(Draft.seen(g))
	ok(now.quarrels < was.quarrels, "it is quieter there (%d)" % now.quarrels)
	ok(now.luck >= was.luck - 2, "and no worse (%.1f, was %.1f)" % [now.luck, was.luck])
	eq(g.stock, stock, "on paper it costs nothing")
	ok(Draft.undo(g) and Draft.items(g).is_empty(), "one step back takes all of it away")

func test_haul() -> void:
	var g := staffed(71)
	var d: Dictionary = g.disciples[0]
	d.merge({"food": 100.0, "rest": 100.0}, true)
	g.time = 10 * Data.DAY + 12 * Data.HOUR
	var n: Dictionary = g.nodes.filter(func(x: Dictionary) -> bool: return x.kind == "tree" and x.regrow <= g.time)[0]
	var wood: int = g.stock.wood
	d.pos = Vector2(n.x, n.y)
	d.task = {"kind": "gather", "pos": Vector2i(n.x, n.y), "path": [], "node": n.id, "res": "wood", "left": 0.0, "room": -1}
	Brain._work(g, d)
	eq(g.stock.wood, wood, "a tree in the forest is not timber in the store")
	ok(d.load.wood >= 6 and d.loads == 1 and Haul.coming(g, "wood") == d.load.wood, "it is on a shoulder")
	ok(g.fx.any(func(x: Dictionary) -> bool: return x.kind == "fell"), "and it was seen to fall")
	ok(not Haul.due(g, d), "one load is not worth the walk")
	d.loads = 3
	ok(Haul.due(g, d), "three are")
	var load_: int = d.load.wood
	d.task = {"kind": "haul", "pos": Haul.store(g, d), "path": [], "left": 1, "room": -1}
	Brain._work(g, d)
	ok(g.stock.wood == wood + load_ and not d.has("load") and not d.has("loads"), "set down, and counted")
	Haul.take(g, d, "stone", 5)
	var stone: int = g.stock.stone
	Haul.drop(g, d)
	eq(g.stock.stone, stone + 5, "nothing is lost on the way")

func test_haul_life() -> void:
	var g := Sim.new_game(72, "T")
	var hauled := 0
	var most := 0
	var end: int = g.time + 2 * Data.DAY
	while g.time < end and not g.lost:
		Sim.step(g)
		if g.event: last_answer(g)
		for d: Dictionary in g.disciples:
			if d.has("load"):
				most = maxi(most, g.time - d.laden)
				hauled += 1
	ok(hauled > 0, "people are seen carrying things")
	ok(most < Haul.LONG + Data.DAY / 2, "and nobody carries them about for ever (%d steps)" % most)

## A field far from every store, a paved way past it, and a storehouse with a cart when asked for.
func _outlying(seed_: int, carts := 1) -> Array:
	var g := staffed(seed_, 10)
	g.time = 10 * Data.DAY + 10 * Data.HOUR
	var c := World.center(g)
	var p := c
	for i in range(14, 40):
		var q := c + Vector2i(i, 0)
		if World.reachable(g, q.x, q.y): p = q
		if Goods.steps(g, p) > Goods.FAR + 4: break
	g.floors[p] = "slate"
	g.edit_n += 1
	g.goods.carts = carts
	return [g, p]

func test_two_sides() -> void:
	var g := staffed(88)
	var sword: Array = Tenets.LIST.keys().filter(func(k: String) -> bool: return Tenets.LIST[k].who == "sword")
	g.oath.held = [{"id": sword[0], "zeal": 50.0, "since": g.time}]
	var least := 9
	var timid := 0
	for i in 900:
		var x := Renown.stranger(g)
		least = mini(least, x.traits.size())
		timid += int(x.traits.has("timid"))
	eq(least, 2, "nobody comes to the gate with only one side to them")
	ok(timid > 0, "some are timid all the same")
	var r := Renown.stranger(g)
	r.traits = ["lazy" if Data.TRAITS.has("lazy") else Data.TRAITS.keys()[0]]
	g.event = {"id": "wanderer", "who": g.disciples[0].id, "recruit": r}
	eq(Events.view(g).options.size(), 3, "and whoever did in an older sect can still be answered")

func test_goods_steps() -> void:
	var g := staffed(81)
	var c := World.center(g)
	var r: Dictionary = g.rooms.filter(func(x: Dictionary) -> bool: return x.type == "kitchen")[0]
	ok(Goods.steps(g, Roads.door(r)) <= 1, "a kitchen is a store itself")
	var far := Vector2i(-1, -1)
	var ground := []
	for y in g.h: for x in g.w:
		var p := Vector2i(x, y)
		if not World.reachable(g, x, y): continue
		ground.append(p)
		var n := Goods.steps(g, p)
		if n > 20 and n < 28 and (far.x < 0 or n > Goods.steps(g, far)): far = p
	ok(far.x >= 0, "somewhere is far away")
	var was := Goods.steps(g, far)
	for p: Vector2i in ground: g.floors[p] = "slate"
	g.edit_n += 1
	ok(Goods.steps(g, far) < was * 0.75, "paving brings it closer (%.1f, was %.1f)" % [Goods.steps(g, far), was])

## The measure has to agree with how people walk, or workshops are called cut off that nobody goes around to.
func test_goods_true_steps() -> void:
	var g := staffed(87)
	var c := World.center(g)
	for i in 8:
		var p := c + Vector2i(-12 + i * 3, 9 - i * 2)
		if not World.reachable(g, p.x, p.y): continue
		var real := 999
		for r: Dictionary in g.rooms: if r.type in Haul.STORES and r.done: real = mini(real, World.path(g, Vector2(p), Roads.door(r)).size())
		var said := Goods.steps(g, p)
		ok(said <= real * 1.5 + 1 and (said >= real * 0.7 - 2 or said >= Goods.MOST), "%s is %d steps on foot, and it says %.1f" % [p - c, real, said])

func test_goods_cart() -> void:
	var x := _outlying(82)
	var g: Dictionary = x[0]
	var p: Vector2i = x[1]
	ok(Goods.steps(g, p) >= Goods.FAR, "it is far from a store (%.1f)" % Goods.steps(g, p))
	var d: Dictionary = g.disciples[0]
	d.pos = Vector2(p)
	d.task = {}
	var wood: int = g.stock.wood
	for i in 4:
		Haul.take(g, d, "wood", 18)
		d.loads = 3
		ok(Goods.leave(g, d) and not d.has("load"), "what was cut is set down")
	ok(g.goods.heaps.size() == 1 and Goods.waiting(g) == 72 and Goods.lying(g, "wood") == 72, "all on one heap")
	ok(g.stock.wood == wood and Haul.coming(g, "wood") == 72, "not in the store, but on its way")
	var t := Goods.task(g, d)
	ok(not t.is_empty() and t.kind == "port", "somebody thinks of fetching it")
	d.task = {"kind": "port", "pos": p, "path": [], "left": 1.0, "room": -1, "heap": t.extra.heap}
	Brain._work(g, d)
	ok(d.get("cart", false) and d.load.wood == 72 and g.goods.heaps.is_empty(), "the cart takes all of it at once")
	ok(Haul.due(g, d) and not Goods.leave(g, d), "and nobody puts it down again half way")
	eq(Goods.out_with(g), 1, "the cart is out")
	g.floors.erase(p)
	ok(Goods.drag(g, d) < 1, "off the way the ox is slow")
	Haul.drop(g, d)
	ok(g.stock.wood == wood + 72 and not d.has("cart") and Goods.out_with(g) == 0, "home, counted, and the cart is free")

func test_goods_no_cart() -> void:
	var x := _outlying(83, 0)
	var g: Dictionary = x[0]
	var d: Dictionary = g.disciples[0]
	d.pos = Vector2(x[1])
	Haul.take(g, d, "wood", 18)
	ok(not Goods.leave(g, d) and d.load.wood == 18, "without a cart everybody carries their own home")
	g.goods.carts = 1
	g.floors.clear()
	g.edit_n += 1
	ok(not Goods.leave(g, d), "and so they do where no way goes")
	ok(Goods.cart_problem(g) != "", "no storehouse, no ox")
	g.erase("goods")
	Sim.upgrade(g)
	ok(g.goods.heaps.is_empty() and g.goods.carts == 0, "an older sect starts with none")

func test_goods_kept() -> void:
	var x := _outlying(84)
	var g: Dictionary = x[0]
	g.goods.heaps.append({"id": 1, "x": x[1].x, "y": x[1].y, "res": {"rice": 9}, "since": g.time})
	var rice: int = g.stock.rice
	Goods.daily(g)
	eq(g.goods.heaps.size(), 1, "a fresh heap lies where it is")
	g.goods.heaps[0].since -= (Goods.LOST + 1) * Data.DAY
	Goods.daily(g)
	ok(g.goods.heaps.is_empty() and g.stock.rice == rice + 9, "nothing is ever lost")

func test_goods_depot() -> void:
	var x := _outlying(85)
	var g: Dictionary = x[0]
	var p: Vector2i = x[1]
	for y in range(-6, 7): for i in range(-6, 7):
		if g.rooms.any(func(r: Dictionary) -> bool: return r.type == "forge"): break
		if World.place_problem(g, "forge", p.x + i, p.y + y) == "" and Goods.steps(g, p + Vector2i(i, y)) > 16: stand(g, "forge", p + Vector2i(i, y))
	var forge: Dictionary = g.rooms[-1]
	eq(forge.type, "forge", "a forge out there")
	g.edit_n += 1
	var was := Goods.at_hand(g, forge)
	ok(was < 1.05, "far from its material (%.2f)" % was)
	var q := Goods.suggest(g)
	ok(q.x >= 0 and World.place_problem(g, "depot", q.x, q.y) == "", "there is a good place for a storehouse")
	stand(g, "depot", q)
	g.edit_n += 1
	ok(Goods.at_hand(g, forge) > was + 0.05, "it works faster beside one (%.2f)" % Goods.at_hand(g, forge))
	g.goods.carts = 0
	for k: String in Goods.CART_COST: g.stock[k] = 200
	ok(Goods.buy_cart(g) and Goods.buy_cart(g) and not Goods.buy_cart(g), "two carts stand beside it, and no third")
	ok(Goods.suggest(g) != q, "another one there would not help")

func test_goods_feet() -> void:
	var g := staffed(86, 10)
	ok(Goods.walking(g).share < 0, "nobody has counted yet")
	for d: Dictionary in g.disciples: d.task = {"kind": "eat", "path": [Vector2i.ONE], "pos": Vector2i.ONE, "left": 1, "room": -1}
	g.disciples[0].task = {"kind": "sleep", "path": [], "pos": Vector2i.ONE, "left": 1, "room": -1}
	g.disciples[1].task = {"kind": "forge", "path": [], "pos": Vector2i.ONE, "left": 1, "room": -1}
	for i in 12: Goods.hourly(g)
	var w := Goods.walking(g)
	ok(w.most[0][0] == "eat" and w.share > 0.8 and w.share < 1.0, "most of them walk to the kitchen (%.2f)" % w.share)

## Two stations with everything between them, and somebody who has to cross.
func _far_apart(seed_: int) -> Dictionary:
	var g := staffed(seed_)
	var c := World.center(g)
	var ends := []
	for s: int in [-1, 1]:
		var best := Vector2i(-1, -1)
		for y in range(1, g.h - 3): for x in range(1, g.w - 4):
			if World.place_problem(g, "relay", x, y) == "" and World.reachable(g, x, y + 2) and (best.x < 0 or (x - best.x) * s > 0) and absi(x - c.x) < 24 and absi(y - c.y) < 14: best = Vector2i(x, y)
		g.rooms.append({"id": g.next_id, "type": "relay", "mat": "timber", "x": best.x, "y": best.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
		ends.append(g.rooms[-1])
	g.edit_n = g.get("edit_n", 0) + 1
	g.relay.gift = true
	Relay._add(g, "crane")
	return {"g": g, "a": ends[0], "b": ends[1]}

func test_relay_flight() -> void:
	var w := _far_apart(74)
	var g: Dictionary = w.g
	var d: Dictionary = g.disciples[0]
	d.merge({"food": 90.0, "rest": 60.0, "stage": 0}, true)
	d.pos = Vector2(Roads.way_in(g, w.a))
	var goal := Roads.way_in(g, w.b)
	Brain._start(g, d, "visit", goal, 5)
	ok(d.task.has("hop"), "a long way goes by the station")
	eq(d.task.hop.b, w.b.id, "to the one nearest to the goal")
	var steps := 0
	var flew := false
	var tired := 0.0
	while steps < 200 and (d.has("aboard") or d.task.has("hop")):
		var was: float = d.rest
		if not Brain.walk(g, d) and Relay.at_rest(d): Brain._body(g, d)
		if d.has("aboard"):
			flew = true
			tired += was - d.rest
		g.time += 1
		Relay.step(g)
		steps += 1
	ok(flew, "they flew")
	eq(tired, 0.0, "nobody tires in the air")
	ok(d.pos.distance_to(Vector2(goal)) < 3.0, "and got off at the other end (%s, %s)" % [d.pos, goal])
	var on_foot := World.path(g, Vector2(Roads.way_in(g, w.a)), goal).size() / (Brain.pace(d) * Brain.stride(30))
	ok(steps < on_foot, "sooner than on foot: %d against %d" % [steps, on_foot])
	eq(g.relay.beasts[0].at, w.b.id, "the crane waits there now")
	Brain._start(g, d, "visit", Vector2i(d.pos) + Vector2i(2, 0), 5)
	ok(not d.task.has("hop"), "nobody flies three steps")

func test_relay_fetches_the_weary() -> void:
	var w := _far_apart(78)
	var g: Dictionary = w.g
	g.rooms.erase(w.b)
	g.edit_n += 1
	var start := Vector2(Roads.way_in(g, w.a))
	var goal := Vector2i(-1, -1)
	for y in range(1, g.h): for x in range(1, g.w): if goal.x < 0 and World.reachable(g, x, y) and World.path(g, start, Vector2i(x, y)).size() in range(14, 18): goal = Vector2i(x, y)
	var fresh: Dictionary = g.disciples[0]
	var weary: Dictionary = g.disciples[1]
	for d: Dictionary in [fresh, weary]:
		d.merge({"food": 90.0, "rest": 90.0, "stage": 0}, true)
		d.pos = start
		Brain._start(g, d, "visit", goal, 5)
	for d: Dictionary in g.disciples.slice(2): d.task = {}
	weary.rest = 20.0
	Relay._send_out(g)
	eq(g.relay.beasts[0].who, weary.id, "the crane goes to the weary first, with only one station")
	var steps := 0
	while steps < 100 and g.relay.beasts[0].to != Relay.HERE:
		if not Relay.riding(weary): Brain.walk(g, weary)
		if g.relay.beasts[0].to == Relay.OUT: Relay._job(g, g.relay.beasts[0])
		else: Relay._fly(g, g.relay.beasts[0])
		steps += 1
	ok(weary.pos.distance_to(Vector2(goal)) < 2.0 and not weary.has("aboard"), "set down where they were going")
	eq(g.relay.beasts[0].at, w.a.id, "and the crane is back at its station")
	eq(g.relay.flown, 1, "one ride")

func test_relay_suggest() -> void:
	var g := SaveGame._check(bytes_to_var(var_to_bytes(Sim.new_game(77, "T"))))
	g.goal = 12
	for k: String in g.stock: g.stock[k] = 9000
	for t: String in ["long", "kitchen", "hall", "library", "yard", "long", "kitchen", "field", "field", "hall", "forge", "market", "teach", "long", "field", "field", "garden", "garden"]:
		var p := Sim.suggest(g, t, "timber")
		Sim.build(g, t, "timber", p.x, p.y)
	for i in 2:
		var p := Sim.suggest(g, "relay", "timber")
		eq(Sim.build_problem(g, "relay", "timber", p.x, p.y), "", "there is a place for station %d" % (i + 1))
		Sim.build(g, "relay", "timber", p.x, p.y)
	var them: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "relay").map(Relay.pad)
	ok(them.size() == 2 and them[0].distance_to(them[1]) >= Relay.FAR * 0.75, "the second stands well away from the first")

func test_relay_crowd() -> void:
	var w := _far_apart(75)
	var g: Dictionary = w.g
	Relay._add(g, "roc")
	var who: Array = g.disciples.slice(0, 5)
	for d: Dictionary in who:
		d.merge({"food": 90.0, "rest": 60.0, "stage": 0}, true)
		d.pos = Vector2(Roads.way_in(g, w.a))
		Brain._start(g, d, "visit", Roads.way_in(g, w.b), 5)
	var most := 0
	for i in 120:
		for d: Dictionary in who: if d.task.has("hop") and not d.has("aboard"): Brain.walk(g, d)
		g.time += 1
		Relay.step(g)
		most = maxi(most, who.filter(Relay.riding).size())
	eq(most, who.size(), "the big one takes them all at once")
	ok(who.all(func(d: Dictionary) -> bool: return not d.has("aboard") and not d.task.has("hop")), "and sets them all down")
	g.stock.rice = 0
	Relay.daily(g)
	ok(not g.relay.fed, "hungry beasts do not fly")
	who[0].pos = Vector2(Roads.way_in(g, w.a))
	Brain._start(g, who[0], "visit", Roads.way_in(g, w.b), 5)
	ok(not who[0].task.has("hop"), "so people walk")

func test_relay_roads() -> void:
	var w := _far_apart(76)
	var g: Dictionary = w.g
	for k: String in g.stock: g.stock[k] = 900
	var far: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind != "seat" and s.owner in ["", "us"] and s.threat.is_empty())
	far.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Region.hours(a) > Region.hours(b))
	var s: Dictionary = far[0]
	s.known = true
	var party: Array = g.disciples.slice(0, 2)
	var before := Region.road(s, party, g, "foot")
	eq(Relay.post_problem(g, s), "", "a station can be opened there")
	ok(Relay.set_up(g, s), "and is")
	ok(Region.road(s, party, g, "foot") < before, "the road is shorter: %d, was %d" % [Region.road(s, party, g, "foot"), before])
	ok("crane" in Travel.ways(g, party) and not "roc" in Travel.ways(g, party), "a crane carries two over the map")
	ok(not "crane" in Travel.ways(g, g.disciples.slice(0, 3)), "but not three")
	ok(Region.send(g, party.map(func(d: Dictionary) -> int: return d.id), s.id, "journey", false, "crane"), "they set out")
	eq(g.region.trips[-1].ride, "crane", "on the crane")
	eq(Relay.spare(g, "crane"), 0, "which is not at home meanwhile")
	g.region.trips.clear()
	eq(Relay.spare(g, "crane"), 1, "and comes back with them")
	var old := SaveGame._check(bytes_to_var(var_to_bytes(g)))
	ok(old.relay.beasts.size() == 1, "all of it is kept in a save")
	g.erase("relay")
	Sim.upgrade(g)
	eq(g.relay.beasts.size(), 0, "a save from before has none yet")

# --- slopes and water (1.6) ---

## An open, level field round home, with a river along its south.
func _field(seed_: int) -> Dictionary:
	var g := Sim.new_game(seed_, "Test")
	var c := World.center(g)
	var t: PackedByteArray = g.terrain.duplicate()
	for y in range(-18, 19): for x in range(-18, 19): t[(c.y + y) * g.w + c.x + x] = World.WATER if y in [12, 13] and x < 16 else World.GRASS
	g.terrain = t
	g.high = PackedByteArray()
	g.stairs = {}
	g.nodes = []
	g.wonders = []
	g.goal = 20
	g.edit_n += 1
	for k: String in ["stone", "wood"]: g.stock[k] = 3000
	return g

func _shape(g: Dictionary, tool: String, a: Vector2i, b: Vector2i) -> int:
	var c := World.center(g)
	var p := Sim.plan(g, tool, c + a, c + b, false)
	return p.size() if Sim.paint(g, tool, p) else 0

func test_slope_lays() -> void:
	var kinds := {}
	for s in 10:
		var g := Sim.new_game(s, "Test")
		var c := World.center(g)
		kinds[g.lay] = true
		if s < 2: ok(g.high == Sim.new_game(s, "Test").high, "the same seed gives the same heights")
		ok(Slope.level(g, Rect2i(c - Vector2i(9, 7), Vector2i(18, 14))) and Slope.at(g, c) == 0, "seed %d: home stands on level ground" % s)
		var steep := 0
		for i in g.high.size() - int(g.w): if absi(g.high[i] - g.high[i + int(g.w)]) > 1 or i % int(g.w) and absi(g.high[i] - g.high[i - 1]) > 1: steep += 1
		eq(steep, 0, "seed %d: never more than one level at once" % s)
		for p: Vector2i in g.stairs: ok(Slope.down(g, p) != Vector2i.ZERO and World.reachable(g, p.x, p.y), "seed %d: stairs lead down" % s)
	eq(kinds.size(), Slope.LAYS.size(), "ten valleys show every way the land can lie")

func test_slope_terrace() -> void:
	var g := _field(3)
	var c := World.center(g)
	var before: int = g.stock.stone
	eq(_shape(g, "raise", Vector2i(-6, -10), Vector2i(5, -3)), 96, "a terrace of 12 by 8")
	eq(g.stock.stone, before - 48, "paid for in stone")
	ok(World.place_problem(g, "hall", c.x - 2, c.y - 8) == "", "a hall fits on top")
	eq(World.place_problem(g, "hall", c.x - 6, c.y - 8), "The ground is not level here", "but not on its edge")
	eq(_shape(g, "raise", Vector2i(-6, -10), Vector2i(5, -3)), 60, "the second level keeps a step free all round")
	eq(Slope.at(g, c + Vector2i(0, -6)), 2, "two up")
	var to := c + Vector2i(0, -7)
	var cost := func() -> float: return World.path(g, Vector2(c), to).reduce(func(v: float, p: Vector2i) -> float: return v + 1.0 / World.pace(g, Vector2(p)), 0.0)
	var hard: float = cost.call()
	eq(_shape(g, "stairs", Vector2i(0, -3), Vector2i(0, -3)) + _shape(g, "stairs", Vector2i(0, -4), Vector2i(0, -4)), 2, "stairs up both walls")
	ok(cost.call() < hard * 0.7, "stairs save most of the climb (%.1f, before %.1f)" % [cost.call(), hard])
	_shape(g, "lower", Vector2i(-6, -10), Vector2i(5, -3))
	_shape(g, "lower", Vector2i(-6, -10), Vector2i(5, -3))
	ok(Slope.at(g, to) == 0 and g.stairs.is_empty(), "taken down again, and the stairs with it")

func test_slope_steady() -> void:
	var g := _field(4)
	var c := World.center(g)
	g.rooms = [{"id": 900, "type": "hall", "mat": "timber", "x": c.x, "y": c.y - 6, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}]
	var s := World.room_rect(g.rooms[0])
	_shape(g, "raise", Vector2i(1, -10), Vector2i(8, -2))
	ok(Slope.level(g, s), "a house is never left half up a wall")
	eq(Slope.at(g, s.position), 0, "the part under it stayed down")
	_shape(g, "raise", Vector2i(-6, -12), Vector2i(10, 2))
	ok(Slope.level(g, s) and Slope.at(g, s.position) == 1, "all of it raised at once, house and all")
	_shape(g, "lower", s.position - c, s.position - c)
	ok(Slope.level(g, s) and Slope.at(g, s.position) == 1, "nobody digs its corner away")

func test_slope_good_for() -> void:
	var g := _field(5)
	var c := World.center(g)
	g.vein.fill(0.0)
	var hall := {"id": -2, "type": "hall", "mat": "timber", "x": c.x, "y": c.y - 7}
	var shed := hall.merged({"type": "treasury"}, true)
	var was: int = FengShui.score(g, hall).score
	var before := QiFlow.at(g, Roads.door(hall))
	var shed_was: int = FengShui.score(g, shed).score
	_shape(g, "raise", Vector2i(-6, -11), Vector2i(8, -1))
	# Qi pays for the climb, so the door may drop below "some Qi" (4). Height itself is worth what it was.
	var now := FengShui.score(g, hall)
	eq(now.why.filter(func(w: Array) -> bool: return w[0].begins_with("High up")).map(func(w: Array) -> int: return w[1]), [Slope.LIFT], "a meditation hall gains by height")
	ok(now.score > was, "and is better off for it, climb and all (%d, before %d)" % [now.score, was])
	eq(roundi((before - QiFlow.at(g, Roads.door(hall))) * QiFlow.FULL), QiFlow.CLIMB, "the climb uses up its share of the Qi")
	eq(FengShui.score(g, shed).score, shed_was, "a treasury does not")
	var low := {"id": -2, "type": "treasury", "mat": "timber", "x": c.x, "y": c.y}
	ok(FengShui.score(g, low).why.any(func(w: Array) -> bool: return w[1] == Slope.BACKED), "a terrace wall is a mountain at one's back")
	# The hammering stays below.
	hall.id = 901
	hall.done = true
	var forge := {"id": 902, "type": "forge", "mat": "timber", "x": c.x, "y": c.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
	hall.y = c.y - 4
	g.rooms = [hall, forge]
	ok(Slope.above(g, hall, forge) and Precinct.quarrels(g).is_empty(), "nobody up there hears the forge")
	g.high = PackedByteArray()
	g.edit_n += 1
	eq(Precinct.quarrels(g).size(), 1, "on the flat they do")

func test_slope_water() -> void:
	var g := _field(6)
	var c := World.center(g)
	eq(_shape(g, "stream", Vector2i(5, 2), Vector2i(5, 8)), 0, "water comes from somewhere")
	eq(_shape(g, "stream", Vector2i(5, 4), Vector2i(5, 11)), 8, "led up from the river")
	ok(World.at(g, c.x + 5, c.y + 4) == World.WATER and not World.reachable(g, c.x + 5, c.y + 6), "it is water")
	var hall := {"id": -2, "type": "hall", "mat": "timber", "x": c.x + 4, "y": c.y}
	ok(FengShui.score(g, hall).why.any(func(w: Array) -> bool: return w[0] == "Water at its front (south)"), "and counts as water before a door")
	var far := World.path(g, Vector2(c + Vector2i(8, 11)), c + Vector2i(2, 11)).size()
	eq(_shape(g, "span", Vector2i(5, 10), Vector2i(5, 10)), 1, "a bridge")
	ok(World.path(g, Vector2(c + Vector2i(8, 11)), c + Vector2i(2, 11)).size() < far, "is the shorter way")
	_shape(g, "fill", Vector2i(5, 10), Vector2i(5, 10))
	eq(World.at(g, c.x + 5, c.y + 10), World.WATER, "without the bridge the water is back")
	_shape(g, "fill", Vector2i(5, 4), Vector2i(5, 11))
	ok(World.at(g, c.x + 5, c.y + 6) == World.GRASS and g.streams.is_empty(), "and filled in it is dry land")
	eq(_shape(g, "fill", Vector2i(0, 12), Vector2i(3, 13)), 0, "nobody fills in the river itself")

func test_slope_not_cut_off() -> void:
	var g := _field(7)
	var c := World.center(g)
	var t: PackedByteArray = g.terrain.duplicate()
	for y in range(-18, 19): for x in range(-18, 19): if absi(x) == 18 or y in [-18, 18]: t[(c.y + y) * g.w + c.x + x] = World.ROCK
	g.terrain = t
	g.edit_n += 1
	g.rooms = [{"id": 900, "type": "field", "mat": "timber", "x": c.x + 12, "y": c.y - 6, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}]
	var stone: int = g.stock.wood
	eq(_shape(g, "stream", Vector2i(8, -17), Vector2i(8, 11)), 0, "a stream that would cut a house off is not dug")
	eq(g.stock.wood, stone, "and costs nothing")
	ok(World.reachable(g, c.x + 12, c.y - 6), "the house can still be reached")

func test_slope_old_save() -> void:
	var g := _field(8)
	for k: String in ["high", "stairs", "spans", "streams", "lay"]: g.erase(k)
	Sim.upgrade(g)
	ok(g.high.is_empty() and Slope.lay(g) == "", "an older valley stays as flat as it was")
	ok(_shape(g, "raise", Vector2i(-4, -8), Vector2i(4, -2)) > 0, "and can be built up")
	var high: PackedByteArray = g.high
	War.aside(g, [], {"terrain": g.terrain}, "", {})
	ok(g.high.is_empty(), "their mountain does not have our heights")
	War.restore(g)
	ok(is_same(g.high, high) or g.high == high, "ours are there when we come home")

func test_slope_picking() -> void:
	var g := _field(9)
	var c := World.center(g)
	_shape(g, "raise", Vector2i(-6, -10), Vector2i(5, -3))
	_shape(g, "raise", Vector2i(-6, -10), Vector2i(5, -3))
	_shape(g, "stairs", Vector2i(0, -3), Vector2i(0, -3))
	Art.high = g.high
	Art.across = g.w
	Art.ramps = {c + Vector2i(0, -3): Vector2i.DOWN}
	for y in range(-9, 6): for x in range(-9, 9):
		var p := c + Vector2i(x, y)
		if Slope.edge(g, p) or Slope.at(g, p) == 0 and y < -8: continue
		var mid := Vector2(p) + Vector2(0.5, 0.5)
		# What lies close behind a terrace is hidden by it.
		if Slope.at(g, p) == 0 and (Slope.at(g, p + Vector2i.ONE) or Slope.at(g, p + Vector2i.DOWN) or Slope.at(g, p + Vector2i.RIGHT)): continue
		eq(Vector2i(Art.ground_at(Art.iso(mid)).floor()), p, "a tap finds the tile it is on")
	Art.high = PackedByteArray()
	eq(Art.iso(Vector2(3, 5)), Art.ISO * (Vector2(3, 5) * Art.T), "flat land is drawn as it always was")

func test_slope_plans() -> void:
	for s in 4:
		var g := Sim.new_game(s, "Test")
		g.goal = 20
		Layout.choose(g, "axis")
		ok(Layout.empty(g).size() > 5, "seed %d, %s: the plan finds room (%d outlines)" % [s, g.lay, Layout.empty(g).size()])
		for o: Dictionary in Layout.outlines(g, "axis", Layout.mid(g)): ok(Slope.level(g, Layout.rect(o)), "seed %d: every outline lies on level ground" % s)

# --- formations with places of their own (1.6.1) ---

func test_zhen_shapes() -> void:
	for form: String in Battle.FORMS:
		for n in range(3, Forms.LIST[form].squad + 1):
			var at := []
			for i in n: at.append(Zhen.spot(form, i, n, Vector2.RIGHT))
			var near := 99.0
			for i in n: for j in i: near = minf(near, at[i].distance_to(at[j]))
			ok(near > 0.9, "%s of %d: everyone has room (%.2f)" % [form, n, near])
			ok(at.all(func(p: Vector2) -> bool: return p.length() < 26), "%s of %d stays together" % [form, n])
			var seen := {}
			for l: Array in Zhen.links(form, n):
				ok(l[0] != l[1] and l[0] < n and l[1] < n and l[0] >= 0 and l[1] >= 0, "%s of %d links places that exist: %s" % [form, n, l])
				seen[l[0]] = true
				seen[l[1]] = true
			eq(seen.size(), n, "%s of %d leaves nobody out" % [form, n])

func test_zhen_holds() -> void:
	for form: String in Battle.FORMS:
		var g := lines(form)
		if Battle.problem(g, form): continue
		var c := Vector2(World.center(g))
		var f := Zhen.of(g, "us")
		eq(f.who.size(), mini(Forms.LIST[form].squad, Zhen.ours(g).size()), "%s: a place for as many as it holds" % form)
		var places := {}
		for id: int in f.who: places[Zhen.seat(f, id)] = true
		eq(places.size(), f.who.size(), "%s: and for nobody else" % form)
		for e: Dictionary in g.enemies:
			e.pos += Vector2(8, 0)
			e.aim = "people"
			e.max_hp = 9000.0
			e.hp = 9000.0
			e.atk = 0.1
		# Scattered, they find their places again, and keep them while they fight.
		for d: Dictionary in g.disciples: d.pos = c + Vector2.from_angle(d.id) * 3
		var held := 0
		var close := 0
		for i in 160:
			Battle.tick(g)
			for d: Dictionary in g.disciples: if not d.downed: Combat.fight(g, d)
			for e: Dictionary in g.enemies.duplicate(): Combat._enemy(g, e)
			g.time += 1
			if i < 60: continue
			close += 1
			held += int(g.battle.now.us == form)
		ok(held > close * 0.8, "%s holds through the fight (%d of %d)" % [form, held, close])
		ok(g.enemies.any(func(e: Dictionary) -> bool: return e.hp < e.max_hp), "%s: and they strike from it" % form)

func test_zhen_gap() -> void:
	var g := lines("sword")
	var f := Zhen.of(g, "us")
	var first: int = f.who[0]
	var last: int = f.who[-1]
	var second: int = f.who[1]
	Person.find(g, first).downed = true
	Zhen.tick(g)
	eq(Zhen.of(g, "us").who[0], last, "whoever stands last steps into the gap")
	eq(Zhen.of(g, "us").who[1], second, "and nobody else has to move")
	Battle.order(g, "back")
	Zhen.tick(g)
	ok(Zhen.of(g, "us").is_empty(), "falling back, nobody keeps a line")
	var head := Battle.chief(g)
	ok(Zhen.of(g, "them").who.find(head.id) > 0, "their captain does not stand in front")
	g.battle.erase("figs")
	Battle.tick(g)
	ok(g.battle.has("figs"), "a battle saved before this version goes on")

func test_forms_book() -> void:
	for k: String in Forms.LIST:
		var f: Dictionary = Forms.LIST[k]
		ok(Forms.WAY.has(f.way) and Forms.SCHOOL.has(f.school) and f.tier in range(5), "%s has its kind, school and tier" % k)
		ok(Zh.of(f.name) != "" and f.strike.size() == 3, "%s is whole" % k)
	# Better tiers are better, whatever the kind.
	for way: String in Forms.WAY:
		var last := 0.0
		for t in 5:
			var worth: Array = Forms.LIST.values().filter(func(f: Dictionary) -> bool: return f.way == way and f.tier == t).map(func(f: Dictionary) -> float: return f.hit / f.take)
			if worth.is_empty(): continue
			ok(worth.min() >= last * 0.93, "%s of tier %d is worth finding" % [way, t])
			last = maxf(last, worth.max())
	var pools := {}
	for i in 30:
		var g := game(i + 1)
		eq(g.battle.known.keys(), ["tortoise"], "a new sect knows one")
		eq(g.battle.pool.size(), Forms.HOLDS.reduce(func(v: int, n: int) -> int: return v + n, 0), "and the world holds this many")
		for k: String in Forms.ALWAYS: ok(k in g.battle.pool, "%s is in every world" % k)
		pools[str(g.battle.pool)] = true
	ok(pools.size() > 10, "worlds differ")

func test_forms_learned() -> void:
	var g := staffed(4, 8, 5)
	g.battle.known = {"tortoise": 20.0}
	var great: String = g.battle.pool.filter(func(k: String) -> bool: return Forms.LIST[k].tier == 3 and k != "blood")[0]
	Forms.give(g, "sword", "Found")
	Forms.give(g, great, "Found")
	ok(not g.battle.known.has("sword") and g.battle.books.has("sword"), "a manual is not yet a formation")
	for k: String in g.battle.known: ok(k == "tortoise", "nobody can stand in it")
	g.battle.choose = "sword"
	Battle.begin(g)
	ok(g.battle.form != "sword", "not even when told to")
	g.battle.choose = ""
	var days := 0
	while g.battle.books.has("sword") and days < 60:
		Forms.daily(g)
		days += 1
	ok(days > 4 and days < 20, "read of an evening, a simple one takes some days (%d)" % days)
	ok(g.battle.known.has("sword"), "and then we know it")
	var was: float = g.battle.books[great]
	for i in 5: Forms.daily(g)
	ok(g.battle.books[great] == was and Forms.problem(g, great) != "", "a great one needs a formation master")
	g.disciples[0].job = {"id": "arraymaster"}
	for i in 80: if g.battle.books.has(great): Battle.study(g, g.disciples[0], 8)
	ok(g.battle.known.has(great), "who gets through it")
	# Ways to a manual.
	for way: String in Forms.WAYS:
		var g2 := staffed(5, 6, 5)
		var got := 0
		for i in 60:
			var n: int = g2.battle.books.size()
			Forms.hook(g2, way)
			got += g2.battle.books.size() - n
		ok(got > 0, "manuals are found: %s" % way)
		ok(not g2.battle.books.has("blood"), "a righteous sect is never handed the bloody one")
	g.stock.spirit = 100
	g.battle.ware = {"form": "crane", "price": 14, "until": g.time + 99}
	ok(Forms.buy(g) and g.battle.books.has("crane") and g.stock.spirit == 86, "one can be bought")
	g.sects.reed.rel = 10.0
	g.sects.reed.ally = false
	ok(not Forms.ask(g, "reed"), "strangers lend nothing")
	g.sects.reed.rel = 80.0
	ok(Forms.ask(g, "reed") and not Forms.ask(g, "reed"), "friends can be asked, now and then")

## Teams (1.6.2): a formation holds so many and no more, and the master says who stands with whom.
func test_teams() -> void:
	var g := lines("sword")
	while g.disciples.size() < 40: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.prio.guard = 3
		d.hp = Person.max_hp(d)
		d.task = {"kind": "fight", "path": []}
	for k: String in ["sword", "crane", "three", "dipper"]: g.battle.known[k] = 40.0
	var t := Teams.add(g)
	Teams.set_form(t, "dipper")
	for d: Dictionary in g.disciples: Teams.put(g, t, d.id)
	eq(t.who.size(), 7, "seven stars, seven people")
	eq(Teams.problem(g, t), "", "and they can stand")
	var u := Teams.add(g)
	ok(Teams.put(g, u, t.who[0]) and t.who.size() == 6, "nobody is in two teams")
	ok(Teams.problem(g, t) != "", "six are no Dipper")
	Teams.fill(g, t)
	eq(t.who.size(), 7, "the strongest fill it up")
	var lone: int = g.disciples.filter(func(d: Dictionary) -> bool: return Teams.of(g, d.id).is_empty())[0].id
	g.battle.stations[lone] = "alone"
	Zhen.tick(g)
	var f := Teams._team(Zhen.all(g, "us"), t.id)
	ok(f and f.form == "dipper" and f.who.all(func(id: int) -> bool: return id in t.who), "the team stands as it was told")
	ok(Zhen.mine(g, "us", lone).is_empty(), "who fights alone stands in none")
	ok(Teams.loner(g, Person.find(g, lone)) > 1.0 and Teams.loner(g, Person.find(g, t.who[0])) == 1.0, "and strikes harder for it")
	ok(Zhen.all(g, "us").size() >= 3, "the others make teams beside it")
	for id: int in t.who.slice(0, 4): Person.find(g, id).downed = true
	Zhen.tick(g)
	ok(Teams._team(Zhen.all(g, "us"), t.id).is_empty(), "three cannot hold a Dipper")
	g.battle.rest = "alone"
	g.battle.teams = []
	Zhen.tick(g)
	eq(Zhen.all(g, "us").size(), 0, "told to fight alone, nobody lines up")
	g.battle.rest = ""
	Teams.draft(g)
	ok(g.battle.teams.size() >= 3 and g.battle.teams.all(func(x: Dictionary) -> bool: return x.who.size() >= Forms.LIST[x.form].need and x.who.size() <= Forms.LIST[x.form].squad), "they can draw up the list themselves")
	Teams.set_form(g.battle.teams[0], "three")
	eq(g.battle.teams[0].who.size(), 3, "a smaller formation sends the last ones back")

## The last formation: it holds many, costs dearly, and a guardian that came stays with it.
func test_grand() -> void:
	for kind: String in Grand.KINDS:
		var g := lines("sword")
		while g.disciples.size() < 60: g.disciples.append(Person.create(g, Vector2(World.center(g))))
		for d: Dictionary in g.disciples:
			d.prio.guard = 3
			d.hp = Person.max_hp(d)
			d.rest = 90.0
			d.task = {"kind": "fight", "path": []}
		ok(Grand.problem(g) != "" and not Grand.raise(g), "what is not drawn cannot be raised")
		g.grand.merge({"kind": kind, "rank": 1}, true)
		g.stock.spirit = 200
		for e: Dictionary in g.enemies: e.merge({"hp": 40000.0, "max_hp": 40000.0, "atk": 1.0}, true)  # nobody falls or runs before it is measured
		eq(Grand.problem(g), "", "it can be raised")
		ok(Grand.raise(g) and g.stock.spirit == 200 - Grand.RAISE[0], "and it is paid for")
		var was: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		g.wardens.kept.lion = {"bond": 60.0, "since": 0}
		ok(Wardens.call_down(g, "lion") and Grand.helps(g, ["wall"]) > 0.2, "a guardian stands with it")
		var up := 0
		for i in 100:
			Battle.tick(g)
			for d: Dictionary in g.disciples: if not d.downed: Combat.fight(g, d)
			for e: Dictionary in g.enemies.duplicate(): Combat._enemy(g, e)
			g.time += 1
			up += int(g.battle.now.us == "grand")
		var f := Grand._fig(g, "us")
		ok(f.who.size() <= Grand.HOLDS[0] and f.who.size() >= 40, "%s: it holds %d" % [kind, f.who.size()])
		ok(up > 50, "%s: and it stands (%d of 100)" % [kind, up])
		ok(g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) < was, "%s: it strikes" % kind)
		ok(g.stock.spirit <= 200 - Grand.RAISE[0] - Grand.RUN[0] * 4, "it eats as long as it stands")
		g.stock.spirit = 0
		for i in 25:
			Battle.tick(g)
			g.time += 1
		ok(not Grand.standing(g, "us") and Person.find(g, f.who[0]).rest <= 15, "without stones it goes out, and everyone is worn out")
		g.stock.spirit = 500
		ok(Grand.problem(g).begins_with("The ground"), "and it cannot be raised again at once")

# --- streets and lanes ---

## A sect that grew wall to wall: rows of houses without a step between them.
func crowded(seed_ := 11) -> Dictionary:
	var g := staffed(seed_, 10, 6)
	g.goal = 12
	g.rooms = []
	g.floors.clear()
	var c := World.center(g)
	var id := 7000
	for q: Array in [["great", 0, -4], ["dorm", -3, -4], ["dorm", -6, -4], ["forge", -3, -1], ["library", -6, -1], ["kitchen", 5, -4], ["hall", 5, -2], ["alchemy", 8, -4], ["market", 8, -1], ["field", 0, 2], ["field", 4, 2]]:
		g.rooms.append({"id": id, "type": q[0], "mat": "timber", "x": c.x + q[1], "y": c.y + q[2], "done": true, "progress": 1.0, "growth": -1.0, "cool": 0, "harm": 0.0})
		id += 1
	for r: Dictionary in g.rooms:
		for y in range(r.y, r.y + Data.ROOMS[r.type].h): for x in range(r.x, r.x + Data.ROOMS[r.type].w): g.terrain[y * g.w + x] = World.GRASS
	g.stock.merge({"stone": 400, "wood": 200}, true)
	g.edit_n += 1
	return g

func test_streets_lanes() -> void:
	var g := crowded()
	ok(Streets.tight(g).size() >= 8, "they stand wall to wall")
	for type: String in ["dorm", "kitchen", "library", "yard"]:
		var p := Sim.suggest(g, type, "timber")
		eq(World.place_problem(g, type, p.x, p.y), "", "the %s can stand there" % type)
		ok(Streets.close(g, type, p).is_empty(), "and leaves a lane")
	var hall: Dictionary = g.rooms[0]
	var beside := Vector2i(hall.x + 5, hall.y - 3)
	var to := Streets.snap(g, "tower", beside, -1, 6)
	ok(to == beside or Streets.close(g, "tower", to).is_empty(), "a house that is carried slides to where a lane stays free")
	# Whoever wants it otherwise may.
	g.rooms = [hall]
	g.edit_n += 1
	if World.place_problem(g, "dorm", hall.x - 3, hall.y) == "": ok(Sim.build(g, "dorm", "timber", hall.x - 3, hall.y), "wall to wall is still allowed by hand")

func test_streets_breathe() -> void:
	var g := crowded()
	var r: Dictionary = g.rooms[4]
	g.rooms = [g.rooms[0], r]
	r.x = g.rooms[0].x - 8
	eq(Streets.why(g, r).size(), 0, "without a road nothing")
	g.floors[Roads.door(r)] = "gravel"
	eq(Streets.why(g, r)[0][1], Streets.GOOD, "with its door on a street it breathes")
	g.rooms.append(g.rooms[0].merged({"id": 7999, "type": "dorm", "x": r.x + 3, "y": r.y}, true))
	eq(Streets.why(g, r).size(), 0, "but not with a wall against its wall")

## One tap sets the whole sect out; everything can go where it is sent, one after the other.
func test_streets_lay() -> void:
	for s: int in [11, 12, 13]:
		var g := crowded(s)
		Draft.forget()
		var stray := Vector2i(g.rooms[0].x + 2, g.rooms[0].y - 9)
		g.floors[stray] = "gravel"
		var before: Array = g.rooms.map(func(r: Dictionary) -> Vector2i: return Vector2i(r.x, r.y))
		var x := Streets.lay(g)
		ok(x.get("moved", 0) > 3 and x.tiles > 10, "%d: it is drawn: %s" % [s, x])
		eq(g.rooms.map(func(r: Dictionary) -> Vector2i: return Vector2i(r.x, r.y)), before, "nothing has moved yet")
		var v := Draft.seen(g)
		eq(Streets.tight(v).size(), 0, "nobody would stand wall to wall")
		ok(Draft.items(g).all(func(it: Dictionary) -> bool: return Draft.fault(g, it) == ""), "and everybody can stand where they are sent")
		eq(Vector2i(v.rooms[0].x, v.rooms[0].y), before[0], "the great hall stays")
		ok(Roads.loose(v).size() <= 1, "every door has its road: %d" % Roads.loose(v).size())
		ok(not v.floors.has(stray), "old gravel that leads nowhere is gone")
		# In this order nobody waits for somebody who waits for them.
		var now := {}
		for r: Dictionary in g.rooms: now[r.id] = World.room_rect(r)
		for it: Dictionary in Draft.items(g):
			if it.k != "move": continue
			ok(now.keys().all(func(id: int) -> bool: return id == it.room or not now[id].intersects(Draft.rect(it))), "%d: the ground is empty when its turn comes" % s)
			now[it.room] = Draft.rect(it)
		Draft.undo(g)
		ok(Draft.items(g).is_empty(), "one step back and it was only a drawing")

func test_roads_round_the_great_trees() -> void:
	var g := crowded()
	g.rooms = [g.rooms[0], g.rooms[1]]
	var h: Dictionary = g.rooms[0]
	var r: Dictionary = g.rooms[1]
	r.x = h.x
	r.y = h.y + 14
	for y in range(h.y, r.y + 8): for x in range(h.x - 8, h.x + 14): g.terrain[y * g.w + x] = World.GRASS
	g.nodes = []
	g.wonders = []
	g.giants = [{"k": "cherry", "x": Roads.door(r).x, "y": r.y + 6}]
	g.giants.append({"k": "pine", "x": h.x + 2, "y": h.y + 8})
	g.edit_n += 1
	var way := Roads._line(g, Roads.door(r), Roads.door(h))
	ok(way.size() > 8 and way[-1] == Roads.door(h), "the way arrives")
	ok(way.all(func(p: Vector2i) -> bool: return not g.giants.any(func(o: Dictionary) -> bool: return Giants.roots(o).has_point(p))), "and goes round the roots")

func test_streets_built() -> void:
	var g := crowded()
	Draft.forget()
	Streets.lay(g)
	Draft.start(g, true)
	for i in 14 * Data.DAY:
		g.event = {}
		g.trib = {}
		g.bout = {}
		Sim.step(g)
		if not g.draft.on: break
	ok(not g.draft.on, "the builders finish it, left: %d" % Draft.items(g).size())
	eq(Streets.tight(g).size(), 0, "and there is a lane round every house")

## When every one of them runs, it goes out because it has won.
func test_grand_won() -> void:
	var g := lines("sword")
	while g.disciples.size() < 40: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples: d.task = {"kind": "fight", "path": []}
	g.grand.merge({"kind": "stars", "rank": 1}, true)
	g.stock.spirit = 200
	ok(Grand.raise(g), "raised")
	g.time += 30
	for e: Dictionary in g.enemies: e.aim = "away"
	Battle.tick(g)
	ok(not Grand.standing(g, "us") and g.log.any(func(l: Dictionary) -> bool: return l.text.begins_with("They are leaving")), "it says that they are leaving")

func test_grand_drawn() -> void:
	var g := staffed(6, 8, 5)
	eq(g.grand.offer.size(), 3, "three are offered")
	g.goal = 12
	g.stock.merge({"spirit": 100, "stone": 200, "ore": 60}, true)
	g.disciples[0].job = {"id": "arraymaster"}
	ok(not Grand.draw(g, g.grand.offer[0]), "not without a hall")
	g.rooms.append({"id": 7001, "type": "great", "x": 5, "y": 5, "done": true, "grade": 1, "progress": 1.0, "cool": 0, "harm": 0.0})
	eq(Grand.draw_problem(g), "", "now it can be drawn")
	ok(not Grand.draw(g, Grand.KINDS.keys().filter(func(k: String) -> bool: return k not in g.grand.offer)[0]), "only one of the three")
	ok(Grand.draw(g, g.grand.offer[1]) and g.stock.spirit == 40, "it is begun")
	for i in 200: if g.grand.rank == 0: Battle.study(g, g.disciples[0], 8)
	ok(g.grand.rank == 1 and g.grand.work == 0, "and finished")
	for id: String in Far.SECTS.keys() + ["iron", "reed", "cinder", "moss", "kite", "veil"]: ok(Grand.OF_SECT.has(id) and Grand.KINDS.has(Grand.OF_SECT[id][0]), "%s has its own" % id)

func test_wardens() -> void:
	var worlds := {}
	for i in 12:
		var w := game(i + 1)
		eq(w.wardens.pool.size(), 8, "a world holds eight")
		ok("lion" in w.wardens.pool, "and one that only needs a chisel")
		worlds[str(w.wardens.pool)] = true
	ok(worlds.size() > 4, "worlds differ")
	var g := game(4)
	g.goal = 20
	g.stock.stone = 100
	eq(Wardens.gift(g, "take"), 1.0, "nothing yet")
	ok(Wardens.offer(g, "lion") and g.stock.stone == 60 and Wardens.gift(g, "take") < 1.0, "carved, and it helps")
	eq(Wardens.most(g), 1, "a mountain without a great hall has room for one")
	g.wardens.pool = Wardens.LIST.keys()
	for k: String in Wardens.LIST:
		if Wardens.LIST[k].get("carve", false): continue
		g.wardens.kept = {}
		var tries := 0
		while not Wardens.has(g, k) and tries < 80:
			tries += 1
			g.wardens.guest = {"k": k, "until": g.time + 99, "tried": -1}
			for r: String in Wardens.LIST[k].price: g.stock[r] = 500
			Wardens.offer(g, k)
		ok(Wardens.has(g, k), "%s can be won (%d tries)" % [k, tries])
	g.wardens.guest = {}
	g.virtue = 0
	var seen := {}
	g.wardens.kept = {}
	for i in 400:
		g.time += Data.DAY
		Wardens.daily(g)
		if g.wardens.guest: seen[g.wardens.guest.k] = true
	ok(seen.size() >= 8, "they come to look, one after another (%d)" % seen.size())
	# A hungry one leaves.
	g.wardens.kept = {"fox": {"bond": 40.0, "since": g.time}}
	g.stock.spirit = 0
	for i in 40:
		g.time += Data.DAY
		Wardens.daily(g)
	ok(not Wardens.has(g, "fox"), "a hungry one leaves")
	for k: String in Wardens.LIST:
		g = lines("sword")
		for d: Dictionary in g.disciples: d.hp *= 0.6
		for e: Dictionary in g.enemies: e.merge({"hp": 500.0, "max_hp": 500.0}, true)
		var sum := func() -> float: return g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp + d.ward, 0.0) - g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp - 9.0 * int(e.get("still", 0) > g.time or e.get("astray", 0) > g.time), 0.0)
		var was: float = sum.call()
		g.wardens.kept[k] = {"bond": 50.0, "since": 0}
		ok(Wardens.call_down(g, k) and sum.call() > was, "%s helps when it is called" % k)
		ok(not Wardens.call_down(g, k), "and only once")

func test_forms_gifts() -> void:
	# The linked carry part of a wound.
	var g := lines("snake")
	var f := Zhen.of(g, "us")
	f.up = true
	var d: Dictionary = Person.find(g, f.who[3])
	eq(Zhen.beside(g, f, d, Zhen.ours(g)).size(), 2, "two stand beside everyone in the snake")
	var hp: float = g.disciples.reduce(func(v: float, o: Dictionary) -> float: return v + o.hp, 0.0)
	var others := 0
	for i in 20: Combat._hurt(g, d, 6.0)
	for o: Dictionary in g.disciples: if o != d and o.hp < Person.max_hp(o): others += 1
	eq(others, 2, "and both feel it")
	ok(g.disciples.reduce(func(v: float, o: Dictionary) -> float: return v + o.hp, 0.0) < hp, "nothing is lost on the way")
	# It is the links that do it: out of their place they carry nothing.
	d.pos += Vector2(9, 9)
	eq(Zhen.beside(g, f, d, Zhen.ours(g)).size(), 0, "whoever leaves is on their own")
	# Someone who dies is replaced, and half of them can hold it.
	g = lines("nine")
	eq(Zhen.of(g, "us").form, "nine", "nine palaces are drawn")
	var nine: Array = Zhen.of(g, "us").who
	for o: Dictionary in Zhen.ours(g): o.downed = o.id not in nine.slice(0, 5)
	Zhen.tick(g)
	eq(Zhen.of(g, "us").get("form", ""), "nine", "five can still hold it")
	for o: Dictionary in Zhen.ours(g).slice(0, 2): o.downed = true
	Zhen.tick(g)
	ok(Zhen.of(g, "us").get("form", "") != "nine", "three cannot, and take up something simpler")
	# Others draw up what suits their strength.
	g = game(8)
	g.hard = 1
	g.sects.iron.power = 20.0
	eq(Forms.LIST[Forms.of_sect(g, "iron", 9)].tier, 1, "a weak sect, a simple one")
	var most := 0
	for s in 12:
		g = game(s + 1)
		g.hard = 2
		g.sects.iron.power = 200.0
		most = maxi(most, Forms.LIST[Forms.of_sect(g, "iron", 20)].tier)
	ok(most >= 3, "a great sect, a great one")

# --- 1.7: defence by layout ---

## A sect of some size, and the same one behind a wall.
func fort(s: int, wall := true, grade := 1) -> Dictionary:
	var g := Sim.new_game(s, "Test", 1)
	g.goal = 12
	for k: String in g.stock: g.stock[k] = 9000
	for t: String in ["great", "long", "long", "kitchen", "kitchen", "treasury", "forge", "alchemy", "library", "dorm", "dorm", "field", "field", "tower", "tower"]:
		var p := Sim.suggest(g, t, "timber")
		if t == "field" and not g.ways.gate: Roads.raise(g)
		if Sim.build(g, t, "timber", p.x, p.y): g.rooms[-1].done = true
	while g.disciples.size() < 24: Admission._enter(g, Admission.applicant(g))
	g.keep.grade = grade
	if wall: Bastion.enclose(g)
	g.time = 60 * Data.DAY + 9 * Data.HOUR
	return g

func storm(g: Dictionary, most := 1100) -> int:
	g.raids = 5
	g.next_raid = g.time
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.plan = ""
	var i := 0
	while i < most and (i < 5 or g.raiding):
		g.event = {}
		Sim.step(g)
		i += 1
	return i

func test_bastion_line() -> void:
	for s: int in [3, 7, 10]:
		var g := fort(s, false)
		ok(not Bastion.survey(g).held, "an open sect is open")
		var stone: float = g.stock.stone
		var n := Bastion.gaps(g).size()
		ok(Bastion.enclose(g), "the wall is built")
		# Rocks that lay in the line give a little stone back.
		ok(g.stock.stone < stone and g.stock.stone >= stone - Bastion.ring_cost(g, n).stone, "and paid for")
		var v := Bastion.survey(g)
		ok(v.held, "it closes the sect off")
		eq(v.inside, g.rooms.size(), "with every house in it")
		eq(Bastion.gaps(g).size(), 0, "nothing is missing")
		ok(v.gates.any(func(x: Dictionary) -> bool: return x.kind == "main"), "the mountain gate is in it")
		# Our people come and go, and builders do not mind.
		ok(not World.path(g, Vector2(World.center(g)), Vector2i(g.ways.gate.x, g.ways.gate.y + 3)).is_empty(), "the gate stands open for us")
		ok(not Bastion.inside(g, Vector2(g.ways.gate.x, g.ways.gate.y + 4)), "before the gate is outside")
		var h: int = g.walls.size()
		Bastion.open(g)
		ok(g.walls.size() < h and not Bastion.survey(g).held, "it can come down again")
	var o := game(3)
	ok(Bastion.ring_problem(o) != "", "no gate, no wall")
	ok(not Bastion.enclose(o), "and none is built")

func test_bastion_bars() -> void:
	# As long as it stands nobody gets through, whatever they are doing.
	for s: int in [4, 9]:
		var g := fort(s, true, 2)
		g.raids = 5
		g.next_raid = g.time
		g.raid_kind = "rival"
		g.raid_sect = "iron"
		var bad := 0
		var struck := false
		for i in 160:
			g.event = {}
			Sim.step(g)
			if not Bastion.holds(g): break
			for e: Dictionary in g.enemies: if Bastion.inside(g, e.pos): bad += 1
			struck = struck or not g.keep.hurt.is_empty()
		eq(bad, 0, "nobody walks through a shut gate")
		ok(struck, "they have to break it")
	# A thief climbs, and one who runs is not stopped.
	var g := fort(4)
	var at := Vector2(g.ways.gate.x, g.ways.gate.y)
	var e := {"id": 1, "pos": at + Vector2(0, 1), "aim": "people", "kind": "x", "path": []}
	ok(Bastion.bars(g, e, at), "the gate bars the way")
	e.aim = "away"
	ok(not Bastion.bars(g, e, at), "but not for one who runs")

func test_bastion_breach() -> void:
	var g := fort(7)
	var p := Vector2i(g.ways.gate.x, g.ways.gate.y)
	ok(Bastion.firm(g, p) > Bastion.firm(g, g.walls.keys()[0]), "the mountain gate is stronger than the wall")
	Bastion.batter(g, p, Bastion.firm(g, p) * 0.5)
	ok(absf(Bastion.left(g, p) - 0.5) < 0.01 and Bastion.holds(g), "half of it is left")
	Bastion.batter(g, p, Bastion.firm(g, p) * 0.6)
	ok(not Bastion.holds(g) and g.keep.broken.has(p), "then it lies open")
	eq(g.keep.fell[-1][0], "The mountain gate", "and is remembered")
	ok(Bastion.in_gap(g, Vector2(p)), "whoever comes through is in the gap")
	# Builders mend it by themselves.
	var i := 0
	while g.keep.broken and i < 3 * Data.DAY:
		g.event = {}
		Sim.step(g)
		i += 1
	ok(g.keep.broken.is_empty() and Bastion.holds(g), "it is mended")

func test_bastion_towers() -> void:
	var g := fort(5)
	for r: Dictionary in Bastion.towers(g):
		var v := Bastion.view(g, r)
		ok(v.size() > 10, "it looks out")
		for q: Vector2i in v: if Vector2(q).distance_to(Vector2(r.x + 0.5, r.y + 0.5)) > Bastion.far(g, r) + 0.01: ok(false, "too far")
	# A house in the way.
	var o := game(5)
	var c := World.center(o)
	o.rooms = [{"id": 901, "type": "dorm", "mat": "timber", "x": c.x, "y": c.y, "done": true, "progress": 1.0, "growth": -1.0, "cool": 0}]
	var b := World.room_rect(o.rooms[0])
	var eye := {"id": -5, "x": b.position.x - 3, "y": b.position.y}
	ok(Bastion.sees(o, eye, Vector2(b.position.x - 1, b.position.y)), "before the house")
	ok(not Bastion.sees(o, eye, Vector2(b.end.x, b.position.y + 0.4)), "not behind it")
	var p := Bastion.perch(g)
	ok(p.x >= 0 and World.place_problem(g, "tower", p.x, p.y) == "", "there is a good place for another")
	ok(Bastion.survey(g).gates.any(func(x: Dictionary) -> bool: return Bastion.sees(g, {"id": -1, "x": p.x, "y": p.y}, Vector2(x.at))), "that sees a gate")
	ok(Bastion.inside(g, Vector2(p)), "within the wall")

func test_bastion_fire() -> void:
	# Far apart, or of stone, it does not cross.
	var near := 0
	var far := 0
	for s in 6:
		for d: int in [0, 4]:
			var g := rich(3 + s)
			g.hard = 1
			g.disciples = []
			var c := World.center(g)
			var a := {"id": 901, "type": "dorm", "mat": "timber", "x": c.x, "y": c.y, "done": true, "progress": 1.0, "growth": -1.0, "cool": 0}
			var b := a.duplicate()
			b.id = 902
			b.x = c.x + Data.ROOMS.dorm.w + d
			g.rooms = [a, b]
			eq(Bastion.gap(a, b), d, "steps between them")
			Bastion.kindle(g, a, 0.6)
			for i in 1200:
				g.time += 1
				if Sim.weather(g) not in ["rain", "snow"]: Bastion.step(g)
			if b.has("harm") or not b.done:
				if d: far += 1
				else: near += 1
	ok(near >= 3, "it leaps to a house that touches (%d of 6)" % near)
	eq(far, 0, "and not over four steps")
	# People run with buckets.
	var g := fort(6)
	Bastion.kindle(g, g.rooms[1], 0.3)
	var came := false
	for i in 300:
		g.event = {}
		Sim.step(g)
		came = came or g.disciples.any(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "douse")
	ok(came and g.keep.fires.is_empty(), "they put it out")
	ok(g.rooms[1].done, "in time")

func test_bastion_last_court() -> void:
	var g := fort(8)
	var c := Precinct.make(g, "home", Precinct.propose(g, "home")) if Precinct.KINDS.has("home") else {}
	for k: String in Precinct.KINDS: if c.is_empty() and Precinct.propose(g, k).has_area(): c = Precinct.make(g, k, Precinct.propose(g, k))
	if c.is_empty(): return
	eq(Bastion.last(g).get("id", -1), c.id, "a closed court is the last one")
	var at: Variant = Bastion.refuge(g)
	ok(at is Vector2 and Precinct.rect(c).has_point(Vector2i(at)), "one falls back into it")
	g.keep.last = 9999
	eq(Bastion.last(g).get("id", -1), c.id, "a court that is gone is forgotten")

func test_bastion_decides() -> void:
	# The same people, the same raid: a good layout holds more often, and fewer go down.
	var won := [0, 0]
	var down := [0, 0]
	for s: int in [3, 4, 7, 9]:
		for k in 2:
			var g := fort(s, k == 1, 2)
			storm(g)
			var r: Dictionary = g.battle.report
			won[k] += int(r.won)
			down[k] += r.down.size()
			ok(not r.where.places.is_empty() and r.where.at == r.where.places[0][0], "the account says where")
			if k == 1: ok(r.where.whole or "The mountain gate" in r.where.lost or r.where.lost.any(func(t: String) -> bool: return "wall" in t or "gate" in t), "whole, or what they broke")
	ok(won[1] >= 3 and won[1] > won[0], "%d won behind the wall, %d without" % [won[1], won[0]])
	ok(down[1] < down[0], "%d down behind it, %d without" % [down[1], down[0]])

func test_bastion_raise() -> void:
	var g := fort(3, true, 0)
	var was := Bastion.firm(g, g.walls.keys()[0])
	var cost := Bastion.raise_cost(g)
	var stone: float = g.stock.stone
	ok(Bastion.raise(g) and g.keep.grade == 1, "brick")
	eq(g.stock.stone, stone - cost.stone, "paid")
	ok(Bastion.firm(g, g.walls.keys()[0]) > was * 1.5, "and stronger")
	ok(Bastion.raise(g) and not Bastion.raise(g), "after stone there is nothing better")
	# An old save knows nothing of all this.
	var old := SaveGame.load_game("res://tests/v0.5.save")
	ok(old.has("keep") and old.keep.has("fires") and old.keep.grade == 0, "old saves get it")
	for i in 60: Sim.step(old)
	ok(true, "and go on")

# --- 1.8: feng shui of the whole mountain ---

func test_qi_runs() -> void:
	for s: int in [3, 5, 8]:
		var g := fort(s, false)
		var f := QiFlow.field(g)
		ok(not f.springs.is_empty(), "it rises somewhere")
		var reached := 0
		for r: Dictionary in g.rooms:
			var way := QiFlow.course(g, Roads.door(r))
			if way.is_empty(): continue
			reached += 1
			ok(way[0] in f.springs and way[-1] == Roads.door(r), "from the spring to the door")
			var was := 2.0
			for p: Vector2i in way:
				ok(QiFlow.at(g, p) < was, "a little less with each step") if QiFlow.at(g, p) >= was else null
				ok(not g.walls.has(p) and World.at(g, p.x, p.y) == World.GRASS, "never through a wall") if g.walls.has(p) else null
				was = QiFlow.at(g, p)
		ok(reached > g.rooms.size() / 2, "most houses have some")

func test_qi_marks() -> void:
	var g := fort(3, false)
	QiArt._lines = {}
	var w := QiArt._work(g)
	var m: Dictionary = w.marks
	var rich: int = w.doors.filter(func(d: Array) -> bool: return d[1]).size()
	var shut: int = w.dry.filter(func(d: Array) -> bool: return d[1]).size()
	ok(not w.doors.is_empty() or not w.dry.is_empty(), "there are doors to mark")
	ok(m.pool_rich.size() == rich * 60 and m.pool.size() == (w.doors.size() - rich) * 60, "every door with Qi has its pool")
	ok(m.seal.size() == w.dry.size() * 60 and m.halo.size() == shut * 60, "every door without has its seal")
	ok(m.cross.size() + m.cross_shut.size() == w.dry.size() * 4, "and its cross")
	for r: Dictionary in g.rooms: r.done = false
	w = QiArt._work(g)
	ok(w.marks.seal.is_empty() and w.marks.pool.is_empty(), "no marks at houses that do not stand yet")

func test_sleeves_can_be_filled() -> void:
	var bad := 0
	for i in 401:
		for side: float in [1.0, -1.0]:
			var ext := i / 400.0
			var sh := Vector2(7.0 * side, -27.0)
			if Geometry2D.triangulate_polygon(PackedVector2Array(LifeArt.sleeve_shape(sh, sh.lerp(Vector2(25.0 * side, -29.0), ext), ext, side))).is_empty(): bad += 1
	ok(bad == 0, "a sleeve at every length of the punch (%d bad)" % bad)

func test_qi_is_led() -> void:
	# Open ground some way below a spring, wherever this valley has it.
	var g := {}
	var p := Vector2i(-1, -1)
	for k in range(1, 12):
		g = game(k)
		g.rooms = []
		g.walls = {}
		g.floors = {}
		for s: Vector2i in QiFlow.field(g).springs:
			var clear := true
			for y in range(1, 16): for x in range(-3, 4): clear = clear and World.at(g, s.x + x, s.y + y) == World.GRASS
			if clear: p = s + Vector2i(0, 12)
		if p.x >= 0: break
	ok(p.x >= 0, "there is such ground")
	if p.x < 0: return
	var bare := QiFlow.at(g, p)
	for y in range(1, 13): g.floors[p - Vector2i(0, 12 - y)] = "slate"
	g.edit_n += 1
	ok(QiFlow.at(g, p) > bare, "a way leads it on (%.2f, bare %.2f)" % [QiFlow.at(g, p), bare])
	g.rooms = [{"id": 1, "type": "dorm", "mat": "timber", "x": p.x, "y": p.y, "done": true}]
	g.rooms[0].x += p.x - Roads.door(g.rooms[0]).x
	g.rooms[0].y += p.y - Roads.door(g.rooms[0]).y
	g.edit_n += 1
	var way := QiFlow.course(g, p)
	ok(way.size() > 2 and way[-1] == p, "its course ends at the door")
	eq(QiFlow.crossed(g, Rect2i(way[way.size() / 2], Vector2i.ONE)), 1, "a house on its course would stand in the way")
	eq(QiFlow.crossed(g, Rect2i(way[way.size() / 2], Vector2i.ONE), 1), 0, "but not in its own")
	g.rooms = []
	g.edit_n += 1
	# Walled in on every side it does not arrive.
	for v: Vector2i in Precinct.ring(Rect2i(p - Vector2i(2, 2), Vector2i(5, 5))): g.walls[v] = true
	g.edit_n += 1
	eq(QiFlow.at(g, p), 0.0, "a closed wall keeps it out")
	g.walls.erase(p + Vector2i(0, -2))
	g.edit_n += 1
	ok(QiFlow.at(g, p) > 0.0, "a gate lets it in")
	eq(QiFlow.sheltered(g, p + Vector2i(1, 0)), 4, "and the walls keep it")

func test_qi_courts() -> void:
	var g := fort(4, false)
	g.courts = []
	g.rooms = []
	g.walls = {}
	var c := World.center(g)
	# Two courts side by side, each with one house of its own kind.
	var pair := []
	for a: String in Precinct.KINDS: for t: String in Precinct.KINDS[a].types: for b: String in Precinct.KINDS: for u: String in Precinct.KINDS[b].types:
		if pair.is_empty() and a != b and Data.ROOMS[t].el and Data.ROOMS[u].el and Data.GENERATES[Data.ROOMS[t].el] == Data.ROOMS[u].el and not t in Data.OPEN_AIR and not u in Data.OPEN_AIR: pair = [[a, t], [b, u]]
	ok(not pair.is_empty(), "there are kinds that feed each other")
	for i in 2:
		g.courts.append({"id": 900 + i, "kind": pair[i][0], "x": c.x + i * 16, "y": c.y, "w": 14, "h": 12, "gate": Vector2i(c.x + i * 16 + 7, c.y + 11), "name": 0, "grade": 1})
		g.rooms.append({"id": 910 + i, "type": pair[i][1], "mat": "timber", "x": c.x + i * 16 + 3, "y": c.y + 3, "done": true, "progress": 1.0, "growth": -1.0, "cool": 0})
	g.edit_n += 1
	var t := QiFlow.ties(g)
	ok(t.any(func(x: Array) -> bool: return x[0].id == 900 and x[1].id == 901 and x[2] == 1), "one feeds the other")
	var has := func(r: Dictionary) -> bool: return QiFlow.why(g, r).any(func(w: Array) -> bool: return w[0] == "A court beside its own feeds it")
	ok(has.call(g.rooms[1]), "and its houses gain")
	ok(not has.call(g.rooms[0]), "not the other way round")
	g.courts[1].x += 30
	g.rooms[1].x += 30
	g.edit_n += 1
	ok(QiFlow.ties(g).is_empty(), "too far apart they do not feel each other")

# --- 1.9: a lived-in mountain ---

func _open_ground(g: Dictionary, n: int) -> Vector2i:
	var c := World.center(g)
	for far in range(0, 30): for y in range(-far, far + 1): for x in range(-far, far + 1):
		if maxi(absi(x), absi(y)) != far: continue
		var s := Rect2i(c + Vector2i(x, y), Vector2i(n, n))
		var clear := true
		for i in n * n:
			var p := s.position + Vector2i(i % n, i / n)
			clear = clear and World.reachable(g, p.x, p.y) and not World.room_at(g, p) and p != Vector2i(g.post)
		if clear: return s.position
	return Vector2i(-1, -1)

func _square_game(s: int) -> Dictionary:
	var g := court_game(s)[0] as Dictionary
	g.nodes = []
	g.enemies = []
	g.commons.drill = {}
	var p := _open_ground(g, 7)
	for y in 7: for x in 7: g.floors[p + Vector2i(x, y)] = "slate"
	g.edit_n += 1
	return g

func test_commons_square() -> void:
	var g := _square_game(61)
	var q := Commons.square(g)
	ok(not q.is_empty() and q.rect.size.x >= 7 and not q.yard, "the open floor is the square")
	var n := Commons.places(g).size()
	ok(n >= 20, "%d can stand in it" % n)
	var mid: Vector2i = q.rect.get_center()
	g.decor.append({"kind": "lion", "x": mid.x, "y": mid.y})
	g.edit_n += 1
	ok(not Commons.square(g).get("rect", Rect2i()).has_point(mid), "what stands in the way makes it smaller")
	g.decor.pop_back()
	g.edit_n += 1

func test_commons_drill() -> void:
	var g := _square_game(62)
	while g.disciples.size() < 9: Admission._enter(g, Admission.applicant(g))
	var c := World.center(g)
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		d.pos = Vector2(c)
		d.task = {}
		for k: String in ["food", "rest", "mood"]: d[k] = 95.0
		d.hp = Person.max_hp(d)
		d.ill = {}
	g.next_raid = g.time + 9 * Data.DAY
	g.raid_warned = false
	g.commons.on = false
	Commons._bell(g)
	ok(g.commons.drill.is_empty(), "no gong when it is switched off")
	g.commons.on = true
	g.time = int(g.time / Data.DAY) * Data.DAY + Commons.FROM * Data.HOUR
	Commons._bell(g)
	if Sim.weather(g) == "rain" or not Halls.open(g):
		ok(g.commons.drill.is_empty(), "not in the rain")
		return
	ok(g.commons.drill.get("who", []).size() >= Commons.FEW, "the gong calls people out")
	var taken := {}
	for id: int in g.commons.drill.who:
		var d := Person.find(g, id)
		ok(Commons.calls(g, d), "they are called")
		Commons.go(g, d)
		eq(d.task.kind, "drill", "they go")
		ok(not taken.has(d.task.pos), "each has a place")
		taken[d.task.pos] = true
		d.drilled = Commons.today(g)
	var was: Array = g.commons.drill.who.map(func(id: int) -> float: return Person.find(g, id).skills.step)
	Commons._over(g)
	ok(g.commons.drill.who.all(func(id: int) -> bool: return Person.find(g, id).skills.step > was[g.commons.drill.who.find(id)]), "and they learn something")
	eq(g.commons.last.n, g.commons.drill.who.size(), "it is written down how many came")

func test_commons_nooks() -> void:
	var g := _square_game(63)
	g.decor = []
	g.edit_n += 1
	var p: Vector2i = Commons.square(g).rect.position + Vector2i(3, 3)
	g.decor.append({"kind": "basin", "x": p.x, "y": p.y})
	g.edit_n += 1
	var of := func() -> Dictionary:
		for x: Dictionary in Commons.nooks(g): if x.pos == p + Vector2i(0, 1): return x
		return {}
	var x: Dictionary = of.call()
	ok(not x.is_empty(), "a lotus basin is a place to sit")
	if not x: return
	eq(x.worth, float(x.why.reduce(func(n: int, w: Array) -> int: return n + w[1], 0)), "its worth is the sum of its reasons")
	g.decor.append({"kind": "blossom", "x": p.x + 2, "y": p.y})
	g.edit_n += 1
	ok(of.call().get("worth", 0) > x.worth, "ornaments make it better")
	var d: Dictionary = g.disciples[-1]
	d.pos = Vector2(p + Vector2i(0, 1))
	d.erase("sat")
	Commons._sat(g, d, {"nook": p + Vector2i(0, 1), "place": "basin", "worth": 3.0})
	ok(d.moodlets.any(func(m: Dictionary) -> bool: return m.val > 0 and m.text == "Sat somewhere beautiful"), "one gets up lighter")
	eq(Commons.options(g, d).size(), 0, "and not twice in a day")

func test_commons_feast() -> void:
	var g := _square_game(64)
	g.enemies = []
	eq(Commons.lanterns(g), 0.0, "no lanterns on a common day")
	g.time = int(g.time / Data.DAY) * Data.DAY + 19 * Data.HOUR
	Commons.celebrate(g, "moon")
	ok(Commons.lanterns(g) > 0.9, "on a feast they burn")
	var d: Dictionary = Person.folk(g)[0]
	for k: String in ["food", "rest"]: d[k] = 90.0
	d.ill = {}
	d.pos = Vector2(World.center(g))
	ok(Commons.invited(g, d), "everybody is invited")
	Commons.join(g, d)
	d.task.left = 1
	Commons.work(g, d, d.task)
	ok(not Commons.invited(g, d), "but only once")
	g.time += Data.DAY
	eq(Commons.lanterns(g), 0.0, "the next day they are out")

func test_commons_litter() -> void:
	var g := _square_game(65)
	g.rooms = g.rooms.filter(func(r: Dictionary) -> bool: return r.type != "infirmary")
	var all: Array = Person.folk(g)
	var d: Dictionary = all[0]
	var o: Dictionary = all[1]
	o.pos = Vector2(World.center(g))
	d.pos = o.pos
	o.downed = true
	ok(Commons.ward(g, o).is_empty(), "nowhere to take them")
	var r := put(g, "infirmary")
	g.edit_n += 1
	eq(Commons.ward(g, o).get("id", -1), r.id, "to the healing house")
	Brain._start(g, d, "bear", Vector2i(o.pos), 12, {"with": o.id})
	for i in 900:
		if d.task.is_empty() or d.task.kind != "bear" or d.task.left <= 0: break
		if Brain.walk(g, d): Commons.bear(g, d, d.task)
		else: Commons.drawn(g, d)
	ok(World.room_rect(r).has_point(Vector2i(o.pos.round())), "they lie in the healing house now")
	ok(Commons.ward(g, o).is_empty(), "and nobody carries them again")

func test_marvels() -> void:
	var g := _square_game(66)
	g.goal = Goals.LIST.size()
	for res: String in Data.RES + Data.RARE: g.stock[res] = 9000
	for k: String in Marvels.LIST:
		ok(Data.ROOMS.has(k) and Works.GIVES[k] == ["marvel"], k + " can be built")
		for n in [1, 2, 3]: ok(not "%d" in Marvels.gain(k, n), Marvels.gain(k, n))
	var p := Sim.suggest(g, "bell", "stone")
	ok(Sim.build(g, "bell", "stone", p.x, p.y), "there is ground for a bell tower")
	eq(Sim.build_problem(g, "bell", "stone", p.x + 6, p.y), "A sect has only one of these", "one is enough")
	var r: Dictionary = g.rooms[-1]
	var fame: int = g.fame
	var steps := 0
	while not r.done:
		Works.work(g, r, 1.0)
		steps += 1
	ok(steps > Data.DAY * 2, "one pair of hands needs %d hours for the first stage" % (steps / Data.HOUR))
	eq(g.fame, fame + Marvels.FAME[1], "people hear of it")
	var hall := Court.hall(g)
	if hall.is_empty(): hall = put(g, "great")
	hall.grade = 3
	ok(Works.begin(g, r.id), "the second stage: " + Works.problem(g, r))
	ok(Works.wanted(r), "wants builders")
	while r.has("up"): Works.work(g, r, 1.0)
	eq(Works.grade(r), 2, "stands")
	eq(g.fame, fame + Marvels.FAME[1] + Marvels.FAME[2], "and people hear of it again")
	Works.move(g, r.id, p.x, p.y + 1)
	r.done = false
	r.progress = 0.99
	while not r.done: Works.work(g, r, 1.0)
	eq(g.fame, fame + Marvels.FAME[1] + Marvels.FAME[2], "but not when it is only put up again")
	var herbs: int = g.stock.herbs
	put(g, "seasons").grade = 2
	Marvels.daily(g)
	if Roads.home(g): eq(g.stock.herbs, herbs + 6, "the garden yields")

func test_sightseers() -> void:
	var g := _square_game(67)
	g.goal = 20
	g.guests = []
	g.event = {}
	ok(Sightseers.sights(g).size() >= 2, "there is something to see: %s" % [Sightseers.sights(g).map(func(x: Dictionary) -> String: return x.k)])
	var walk := Sightseers.route(g)
	ok(walk.size() <= Sightseers.STOPS and walk.size() >= 2, "a walk of %d stops" % walk.size())
	ok(Sightseers.come(g), "they come")
	ok(Sightseers.party(g).size() >= 1, "and are here")
	var n := 0
	while Sightseers.party(g) and n < 9000:
		Guests.step(g)
		g.time += 1
		n += 1
	var last: Dictionary = g.tours.last
	ok(not last.is_empty() and last.lines.size() >= walk.size() - 1, "they tell what they saw")
	eq(last.get("sum", 0), last.get("lines", []).reduce(func(v: int, l: Array) -> int: return v + l[1], 0), "the sum is the sum")
	ok(not g.tours.has("now"), "the walk is over")
	ok(JSON.stringify(g).length() > 0, "it can be written down")
	# Raiders put an end to it.
	g.guests = []
	Sightseers.come(g)
	g.enemies = [{"id": 1, "pos": Vector2.ZERO, "hp": 1.0}]
	for u: Dictionary in g.guests: Sightseers.step(g, u)
	ok(g.guests.all(func(u: Dictionary) -> bool: return u.stage == "out"), "they run")

func test_lived_in_chinese() -> void:
	var was := Zh.on
	Zh.on = true
	var all := []
	for k: String in Marvels.LIST:
		all.append_array([Marvels.LIST[k].read, Data.ROOMS[k].name, Data.ROOMS[k].desc, Marvels.gain(k, 2)])
		for n in [1, 2, 3]: all.append("%s: %s. People have come out to look at it, and nobody says anything for a while." % [Data.ROOMS[k].name, Marvels.STAGE[n].to_lower()])
	all.append_array(Sightseers.FACES + Sightseers.LOVED.values() + Sightseers.AGAIN.values() + Sightseers.AT.values())
	for k: String in ["drill", "feast", "linger"]: all.append(Brain.DOING[k])
	var g := _square_game(68)
	for x: Dictionary in Commons.nooks(g): all.append_array([x.name] + x.why.map(func(w: Array) -> String: return w[0]))
	g.goal = 20
	g.guests = []
	g.event = {}
	Sightseers.come(g)
	g.log = []
	for i in 9000:
		if g.guests.is_empty(): break
		Guests.step(g)
	for l: Array in g.tours.last.lines: all.append_array([l[0], l[2]])
	for m: Dictionary in g.log: all.append(m.text)
	for s: String in all: ok(not RegEx.create_from_string("[A-Za-z]{2}").search(Zh.of(s)), "%s -> %s" % [s, Zh.of(s)])
	Zh.on = was

func test_riding_at_home() -> void:
	var g := _square_game(69)
	var d: Dictionary = Person.folk(g)[0]
	d.gear.beast = {"id": 9000, "kind": "lynx", "tier": 3, "duty": "", "form": "", "rise": ""}
	d.gear.erase("weapon")
	d.rank = 1
	eq(Travel.steed(d), "", "a common disciple walks beside it")
	d.rank = 3
	eq(Travel.steed(d), "lynx", "an elder rides")
	d.gear.beast.duty = "guard"
	eq(Travel.steed(d), "", "not one that keeps watch")
	d.gear.beast.duty = ""
	d.pos = Vector2(World.center(g))
	var far := Vector2i(-1, -1)
	for x in range(10, 24): if World.reachable(g, World.center(g).x + x, World.center(g).y) and World.path(g, d.pos, World.center(g) + Vector2i(x, 0)).size() >= 10: far = World.center(g) + Vector2i(x, 0)
	ok(far.x > 0, "somewhere to ride to")
	Brain._start(g, d, "watch", far, 10)
	ok(Travel.riding(d) and not Travel.aloft(d), "on the ground")
	d.gear.beast.kind = "crane"
	Brain._start(g, d, "watch", far, 10)
	ok(Travel.riding(d) and Travel.aloft(d), "a crane flies")
	Brain._start(g, d, "fight", far, 10)
	ok(not Travel.riding(d), "but nobody rides into a fight")

func test_mountains_of_others_live() -> void:
	var g := _square_game(70)
	g.guests = []
	var c := World.center(g)
	Town._folk(g, c, "", "")
	Town._folk(g, c + Vector2i(1, 0), "", "drill")
	eq(g.guests.size(), 2, "two of them")
	var u: Dictionary = g.guests[0]
	var at: Vector2 = g.guests[1].pos
	var moved := false
	for i in 900:
		Guests.step(g)
		moved = moved or u.pos.distance_to(Vector2(c)) > 1.5
	ok(moved, "one strolls about")
	eq(g.guests[1].pos, at, "one is at practice")
	eq(g.guests.size(), 2, "and neither leaves")

func test_five_forms() -> void:
	var g := Sim.new_game(71, "T")
	eq(Stature.form(g), 1, "a camp at first")
	eq(Stature.asks(g).size(), Stature.ASKS[1].size(), "with a list")
	ok(Stature.hint(g).is_empty(), "the very first goal comes alone")
	g.goal = 2
	eq(Stature.hint(g).get("k", ""), "gate", "then there is something to lay out")
	for r in ["wood", "stone", "spirit"]: g.stock[r] = 2000
	ok(Roads.raise(g), "a gate")
	eq(Stature.hint(g).k, "square" if Stature.have(g, "doors") >= 60 else "doors", "and on to the next")
	var folk := 0
	while Person.folk(g).size() < Stature.PEOPLE[1]:
		g.disciples.append(Person.create(g, Vector2(World.center(g))))
		folk += 1
	ok(folk > 0 and not Stature.ready(g), "people alone are not a sect")
	var p := _open_ground(g, 5)
	for y in 5: for x in 5: g.floors[p + Vector2i(x, y)] = "slate"
	var types := ["dorm", "hall", "kitchen", "alchemy", "library"]
	for t: String in types:
		var at := World.center(g)
		var found := false
		for y in range(-6, 14): for x in range(-9, 10):
			if not found and World.place_problem(g, t, at.x + x, at.y + y) == "" and not range(5).any(func(i: int) -> bool: return range(5).any(func(j: int) -> bool: return Rect2i(at.x + x, at.y + y, Data.ROOMS[t].w, Data.ROOMS[t].h).has_point(p + Vector2i(i, j)))):
				found = true
				Sim.build(g, t, "timber", at.x + x, at.y + y)
		ok(found, "room for a %s" % t)
	for r: Dictionary in g.rooms: r.done = true
	g.edit_n += 1
	var way: Array[Vector2i] = []
	way.assign(Roads.main_way(g))
	ok(Sim.paint(g, "gravel", way), "the main way")
	for r: Dictionary in Roads.loose(g): Roads.join(g, r)
	ok(Stature.have(g, "doors") >= 60, "the doors lie on the way: %d" % Stature.have(g, "doors"))
	eq(Stature.have(g, "square"), 5, "a square")
	g.enemies = []
	g.event = {}
	var fame: int = g.fame
	Stature.hourly(g)
	eq(Stature.form(g), 2, "a gate in the hills")
	eq(g.fame, fame + Stature.FAME[1], "which is talked about")
	ok(Commons.feast(g) or g.commons.feast == Commons.today(g) + 1, "and feasted")
	Stature.hourly(g)
	eq(Stature.form(g), 2, "one step a day")
	g.ways.gate = {}
	g.edit_n += 1
	eq(Stature.form(g), 2, "what has been reached stays")
	ok(Stature.asks(g).any(func(a: Dictionary) -> bool: return a.k == "court"), "the next list")
	g.erase("stature")
	Stature.fresh(g)
	eq(Stature.form(g), 1, "an old save is judged as it stands")

func test_forms_can_be_reached() -> void:
	var g := Sim.new_game(72, "T")
	g.goal = 20
	for n in range(2, 6):
		ok(Stature.NEED[n - 1] < Stature.ASKS[n - 1].size(), "form %d leaves a choice" % n)
		ok(Stature.PEOPLE[n - 1] > Stature.PEOPLE[n - 2], "and wants more people")
		for a: Dictionary in Stature.asks(g, n): ok(a.text != "" and a.to.contains(":") or a.to == "world", "%s says where to go" % a.k)
	# Qi is a share from 0 to 1, and the list counts houses whose door gets enough of it.
	g.stock.wood = 9999
	for p: Vector2i in QiFlow.field(g).springs.duplicate(): for y in range(-6, 7, 2): for x in range(-6, 7, 2): if g.rooms.size() < 12: Sim.build(g, "dorm", "timber", p.x + x, p.y + y)
	for r: Dictionary in g.rooms: r.done = true
	g.edit_n += 1
	ok(g.rooms.size() >= 6, "%d huts by the springs" % g.rooms.size())
	ok(Stature.have(g, "qi") >= 50, "most of them are fed: %d%%" % Stature.have(g, "qi"))

func test_plan_grows_from_the_beds() -> void:
	for s in [1001, 2002, 3003]:
		var g := Sim.new_game(s, "T")
		g.stock.wood = 900
		var c := World.center(g)
		for t in ["dorm", "kitchen", "dorm"]:
			var done := false
			for y in range(-8, 9): for x in range(-8, 9): if not done: done = Sim.build(g, t, "timber", c.x + x, c.y + y)
		var home := Layout.heart(g, c)
		Layout.choose(g, "axis")
		ok(Vector2(Layout.mid(g) - home).length() < 26, "the plan lies where we live: %d" % Vector2(Layout.mid(g) - home).length())
		var at := Layout.spot(g, "hall")
		ok(at.x >= 0 and Vector2(at - home).length() < 22, "and the next hall near the beds: %d" % Vector2(at - home).length())

func test_forms_in_chinese() -> void:
	var was := Zh.on
	Zh.on = true
	var all := []
	var g := Sim.new_game(73, "T")
	for f: Dictionary in Stature.FORMS:
		all.append_array([f.name, f.text, "From the foot of the mountain it looks different now: %s. Fame +%d." % [f.name.to_lower(), 8], "Next: %s" % Zh.of(f.name)])
	for n in range(2, 6): for a: Dictionary in Stature.asks(g, n): all.append_array([a.text, "Meanwhile: %s." % Zh.of(a.text), "%d of %d people, %d of %d things" % [3, 8, 1, 3]])
	for n in 60:
		var a := Stature.asks(g, 2)[n % 5] as Dictionary
		a.have = n
		all.append(StaturePage._so_far(a))
	for s: String in all: ok(not RegEx.create_from_string("[A-Za-z]{2}").search(Zh.of(s)), "%s -> %s" % [s, Zh.of(s)])
	Zh.on = was

func test_picture_takes_everything_in() -> void:
	var g := Sim.new_game(74, "T")
	g.stock.wood = 900
	var c := World.center(g)
	var n := 0
	for y in range(-24, 24, 5): for x in range(-24, 24, 6): n += int(Sim.build(g, "dorm", "timber", c.x + x, c.y + y))
	ok(n > 5, "%d huts" % n)
	var box := Postcard.frame(g)
	for r: Dictionary in g.rooms: ok(box.has_point(Art.iso(Vector2(r.x, r.y))) and box.has_point(Art.iso(Vector2(World.room_rect(r).end))), "in the picture")
	ok(box.size.x >= box.size.y * 0.79 and box.size.y >= box.size.x * 0.65, "and a shape to hang up: %s" % box.size)

## The crossings are remembered, and must be the same as when every tile is asked.
func test_bridges_are_remembered() -> void:
	for s in [5, 9, 1001]:
		var g := Sim.new_game(s, "T")
		var a := Valley.find_bridges(g)
		eq(Valley.find_bridges(g), a, "twice the same")
		if a.is_empty(): continue
		var p: Vector2i = a.keys()[0]
		g.walls[p] = true
		ok(not Valley.find_bridges(g).has(p), "not under a wall")
		g.walls.erase(p)
		eq(Valley.find_bridges(g), a, "and back")
		var i := p.y * int(g.w) + p.x
		var was: int = g.terrain[i]
		g.terrain[i] = World.WATER
		ok(not Valley.find_bridges(g).has(p), "not on open water")
		g.terrain[i] = was

## A crowd's lives are looked at a few at a time, and nobody is left out or taken twice.
func test_lives_in_several_goes() -> void:
	var g := game()
	while g.disciples.size() < 40: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples: d.refused = 3
	var goes := 1
	while Lives.daily(g) and goes < 50: goes += 1
	ok(goes >= 40 / Lives.AT_ONCE, "in several goes: %d" % goes)
	ok(g.lives_due.is_empty(), "nobody is left")
	eq(g.disciples.filter(func(d: Dictionary) -> bool: return d.get("refused", 0) == 3 and not Myself.is_me(d)).size(), 0, "everybody was looked at")

## The grid people find their way on is kept while the ground is the same, and must not remember what has been taken away.
func test_ways_after_building() -> void:
	var g := game()
	var c := World.center(g)
	World.path(g, Vector2(c), c + Vector2i(3, 0))
	for k in 3:
		for i in 6: g.floors[c + Vector2i(i, k)] = "stone"
		g.walls[c + Vector2i(k, 4)] = true
		g.edit_n += 1
		World.path(g, Vector2(c), c + Vector2i(3, 0))
		g.floors.erase(c + Vector2i(0, k))
		g.walls.erase(c + Vector2i(k, 4))
		g.edit_n += 1
		World.path(g, Vector2(c), c + Vector2i(3, 0))
		var new := World.ground(g)
		var wrong := 0
		for y in int(g.h): for x in int(g.w): if new.get_point_weight_scale(Vector2i(x, y)) != World._astar.get_point_weight_scale(Vector2i(x, y)) or new.is_point_solid(Vector2i(x, y)) != World._astar.is_point_solid(Vector2i(x, y)): wrong += 1
		eq(wrong, 0, "the same as a new grid")
	var at := c + Vector2i(0, 9)
	while not World.reachable(g, at.x, at.y): at.y += 1
	g.terrain[at.y * g.w + at.x] = World.WATER
	g.edit_n += 1
	World.path(g, Vector2(c), c + Vector2i(3, 0))
	ok(not World.reachable(g, at.x, at.y), "a pond is noticed")

## Something to lay out is only proposed while the goal itself leaves time for it.
func test_goals_leave_time() -> void:
	var g := game()
	for k: String in g.stock: g.stock[k] = 900
	g.goal = 3
	g.rooms = g.rooms.filter(func(r: Dictionary) -> bool: return r.type != "hall")
	ok(not Goals.waits(Goals.next(g)), "a hall can be placed now")
	for k: String in g.stock: g.stock[k] = 0
	ok(Goals.waits(Goals.next(g)), "until then there is time")
	g.goal = 7
	g.raiding = false
	var step := Goals.next(g)
	ok(step.to == "battle" and Goals.waits(step), "so there is before an attack")

# --- 2.1, people one remembers ---

func _cast_game(n: int) -> Dictionary:
	var g := rich(n)
	for i in 6: g.disciples.append(Person.create(g, Vector2(World.center(g)) + Vector2(i - 3, 2)))
	g.next_raid = g.time + 90 * Data.DAY
	return g

func test_cast_closeness() -> void:
	var g := _cast_game(3)
	var d: Dictionary = Person.folk(g)[0]
	var i := Cast.of(g, d)
	ok(i.trust == 0.0 and i.love != i.hate and Origins.QUIRKS.has(i.quirk), "somebody new is a stranger with a nature of their own")
	ok(Cast.of(g, d.duplicate(true)).quirk == i.quirk, "and stays who they are")
	Lives.loyalty(g, d, 5, "The master praised me")
	ok(i.trust == 3.0, "what the master does for them brings them closer")
	Lives.loyalty(g, d, 5, "Good rice")
	ok(i.trust == 3.0, "rice does not")
	Lives.loyalty(g, d, -9, "The master scolded me")
	ok(i.trust == 3.0, "and a scolding does not make a stranger")
	for k in Cast.EYES: ok(Cast.watch(g, _another(g)), "there is room for number %d" % k)
	ok(not Cast.watch(g, _another(g)) and Cast.watched(g) == Cast.EYES, "nobody can watch everybody")
	ok(Cast.circle(g).size() == Cast.EYES, "they are the circle")
	ok(Cast.worth(g).all(func(x: Array) -> bool: return not Cast.close(g, x[0]) and x[1]), "the others are worth a look, for a reason")

func _another(g: Dictionary) -> Dictionary:
	var d := Person.create(g, Vector2(World.center(g)))
	g.disciples.append(d)
	return d

func test_cast_an_hour_together() -> void:
	for k: String in Origins.TIME:
		var g := _cast_game(5)
		var d: Dictionary = Person.folk(g)[1]
		g.time = int(g.time / Data.DAY + 1) * Data.DAY + 9 * Data.HOUR
		g.next_event = g.time + 9 * Data.DAY
		ok(Cast.time_problem(g, k, d) == "", "%s can be asked: %s" % [k, Cast.time_problem(g, k, d)])
		var herbs: int = g.stock.herbs
		ok(Cast.spend(g, k, d), "and is")
		ok(g.stock.herbs == herbs - Origins.TIME[k].cost.get("herbs", 0), "it costs what it says")
		ok(Cast.left(g) == 1 and Cast.time_problem(g, k, d) != "", "once a day with the same person")
		for n in 400:
			if k in Cast.of(g, d).knows: break
			Sim.step(g)
			g.event = {}
		ok(k in Cast.of(g, d).knows, "%s takes place" % k)
		ok(Cast.trust(g, d) >= Cast.GAIN[Cast.taste(g, d, k)], "and brings them closer")
		ok("%" not in Brain.describe(Myself.here(g), g), "the master is somewhere")

func test_cast_a_story_told() -> void:
	var g := _cast_game(7)
	var d: Dictionary = Person.folk(g)[0]
	var heard := []
	Cast.warm(g, d, 100)
	for n in Data.DAY * 14:
		Sim.step(g)
		if str(g.event.get("id", "")).begins_with("past_"):
			heard.append(g.event.id)
			ok(g.event.who == d.id and not Karma.small(g), "it is theirs, and nobody else answers it")
			Events.choose(g, 0)
			if g.event: ok(g.event.id == "cast" and "%s" not in str(Events.view(g)), "the last page")
		if g.event: Events.choose(g, 0)
		g.event = {}
		if Cast.of(g, d).end: break
	var k: String = Cast.of(g, d).k
	ok(heard == ["past_%s1" % k, "past_%s2" % k, "past_%s3" % k], "three chapters in order: %s" % [heard])
	ok(Cast.of(g, d).end != "" and not Cast.sums(d).is_empty(), "and an end that leaves a mark")
	ok(not Cast.ready(g, d), "after which there is no more to tell")

func test_cast_stories_differ() -> void:
	var g := _cast_game(9)
	var seen := {}
	for n in Origins.LIST.size():
		var d := _another(g)
		Cast._begin(g, d)
		seen[Cast.of(g, d).k] = true
		if Origins.LIST[Cast.of(g, d).k].sect: ok(g.sects.has(Cast.of(g, d).sect), "a real sect is in it")
	ok(seen.size() == Origins.LIST.size(), "nobody tells a story somebody else has told")
	var late := _another(g)
	Cast._begin(g, late)
	ok(Origins.LIST.has(Cast.of(g, late).k), "and one more person can still tell one")

func test_cast_every_end() -> void:
	for k: String in Origins.LIST:
		var ends := {}
		for i in 3:
			for o: Dictionary in Tales.LIST["past_%s3" % k].options: for part: Dictionary in [o, o.get("win", {}), o.get("fail", {})]: if part.has("end"): ends[part.end] = true
			ok(Tales.LIST.has("past_%s%d" % [k, i + 1]) and Tales.LIST["past_%s%d" % [k, i + 1]].at == "past", "%s has chapter %d" % [k, i + 1])
		ok(ends.size() == Origins.LIST[k].ends.size() and ends.keys().all(func(e: String) -> bool: return Origins.LIST[k].ends.has(e)), "%s: every end can be reached: %s" % [k, ends.keys()])
		for o: Dictionary in Tales.LIST["past_%s3" % k].options: ok(o.has("end") or o.has("chance") and o.win.has("end") and o.fail.has("end"), "%s ends whatever is said" % k)
		ok(Tales.LIST["past_%s3" % k].options.any(func(o: Dictionary) -> bool: return o.get("chance", "") == "trust"), "%s: trust counts" % k)
		for e: String in Origins.LIST[k].ends: ok(Items.stat_text(Origins.LIST[k].ends[e].plus) != "", "%s %s leaves something" % [k, e])
	var g := _cast_game(11)
	var d: Dictionary = Person.folk(g)[0]
	var low := Cast.percent(g, d)
	Cast.warm(g, d, 80)
	ok(Cast.percent(g, d) > low + 30, "whoever trusts you follows you further")
	Cast.of(g, d).k = "opera"
	var mood := Person.sum(d, "mood")
	Cast._end(g, d, "crane")
	ok(is_equal_approx(Person.sum(d, "mood"), mood + 12), "the mark counts")

func test_cast_habits() -> void:
	var g := _cast_game(13)
	g.time = int(g.time / Data.DAY + 1) * Data.DAY + 9 * Data.HOUR
	var at: int = g.rng
	for n in 200: Cast._ours(g, func() -> void: Cast._habit(g))
	ok(g.rng == at, "habits throw their own dice")
	ok(Person.folk(g).all(func(d: Dictionary) -> bool: return Cast.of(g, d).saw), "sooner or later one notices")
	ok(g.fx.any(func(x: Dictionary) -> bool: return x.kind == "mutter"), "and hears it")

func test_cast_book_of_lives() -> void:
	var g := _cast_game(15)
	var d: Dictionary = Person.folk(g)[0]
	var o: Dictionary = Person.folk(g)[1]
	Cast.warm(g, d, 60)
	Cast._begin(g, d)
	Cast.of(g, d).n = 3
	Cast._end(g, d, Origins.LIST[Cast.of(g, d).k].ends.keys()[0])
	ok("%" not in "".join(Cast.life(g, d)), "a life has no gaps: %s" % [Cast.life(g, d)])
	Person.remove(g, d, true)
	ok(g.cast.book.size() == 1 and g.cast.book[0].mark != "" and g.cast.book[0].lines[-1].begins_with("Died"), "the dead are written down")
	o.rank = 0
	o.stage = 0
	Person.remove(g, o, false)
	ok(g.cast.book.size() == 1, "a stranger who leaves is not")
	for i in Cast.LIVES + 5:
		var x := _another(g)
		Cast.warm(g, x, 50)
		Person.remove(g, x, false)
	ok(g.cast.book.size() == Cast.LIVES, "the book has an end")

func test_cast_old_saves() -> void:
	var g := _cast_game(17)
	g.time += 20 * Data.DAY
	for d: Dictionary in g.disciples:
		d.erase("inner")
		d.erase("since")
	g.erase("cast")
	Sim.upgrade(g)
	ok(g.has("cast") and Person.folk(g).all(func(d: Dictionary) -> bool: return d.has("since") and d.has("inner")), "a sect from before goes on")
	for n in Data.DAY: Sim.step(g)
	ok(true, "for a day at least")

func test_cast_chinese() -> void:
	var g := _cast_game(19)
	Zh.turn(true)
	Zh.missed = {}
	var d: Dictionary = Person.folk(g)[0]
	for k: String in Origins.LIST:
		Cast.of(g, d).merge({"k": k, "sect": g.sects.keys()[0]}, true)
		for i in 3:
			g.event = {"id": "past_%s%d" % [k, i + 1], "who": d.id, "sect": g.sects.keys()[0]}
			var v := Events.view(g)
			for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): Zh.of(t)
		for e: String in Origins.LIST[k].ends:
			Cast.of(g, d).end = e
			g.event = {"id": "cast", "who": d.id}
			var v := Events.view(g)
			for t: String in [v.title, v.text, v.options[0][0], v.options[0][1]]: Zh.of(t)
		Cast.of(g, d).n = 3
		for t: String in Cast.life(g, d): Zh.of(t)
	for q: Dictionary in Origins.QUIRKS.values(): for t: String in [q.name, q.say, q.notice % Lives.short(d)]: Zh.of(t)
	for p: String in Origins.PLAIN: Zh.of(p + ".")
	for w: Dictionary in Origins.TIME.values(): for t: String in [w.name, w.desc, w.doing % "Lin"] + w.says: Zh.of(t)
	for x: Array in Cast.worth(g): Zh.of(x[1] + ".")
	Cast.of(g, d).saw = true
	Cast._ours(g, func() -> void: for k: String in Origins.TIME: Cast.done(g, Myself.here(g), k, d))
	g.time = 4 * Data.DAY
	Cast.daily(g)
	ok(g.log[-1].text.contains("by the well"), "a new master is told once")
	for l: Dictionary in g.log.slice(-8): Zh.of(l.text)
	for m: Dictionary in d.moodlets: Zh.of(m.text)
	ok(Zh.missed.is_empty(), "all of it is told in Chinese: %s" % [Zh.missed])
	Zh.turn(false)

# --- 2.2: great powers, spells made one's own, one element after another ---

func mighty(k: String, seed_ := 3) -> Array:
	var x := caster("hold", seed_)
	var d: Dictionary = x[1]
	d.might = {"k": k, "at": 0, "n": 0, "charge": 100.0, "keep": false, "full": true}
	d.stage = maxi(d.stage, 5)
	return x

func test_might_every_power_does_something() -> void:
	for k: String in Might.LIST:
		var x := mighty(k)
		var g: Dictionary = x[0]
		var d: Dictionary = x[1]
		var o: Dictionary = g.disciples[1]
		var aim := {}
		var was := 0.0
		if Might.LIST[k].war:
			foe_at(g, d.pos + Vector2(2, 0))
			foe_at(g, d.pos + Vector2(3, 0), k != "sleeve")
			g.raiding = true
			g.raid_ends = g.time + Data.DAY
			g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
			Battle.begin(g)
			aim = {"id": g.enemies[0].id}
		match k:
			"mountain":
				for y in g.h: for xx in g.w: if not aim and Vector2i(xx, y) in Might.cliffs(g, d, Vector2i(xx, y)) and Might.cliffs(g, d, Vector2i(xx, y)).size() > 6: aim = {"pos": Vector2(xx, y)}
				was = Might.cliffs(g, d, Vector2i(aim.pos)).size()
			"flowers":
				put(g, "field")
				g.rooms[-1].growth = 0.2
			"return":
				Person.remove(g, o, true)
				ok(not Person.any(g, o.id).size(), "they are dead")
				aim = {"id": o.id}
			"road": ok(Region.send(g, [o.id], g.region.sites.filter(func(s: Dictionary) -> bool: return s.known)[-1].id), "somebody leaves")
			"sun":
				o.downed = true
				o.hp = 0.0
		eq(Might.aim_problem(g, d, aim), "", k + " can be called")
		var stone: int = g.stock.stone
		var foes: int = g.enemies.size()
		var hp: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		ok(Might.cast(g, d, aim) and d.might.charge == 0 and d.might.n == 1, k + " is called, and is spent")
		ok(g.fx.any(func(f: Dictionary) -> bool: return f.kind == "might" and f.k == k), k + " can be seen")
		match k:
			"giant": ok(Might.tall(g, d), "taller than the roofs")
			"swords": ok(g.enemies.all(func(e: Dictionary) -> bool: return e.hp < e.max_hp), "swords fall on everybody")
			"beans": eq(g.might.beans.men.size(), 6, "six soldiers")
			"sleeve": eq(g.enemies.size(), foes - 1, "one is gone")
			"stars":
				var e: Dictionary = g.enemies[0]
				var mine: float = o.hp
				Combat._hurt(g, o, 30.0, "", e)
				ok(o.hp == mine and e.hp < e.max_hp, "a blow lands on whoever struck it")
			"ice": ok(g.enemies.all(func(e: Dictionary) -> bool: return e.still > g.time and e.glass > g.time), "frozen")
			"skyfire", "beans": pass
			"mountain":
				ok(g.stock.stone == stone + int(was) * 2 and Might.cliffs(g, d, Vector2i(aim.pos)).is_empty(), "the cliff is gone")
				ok(World.at(g, int(aim.pos.x), int(aim.pos.y)) == World.GRASS, "and the ground is level")
			"flowers": eq(g.rooms[-1].growth, 1.0, "ripe")
			"double": ok(Might.doubled(g, d), "two of them")
			"return":
				var back := Person.find(g, o.id)
				ok(not back.is_empty() and back.name == o.name and back.skills == o.skills and not back.downed, "back with everything they knew")
				ok(Souls.find(g, o.id).is_empty() and o.name not in g.fallen, "and no tablet stands for them")
			"gold": ok(g.stock.stone < stone, "stone is turned")
			"road": ok(g.region.trips[0].at <= g.time, "they have arrived")
			"sun": ok(not o.downed and o.hp > 0, "everyone is well again")
		if k in ["beans", "skyfire", "giant"]:
			for i in 150:
				g.event = {}
				if g.enemies: Sim.step(g)
			ok(g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) < hp - 50, k + " goes on for a while")
			g.enemies = []
			Combat._over(g)
			ok(g.might.beans.is_empty() and g.might.burn.is_empty() and not Might.tall(g, d), "and ends with the fight")
		ok(Might.problem(g, d) != "", k + " has to gather again")
		g.enemies = []
		if g.raiding: Combat._over(g)
		for i in Data.DAY:
			g.event = {}
			Sim.step(g)
		ok(d.might.charge > 5, "and does (%s: %.1f)" % [k, d.might.charge])

func test_might_wakes_by_itself() -> void:
	var g := staffed(5, 8, 5)
	g.next_raid = 900 * Data.DAY
	Might.stir(g.disciples[2], "near")
	var seen := 0
	for i in 9 * Data.DAY:
		Sim.step(g)
		if g.event.get("id", "") == "might":
			seen += 1
			eq(g.event.of.size(), 3, "three shapes to choose from")
			ok(g.event.of.any(func(k: String) -> bool: return Might.LIST[k].war) and g.event.of.any(func(k: String) -> bool: return not Might.LIST[k].war), "for a fight and for the days between")
			var v := Events.view(g)
			ok(v.options.size() == 4 and not v.text.contains("%"), "and the choice to let it sleep")
			var who := Person.find(g, g.event.who)
			var k: String = g.event.of[0]
			Events.choose(g, 0)
			ok(who.might.k == k and k not in Might.open(g), "one is theirs, and nobody else's")
			break
		elif g.event: Events.choose(g, 0)
	eq(seen, 1, "one wakes within nine days")
	eq(Might.most(g), 1, "a small house has room for one")
	for i in 2 * Data.DAY:
		Sim.step(g)
		if g.event: g.event = {}
	eq(Might.holders(g).size(), 1, "and it stays one")

func test_might_forced() -> void:
	var hurt := 0
	for s in 12:
		var x := mighty("gold", 20 + s)
		x[1].might.charge = 39.0
		if s == 0: ok(not Might.cast(x[0], x[1]), "not before it has gathered at all")
		x[1].might.charge = 45.0
		x[1].hp = Person.max_hp(x[1])
		ok(Might.risk(x[1]) == 55 and Might.cast(x[0], x[1]), "it can be forced")
		hurt += int(x[1].hp < Person.max_hp(x[1]) * 0.5)
	ok(hurt >= 2 and hurt <= 10, "and sometimes takes its price (%d of 12)" % hurt)

func test_might_of_their_master() -> void:
	for how: String in ["held", "hurt", "met", "let"]:
		var x := mighty("swords")
		var g: Dictionary = x[0]
		var d: Dictionary = x[1]
		var e := foe_at(g, d.pos + Vector2(6, 0), true)
		foe_at(g, d.pos + Vector2(7, 0))
		Battle.begin(g)
		g.raiding = true
		g.raid_ends = g.time + Data.DAY
		e.atk = 5.0
		g.might.foe = {"id": e.id, "k": "swords", "from": g.time, "until": 0, "hp": 0.0}
		Might.step(g)
		ok(Might.gathering(g) and Might.left(g) == Might.GATHER, "it gathers for %d breaths" % Might.GATHER)
		var was: float = e.hp
		match how:
			"held": ok(Spells.cast(g, d, "hold", {"id": e.id}), "held still")
			"hurt": e.hp -= e.max_hp * 0.2
			"met":
				ok(Might.odds(g, d) in range(10, 93), "the odds can be told")
				ok(Might.cast(g, d), "one of ours goes up against it")
				ok(g.might.foe.is_empty(), "and one of the two is gone")
				continue
			"let": g.time = g.might.foe.until
		var hp: float = d.hp
		Might.step(g)
		ok(g.might.foe.is_empty(), "then it is over (%s)" % how)
		if how == "let": ok(d.hp < hp, "and falls on us")
		else: ok(e.hp < was - e.max_hp * 0.1, "and falls back on them (%s)" % how)

func test_spells_become_ones_own() -> void:
	for k: String in Spells.TURNS:
		ok(Spells.KINDS.has(k) and Spells.TURNS[k].size() == 2, k + " can go two ways")
		for i in 2:
			var x := caster(k)
			var g: Dictionary = x[0]
			var d: Dictionary = x[1]
			ok(not Spells.can_turn(d, k), "not at once")
			d.spells[k] = Spells.SKILLED
			ok(Spells.take_turn(g, d, k, i) and Spells.turn(d, k) == i and not Spells.can_turn(d, k), "one of the two, for good")
			var o: Dictionary = g.disciples[1]
			var p: Dictionary = g.disciples[2]
			o.pos = d.pos + Vector2(1, 0)
			p.pos = d.pos + Vector2(1, 1)
			match [k, i]:
				["spring", 0]:
					o.hp = 5.0
					p.hp = 5.0
					Spells.cast(g, d, k, {"id": o.id})
					ok(p.hp > 5, "everyone near is healed")
				["spring", 1]:
					o.hp = 5.0
					Spells.cast(g, d, k, {"id": o.id})
					ok(o.ward > 0, "and covered")
				["unseen", 0]:
					Spells.cast(g, d, k, {"id": o.id})
					ok(Spells.hidden(g, p), "all of them are hidden")
				["fold", 0]:
					p.pos = d.pos + Vector2(9, 0)
					p.downed = true
					Spells.cast(g, d, k, {"pos": Vector2(World.center(g))})
					ok(p.pos.distance_to(d.pos) < 3, "whoever is down comes along")
				["fold", 1], ["letter", 1], ["eye", 1], ["soul", 1]: ok(Spells.cost(d, k) < Spells.KINDS[k].force, "for less")
				["bolt", 0], ["flame", 0], ["hold", 0], ["bolt", 1], ["flame", 1], ["hold", 1]:
					var e := foe_at(g, d.pos + Vector2(3, 0))
					var f := foe_at(g, d.pos + Vector2(3, 2.5 if k != "flame" else 4.0))
					ok(Spells.cast(g, d, k, {"id": e.id}), k + " is cast")
					if i == 0: ok(f.hp < f.max_hp or f.get("still", 0) > g.time, k + " reaches further")
					elif k == "bolt": ok(e.still > g.time, "it stays")
					elif k == "flame": ok(e.has("bleed"), "it clings")
					else: ok(e.glass > g.time, "like glass")

func test_one_element_after_another() -> void:
	var x := caster("bolt")
	var g: Dictionary = x[0]
	var d: Dictionary = x[1]
	d.spells = {"bolt": 0, "hold": 0, "flame": 0}
	var hit := func(first: String, then: String) -> Array:
		g.enemies = []
		var e := foe_at(g, d.pos + Vector2(3, 0))
		e.el = ""
		if first:
			d.force = 100.0
			Spells.cast(g, d, first, {"id": e.id})
		var was: float = e.hp
		d.force = 100.0
		Spells.cast(g, d, then, {"id": e.id})
		return [was - e.hp, e]
	var plain: float = hit.call("", "bolt")[0]
	var fed: Array = hit.call("hold", "bolt")
	ok(fed[0] > plain * 1.5 and not fed[1].has("wet"), "earth feeds metal: the bolt strikes far harder")
	var broke: Array = hit.call("bolt", "flame")
	ok(broke[1].get("still", 0) > g.time, "fire melts metal: it leaves them standing")
	eq(Spells.answers(hit.call("", "bolt")[1], "earth", g.time), "", "earth does not answer metal")
	ok(hit.call("hold", "hold")[1].has("wet"), "the same again only clings")

func test_might_old_saves() -> void:
	var g := staffed(3, 4, 5)
	g.erase("might")
	for d: Dictionary in g.disciples: for k: String in ["turns", "might"]: d.erase(k)
	Sim.upgrade(g)
	ok(g.has("might") and g.disciples.all(func(d: Dictionary) -> bool: return d.has("turns")), "older saves get what is new")
	for i in Data.DAY: Sim.step(g)
	ok(not g.might.has("nothing"), "and go on")

func test_might_chinese() -> void:
	Zh.on = true
	var latin := RegEx.create_from_string("[A-Za-z]")
	var x := mighty("swords")
	var g: Dictionary = x[0]
	var d: Dictionary = x[1]
	var all := []
	for k: String in Might.LIST:
		d.might.k = k
		all += [Might.LIST[k].name, Might.does(d, k) + ".", Might.LIST[k].line + ".", Codex.find("might:" + k).text[1]]
		all.append("A great power has woken in %s: %s." % ["Lin Heyu", Might.LIST[k].name])
	for k: String in Might.CAUSES: all.append(Might.CAUSES[k])
	for k: String in Spells.TURNS: for t: Array in Spells.TURNS[k]: all += [t[0], t[2] + ".", "Lin Heyu has made a spell their own: %s is now %s." % [Spells.KINDS[k].name.to_lower(), t[0].to_lower()]]
	for k: String in MightPage.WORK: all.append(MightPage.WORK[k])
	d.name = "Lin Heyu"
	g.event = {"id": "might", "who": d.id, "why": "near", "of": Might.LIST.keys()}
	var v := Might.view(g)
	all += [v.title, v.text]
	for o: Array in v.options: all += [o[0], o[1]]
	for t: String in all: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s -> %s" % [t, Zh.of(t)])
	Zh.on = false

func test_might_their_masters_come() -> void:
	var g := staffed(4, 10, 5)
	g.time = 80 * Data.DAY
	var armed := 0
	for i in 24:
		g.enemies = []
		g.raid_sect = "iron"
		g.raid_kind = "siege"
		Battle.begin(g)
		Combat._spawn(g, "siege")
		Battle.captain(g)
		Might.arm(g)
		if g.might.foe:
			armed += 1
			ok(Might.LIST[g.might.foe.k].war and Spells._of(g.enemies, g.might.foe.id).get("captain", false), "their captain has one")
	ok(armed > 6 and armed < 24, "some sieges bring a master with a great power (%d of 24)" % armed)
	g.time = 5 * Data.DAY
	for i in 12:
		Might.arm(g)
		ok(g.might.foe.is_empty(), "nobody meets one in the first days")
	# From the first sign to the end, in a fight that runs by itself.
	g.time = 80 * Data.DAY
	while g.might.foe.is_empty(): Might.arm(g)
	g.raiding = true
	g.raid_ends = g.time + 2 * Data.DAY
	g.band = {"kind": "siege", "seen": true, "next": 0, "waves": 0}
	g.battle.auto = true
	for i in 2 * Data.DAY:
		g.event = {}
		if g.raiding: Sim.step(g)
	ok(not g.raiding and g.might.foe.is_empty(), "the siege ends, and nothing is left gathering")

func test_a_debt_to_somebody_who_is_gone() -> void:
	var g := staffed(6, 8, 2)
	g.life.debts = [{"id": 1, "from": g.disciples[1].id, "to": 987654, "owe": 5.0, "due": 0, "why": "", "late": 9, "work": false}]
	ok(Debts.sour(g).is_empty(), "nobody is asked to pay somebody who is not here")
	ok(Steward.asks(g) is Array, "and the desk can be read")

# --- other people's best 江湖恩怨 ---

## A valley with neighbours, and one of their people who already knows us.
func peered(feel := 0.0, temper := "honest") -> Array:
	var g := staffed(5, 8, 6)
	rich_in(g)
	for i in 6: if Admission.free_beds(g) < 1: put(g, "quarters")
	g.time = 30 * Data.DAY + 10 * Data.HOUR
	g.next_raid = g.time + 9 * Data.DAY
	g.raid_warned = false
	g.event = {}
	g.guests = []
	g.stock.spirit = 50
	var p := Peers.of(g, "iron", Rivals.faces(g, "iron")[3])
	p.feel = feel
	p.temper = temper
	Peers._mark(p, g.disciples[1])
	p.at = 0
	return [g, p]

func test_peers_lead() -> void:
	var g := staffed(4, 10, 5)
	g.time = 40 * Data.DAY
	g.raid_sect = "iron"
	g.raid_kind = "rival"
	Combat._spawn(g, "rival")
	var e: Dictionary = g.enemies[-1]
	ok(e.get("name", "") != "" and e.has("peer"), "whoever leads a raid is somebody")
	var p := Peers.find(g, e.peer)
	eq(p.sect, "iron", "of the house that sent them")
	ok(Peers.fell(g, e, g.disciples[0]), "when they go down, somebody else decides about them")
	Peers.over(g, true)
	eq([p.state, p.lost, p.eye], ["held", 1, g.disciples[0].id], "they are ours for a day, and know who did it")
	g.enemies = []
	g.raiding = false
	Peers.hourly(g)
	eq([g.event.get("id", ""), g.event.get("what", "")], ["peer", "fallen"], "and the master is asked at once")
	Peers.choose(g, 0)
	ok(p.state == "shut" and g.event.is_empty(), "let go, they shut themselves away")
	g.time = p.back + 1
	Peers._day(g)
	eq(p.state, "home", "and come out again")
	p.feel = -60.0
	var again := 0
	for i in 12:
		g.enemies = []
		Combat._spawn(g, "rival")
		if g.enemies[-1].get("peer", -1) == p.id: again += 1
	eq(again, 12, "whoever hates us leads them every time")
	p.feel = 60.0
	g.enemies = []
	Combat._spawn(g, "rival")
	ok(g.enemies[-1].get("peer", -1) != p.id, "a friend does not")
	Peers.over(g, false)
	ok(g.peers.now.is_empty(), "the fight is forgotten, the people are not")

func test_peers_every_matter() -> void:
	for what: String in ["meet", "challenge", "avenge", "fallen", "warn", "letter", "refuge", "swear", "grave", "seat"]:
		for i in 5:
			var x := peered(10)
			var g: Dictionary = x[0]
			var p: Dictionary = x[1]
			if what == "refuge" and i % 2: p.sect = ""
			if what == "avenge": p.blood = true
			g.event = {"id": "peer", "what": what, "p": p.id, "who": p.eye, "face": Peers.face(p)}
			var v := Events.view(g)
			ok(v.title != "" and v.text != "" and v.options.size() > 1, "%s says something" % what)
			if i >= v.options.size() or not v.options[i][2]: continue
			var was: Array = [p.feel, p.state, g.fame, g.virtue, g.disciples.size(), g.stock.spirit, g.bout.size(), g.next_raid, g.peers.list.size(), p.blood, g.sects.iron.get("truce", 0), g.log.size()]
			Events.choose(g, i)
			ok(g.event.is_empty(), "%s %d is settled" % [what, i])
			ok(was != [p.feel, p.state, g.fame, g.virtue, g.disciples.size(), g.stock.spirit, g.bout.size(), g.next_raid, g.peers.list.size(), p.blood, g.sects.iron.get("truce", 0), g.log.size()], "%s %d does something" % [what, i])
			var n := 0
			while g.bout and g.bout.result == "" and n < 40:
				n += 1
				Cup.act(g, "press")
			if g.bout: ok(p.won + p.lost == 1, "a duel is counted once")

func test_peers_mercy_and_blood() -> void:
	var x := peered(0, "gentle")
	var g: Dictionary = x[0]
	var p: Dictionary = x[1]
	g.event = {"id": "peer", "what": "fallen", "p": p.id, "who": p.eye, "face": {}}
	Peers.choose(g, 0)
	ok(p.owe and p.feel > 20, "somebody gentle owes us a life")
	p.state = "home"
	p.at = 0
	g.raid_sect = "iron"
	g.raid_kind = "rival"
	g.next_raid = g.time + 2 * Data.DAY
	g.foretold = false
	eq(Peers.wants(g, p), "warn", "and pays with a warning about their own house")
	x = peered(-30, "cruel")
	g = x[0]
	p = x[1]
	g.event = {"id": "peer", "what": "fallen", "p": p.id, "who": p.eye, "face": {}}
	Peers.choose(g, 3)
	eq(p.state, "gone", "the dead do not come back")
	ok(not Rivals.faces(g, "iron").any(func(f: Dictionary) -> bool: return f.name == p.name), "somebody else has their place")
	var heir: Array = g.peers.list.filter(func(o: Dictionary) -> bool: return o.of == p.name)
	ok(heir.size() == 1 and heir[0].blood and heir[0].state == "shut", "but somebody loved them")
	heir[0].state = "home"
	eq(Peers.wants(g, heir[0]), "avenge", "and will come")

func test_peers_come_over() -> void:
	var x := peered(80)
	var g: Dictionary = x[0]
	var p: Dictionary = x[1]
	eq(Peers.problem(g, p, "ask"), "", "a good friend can be asked")
	var n: int = g.disciples.size()
	var d := Peers.join(g, p)
	eq([g.disciples.size(), d.name, d.stage, p.state], [n + 1, p.name, p.stage, "ours"], "they bring what they can do")
	ok(Peers.act(g, p, "gift") == false, "and are not a stranger any more")
	x = peered(20)
	g = x[0]
	p = x[1]
	Sects.fall(g, "iron", "us")
	ok(p.sect == "" and p.state == "road" and p.blood and p.feel < 0, "whoever loses their house to us does not forget it")
	x = peered(0)
	g = x[0]
	p = x[1]
	Captives.hold(g, p.name, p.sect, p.stage, true, {"peer": p.id, "look": p.look})
	p.state = "held"
	eq(g.cell[-1].person.name, p.name, "in the cell they are still themselves")
	Peers.freed(g, g.cell[-1], "go")
	ok(p.state == "shut" and p.feel > 0, "and remember that we opened the door")

func test_peers_seat() -> void:
	var x := peered(60)
	var g: Dictionary = x[0]
	var p: Dictionary = x[1]
	Peers.seated(g, "iron", p.name)
	ok(p.seat and Peers.tilt(g, "iron") > 15, "a friend in the high seat turns a whole house")
	Peers.hourly(g)
	eq(g.event.get("what", ""), "seat", "and we hear of it")

func test_peers_wait_for_the_master() -> void:
	var g := ready_to_walk(41, 3, 1)
	var p := Peers.of(g, "iron", Rivals.faces(g, "iron")[3])
	p.blood = true
	p.at = -99999
	g.peers.next = 0
	g.next_raid = g.time + 9 * Data.DAY
	var home: Dictionary = str_to_var(var_to_str(g))
	home.time = int(home.time / Data.DAY) * Data.DAY + 10 * Data.HOUR
	Peers.hourly(home)
	ok(home.event.get("id", "") == "peer" or home.guests.size() > 0, "at home they are seen")
	walk_to(g, "lair")
	Roam.depart(g, -1)
	g.event = {}
	g.enemies = []
	g.raiding = false
	g.time = int(g.time / Data.DAY + 1) * Data.DAY + 10 * Data.HOUR
	ok(Roam.on(g) and not Roam.here(g), "the master is on the road")
	Peers.hourly(g)
	ok(g.guests.is_empty() and g.event.get("id", "") != "peer", "whoever wants the master waits until the master is home")

func test_peers_go_on() -> void:
	var g := staffed(5, 8, 6)
	g.time = 20 * Data.DAY
	for i in 10:
		var sect: String = ["iron", g.sects.keys()[1]][i / 5]
		Peers.of(g, sect, Rivals.faces(g, sect)[i % 5])
	for p: Dictionary in g.peers.list: Peers._mark(p, g.disciples[p.id % 5])
	var first: Array = g.peers.list.map(func(p: Dictionary) -> int: return p.stage)
	for i in 80:
		g.time += Data.DAY
		Peers.daily(g)
	var up := 0
	for i in 10: up += g.peers.list[i].stage - first[i]
	ok(up > 5 and up < 60, "they grow while we do (%d stages in eighty days)" % up)
	ok(g.peers.list.all(func(p: Dictionary) -> bool: return p.stage <= 12), "but not without end")
	for i in 60: Peers._make(g, "iron", {"name": "Somebody %d" % i, "look": i, "stage": 1})
	ok(g.peers.list.size() <= Peers.MOST, "nobody remembers everyone")
	var all := Peers.ranking(g)
	ok(all.size() > 20 and all.any(func(r: Dictionary) -> bool: return r.sect == "us"), "the ranking knows them and us")
	for i in all.size() - 1: if all[i].n < all[i + 1].n: ok(false, "the ranking is in order")

func test_peers_old_saves() -> void:
	var g := staffed(3, 4, 5)
	g.erase("peers")
	Sim.upgrade(g)
	ok(g.has("peers") and g.peers.list.is_empty(), "older saves get what is new")
	var was := var_to_str(g.peers)
	Sim.upgrade(g)
	eq(var_to_str(g.peers), was, "only once")
	for i in Data.DAY * 2: Sim.step(g)
	ok(g.has("peers"), "and go on")

func test_peers_chinese() -> void:
	Zh.on = true
	var latin := RegEx.create_from_string("[A-Za-z]")
	var all := []
	for sect: String in ["iron", ""]:
		for temper: String in Peers.TEMPERS:
			for what: String in ["meet", "challenge", "avenge", "fallen", "warn", "letter", "refuge", "swear", "grave", "seat"]:
				if sect == "" and what in ["meet", "warn", "letter", "seat"]: continue
				var x := peered(-10 if temper == "cruel" else 10, temper)
				var g: Dictionary = x[0]
				var p: Dictionary = x[1]
				p.sect = sect
				p.won = 1 if temper == "sly" else 0
				p.lost = 1 if temper == "wild" else 0
				if temper == "gentle": p.of = "Lin Heyu"
				g.event = {"id": "peer", "what": what, "p": p.id, "who": p.eye, "face": {}}
				var v := Events.view(g)
				all += [v.title, v.text]
				for o: Array in v.options: for j in o.size(): if o[j] is String: all.append(o[j])
				var from: int = g.log.size()
				var i: int = absi(hash(temper + what)) % v.options.size()
				Peers.choose(g, i)
				var n := 0
				while g.bout and g.bout.result == "" and n < 40:
					n += 1
					Cup.act(g, "press")
				if g.bout: all.append(g.bout.last)
				for l in g.log.slice(from): all.append(l.text if l is Dictionary else str(l))
				for q: Dictionary in g.peers.list: for t: Array in q.told: all.append(t[1])
	for t: Dictionary in Peers.TEMPERS.values(): all.append("%s. %s." % [Zh.of(t.name), Zh.of(t.desc)])
	for w: Array in Peers.WORDS: all += [w[1], w[1] + "."]
	for a: Dictionary in Peers.ACTS.values(): all += [a.name, a.desc]
	all += PeersPage.STATE.values()
	# Everything written in the two files, with the parts filled in.
	var said := RegEx.create_from_string("\"([A-Z“][^\"]* [^\"]*)\"")
	for f: String in ["res://sim/peers.gd", "res://ui/peers_page.gd"]:
		for l: String in FileAccess.get_file_as_string(f).split("\n"):
			if l.strip_edges().begins_with("#"): continue
			for m: RegExMatch in said.search_all(l): if not m.get_string(1).contains("%s%s") and not m.get_string(1).contains("%+d, virtue +3%s"): all.append(m.get_string(1).replace("%d%%", "50%").replace("%+d", "+5").replace("%d", "5").replace("%s", "Lin Heyu"))
	var seen := {}
	for t: String in all:
		if seen.has(t): continue
		seen[t] = true
		ok(latin.search(Zh.of(t)) == null, "in Chinese: %s -> %s" % [t, Zh.of(t)])
	Zh.on = false

# --- a war with an army ---

func host(s := 5, n := 20) -> Dictionary:
	var g := staffed(s, 26, 5)
	g.goal = 12
	g.hard = 1
	g.time = 50 * Data.DAY + 9 * Data.HOUR
	g.next_event = g.time + 9999 * Data.DAY
	g.next_raid = g.time + 999 * Data.DAY
	g.next_thief = g.next_raid
	for res: String in g.stock: g.stock[res] = 400
	Campaign.levy(g, n)
	return g

func camping(s := 5, n := 20, sect := "iron") -> Dictionary:
	var g := host(s, n)
	ok(Campaign.march(g, sect), "the army leaves: " + Campaign.problem(g, sect))
	War.arrive(g, Campaign.trip(g))
	return g

## Everyone there is, wherever they are just now.
func heads(g: Dictionary) -> Array:
	var out: Array = Person.everyone(g).map(func(d: Dictionary) -> int: return d.id)
	out.sort()
	return out

func stormed(g: Dictionary) -> void:
	for i in 2600:
		if not War.on(g): return
		if g.event: Events.choose(g, i % 2)
		Sim.step(g)
		g.fx.clear()
	ok(false, "a storm ends")

func calmly(g: Dictionary, n: int) -> void:
	for i in n:
		if g.event: Events.choose(g, 0)
		g.trib = {}
		g.bout = {}
		Sim.step(g)
		g.fx.clear()

func test_campaign_army() -> void:
	var g := host()
	var teams: Array = g.host.draft.teams
	eq(Campaign.going(g).size(), 20, "twenty were asked for")
	ok(teams.all(func(t: Dictionary) -> bool: return t.who.size() <= Campaign.TEAM and t.lead in t.who), "each team has room and a leader")
	for job: String in Campaign.JOBS: ok(teams.any(func(t: Dictionary) -> bool: return t.job == job), "somebody does this: " + job)
	for n: int in [0, 7, 8, 13, 16, 22, 60]:
		Campaign.levy(g, n)
		var all := Campaign.going(g)
		eq(all.size(), 0 if n < 8 else mini(n, g.disciples.size() - Campaign.HOME), "a levy of %d" % n)
		var once := {}
		for id: int in all: once[id] = true
		eq(once.size(), all.size(), "nobody stands in two teams")
	Campaign.levy(g, 20)
	teams = g.host.draft.teams
	var id: int = teams[0].lead
	ok(Campaign.put(g, id, teams[-1].id), "somebody changes teams")
	ok(teams[0].lead != id and teams[0].lead in teams[0].who and id in teams[-1].who, "and another leads the first")
	ok(Campaign.put(g, id, -1) and id not in Campaign.going(g), "or stays home")
	for t: Dictionary in teams: t.job = "guard"
	ok(Campaign.problem(g, "iron") != "", "somebody has to climb or to push")
	Campaign.levy(g, 20)
	g.stock.rice = 1
	ok(not Campaign.march(g, "iron"), "nobody marches without rice")
	g.stock.rice = 400
	g.sects.iron.ally = true
	ok(Campaign.barred(g, "iron") != "", "nor on a friend")
	g.sects.iron.ally = false
	var was := heads(g)
	ok(Campaign.march(g, "iron"), "they march")
	eq(heads(g), was, "nobody is lost on the way out of the gate")
	eq(War.foe(g), "iron", "and it is war")
	ok(Campaign.barred(g, "reed") != "", "one army at a time")
	ok(War.barred(g, "reed") != "", "and one war")
	ok("road" in Campaign.word(g), "one can read where they are")
	var t := Campaign.trip(g)
	calmly(g, int(t.at - g.time) + 25)
	eq(Campaign.now(g).stage, "camp", "they pitch their tents")
	eq(t.stage, "siege", "below the mountain")
	eq(heads(g), was, "everyone is there")
	Campaign.home(g, "")
	ok(Campaign.now(g).is_empty() and t.stage == "back", "they can be called home")
	ok(t.loot.get("rice", 0) > 50, "and bring the rice back")
	calmly(g, int(t.at - g.time) + 25)
	ok(not g.region.trips.any(func(x: Dictionary) -> bool: return x.get("host", false)) and heads(g) == was, "all of them come in at the gate")

func test_campaign_camp() -> void:
	var g := camping()
	var c := Campaign.now(g)
	for k: String in ["scout", "tower", "road", "spring"]:
		ok(Campaign.act_problem(g, k, 0) == "", "one can " + k)
		var many := 0
		while (not c.posts.has(k) if k != "scout" else c.seen.size() < 4) and many < 60:
			for d: Dictionary in Campaign.trip(g).party: d.hp = Person.max_hp(d)
			ok(Campaign.act(g, k, 0), "a team sets out")
			ok(Campaign.act_problem(g, "road" if k != "road" else "tower", 1) != "", "one thing at a time")
			c.busy.until = g.time
			Campaign._ours(g, func() -> void: Campaign._hour(g, c, Campaign.trip(g)))
			c.rice = 200.0
			g.event = {}
			many += 1
		ok(many < 60, "it is done one day: " + k)
	eq(c.ward, 0.5, "half of their light is gone")
	eq(c.watch, "gate", "nobody waits for us on the cliff")
	ok(Campaign.act_problem(g, "scout", 0) != "" and Campaign.act_problem(g, "road", 0) != "", "nothing is done twice")
	var before: float = c.force
	g.time = int(g.time / Data.DAY + 1) * Data.DAY + 6 * Data.HOUR
	c.since = g.time - Data.DAY
	c.night = 99999
	Campaign.hourly(g)
	ok(c.force < before, "without their road they grow weaker")
	c.convoy = 0
	var rice: float = c.rice
	ok(Campaign.act(g, "food"), "rice is sent for")
	c.convoy = g.time
	Campaign.hourly(g)
	ok(c.rice > rice + 10, "and arrives")
	# Hunger ends every siege.
	c.rice = 0.0
	for i in 4:
		g.time = int(g.time / Data.DAY + 1) * Data.DAY + 12 * Data.HOUR
		g.event = {}
		if Campaign.now(g): Campaign.hourly(g)
	ok(Campaign.now(g).is_empty(), "nobody can live on air")
	# Whoever has little left asks for terms.
	g = camping(6)
	Campaign.now(g).force = 0.2
	Campaign.hourly(g)
	eq(g.feud.ask, "terms", "they come out with a white cloth")

func test_campaign_walls() -> void:
	var g := host()
	for id: String in Far.SECTS: if not g.sects.has(id): g.sects[id] = g.sects.iron.duplicate(true)
	g.sects[Demonic.SECT] = g.sects.iron.duplicate(true)
	Sects.wake(g)
	for id: String in Sects.ALL:
		var land := War.ground(g, id)
		var cut := Siege.fortify(land, id)
		Siege._towers(land, cut[0], cut[1][1].x)
		var keep := War.aside(g, g.disciples, land, id, {"host": true, "row": cut[0], "gate": cut[1], "duel": {}, "hold": 1.0, "most": 1.0, "camp": Mounts.mark(id, "camp"), "ward": 1.0, "leads": {}, "wait": []})
		keep.stand = Siege.at(g)
		var foot := Siege._near(g, Siege.at(g) + Vector2(0, 3))
		var hall := Siege._near(g, Mounts.mark(id, "hall"))
		var top := Siege._near(g, Mounts.mark(id, "path"))
		ok(not Siege.inside(g, foot) and Siege.inside(g, hall) and Siege.inside(g, top), "the wall of %s runs between us and them" % id)
		var gaps := range(land.w).filter(func(x: int) -> bool: return land.terrain[cut[0] * land.w + x] == World.GRASS and not land.walls.has(Vector2i(x, cut[0])))
		ok(gaps.is_empty(), "there is no hole in the wall of %s" % id)
		ok(not World.path(g, top, Vector2i(hall.round())).is_empty() or top.distance_to(hall) < 1.5, "the cliff of %s leads to the hall" % id)
		for t: Vector2i in keep.gate: g.walls.erase(t)
		g.edit_n += 1
		ok(World.path(g, foot, Vector2i(hall.round())).any(func(p: Vector2i) -> bool: return p in keep.gate), "an open gate lets everyone in at %s" % id)
		War.restore(g)

func test_campaign_storm() -> void:
	var g := camping(5, 20)
	var was := heads(g)
	var home: Array = g.battle.teams.duplicate(true)
	var c := Campaign.now(g)
	g.sects.iron.power = 20
	c.force = 0.5
	ok(Campaign.act(g, "storm"), "the drums begin")
	ok(War.on(g) and Siege.shut(g), "before a shut gate")
	ok(g.disciples.any(func(d: Dictionary) -> bool: return Siege.inside(g, d.pos)) and g.disciples.any(func(d: Dictionary) -> bool: return not Siege.inside(g, d.pos)), "some stand below and some on the cliff")
	for i in 30: Sim.step(g)
	ok(g.away.hold < g.away.most, "they beat on the gate")
	ok(g.enemies.all(func(e: Dictionary) -> bool: return Siege.inside(g, e.pos)), "nobody comes out while it holds")
	# A game put away in the middle of it goes on where it was.
	g = bytes_to_var(var_to_bytes(g))
	Sim.upgrade(g)
	c = Campaign.now(g)
	var wait: int = g.away.wait.size()
	var up: int = g.disciples.size()
	ok(Siege.call_up(g) and not Siege.call_up(g), "the reserve is called once")
	eq(g.disciples.size(), up + wait, "and comes")
	for e: Dictionary in g.enemies: e.hp = minf(e.hp, 30.0)
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	stormed(g)
	ok(g.battle.report.won, "a weak mountain falls")
	ok(g.feud.host and g.feud.ask == "terms", "and they ask what we want")
	eq(g.battle.teams, home, "the teams of home are as they were")
	ok(Campaign.now(g).is_empty(), "the siege is over")
	var kept: int = g.region.trips.filter(func(t: Dictionary) -> bool: return t.stage == "kept" or t.get("captive", "") != "").reduce(func(v: int, t: Dictionary) -> int: return v + t.party.size(), 0)
	eq(heads(g).size() + g.fallen.size(), was.size(), "everyone is accounted for, %d of them held" % kept)

func test_campaign_beaten_back() -> void:
	var g := camping(7, 20)
	var was := heads(g)
	var c := Campaign.now(g)
	g.sects.iron.power = 140
	ok(Campaign.act(g, "dark"), "they go at night")
	eq(g.away.way, "night", "in the dark")
	for i in 60: Sim.step(g)
	var gate: float = g.away.hold / g.away.most
	War.retreat(g)
	stormed(g)
	ok(not g.battle.report.won, "we were thrown back")
	c = Campaign.now(g)
	if c:
		ok(absf(c.gate - gate) < 0.1, "what we broke stays broken: %.2f %.2f" % [c.gate, gate])
		eq(Campaign.trip(g).stage, "siege", "the camp still stands")
		ok(Campaign.act_problem(g, "storm") != "", "people have to rest")
		eq(c.teams.reduce(func(v: int, t: Dictionary) -> int: return v + t.who.size(), 0), Campaign.trip(g).party.size(), "whoever fell is off the lists")
	eq(heads(g).size() + g.fallen.size(), was.size(), "nobody has vanished")

func test_campaign_duel_in_the_yard() -> void:
	var g := camping(8, 20)
	Campaign.now(g).inner = true
	Campaign.now(g).force = 0.4
	Campaign.act(g, "storm")
	ok(War.on(g) and not Siege.shut(g), "somebody has opened the gate")
	var head := Battle.chief(g)
	if head.is_empty(): head = g.enemies[0]
	head.captain = true
	var d: Dictionary = g.disciples[0]
	var p := Peers.of(g, "iron", Rivals.faces(g, "iron")[0])
	Siege.dare(g, true, p, d)
	if g.away.duel:
		ok(Siege.barred(g, d.id, g.enemies.filter(func(e: Dictionary) -> bool: return e.id != g.away.duel.them)[0].id), "nobody else touches them")
		ok(not Siege.barred(g, d.id, g.away.duel.them), "but each other")
		for i in 40: Sim.step(g)
	var hit: Array = g.enemies.filter(func(e: Dictionary) -> bool: return e.id == g.away.get("duel", {}).get("them", -1)) if War.on(g) else []
	if hit:
		hit[0].hp = 0.0
		g.enemies.erase(hit[0])
		Siege._judge(g)
		ok(g.away.duel.is_empty(), "it is decided")
	if War.on(g): War.retreat(g)
	stormed(g)

func test_campaign_terms() -> void:
	for pick: String in ["branch", "folk", "mercy", "bow"]:
		var g := camping(9, 20)
		g.feud.host = true
		g.feud.won = true
		Campaign.home(g, "")
		if pick in ["branch", "folk"]: ok(Campaign.terms(g, "iron").any(func(o: Array) -> bool: return o[0] == pick), "one can ask for " + pick)
		var n: int = g.disciples.size()
		_settle(g, pick)
		match pick:
			"branch":
				ok(g.sects.iron.has("branch") and War.bowed(g, "iron"), "they are a branch of ours")
				ok(Campaign.due(g.sects.iron) > 3, "and pay more than others")
				for i in 3:
					var h: Dictionary = g.duplicate(true)
					h.host.later[0].at = h.time
					Campaign._later(h)
					eq(h.event.get("tale", ""), "branch", "one day they write")
					Events.choose(h, i)
					ok(h.event.is_empty(), "and get an answer")
					if i == 0: ok(not h.sects.iron.has("branch") and not War.bowed(h, "iron"), "their name is their own again")
			"folk":
				ok(g.disciples.size() > n, "some came along")
				for i in 3:
					var h: Dictionary = g.duplicate(true)
					h.host.later[0].at = h.time
					Campaign._later(h)
					eq(h.event.get("tale", ""), "belt", "one of them packs")
					Events.choose(h, i)
					ok(h.event.is_empty(), "and it is settled")
			"mercy":
				g.host.later[0].at = g.time
				g.sects.iron.rel = 20.0
				var had: int = g.stock.spirit
				Campaign._later(g)
				ok(g.stock.spirit > had, "a cart comes for the gate we did not walk through")

func _settle(g: Dictionary, pick: String) -> void:
	g.feud.ask = "terms"
	g.event = {"id": "war", "what": "terms", "sect": War.foe(g)}
	War._terms(g, War.foe(g), pick)
	g.event = {}

func test_campaign_matters() -> void:
	var latin := RegEx.create_from_string("[A-Za-z]")
	for tale: String in ["lamp", "call", "rain", "village", "coming", "branch", "belt", "dare"]:
		for i in 3:
			var g := camping(20 + i, 16)
			var p := Peers.of(g, "iron", Rivals.faces(g, "iron")[0])
			p.owe = i == 0
			var who: Dictionary = Campaign.trip(g).party[-1] if tale in ["call", "dare"] else g.disciples[1]
			if tale == "coming":
				Campaign.home(g, "")
				g.feud = {}
				Campaign.come(g, "iron")
			elif tale == "dare":
				Campaign.act(g, "storm")
				who = g.disciples[0]
			g.event = {"id": "host", "tale": tale, "sect": "iron", "p": p.id, "who": who.id}
			var v := Events.view(g)
			Zh.turn(true)
			Zh.leave([])
			for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]):
				ok(latin.search(Zh.of(t)) == null, "in Chinese: %s -> %s" % [t, Zh.of(t)])
			Zh.turn(false)
			if i >= v.options.size(): continue
			ok(v.options[i][2], "this can be chosen: " + v.options[i][0])
			Events.choose(g, i)
			ok(g.event.is_empty(), "it is over: %s %d" % [tale, i])
			var said: Array = g.log.map(func(l: Dictionary) -> String: return l.text) + Campaign.now(g).get("told", []).map(func(x: Array) -> String: return x[1])
			Zh.turn(true)
			for t: String in said: ok(latin.search(Zh.of(t)) == null, "in Chinese: %s -> %s" % [t, Zh.of(t)])
			Zh.turn(false)

func test_campaign_before_our_gate() -> void:
	for way in 3:
		var g := host(30 + way)
		g.sects.iron.rel = -80.0
		Campaign.come(g, "iron")
		ok(Campaign.theirs(g), "they are on the road")
		Events.choose(g, 0)
		if way == 2:
			ok(Campaign.give_way(g) and Campaign.now(g).is_empty() and g.feud.is_empty(), "peace can be bought")
			continue
		var c := Campaign.now(g)
		c.at = g.time
		Campaign.hourly(g)
		eq(c.stage, "camp", "and then below our gate")
		for k: String in Campaign.RAID:
			ok(Campaign.answer(g, k), "we can answer: " + k)
			c.busy.until = g.time
			Campaign.hourly(g)
			ok(c.busy.is_empty(), "and it is done")
		c.force = 1.0
		c.next = g.time
		g.event = {}
		Campaign.hourly(g)
		eq([g.raid_kind, g.raid_sect], ["siege", "iron"], "they come for the wall")
		ok(g.next_raid - g.time < Data.DAY, "within hours")
		for turn in 4:
			if Campaign.now(g).is_empty(): break
			g.raid_kind = "siege"
			g.raid_sect = "iron"
			g.band = {"kind": "siege", "seen": true, "next": 0, "waves": 0}
			g.raiding = true
			Battle.begin(g)
			Combat._spawn(g, "siege")
			if way == 0:
				g.enemies = []
				Combat._won(g)
			else: Combat._leave(g, "The attackers withdraw.", true)
			g.event = {}
			if g.trib: g.trib = {}
			Campaign.hourly(g)
		ok(Campaign.now(g).is_empty(), "it comes to an end")
		eq(g.feud.get("ask", ""), "terms" if way == 0 else "demand", "and somebody names the terms")

func test_campaign_old_sects() -> void:
	var g := host()
	g.erase("host")
	Sim.upgrade(g)
	ok(g.has("host") and Campaign.now(g).is_empty(), "an older sect can raise an army too")
	var was: Dictionary = g.host.duplicate(true)
	Sim.upgrade(g)
	eq(g.host, was, "and nothing is changed twice")
	g.goal = 3
	ok(not Campaign.open(g), "a young one has other worries")

func test_campaign_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := []
	for k: String in Campaign.JOBS: said += Campaign.JOBS[k]
	for k: String in Campaign.POSTS:
		said += [Campaign.POSTS[k][0], Campaign.POSTS[k][1], "%s has taken %s." % ["Team One", Campaign._low(Campaign.POSTS[k][0])], "%s sets out for %s." % ["Team Two", Campaign._low(Campaign.POSTS[k][0])]]
	for k: String in Campaign.RAID: said += [Campaign.RAID[k][0], Campaign.RAID[k][1]]
	for v: float in [2.0, 1.2, 0.9, 0.6, 0.3]: said.append(Campaign.forecast(v))
	var g := camping(41, 20)
	for o: Array in Campaign.terms(g, "iron"): said += [o[1], o[2]]
	said.append(Campaign.word(g))
	for i in 5: said.append("The %s storm did not carry the mountain. %d%% of their strength is left." % [["first", "second", "third", "fourth", "fifth"][i], 40])
	var c := Campaign.now(g)
	for i in 3 * Data.DAY:
		if g.event: Events.choose(g, 0)
		if Campaign.camped(g) and not c.busy: Campaign.act(g, ["scout", "road", "spring", "tower", "food"][i % 5], 0)
		if not War.on(g): Sim.step(g)
		g.fx.clear()
	for x: Array in c.told: said.append(x[1])
	for l: Dictionary in g.log: said.append(l.text)
	for s: String in said: ok(latin.search(Zh.of(s)) == null, "in Chinese: %s => %s" % [s, Zh.of(s)])
	Zh.turn(false)

func test_campaign_lessons_lead_somewhere() -> void:
	var desk := FileAccess.get_file_as_string("res://ui/desk_page.gd").get_slice("func _go(", 1)
	for id: String in ["host", "below"]: ok(desk.contains("\"%s\":" % Steward.LESSONS[id][2]), "a lesson shows the way: " + id)

## The village can tell the last thing while scouts are still out looking for it.
func test_campaign_scouts_come_too_late() -> void:
	for i in 8:
		var g := camping(60 + i, 20)
		var c := Campaign.now(g)
		for k: String in ["watch", "cliff", "ward"]: c.seen[k] = true
		ok(Campaign.act(g, "scout", 0), "they set out for the last secret")
		c.seen.force = true
		c.busy.until = g.time
		Campaign._ours(g, func() -> void: Campaign._hour(g, c, Campaign.trip(g)))
		ok(c.busy.is_empty() and c.told[-1][1].begins_with("The scouts"), "and come back without news: " + c.told[-1][1])

# --- 2.5: the desk ---

func _asked(g: Dictionary, id: String, more := {}) -> void: g.event = {"id": id}.merged(more)

func test_tray_keeps_small_matters_off_the_day() -> void:
	var g := staffed(61, 8)
	g.tray = Tray.fresh()
	ok(not g.tray.on, "a sect made in a test asks at once, as it always did")
	Tray.begin(g)
	_asked(g, "quarrel", {"who": g.disciples[0].id, "other": g.disciples[1].id})
	eq(Tray.kind(g), "home", "a quarrel is daily life")
	ok(Tray.takes(g), "and can wait")
	Tray.lay(g)
	ok(g.event.is_empty() and g.tray.list.size() == 1, "it lies on the desk and the day goes on")
	ok(Steward.asks(g).any(func(a: Dictionary) -> bool: return a.to == -34), "the desk says so")
	eq(UiKit.nav_counts(g).desk >= 1, true, "and so does the bar below")
	var x: Dictionary = g.tray.list[0]
	eq(x.until - g.time, Tray.DAYS * Data.DAY, "it waits for two days")
	ok(Tray.open(g, x) and g.event.id == "quarrel" and g.tray.list.is_empty(), "it can be taken up")
	g.time += Data.HOUR
	Tray.lay(g)
	eq(g.tray.list[0].until, x.until, "and laid back without gaining a day")
	g.tray.list.clear()
	g.tray.stop.home = true
	_asked(g, "quarrel", {"who": g.disciples[0].id, "other": g.disciples[1].id})
	ok(not Tray.takes(g), "whoever wants to hear of it at once does")
	g.tray.stop.home = false
	g.event = {}
	for i in Tray.FULL: 
		_asked(g, "rain")
		Tray.lay(g)
	_asked(g, "rain")
	ok(not Tray.takes(g), "a full desk takes no more")

func test_tray_elder_answers_in_their_own_way() -> void:
	var g := staffed(62, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	var by: Dictionary = Steward.aides(g)[0]
	Steward.set_aide(g, by.id)
	_asked(g, "quarrel", {"who": g.disciples[1].id, "other": g.disciples[2].id})
	Tray.lay(g)
	Tray.hourly(g)
	eq(g.tray.list.size(), 1, "they leave us time to answer first")
	g.time += Tray.SOON * Data.HOUR
	Tray.hourly(g)
	ok(g.tray.list.is_empty() and g.event.is_empty(), "then they answer")
	var did: Dictionary = g.tray.done[0]
	eq(did.who, by.id, "and it is written down who did")
	ok(Tray.why(g, did) != "", "and why")
	var was: float = by.get("taught", {}).get(did.lean, 0.0)
	Tray.judge(g, did, false)
	ok(by.taught[did.lean] < was, "what they are told changes how they lean")
	var now: float = by.taught[did.lean]
	Tray.judge(g, did, false)
	eq(by.taught[did.lean], now, "and it is told only once")
	# Weighty letters are ours, unless we say otherwise.
	Tales.begin(g, ["seedrice"], {})
	ok(Tray.heavy(g), "the last sack of seed is no small thing")
	if Tray.heavy(g):
		Tray.lay(g)
		g.time += Tray.SOON * Data.HOUR
		Tray.hourly(g)
		eq(g.tray.list.size(), 1, "a weighty one waits for the master")
		g.time += Tray.DAYS * Data.DAY
		Tray.hourly(g)
		ok(not g.event.is_empty() and g.event.has("late"), "and is put in our hands at the last hour")

func test_tray_never_takes_what_we_began() -> void:
	var g := staffed(63, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	_asked(g, "rain")
	Sim.step(g)
	ok(g.event.get("id", "") == "rain" and g.tray.list.is_empty(), "a question that is already open stays open")

func test_tray_survives_a_save() -> void:
	var g := staffed(64, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	_asked(g, "quarrel", {"who": g.disciples[0].id, "other": g.disciples[1].id})
	Tray.lay(g)
	SaveGame.store(g, "user://tray.bin")
	var h: Dictionary = SaveGame.load_game("user://tray.bin")
	eq(h.tray.list.size(), 1, "letters are saved")
	ok(Tray.open(h, h.tray.list[0]), "and can be opened after loading")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://tray.bin"))
	h.erase("tray")
	h.erase("deeds")
	h.erase("index")
	Sim.upgrade(h)
	ok(h.has("tray") and h.has("deeds") and h.has("index"), "an older save gets a desk of its own")

func test_deeds_are_within_reach() -> void:
	var g := staffed(65, 8)
	Deeds.fill(g)
	ok(g.deeds.now.size() > 0 and g.deeds.now.size() <= 3, "a few small things to aim for")
	for k: String in g.deeds.now:
		ok(Deeds.need(g, k) > 0 and Deeds.share(g, k) <= 1.0, "%s can still be done" % k)
		ok(not "%" in Deeds.text(g, k), "and says what it is: " + Deeds.text(g, k))
		ok(Deeds.gift(g, k).values()[0] > 0, "and brings something")
	for k: String in Deeds.ONE: ok(Deeds.LIST[k][2][0] == 1, "%s begins with a single one" % k)
	for k: String in Deeds.LIST: ok(Deeds.LIST[k][2][0] != 1 or Deeds.ONE.has(k), "%s has a line for the first" % k)

func test_deeds_bring_gifts_and_fortune() -> void:
	var g := staffed(66, 8)
	Deeds.fill(g)
	var n: int = g.deeds.done
	for i in 40:
		if g.deeds.luck: break
		var k: String = g.deeds.now[0] if g.deeds.now else ""
		if k == "": break
		g.deeds.now = ["fame"]
		g.fame = maxi(g.fame, Deeds.need(g, "fame"))
		if Deeds.need(g, "fame") == 0: break
		var spirit: int = g.stock.spirit
		Deeds.hourly(g)
		ok(g.deeds.done > n and g.stock.spirit > spirit, "a finished deed is paid at once")
		n = g.deeds.done
	ok(g.deeds.luck.size() == 1 and g.deeds.done == Deeds.EVERY, "every fourth is a stroke of fortune")
	eq(g.deeds.luck[0].size(), 3, "with three to choose from")
	g.deeds.luck[0][0] = "work"
	var was := Karma.mod(g, "work")
	ok(Deeds.take(g, 0) and g.deeds.luck.is_empty(), "one is taken")
	ok(Karma.mod(g, "work") > was, "and hands are quicker for good")
	ok(not Deeds.take(g, 0), "and only one")

func test_index_opens_one_at_a_time() -> void:
	var g := game(67)
	ok(not Index.known(g, "courts") and Index.known(g, "build"), "a young sect has a few pages")
	g.goal = 5
	Index.hourly(g)
	var first: int = g.index.fresh.filter(func(k: String) -> bool: return k not in Index.PRESSING).size()
	eq(first, 1, "of all that opens, one page turns up")
	Index.hourly(g)
	eq(g.index.fresh.filter(func(k: String) -> bool: return k not in Index.PRESSING).size(), 1, "and the next one takes its time")
	ok(Index.waiting(g) > 0, "though more are waiting")
	g.time += Index.APART * Data.HOUR
	Index.hourly(g)
	eq(g.index.fresh.filter(func(k: String) -> bool: return k not in Index.PRESSING).size(), 2, "half a day later it is there")
	var was: String = g.index.fresh[0]
	Index.looked(g, was)
	ok(not was in g.index.fresh and was in g.index.known, "what has been looked at is no longer new")

func test_index_finds_things() -> void:
	var g := staffed(68, 8)
	for k: String in Index.LIST: Index.turn_up(g, k)
	ok(Index.find(g, "sect wars").has(["page", "campaign"]), "a page by its name")
	ok(Index.find(g, "宗门大战").has(["page", "campaign"]), "and by its Chinese name")
	var d: Dictionary = Person.folk(g)[0]
	ok(Index.find(g, d.name.to_lower()).has(["person", d.id]), "a person")
	ok(Index.find(g, "kitchen").has(["room", "kitchen"]), "a building")
	ok(Index.find(g, "  ").is_empty() and Index.find(g, "zzzz").is_empty(), "nothing by a name that is not there")
	for k: String in Index.LIST.keys().slice(0, Index.PINS): ok(Index.pin(g, k), "a shortcut")
	ok(not Index.pin(g, Index.LIST.keys()[Index.PINS]), "and no more than there is room for")
	ok(Index.pin(g, Index.LIST.keys()[0]) and g.index.pins.size() == Index.PINS - 1, "one can be let go")
	var page := FileAccess.get_file_as_string("res://ui/index_page.gd")
	for k: String in Index.LIST:
		ok(page.contains('"%s":' % k), "every page can be opened: " + k)
		ok(Index.GROUPS.has(Index.LIST[k][1]), "and stands under a heading: " + k)
		Index.ready(g, k)
	for k: String in Deeds.LIST:
		var to: String = str(Deeds.where(k))
		if to.begins_with("page:"): ok(FileAccess.get_file_as_string("res://ui/hud.gd").contains('"%s": ' % to.get_slice(":", 1)), "a deed leads somewhere: " + to)

func test_crowd_seeks_the_same_hall() -> void:
	var g := crowded(69)
	var d: Dictionary = g.disciples[3]
	var halls: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.done)
	var rates := Cultivation.qi_rates(g, d, halls)
	for i in halls.size(): ok(absf(rates[i] - Cultivation.qi_rate(g, d, halls[i])) < 0.0001, "asking about many halls at once gives the same answer")
	eq(Cultivation.qi_rates(g, d, []), [], "and no halls no answer")

func test_desk_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var g := staffed(70, 8)
	var said := []
	for k: String in Index.LIST: said += [Index.LIST[k][0], Index.LIST[k][2]]
	said += Index.GROUPS.values()
	for id: String in Index.STRIP: said += Index.STRIP[id].values()
	for k: String in Tray.KINDS: said += Tray.KINDS[k] + ["%s, and only you can answer" % Tray.KINDS[k][0]]
	for k: String in Tray.WHY: said.append(Tray.WHY[k] % Lives.short(g.disciples[0]))
	for k: String in Deeds.LIST:
		said.append(Deeds.LIST[k][0])
		for i in 2:
			g.deeds.rung[k] = i
			if Deeds.need(g, k): said += [Deeds.text(g, k), "%s: %s. Gift: %s." % [Deeds.LIST[k][0], Deeds.text(g, k), Sim.cost_text(Deeds.gift(g, k))], "%s. Gift: %s." % [Deeds.text(g, k), Sim.cost_text(Deeds.gift(g, k))]]
	for k: String in Deeds.BOONS: said += [Deeds.BOONS[k][0], Deeds.boon_text(g, k) + "."]
	for k: String in Deeds.KEPT: said.append("%s. %s." % [Deeds.BOONS[k][0], Deeds.BOONS[k][1] % 4])
	for id: String in ["quarrel", "rain"]:
		g.event = {"id": id, "who": g.disciples[1].id, "other": g.disciples[2].id}
		Tray.answer(g, g.disciples[0])
	for x: Dictionary in g.tray.done: said += [x.title, x.how + "."]
	for l: Dictionary in g.log: said.append(l.text)
	for s: String in said: ok(latin.search(Zh.of(s)) == null, "in Chinese: %s => %s" % [s, Zh.of(s)])
	Zh.turn(false)

## Whoever walks alone has nobody's robes to show, and the map must not ask for them.
func test_map_shows_a_lone_walker() -> void:
	var g := staffed(71, 8)
	var m := RegionMap.new()
	m.g = g
	m.size = RegionMap.SIZE
	g.region.trips = [{"id": 1, "party": [], "site": g.region.sites[0].id, "stage": "out", "start": g.time, "at": g.time + 100, "aim": "journey"}, {"id": 2, "party": [g.disciples[0]], "site": g.region.sites[1].id, "stage": "out", "start": g.time, "at": g.time + 100, "aim": "journey"}]
	var r: Array = m.facts().roads
	ok(r.size() == 2 and not r[0].has("robe") and r[1].robe.size() == 1, "robes only where there are people")
	m.free()

# --- families and generations ---

## A sect of grown people, six of them of one kind of age, who have eaten and slept.
func village(s := 27) -> Dictionary:
	var g := game(s)
	while g.disciples.size() < 10: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.born = g.time - 30 * Data.YEAR
		d.food = 100.0
		d.rest = 100.0
		d.bonds = {}
		d.feud = -1
		d.blood = {"k": "", "v": 0.0}
	for i in g.disciples.size(): g.disciples[i].name = ["Lin Anran", "Bai Heyu", "Shen Boyan", "Mo Suyin", "Tan Fuling", "Luo Jiuge", "Gu Anzhi", "Han Lingxi", "Ye Minglu", "Du Xueyi"][i % 10]
	for res: String in g.stock: g.stock[res] = 200
	return g

func child_of(g: Dictionary, a: Dictionary, b: Dictionary, years := 0) -> Dictionary:
	if a.partner < 0:
		a.partner = b.id
		b.partner = a.id
	Lives._child(g, a, b)
	var c: Dictionary = g.children[-1]
	c.since = g.time - years * Data.DAY
	g.event = {}
	return c

func test_a_family_begins() -> void:
	var g := village()
	var a: Dictionary = g.disciples[1]
	var b: Dictionary = g.disciples[2]
	ok(not Clan.on(g), "nobody is a family yet")
	var c := child_of(g, a, b)
	var home := Clan.of(g, c)
	ok(home and a.clan == c.clan and b.clan == c.clan, "a child makes one of the three")
	ok(home.name == Clan.surname(c) and Clan.head(g, home), "it has the child's name and a head")
	eq(c.born_as, 2, "the second generation")
	# A second child of the same two stays in the family.
	var c2 := child_of(g, a, b)
	eq(c2.clan, c.clan, "and so is the next one")
	eq(Clan.surname(c2), home.name, "with the same name")
	# Two houses, one cradle.
	var x := child_of(g, g.disciples[3], g.disciples[4])
	c.since = g.time - 30 * Data.DAY
	Lives._children(g)
	ok(g.disciples.has(c) and c.clan == home.id, "grown and still of the family")
	ok(Clan.related(g, c, a) and Clan.related(g, c, c2), "family is family")
	ok(not Clan.related(g, c, g.disciples[3]), "others are not")
	x.clan = Clan.of(g, g.disciples[3]).id
	Lives.wed(g, c, g.disciples[5], true)
	eq(g.disciples[5].clan, home.id, "who has no family marries into one")
	# Everybody dies in the end.
	for d: Dictionary in Clan.members(g, home.id).duplicate(): Person.remove(g, d, true)
	g.children = g.children.filter(func(o: Dictionary) -> bool: return o.get("clan", -1) != home.id)
	home.end = 0
	var last := Person.create(g, Vector2(World.center(g)))
	last.clan = home.id
	g.disciples.append(last)
	Person.remove(g, last, true)
	ok(home.end > 0 and not Clan.alive(g).has(home), "the last one shuts the door")
	for i in 3:
		g.event = {}
		Clan.daily(g)

func test_two_names_for_one_child() -> void:
	for i in 3:
		var g := village(30 + i)
		child_of(g, g.disciples[1], g.disciples[2])
		child_of(g, g.disciples[3], g.disciples[4])
		var p: Dictionary = g.children[0]
		var q: Dictionary = g.children[1]
		g.children = []
		for d: Dictionary in [p, q]:
			d.erase("since")
			d.born = g.time - 25 * Data.YEAR
			g.disciples.append(d)
		g.event = {}
		Lives.wed(g, p, q, true)
		Lives._child(g, p, q)
		var c: Dictionary = g.children[-1]
		ok(g.event.get("id", "") == "clan" and g.event.k == "name", "we are asked")
		eq(Events.view(g).options.size(), 3, "three answers")
		Events.choose(g, i)
		ok(c.clan in [p.clan, q.clan] and Clan.surname(c) == Clan.of(g, c).name, "the name is the family's")
		if i < 2: eq(c.clan, [p.clan, q.clan][i], "the one we said")
		eq(c.born_as, 3, "the third generation")

func test_old_blood() -> void:
	var g := village()
	var a: Dictionary = g.disciples[1]
	var b: Dictionary = g.disciples[2]
	eq(Clan.may_have(g, a, b), [], "nothing comes of nothing")
	a.blood = {"k": "ember", "v": 20.0}
	b.blood = {"k": "ember", "v": 20.0}
	eq(Clan.may_have(g, a, b)[0][1], 100, "like with like is certain")
	ok(Clan.may_have(g, a, b)[0][2] > 20, "and grows")
	b.blood = {"k": "tide", "v": 30.0}
	eq(Clan.may_have(g, a, b)[0][0], "mist", "fire and water make mist")
	eq(Clan.may_have(g, a, b).reduce(func(n: int, x: Array) -> int: return n + x[1], 0), 100, "it adds up")
	b.blood = {"k": "moon", "v": 10.0}
	eq(Clan.may_have(g, a, b).reduce(func(n: int, x: Array) -> int: return n + x[1], 0), 100, "it adds up here too")
	eq(Clan.blood_sums(a), {}, "asleep")
	a.blood.v = 50.0
	ok(absf(Clan.blood_sums(a).attack - 0.08) < 0.001 and not Clan.blood_sums(a).has("crit"), "half of it")
	a.blood.v = 90.0
	ok(Clan.blood_sums(a).has("crit"), "and more in the strongest")
	Arts.tally(g, a)
	ok(a.sum.get("attack", 0.0) >= 0.14, "it counts")
	# Generation on generation of like with like.
	var v := 18.0
	for i in 5:
		a.blood = {"k": "iron", "v": v}
		b.blood = {"k": "iron", "v": v}
		var c := Lives.born(g, a, b)
		eq(c.blood.k, "iron", "it stays")
		v = c.blood.v
	ok(v > 45, "five generations make it strong: %d" % v)
	# Whoever comes in is mostly nobody's heir.
	var some := 0
	for i in 200: some += int(Clan.blood(g, Person.create(g, Vector2.ZERO)).k != "")
	ok(some > 8 and some < 45, "one in nine: %d of 200" % some)
	for k: String in ClanLore.BLOODS:
		for s: String in ClanLore.BLOODS[k].plus: ok(Data.STAT.has(s) or Laws.DEEDS.has(s), "%s means something" % s)
		for s: String in ClanLore.BLOODS[k].more: ok(Data.STAT.has(s) or Laws.DEEDS.has(s), "%s means something" % s)

func test_bringing_up_a_child() -> void:
	var g := village()
	var c := child_of(g, g.disciples[1], g.disciples[2], 1)
	eq(Clan.laid(g, c).size(), 3, "three things lie near")
	c.eye = true
	g.clans.kid = -99999
	g.time += 1
	ok(Clan.close(g, c), "we asked to be told")
	c.did = []
	ok(Clan._ask_kid(g) and g.event.k == "grab", "the red cloth")
	var six: int = c.six.values().reduce(func(n: int, v: int) -> int: return n + v, 0)
	Events.choose(g, 0)
	ok(c.has("grab") and c.six.values().reduce(func(n: int, v: int) -> int: return n + v, 0) > six, "they took something")
	for k: String in ClanLore.MOMENTS:
		for i in ClanLore.MOMENTS[k].opts.size():
			g.event = {"id": "clan", "k": "moment", "kid": c.id, "m": k}
			ok(Events.view(g).options[i][1] != "", "%s %d says what it does" % [k, i])
			Events.choose(g, i)
			ok(g.event.is_empty(), "%s is over" % k)
	for s: String in c.six: ok(c.six[s] >= 1 and c.six[s] <= 18, "within bounds")
	# What they do all day.
	for w: String in ClanLore.WAYS:
		var d := child_of(g, g.disciples[3], g.disciples[4], 5)
		d.way = w
		for s: String in d.skills: d.skills[s] = 1.0
		d.did = ["grab", "roof", "x", "y"]
		var alone := 0.0
		for i in 6: Clan._grow(g, d)
		for s: String in Clan.way_skills(g, d): alone += d.skills[s]
		ok(alone > 1.0 * Clan.way_skills(g, d).size(), "%s teaches" % w)
		var by: Dictionary = g.disciples[6]
		for s: String in by.skills: by.skills[s] = 14.0
		ok(Clan.tutors(g, d).has(by), "somebody could teach them")
		d.tutor = by.id
		for s: String in d.skills: d.skills[s] = 1.0
		for i in 6: Clan._grow(g, d)
		ok(Clan.way_skills(g, d).reduce(func(v: float, s: String) -> float: return v + d.skills[s], 0.0) > alone, "a teacher helps")
		g.children.erase(d)
	# A teacher who has died is no teacher.
	c.tutor = 987654
	Clan._grow(g, c)
	c.since = g.time - 30 * Data.DAY
	Lives._children(g)
	ok(g.disciples.has(c) and not c.has("tutor") and not c.has("eye"), "they put on the robe")

func test_children_nobody_asks_about() -> void:
	var g := village()
	var c := child_of(g, g.disciples[1], g.disciples[2])
	for i in 17:
		g.time += Data.DAY
		Clan._grow(g, c)
	ok(c.has("grab") and c.did.size() == Clan.ASKS.size(), "their lives went on without us: %s" % [c.did])
	eq(c.did.size(), c.did.reduce(func(m: Dictionary, k: String) -> Dictionary: return m.merged({k: true}), {}).size(), "nothing twice")

func test_a_family_art() -> void:
	var g := village()
	child_of(g, g.disciples[1], g.disciples[2])
	var a: Dictionary = g.disciples[1]
	var home := Clan.of(g, a)
	ok(Clan.art_problem(g, home) != "", "not yet")
	a.skills.combat = 12.0
	home.standing = 40.0
	eq(Clan.art_problem(g, home), "", "now")
	g.event = {"id": "clan", "k": "art", "a": home.id, "who": a.id}
	Events.choose(g, 0)
	eq(home.art.bent, "sword", "what they are best at")
	eq(Clan.art_level(home), 1, "from the beginning")
	var out: Dictionary = g.disciples[7]
	Arts.tally(g, out)
	var bare: float = out.sum.get("attack", 0.0)
	home.art.xp = Clan._art_at(5) + 0.01
	eq(Clan.art_level(home), 5, "level by level")
	for n in range(1, 10):
		home.art.xp = Clan._art_at(n) + 0.01
		eq(Clan.art_level(home), n, "level %d" % n)
	home.art.xp = 1e9
	eq(Clan.art_level(home), 9, "and no further")
	eq(Clan.art_part(home), 1.0, "full")
	var was: float = Clan.sums(g, a).attack
	ok(absf(was - 0.108) < 0.001, "for the family")
	eq(Clan.sums(g, out).get("attack", 0.0), 0.0, "and nobody else")
	home.content = 30.0
	ok(Clan.open_problem(home) != "", "they would rather burn it")
	home.content = 80.0
	Clan.open_art(g, home)
	Arts.tally(g, out)
	ok(out.sum.attack > bare and home.content < 80, "now everybody has some of it")
	# The other answers.
	for i in [1, 2]:
		var h := village(40 + i)
		child_of(h, h.disciples[1], h.disciples[2])
		h.disciples[1].skills.heal = 12.0
		Clan.of(h, h.disciples[1]).standing = 40.0
		h.event = {"id": "clan", "k": "art", "a": 1, "who": h.disciples[1].id}
		Events.choose(h, i)
		ok(h.event.is_empty() and Clan.at(h, 1).art.is_empty(), "no book: %d" % i)

func test_a_thing_handed_down() -> void:
	var g := village()
	var c := child_of(g, g.disciples[1], g.disciples[2], 30)
	Lives._children(g)
	var a: Dictionary = g.disciples[1]
	var home := Clan.of(g, a)
	var it := Items.make(g, "weapon", "sword", 2)
	a.gear = {"weapon": it}
	c.gear = {}
	var b: Dictionary = g.disciples[2]
	b.gear = {}
	Person.remove(g, a, true)
	g.event = {}
	eq(home.relic, it.id, "the best of it goes on")
	ok(b.gear.get("weapon", {}).get("id", -1) == it.id and it.kin.gens == 0, "first to whoever is left behind")
	Person.remove(g, b, true)
	g.event = {}
	ok(c.gear.get("weapon", {}).get("id", -1) == it.id, "to the child")
	eq(it.kin.hands.size(), 3, "three have held it")
	ok(Clan.sums(g, c).get("attack", 0.0) > 0, "it is worth more in the family")
	eq(Clan.relic(g, home)[1].id, c.id, "we know where it is")
	ok(Clan.relic_text(g, it) != "", "and what became of it")
	ok(not Furnace.can_melt(it), "nobody melts it")
	# In the stores it is not lent, and they want it back.
	c.gear = {}
	g.vault.append(it)
	eq(Clan.relic(g, home)[1], {}, "in our stores")
	for d: Dictionary in g.disciples: Items.borrow(g, d)
	Items.outfit(g, "battle")
	ok(g.vault.has(it), "it stays there")
	g.clans.next = g.time + 999999
	home.next = 0
	home.wish = {}
	Clan._wishes(g, home)
	eq(home.wish.get("kind", ""), "back", "they ask for it")
	var had: float = home.content
	ok(Clan.grant(g, home) and not g.vault.has(it) and home.content > had, "and have it")
	# Sold, it is not forgotten.
	Items._drop(g, Clan.relic(g, home)[1], it)
	g.vault.append(it)
	had = home.content
	Items.sell(g, it)
	ok(home.relic == -1 and home.content < had, "they have heard of it")

func test_what_families_want() -> void:
	var g := village()
	child_of(g, g.disciples[1], g.disciples[2], 6)
	var home := Clan.of(g, g.disciples[1])
	for k: String in ClanLore.WISHES:
		home.wish = {"kind": k, "until": g.time + 999, "had": 0}
		ok(Clan.wish_text(home) != "", "%s has words" % k)
		var no := Clan.wish_problem(g, home)
		if ClanLore.WISHES[k].act and no == "": ok(Clan.grant(g, home) and home.wish.is_empty(), "%s granted" % k)
		else: ok(not Clan.grant(g, home), "%s is not ours to give" % k)
	home.wish = {"kind": "rite", "until": g.time + 999, "had": 0}
	Clan.rite(g, home)
	ok(home.wish.is_empty() and Clan.rite_problem(g, home) != "", "one table at a time")
	home.wish = {"kind": "match", "until": g.time + 999, "had": 0}
	g.disciples[1].partner = -1
	g.disciples[2].partner = -1
	Lives.wed(g, g.disciples[1], g.disciples[6], true)
	ok(home.wish.is_empty(), "a wedding")
	home.wish = {"kind": "seat", "until": g.time + 999, "had": Clan._seats(g, home)}
	g.disciples[1].rank += 1
	Clan._wishes(g, home)
	ok(home.wish.is_empty(), "a higher seat")
	home.wish = {"kind": "gift", "until": g.time - 1, "had": 0}
	var was: float = home.content
	Clan._wishes(g, home)
	ok(home.wish.is_empty() and home.content < was, "they stopped waiting")

## Two families of three, side by side.
func two_houses(s: int) -> Dictionary:
	var g := village(s)
	child_of(g, g.disciples[1], g.disciples[2], 30)
	Lives._children(g)
	child_of(g, g.disciples[3], g.disciples[4], 30)
	Lives._children(g)
	for d: Dictionary in g.disciples.slice(-2): d.born = g.time - 25 * Data.YEAR
	g.event = {}
	return g

func test_two_families_at_odds() -> void:
	for i in 4:
		var g := two_houses(50 + i)
		var all := Clan.alive(g)
		eq(all.size(), 2, "two of them")
		Clan.push(g, all[0].id, all[1].id, 60)
		eq(Clan.worst(g).size(), 2, "they do not get on")
		g.event = {"id": "clan", "k": "rift", "a": all[0].id, "b": all[1].id, "why": i}
		eq(Events.view(g).options.size(), 4, "four ways")
		Events.choose(g, i)
		ok(g.event.is_empty() and Clan.rift(g, all[0].id, all[1].id) != 60, "it moves: %d" % i)
	for i in 3:
		var g := two_houses(60 + i)
		var a: Dictionary = g.disciples[-1]
		var b: Dictionary = g.disciples[-2]
		Clan.push(g, a.clan, b.clan, 60)
		a.bonds[b.id] = 60.0
		b.bonds[a.id] = 60.0
		eq(Clan.lovers(g).size(), 2, "on the wall between the houses")
		g.event = {"id": "clan", "k": "lovers", "who": a.id, "other": b.id, "a": a.clan, "b": b.clan}
		Events.choose(g, i)
		eq(a.partner == b.id, i < 2, "married or not: %d" % i)
	# A death at the hands of the other house does not end the story of a family.
	var g := two_houses(70)
	g.disciples[-1].feud = g.disciples[-2].id
	g.disciples[-2].feud = g.disciples[-1].id
	Clan._rub(g)
	ok(Clan.rift(g, g.disciples[-1].clan, g.disciples[-2].clan) > 0, "a feud spreads to the houses")

func test_one_name_on_every_door() -> void:
	for i in 3:
		var g := two_houses(80 + i)
		var home := Clan.of(g, g.disciples[1])
		var kid: Dictionary = g.disciples[-2]
		Lives.wed(g, kid, g.disciples[6], true)
		home.standing = 100.0
		home.head = g.disciples[1].id
		g.event = {"id": "clan", "k": "great", "a": home.id}
		Events.choose(g, i)
		ok(g.event.is_empty(), "answered")
		if i == 0:
			ok(kid.clan != home.id and Clan.of(g, kid).same == 1, "a branch of its own")
			eq(Clan.of(g, kid).name, home.name, "with the same name")

func test_letters_and_baskets() -> void:
	var yes := 0
	for i in 12:
		var g := two_houses(90 + i)
		var d: Dictionary = g.disciples[-1]
		var id: String = Sects.fresh(g).keys()[0]
		var e := {"id": "clan", "k": "suitor", "who": d.id, "sect": id}
		e.recruit = Clan._suitor(g, e)
		g.event = e
		var n: int = g.disciples.size()
		ok(Clan.blood_text(e.recruit).contains("Blood"), "they bring something")
		Events.choose(g, 0 if i < 9 else i - 9)
		ok(g.event.is_empty() or g.event.id != "clan", "answered")
		if g.disciples.size() > n:
			yes += 1
			eq(d.partner, g.disciples[-1].id, "married")
			eq(g.disciples[-1].clan, d.clan, "and of the family")
	ok(yes > 0, "some of them stay: %d" % yes)
	for i in 3:
		var g := village(110 + i)
		var a: Dictionary = g.disciples[1]
		var b: Dictionary = g.disciples[2]
		Lives.wed(g, a, b, true)
		ok(not Clan.couples(g).is_empty(), "a couple without a child")
		g.event = {"id": "clan", "k": "basket", "who": a.id}
		Events.choose(g, i)
		eq(g.children.size(), 1 if i == 0 else 0, "a child in the house: %d" % i)
		if i == 0: ok(g.children[0].clan == a.clan and g.children[0].parents == [a.id, b.id], "it is theirs")

func test_introducing_two_people() -> void:
	var g := village()
	var a: Dictionary = g.disciples[1]
	ok(Clan.matches(g, a).size() >= 5, "there are some")
	for x: Array in Clan.matches(g, a): ok(x[1] >= 2 and x[1] <= 85 and x[0].id != a.id, "never certain")
	var b: Dictionary = Clan.matches(g, a)[0][0]
	ok(Clan.introduce(g, a, b) != "", "something comes of it")
	g.event = {}
	ok(Clan.intro_problem(g, a) != "" and Clan.introduce(g, a, b) == "", "not twice in a day")
	b.born = g.time - 90 * Data.YEAR
	eq(Clan.bars(g, a, b), "Not free", "not at ninety")
	var won := 0
	for i in 40:
		var h := village(200 + i)
		var x: Array = Clan.matches(h, h.disciples[1])[0]
		Clan.introduce(h, h.disciples[1], x[0])
		if h.event: won += 1
	ok(won > 2 and won < 34, "sometimes: %d of 40" % won)

func test_the_seat_in_a_family() -> void:
	var g := two_houses(130)
	var me := Myself.of(g)
	ok(not me.is_empty(), "the master is here in person")
	var home := Clan.of(g, g.disciples[-1])
	var heir: Dictionary = g.disciples[-1]
	me.clan = home.id
	home.head = me.id
	g.me.heir = heir.id
	var was: float = home.standing
	ok(Heir.succeed(g, "age"), "somebody follows")
	ok(home.standing > was or Myself.of(g).clan != home.id, "the family is proud")
	if Myself.of(g).get("clan", -1) == home.id: eq(home.head, Myself.of(g).id, "and has a new head")

func test_families_in_an_old_save() -> void:
	var g := two_houses(140)
	g.children = []
	child_of(g, g.disciples[5], g.disciples[6], 3)
	g.erase("clans")
	for d: Dictionary in g.disciples + g.children: for k: String in ["clan", "blood", "born_as", "way", "did", "grab"]: d.erase(k)
	SaveGame.store(g, "user://clans.bin")
	var h := SaveGame.load_game("user://clans.bin")
	Sim.upgrade(h)
	eq(Clan.alive(h).size(), 3, "three families were there all along")
	ok(h.children[0].clan >= 0 and h.children[0].has("way"), "and the child is of one")
	for i in 3:
		h.event = {}
		h.time += Data.DAY
		Clan.daily(h)
	Sim.upgrade(h)
	eq(Clan.alive(h).size(), 3, "opening it again changes nothing")

func test_family_matters_left_too_long() -> void:
	for k: String in ["name", "grab", "moment", "head", "art", "rift", "lovers", "great", "suitor", "basket"]:
		var g := two_houses(150)
		var e := {"id": "clan", "k": k, "a": 77, "b": 78, "kid": 9999, "m": "roof", "who": 9999, "other": 9999, "old": 9999, "able": 9999, "why": 0, "sect": "x", "recruit": {}}
		g.event = e
		eq(Events.view(g).options.size(), 1, "%s: nothing left to decide" % k)
		Events.choose(g, 0)
		ok(g.event.is_empty(), "%s is gone" % k)
		ok(not Tray._stands(g, {"e": e}), "%s does not lie on the desk" % k)

func test_families_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	var heard := func(g: Dictionary) -> void: for l: Dictionary in g.log.slice(-14): said[l.text] = true
	for x: Array in ClanLore.STANDING: said[x[1]] = true
	for x: Dictionary in ClanLore.BLOODS.values(): for k: String in ["name", "text"]: said[x[k]] = true
	for x: Dictionary in ClanLore.ARTS.values(): said[Items.stat_text(x.plus)] = true
	for x: Dictionary in ClanLore.WAYS.values(): for k: String in ["name", "does"]: said[x[k]] = true
	for x: Dictionary in ClanLore.WISHES.values(): for k: String in ["name", "act"]: said[x[k]] = true
	for k: String in ClanLore.BLOODS: for v: float in [10.0, 30.0, 60.0, 90.0]:
		said[Clan.blood_text({"blood": {"k": k, "v": v}})] = true
		said[Items.stat_text(Clan.blood_sums({"blood": {"k": k, "v": v}}))] = true
	said[Clan.blood_text({})] = true
	for v: float in [5.0, 50.0, 60.0, 90.0]:
		said[Clan.rift_text(v)] = true
		said[Clan.content_text(v)] = true
	var g := village(300)
	var c := child_of(g, g.disciples[1], g.disciples[2])
	for k: String in ClanLore.GRAB:
		for i in 1:
			said["At one year they reached for %s." % ClanLore.GRAB[k].name] = true
			said["%s reached for %s. %s" % ["Anran", ClanLore.GRAB[k].name, ClanLore.GRAB[k].text]] = true
	g.event = {"id": "clan", "k": "grab", "kid": c.id}
	var look := func(h: Dictionary) -> void:
		var v := Events.view(h)
		for x: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[x] = true
	look.call(g)
	for k: String in ClanLore.MOMENTS: for i in 3:
		g.event = {"id": "clan", "k": "moment", "kid": c.id, "m": k}
		look.call(g)
		Events.choose(g, i)
		said[g.log[-1].text] = true
		heard.call(g)
	# Everything there is to decide, with every answer and both ways it can go.
	for k: String in ["name", "head", "art", "rift", "lovers", "great", "suitor", "basket"]: for i in 4: for luck in 4:
		var h := two_houses(310 + luck)
		h.clans.rng += luck * 7919
		var a: Dictionary = h.disciples[-1]
		var b: Dictionary = h.disciples[-2]
		var e := {"id": "clan", "k": k, "a": a.clan, "b": b.clan, "who": a.id, "other": b.id, "why": (i + luck * 4) % ClanLore.CAUSES.size()}
		match k:
			"name":
				Lives.wed(h, a, b, true)
				Lives._child(h, a, b)
				e.kid = h.children[-1].id
			"head": e.merge({"old": h.disciples[3].id, "able": a.id})
			"art":
				a.skills[ClanLore.ARTS.values()[(i * 4 + luck) % 8].skill] = 16.0
				Clan.of(h, a).standing = 60.0
			"great": Lives.wed(h, a, h.disciples[6], true)
			"suitor":
				e.sect = Sects.fresh(h).keys()[luck]
				e.recruit = Clan._suitor(h, e)
			"basket":
				h.disciples[5].partner = h.disciples[6].id
				h.disciples[6].partner = h.disciples[5].id
				e.who = h.disciples[5].id
		for key: String in ["a", "b", "other"]: if k in ["suitor", "basket"]: e.erase(key)
		h.event = e
		look.call(h)
		Events.choose(h, i)
		heard.call(h)
		for f: Dictionary in Clan.alive(h):
			said[Clan.called(f)] = true
			for x: Array in f.log: said[x[1]] = true
		for d: Dictionary in h.disciples: for m: Dictionary in d.get("mem", []): said[m.text] = true
	# Days on end, with wishes, rites, things handed down and doors shut.
	var h := two_houses(330)
	h.sect = "Cloudroot"
	h.disciples[1].gear = {"weapon": Items.make(h, "weapon", "sword", 2)}
	h.disciples[1].skills.combat = 14.0
	Person.remove(h, h.disciples[1], true)
	for i in 60: Clan._rub(h)
	ok(not Clan.worst(h).is_empty(), "two houses find something to quarrel about")
	for x: String in ClanLore.SAME: said[x % "Bai"] = true
	for x: String in ClanLore.WORDS: said[x % "the southern Lin family"] = true
	for f: Dictionary in Clan.alive(h):
		f.standing = 60.0
		for k: String in ClanLore.WISHES:
			f.wish = {"kind": k, "until": h.time + 99, "had": 0}
			said[Clan.wish_text(f)] = true
			said[Clan.wish_problem(h, f)] = true
		f.wish = {}
		if Clan.relic(h, f): said[Clan.relic_text(h, Clan.relic(h, f)[0])] = true
		said[Clan.art_problem(h, f)] = true
		Clan.write(h, f)
		for n: int in [5, 9]:
			f.art.xp = Clan._art_at(n) - 0.01
			Clan._practise(h, f)
		said[Clan.art_name(f)] = true
		f.content = 90.0
		Clan.open_art(h, f)
		Clan.rite(h, f)
		said[Clan.rite_problem(h, f)] = true
		Clan.rise(h, f, 900)
		f.wish = {"kind": "gift", "until": h.time, "had": 0}
		Clan._wishes(h, f)
		f.next = 0
		Clan._wishes(h, f)
	for i in 30: said[Clan.introduce(village(340 + i), {"id": -5, "partner": 9, "bonds": {}}, {"id": -5})] = true
	for i in 12:
		var x := village(340 + i)
		var m: Dictionary = Clan.matches(x, x.disciples[1])[-1][0]
		said[Clan.introduce(x, x.disciples[1], m)] = true
		said[Clan.intro_problem(x, m)] = true
	for f: Dictionary in Clan.alive(h):
		for x: Array in f.log: said[x[1]] = true
		for d: Dictionary in Clan.members(h, f.id): Person.remove(h, d, true)
	heard.call(h)
	for k: String in ["Two fifths of it for everybody, for good. The family will take it badly.", "The family's standing +4 and more content, mood +7, and old blood +3 in each who has any.", "The Bai family, generation 3", "Head of the family, generation 2", "Head of the house: Bai Heyu.\nOne person. 2 children", "Family standing 41, the next step at 110", "For each of theirs:\nHits 5% harder.\nTwo fifths of it for everybody else.", "Nothing is written down yet.\nThey have to have been a family for a while longer.", "Let them run wild\nTaught by Heyu", "In their children:\nMist Dragon 40%, Ember Crow 30%", "The Bai family and the western Lin family", "The Bai family, day 3 to day 41"]: said[k] = true
	said[Steward.LESSONS.clans[1]] = true
	if OS.get_environment("SAID"): for k: String in said: print(k.replace("\n", " / "), "  =>  ", Zh.of(k).replace("\n", " / "))
	var bad := said.keys().filter(func(x: String) -> bool: return x != "" and latin.search(Zh.of(x)) != null)
	for x: String in bad.slice(0, 40): printerr("   ", x.replace("\n", " / "), " => ", Zh.of(x).replace("\n", " / "))
	eq(bad.size(), 0, "all of it is in Chinese, of %d" % said.size())
	Zh.turn(false)

# --- the market street ---

## A village with a market hall and a name people have heard.
func street(s := 28) -> Dictionary:
	var g := village(s)
	g.goal = 8
	g.fame = 60
	near(g, "market")
	g.mart.next = 1 << 40
	g.mart.night = 1 << 40
	return g

func with_shop(g: Dictionary, k: String, owner := "them", who := -1, temper := "honest") -> Dictionary:
	Mart._ours(g, func() -> void:
		var s := Mart._make(g, k, owner, who)
		s.temper = temper
		s.gift = 0
		Mart._put(g, s))
	return g.mart.shops[-1]

func test_a_street_begins() -> void:
	var g := village(28)
	g.goal = 8
	ok(not Mart.open(g), "no street without a market")
	Mart.daily(g)
	ok(g.mart.asks.is_empty(), "and nobody asks")
	g = street()
	ok(Mart.open(g), "with one there is")
	eq(Mart.crowd(g), 0, "nobody comes to an empty street")
	Mart.daily(g)
	Mart.daily(g)
	eq(g.mart.asks.size(), 2, "the first two ask at once")
	var a: Dictionary = g.mart.asks[0]
	a.gift = 3
	var had: int = g.stock.spirit
	ok(Mart.admit(g, a) and g.mart.shops.has(a) and not g.mart.asks.has(a), "one is let in")
	eq(int(g.stock.spirit), had + 3, "and leaves a present")
	Mart.refuse(g, g.mart.asks[0])
	ok(g.mart.asks.is_empty(), "the other is not")
	while Mart.room_left(g): with_shop(g, "tea")
	eq(g.mart.shops.size(), 3, "three plots at first")
	Mart._ours(g, func() -> void: g.mart.asks.append(Mart._make(g, "inn")))
	ok(Mart.admit_problem(g) != "" and not Mart.admit(g, g.mart.asks[0]), "then it is full")
	g.mart.custom = 130.0
	eq(Mart.room_left(g), 4, "a livelier street has more plots")
	var at: Array = Mart.spots(g)
	for i in at.size():
		ok(World.reachable(g, at[i].x, at[i].y) and not World.room_at(g, at[i]), "a shop stands on open ground")
		ok(at.count(at[i]) == 1, "each on its own")
		ok(g.floors.has(Mart.door(g, g.mart.shops[i])), "with its door on the paved lane")
	var lane: Dictionary = g.mart.lane
	ok(at.all(func(p: Vector2i) -> bool: return Vector2(p - at[0]).length() < 14), "all in one street")
	# A house is built into the street: whoever stood there moves along.
	var was: Vector2i = at[1]
	g.rooms.append({"id": 9000, "type": "herb_garden" if Data.ROOMS.has("herb_garden") else Data.ROOMS.keys()[0], "mat": "timber", "x": was.x, "y": was.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	g.edit_n += 1
	Mart._ground(g)
	ok(Mart.spots(g).all(func(p: Vector2i) -> bool: return not World.room_at(g, p)), "nobody keeps a shop inside a house")
	g.rooms.pop_back()
	# The master lays it somewhere else.
	var there := Vector2i(-1, -1)
	for y in range(8, g.h - 8): for x in range(8, g.w - 8): if there.x < 0 and Vector2(x - lane.at.x, y - lane.at.y).length() > 20 and World.reachable(g, x, y) and Mart.lane_problem(g, Vector2i(x, y)) == "": there = Vector2i(x, y)
	var paths: int = g.floors.size() - lane.paved.size()
	ok(Mart.lay(g, there), "the street can be moved")
	ok(Mart.spots(g).all(func(p: Vector2i) -> bool: return Vector2(p - there).length() < 18), "and every shop goes along")
	eq(g.floors.size() - g.mart.lane.paved.size(), paths, "the old paving is taken up")
	var again := g.duplicate(true)
	again.erase("mart")
	Sim.upgrade(again)
	ok(again.mart.shops.is_empty(), "an older save gets an empty street")

func test_a_street_lives_by_its_neighbours() -> void:
	var g := street()
	var tea := with_shop(g, "tea")
	var alone := Mart.pull(g, tea)
	var book := with_shop(g, "book")
	ok(Mart.pull(g, tea) > alone, "a bookshop is good for a tea house")
	g.mart.shops.erase(book)
	with_shop(g, "yard")
	ok(Mart.pull(g, tea) < alone, "a timber yard is not")
	with_shop(g, "book")
	ok(Mart.move(g, tea, 1) and g.mart.shops.map(func(s: Dictionary) -> String: return s.k) == ["yard", "tea", "book"], "they change places")
	ok(not Mart.move(g, g.mart.shops[0], -1), "nobody stands before the first")
	var now := Mart.pull(g, tea)
	with_shop(g, "tea")
	ok(Mart.pull(g, tea) < now, "a second one takes customers away")
	g.mart.fad = {"k": "tea", "until": g.time + 9999}
	ok(Mart.pull(g, tea) > now * 0.9, "unless everybody wants tea")
	g.mart.rent = 0
	var low := Mart.pull(g, tea)
	g.mart.rent = 2
	ok(Mart.pull(g, tea) < low, "a high rent drives people off")
	eq(Mart.crowd(g), Mart.why(g).reduce(func(n: int, x: Array) -> int: return n + x[1], 0), "the reasons add up")

func test_shops_pay_grow_and_close() -> void:
	var g := street()
	var s := with_shop(g, "smith")
	var was: float = g.market.book.get("Rents of the street", 0.0)
	Mart.daily(g)
	ok(absf(g.market.book["Rents of the street"] - was - (MartLore.RENT[1][1])) < 0.01, "rent comes in every day")
	ok(g.mart.custom > 0, "people begin to come")
	s.purse = 60.0
	Mart.daily(g)
	eq(s.tier, 2, "a full purse makes a larger shop")
	ok(absf(Mart.rent(g, s) - (MartLore.RENT[1][1] * 2)) < 0.01, "that pays more")
	g.mart.asks = []
	s.purse = -50.0
	for i in 3: Mart.daily(g)
	ok(not g.mart.shops.has(s) and g.mart.shut == 1, "and an empty one the shutters")
	# Fortune comes and goes, and one can lend a hand.
	var poor := with_shop(g, "paper")
	var usual := Mart.pull(g, poor)
	poor.luck = 0.5
	ok(is_equal_approx(Mart.pull(g, poor), usual * 0.5), "a bad week is a bad week")
	poor.purse = -1.0
	poor.low = 2
	g.stock.spirit = 50
	ok(Mart.help(g, poor) and poor.purse == Mart.HELP and poor.low == 0 and g.stock.spirit == 50 - Mart.HELP, "help over the counter")
	ok(poor.regard > 0 and not Mart.help(g, poor), "once is enough")
	g.mart.shops.erase(poor)
	# Ours.
	var d: Dictionary = g.disciples[2]
	g.stock.spirit = 100
	ok(Mart.start(g, "tea", d) and g.stock.spirit == 100 - Mart.OWN.spirit, "the sect opens one itself")
	var own: Dictionary = g.mart.shops[-1]
	eq(own.who, d.id, "with somebody to see to it")
	eq(Mart.rent(g, own), 0.0, "that pays no rent")
	ok(Mart.own_problem(g) != "", "one is enough for a small street")
	own.purse = 20.0
	Mart.daily(g)
	ok(g.market.book.get("Our own shops", 0.0) > 5, "but everything it earns")
	Person.remove(g, d, true)
	g.event = {}
	Mart.daily(g)
	eq(own.who, -1, "until nobody is left to see to it")
	var e: Dictionary = g.disciples[3]
	var his := with_shop(g, "book", "ours", e.id)
	his.purse = 30.0
	var purse: float = e.purse
	Mart.daily(g)
	ok(e.purse > purse + 10, "one of ours keeps what their shop earns")
	var loyal: float = e.loyal
	Mart.evict(g, his)
	ok(e.loyal < loyal and not g.mart.shops.has(his), "and minds when it is closed")

func test_buying_in_the_street() -> void:
	var g := street()
	for k: String in MartLore.TRADES:
		g.mart.shops = []
		var s := with_shop(g, k)
		g.stock.spirit = 9999
		for turn in 4:
			Mart._ours(g, func() -> void: Mart._restock(g, s))
			for o: Dictionary in s.stock.duplicate():
				ok(Mart.good_name(o) != "" and Mart.good_text(g, o) != "" and Mart.price(g, s, o) >= 1, "%s: a name, a text and a price" % k)
				var had: int = g.stock.spirit
				var v := Mart.price(g, s, o)
				ok(Mart.buy(g, s, o) and int(g.stock.spirit) == had - v, "%s: bought and paid" % k)
				ok(not Mart.buy(g, s, o), "%s: only once" % k)
	var s := with_shop(g, "grain")
	g.stock.spirit = 300
	var rice: int = g.stock.rice
	var cost := Mart.ask(g, s, "rice")
	for t: String in MartLore.TEMPERS:
		s.temper = t
		ok(Mart.ask(g, s, "rice") > Mart.bid(g, s, "rice"), "%s: they buy for less than they sell" % t)
	s.temper = "honest"
	ok(Mart.trade(g, s, "rice", true) and int(g.stock.rice) == rice + 20 and int(g.stock.spirit) == 300 - cost, "rice by the sack")
	ok(Mart.trade(g, s, "rice", false) and int(g.stock.rice) == rice and g.stock.spirit < 300, "there and back costs money")
	while Mart._count(g, s) > 0: Mart.trade(g, s, "rice", false)
	ok(Mart.lot_problem(g, s, "rice", false) != "", "not without end")
	g.time += Data.DAY
	ok(Mart.lot_problem(g, s, "rice", false) == "", "and again tomorrow")
	var pills := with_shop(g, "pill")
	for p: String in g.pills: g.pills[p] = 0
	g.pills.qi = 2
	ok(Mart.sell_pill(g, pills, "qi") and g.pills.qi == 1, "they take our pills")
	ok(not Mart.sell_pill(g, pills, "heal"), "those we have")
	var it := Items.make(g, "weapon", "sword", 3)
	g.vault.append(it)
	g.mart.shops = []
	var plain := Items.sale(g, it)
	with_shop(g, "smith")
	ok(Items.sale(g, it) > plain, "with a weapon shop, gear fetches more")

func test_people_go_shopping() -> void:
	var g := street()
	for k: String in ["tea", "book", "grain"]: with_shop(g, k)
	g.time = 480 * 9 + 20 * 13
	var d: Dictionary = {}
	for o: Dictionary in g.disciples: if (int(o.id) + Mart.today(g)) % 3 == 0 and not Myself.is_me(o): d = o
	d.purse = 10.0
	d.mission = -1
	ok(Mart.calls(g, d), "somebody with a purse looks in")
	Mart.go(g, d)
	eq(d.task.kind, "browse", "they set out")
	ok(not Mart.calls(g, d), "once a day")
	var s := Mart.shop(g, d.task.shop)
	var had: float = s.purse
	Mart.visit(g, d, d.task)
	ok(d.purse == 9.0 and s.purse > had, "and leave something there")
	ok(d.moodlets.any(func(m: Dictionary) -> bool: return m.text == MartLore.TRADES[s.k].said), "it does them good")
	d.erase("shopped")
	d.purse = 0.0
	ok(not Mart.calls(g, d), "without money nobody goes")
	Mart._ours(g, func() -> void: Mart._comes(g))
	eq(g.mart.folk.size(), 1, "a customer comes up the road")
	ok(g.guests.is_empty(), "who is nobody's guest")
	for i in 4000: Mart.step(g)
	ok(g.mart.folk.is_empty(), "looks round and goes home")

func test_rumours() -> void:
	var g := street()
	ok(Mart.tip_problem(g) != "", "nobody to ask")
	var tea := with_shop(g, "tea", "them", -1, "nosy")
	g.stock.spirit = 50
	ok(Mart.ask_round(g) and g.mart.tips.size() == 1, "the tea house knows something")
	ok(Mart.tip_problem(g) != "", "once a day")
	ok(Mart._sure(tea) > 70, "a curious keeper hears a lot")
	var t: Dictionary = g.mart.tips[0]
	t.real = true
	g.market.news = []
	g.time = t.at
	Mart._tips(g)
	ok(g.market.news.size() == 1 and g.market.news[0].good == Market.NEWS[t.i][1], "it comes true")
	Mart.hear(g, 50, "Somebody")
	g.mart.tips[0].real = false
	g.time = g.mart.tips[0].at
	Mart._tips(g)
	ok(g.market.news.size() == 1 and g.mart.tips.is_empty(), "or it does not")
	# What they say is as true as they say it is.
	var yes := 0
	for i in 400:
		g.mart.tips = []
		g.market.news = []
		Mart.hear(g, 70, "Somebody")
		yes += int(g.mart.tips[0].real)
	ok(absi(yes - 280) < 40, "sure to 70 percent: %d of 400" % yes)

func test_great_houses() -> void:
	var g := street()
	g.stock.spirit = 200
	var o := {"id": 1, "house": "ox", "k": "sell", "res": "rice", "n": 40, "price": 9, "days": 5, "until": g.time + 999}
	g.mart.offers = [o]
	ok(Mart.shake(g, o) and g.mart.offers.is_empty() and g.mart.deals == [o], "a hand is shaken")
	g.stock.rice = 30
	ok(not Mart.deliver(g, o), "not enough")
	g.stock.rice = 60
	ok(Mart.deliver(g, o) and int(g.stock.rice) == 20 and g.mart.houses.ox > 0 and g.mart.houses.sail < 0, "delivered: one house is glad, another is not")
	var bad := {"id": 2, "house": "bell", "k": "sell", "res": "herbs", "n": 500, "price": 9, "days": 5, "until": g.time + 999}
	g.mart.offers = [bad]
	Mart.shake(g, bad)
	g.time = bad.due
	Mart._deals(g)
	ok(g.mart.houses.bell <= -18 and g.mart.deals.is_empty(), "a broken word is remembered")
	for lost: bool in [false, true]:
		var buy := {"id": 3, "house": "lamp", "k": "buy", "res": "ore", "n": 9, "price": 10, "days": 4, "until": g.time + 999}
		g.mart.offers = [buy]
		var had: int = g.stock.spirit
		Mart.shake(g, buy)
		eq(int(g.stock.spirit), had - 10, "paid beforehand")
		buy.lost = lost
		var ore: int = g.stock.ore
		g.time = buy.due
		Mart._deals(g)
		eq(int(g.stock.ore), ore if lost else ore + 9, "robbed" if lost else "and brought")
	for id: String in MartLore.HOUSES: ok(MartLore.HOUSES.has(MartLore.HOUSES[id].foe) and MartLore.HOUSES[id].brings.all(func(k: String) -> bool: return MartLore.TRADES.has(k)), "%s knows its rival and its trades" % id)

func test_under_the_hammer() -> void:
	var g := street()
	g.mart.custom = 60.0
	g.vault = [Items.make(g, "weapon", "sword", 3)]
	var it: Dictionary = g.vault[0]
	ok(Mart.begin_sale(g, it) and Mart.sale_problem(g) != "", "one sale, and then not for a while")
	eq(Events.view(g).options.size(), 3, "sell, hold out or take it back")
	var bid: int = g.event.bid
	var calls := 0
	while g.event and not g.event.cold and calls < 30:
		Events.choose(g, 1)
		calls += 1
	ok(g.event.cold and g.event.bid < bid * 9, "who holds out long enough stands alone")
	bid = g.event.bid
	var had: float = g.market.book.get("Under the hammer", 0.0)
	Events.choose(g, 0)
	ok(g.vault.is_empty() and g.event.is_empty(), "sold")
	ok(absf(g.market.book["Under the hammer"] - had - (bid)) < 0.01, "for the last bid")
	# Selling at the first bid is a little better than the pedlar, and holding out twice is better on average.
	var first := 0.0
	var twice := 0.0
	for i in 300:
		var x := Items.make(g, "weapon", "sword", 3)
		g.vault = [x]
		g.mart.sale_day = 0
		Mart.begin_sale(g, x)
		first += g.event.bid
		for j in 2: if not g.event.cold: Events.choose(g, 1)
		twice += g.event.bid
		g.event = {}
	ok(twice > first and twice < first * 1.5, "patience pays, a little: %d and %d" % [first / 300, twice / 300])

func test_the_market_without_lamps() -> void:
	var g := street()
	g.mart.custom = 60.0
	g.stock.spirit = 9999
	for i in 60:
		g.event = {"id": "mart", "k": "night"}
		Events.choose(g, i % 3)
		ok(g.event.is_empty(), "bought in the dark")
	g.mart.watch = g.disciples[2].id
	g.mart.order = 40.0
	g.event = {"id": "mart", "k": "night"}
	Events.choose(g, 3)
	ok(g.mart.order > 50, "lanterns clear the street")
	g.stock.spirit = 0
	g.event = {"id": "mart", "k": "night"}
	eq(Events.view(g).options.map(func(o: Array) -> bool: return o[2]), [false, false, false, true, true], "without money one can only look")

func test_matters_of_the_street() -> void:
	for k: String in MartLore.MOMENTS:
		var m: Dictionary = MartLore.MOMENTS[k]
		eq(m.opts.size(), 3, "%s has three answers" % k)
		for i in 3:
			var g := street()
			g.stock.spirit = 500
			var s := with_shop(g, m.get("needs", ["tea"])[0], "them", -1, m.get("temper", ["honest"])[0])
			ok(not Mart.moment_problem(g, k, s), "%s can happen" % k)
			g.event = {"id": "mart", "k": "moment", "m": k, "shop": s.id}
			ok(not Events.view(g).options.any(func(o: Array) -> bool: return str(o[1]) == ""), "%s says what comes of it" % k)
			if not Events.view(g).options[i][2]:
				eq(Events.view(g).options[i][1], "No bed is free", "%s: only a bed may be missing" % k)
				continue
			Events.choose(g, i)
			ok(g.event.is_empty() and g.log[-1].text.contains(m.title), "%s, answer %d" % [k, i])
	var g := street()
	var s := with_shop(g, "tea")
	g.event = {"id": "mart", "k": "moment", "m": "fire", "shop": s.id}
	Tray.begin(g)
	eq(Tray.kind(g), "home", "it can wait on the desk")
	Mart.close(g, s, "gone")
	eq(Events.view(g).options.size(), 1, "time settles it")
	Events.choose(g, 0)
	ok(g.event.is_empty(), "and it is over")

func test_peace_of_the_street() -> void:
	var g := street()
	for k: String in ["tea", "book", "pawn"]: with_shop(g, k, "them", -1, "sharp")
	var bare := Mart.calm_at(g)
	var d: Dictionary = g.disciples[2]
	d.skills.combat = 15.0
	g.mart.watch = d.id
	ok(Mart.calm_at(g) > bare + 20, "somebody strong keeps the peace")
	for i in 40: Mart._peace(g, 20)
	ok(g.mart.order > bare, "after a while")
	for v: float in [90.0, 60.0, 40.0, 10.0]: ok(Mart.order_text(v) != "", "there is a word for it")
	Person.remove(g, d, true)
	ok(Mart.watcher(g).is_empty(), "and nobody does once they are gone")

func test_a_street_through_a_save() -> void:
	var g := street()
	for k: String in ["tea", "smith", "pawn"]: with_shop(g, k)
	Mart.ask_round(g)
	Mart._ours(g, func() -> void:
		Mart._offer(g)
		Mart._comes(g))
	SaveGame.store(g, "user://street.save")
	var b: Dictionary = SaveGame.load_game("user://street.save")
	Sim.upgrade(b)
	eq(b.mart.shops.map(func(s: Dictionary) -> Array: return [s.id, s.k, s.pos, s.stock.size()]), g.mart.shops.map(func(s: Dictionary) -> Array: return [s.id, s.k, s.pos, s.stock.size()]), "the shops are still there")
	eq(b.mart.offers.size(), g.mart.offers.size(), "and the offers")
	for i in 960: Sim.step(b)
	ok(b.time > g.time, "and life goes on")

func test_the_street_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for x: Array in MartLore.GRADES + MartLore.RENT: said[x[0]] = true
	for x: Array in MartLore.REGARD: said[x[1]] = true
	for x: Dictionary in MartLore.TRADES.values(): for k: String in ["name", "does", "said"]: said[x[k]] = true
	for x: Dictionary in MartLore.TEMPERS.values() + MartLore.HOUSES.values(): for k: String in ["name", "text"]: said[x[k]] = true
	for v: float in [90.0, 60.0, 40.0, 10.0]: said[Mart.order_text(v)] = true
	var g := street(288)
	g.stock.spirit = 900
	var look := func() -> void:
		var v := Events.view(g)
		for x: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[x] = true
	var heard := func() -> void:
		for l: Dictionary in g.log.slice(-12): said[l.text] = true
		for x: Array in g.mart.log: said[x[1]] = true
	for k: String in MartLore.TRADES:
		var s := with_shop(g, k, ["them", "sect", "ours", "ox"][g.mart.shops.size() % 4], g.disciples[3].id)
		said[Mart.owner_text(g, s)] = true
		for x: Array in Mart.draws(g, s): said[x[0]] = true
		for o: Dictionary in s.stock:
			said[Mart.good_text(g, o)] = true
			if o.k != "item": said[Mart.good_name(o)] = true
		heard.call()
	for v: float in [0.5, 1.3]:
		g.mart.shops[0].luck = v
		for x: Array in Mart.draws(g, g.mart.shops[0]): said[x[0]] = true
	said[Mart.help_problem(g, g.mart.shops[0])] = true
	said["Help them over the week, for 6"] = true
	g.mart.order = 90.0
	for x: Array in Mart.why(g): said[x[0]] = true
	g.mart.order = 10.0
	g.wars = [{"a": "iron", "b": "reed"}]
	g.raid_warned = true
	for x: Array in Mart.why(g): said[x[0]] = true
	g.raid_warned = false
	for k: String in MartLore.MOMENTS: for i in 3: for again in 4:
		var s := with_shop(g, "tea")
		g.event = {"id": "mart", "k": "moment", "m": k, "shop": s.id}
		look.call()
		Events.choose(g, i)
		g.event = {}
		said[g.log[-1].text] = true
		g.mart.shops.erase(s)
	g.mart.watch = g.disciples[4].id
	for i in 5: for again in 9:
		g.event = {"id": "mart", "k": "night"}
		look.call()
		Events.choose(g, i)
		heard.call()
	g.mart.custom = 90.0
	for i in 3: for again in 5:
		var it := Items.make(g, "weapon", "sword", 3)
		g.vault = [it]
		g.mart.sale_day = 0
		Mart.begin_sale(g, it)
		look.call()
		Events.choose(g, i)
		if g.event: look.call()
		g.event = {}
		heard.call()
	for i in Market.NEWS.size():
		var t := {"i": i, "sure": 70, "real": i % 2 == 0, "by": "Xinghe", "at": g.time}
		g.mart.tips = [t]
		g.market.news = []
		said[Mart.tip_text(g, t)] = true
		Mart._tips(g)
		heard.call()
	for id: String in MartLore.HOUSES: for k: String in ["sell", "buy"]: for lost: bool in [true, false]:
		var res: String = MartLore.HOUSES[id].res[int(lost)]
		g.mart.deals = [{"id": 1, "house": id, "k": k, "res": res, "n": 500 if lost else 10, "price": 9, "days": 5, "due": g.time, "lost": lost}]
		g.stock[res] = 100
		Mart._deals(g)
		heard.call()
	var last: Dictionary = g.mart.shops[0]
	last.low = 9
	last.purse = -90.0
	g.mart.shops[4].purse = 90.0
	for i in 9:
		g.mart.order = 0.0
		Mart._day(g)
		heard.call()
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(t == "" or not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- roads of silver ---

func traders(s := 29) -> Dictionary:
	var g := village(s)
	g.goal = 8
	g.fame = 60
	g.stock.spirit = 200
	for x: Dictionary in Trade.towns(g): x.known = true
	return g

## Two towns that will have us, the first cheap for `k` and the second dear.
func two_towns(g: Dictionary, k: String) -> Array:
	var all: Array = Trade.towns(g).filter(func(s: Dictionary) -> bool: return Trade.can_stop(g, s) and s.kind == "village")
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Trade.rate(g, a, k) < Trade.rate(g, b, k))
	for s: Dictionary in [all[0], all[-1]]: Trade.see(g, s)
	return [all[0], all[-1]]

func test_towns_have_stores() -> void:
	var g := traders()
	var s: Dictionary = Trade.towns(g)[0]
	for k: String in Market.GOODS: ok(absf(Trade.rate(g, s, k) - Market.tastes(s).get(k, 1.0)) < 0.01, "%s: in an ordinary week as always" % k)
	var was := Trade.price(g, s, "rice")
	Trade.push(g, s, "rice", 6)
	ok(Trade.price(g, s, "rice") < was, "six loads of rice make it cheaper")
	Trade.push(g, s, "rice", -12)
	ok(Trade.price(g, s, "rice") > was, "and without them it is dear")
	for i in 60: Trade.push(g, s, "rice", -9)
	ok(Trade.rate(g, s, "rice") <= 4.0 and Trade.wants(g, s) == ["rice"], "there is an end to it, and they want rice")
	Trade._ours(g, func() -> void: for i in 60: Trade._day(g))
	ok(Trade.of(g, s).has.rice > 0.25, "in time they help themselves")
	s.hurt = g.time + 9999
	ok(Trade.aim(g, s, "rice") < 1.0, "beasts in the fields are bad for the stores")
	var world: int = g.rng
	Trade.daily(g)
	eq(g.rng, world, "trade throws its own dice")

func test_word_from_other_towns() -> void:
	var g := traders()
	g.trade.seen = {}
	var s: Dictionary = Trade.towns(g)[3]
	eq(Trade.guess(g, s, "ore"), -1.0, "nobody has said anything")
	eq(Trade.age(g, s), -1, "no word at all")
	Trade.see(g, s)
	var said := Trade.guess(g, s, "ore")
	Trade.push(g, s, "ore", 9)
	g.time += 3 * Data.DAY
	ok(is_equal_approx(Trade.guess(g, s, "ore"), said) and Trade.price(g, s, "ore") < said, "what one knows grows old")
	eq(Trade.age(g, s), 3, "three days old")
	two_towns(g, "wood")
	ok(Trade.best_runs(g, 9).any(func(x: Array) -> bool: return x[3] > 0.3), "somewhere it is worth the way")

func test_a_caravan_goes_round() -> void:
	var g := traders()
	var at := two_towns(g, "wood")
	Trade.push(g, at[0], "wood", 8)
	Trade.push(g, at[1], "wood", -5)
	for s: Dictionary in at: Trade.see(g, s)
	var who := [g.disciples[1].id, g.disciples[2].id]
	ok(Trade.problem(g, [], [at[0].id], 20) != "" and Trade.problem(g, who, [], 20) != "" and Trade.problem(g, who, [at[0].id], 9999) != "", "not without people, a way and a purse")
	for d: Dictionary in g.disciples: d.hp = Person.max_hp(d)
	var l := Trade.make(g, who, [at[0].id, at[1].id], 60, false, false)
	var had: int = g.stock.spirit
	var people: int = g.disciples.size()
	ok(Trade.set_out(g, l) and g.stock.spirit == had - 60 and g.disciples.size() == people - 2, "off they go with sixty stones")
	var t := Region.trip(g, l.trip)
	ok(Afoot.trip_ends(g, t)[0] == Region.HOME, "from our own gate")
	g.trade.last = g.time  # nothing happens on this road
	var dear := Trade.price(g, at[1], "wood")
	g.time = t.at
	Trade.stop(g, t, at[0])
	ok(t.cargo.get("wood", 0) > 0 and t.purse < 60, "wood where it is cheap")
	eq(t.site, at[1].id, "then on to the next")
	ok(Afoot.trip_ends(g, t)[0] == Lands.spot(g, at[0].id), "from there and not from home")
	var n: int = t.cargo.wood
	t.at = g.time
	Trade.stop(g, t, at[1])
	ok(t.cargo.get("wood", 0) < n and Trade.price(g, at[1], "wood") < dear, "sold where it is dear, and there it is dear no more")
	eq(t.stage, "back", "and home")
	Region._home(g, t)
	ok(l.trip == -1 and l.runs == 1 and l.book.size() == 2 and g.disciples.size() == people, "everybody is back, with a book")
	ok(g.stock.spirit > had - 60, "and the purse too")
	ok(Trade.name_in(g, at[0]) > 0, "they have seen us there")

func test_a_caravan_by_itself() -> void:
	var g := traders()
	var at := two_towns(g, "herbs")
	for k: String in Market.GOODS: g.stock[k] = 400
	var l := Trade.make(g, [g.disciples[1].id], [at[1].id], 0, true, true)
	var herbs: int = g.stock.herbs
	ok(Trade.set_out(g, l), "goods are as good as silver")
	var t := Region.trip(g, l.trip)
	ok(t.cargo.size() > 0 and Trade.lots(t) <= Trade.room(t.ride, 1), "as much as one can carry")
	ok(t.cargo.get("herbs", 0) == herbs - int(g.stock.herbs), "out of our own stores")
	Region.recall(g, t.id)
	eq(t.stage, "back", "they can be called back")
	g.time = t.at
	Region._home(g, t)
	eq(int(g.stock.herbs), herbs, "with everything")
	g.time += 2 * Data.DAY
	Trade.daily(g)
	ok(l.trip >= 0, "and set out again by themselves")

func test_robbers_and_the_road() -> void:
	var lost := 0
	for i in 60:
		var g := traders()
		g.trade.rng = 977 * i + 5
		var at := two_towns(g, "ore")
		var l := Trade.make(g, [g.disciples[1].id], [at[0].id], 90, false, false)
		Trade.set_out(g, l)
		var t := Region.trip(g, l.trip)
		t.cargo = {"ore": 60}
		g.disciples[0].hp = 9
		var hp: float = t.party[0].hp
		Trade._ours(g, func() -> void: Trade._robbers(g, t, at[0]))
		if t.cargo.get("ore", 0) < 60:
			lost += 1
			ok(t.purse < 90 and t.party[0].hp < hp, "they take from the purse as well")
	ok(lost > 0 and lost < 30, "now and then: %d of 60" % lost)
	for k: String in TradeLore.MOMENTS: for i in 3:
		var g := traders()
		var at := two_towns(g, "ore")
		var l := Trade.make(g, [g.disciples[1].id], [at[0].id], 40, false, false)
		Trade.set_out(g, l)
		var t := Region.trip(g, l.trip)
		t.cargo = {"ore": 30}
		g.event = {"id": "trade", "cart": t.id, "m": k, "who": t.party[0].id, "house": "ox"}
		eq(Events.view(g).options.size(), 3, "%s has three answers" % k)
		Tray.begin(g)
		eq(Tray.kind(g), "home", "it can wait")
		Events.choose(g, i)
		ok(g.event.is_empty() and t.at > g.time and t.purse >= 0, "%s, answer %d" % [k, i])
		g.event = {"id": "trade", "cart": 9999, "m": k, "who": 1, "house": "ox"}
		eq(Events.view(g).options.size(), 1, "too late is too late")
		Events.choose(g, 0)
		ok(g.event.is_empty(), "and over")

func test_rice_for_those_without() -> void:
	var g := traders()
	var at := two_towns(g, "rice")
	var s: Dictionary = at[1]
	for i in 20: Trade.push(g, s, "rice", -9)
	Trade.see(g, s)
	g.stock.rice = 900
	var l := Trade.make(g, [g.disciples[1].id, g.disciples[2].id], [s.id], 0, true, false)
	Trade.set_out(g, l)
	var t := Region.trip(g, l.trip)
	t.cargo = {"rice": 60}
	var fame: float = g.fame
	var name := Trade.name_in(g, s)
	g.trade.last = g.time
	g.trade.rng = 5
	Trade.stop(g, t, s)
	ok(g.fame > fame and Trade.name_in(g, s) > name + 6 and g.trade.fed == 1, "they will not forget it")

func test_a_house_in_another_town() -> void:
	var g := traders()
	g.stock.wood = 300
	var s: Dictionary = two_towns(g, "rice")[0]
	ok(not Trade.open_branch(g, s), "not among strangers")
	Trade.of(g, s).name = 20.0
	ok(Trade.open_branch(g, s) and Trade.branches(g) == [s], "a house of our own")
	eq(Trade.due(g, s), 0.0, "that pays no dues")
	Trade.see(g, s)
	var b: Dictionary = Trade.of(g, s).branch
	b.till = 30.0
	Trade.of(g, s).has.wood = 2.5
	Trade._ours(g, func() -> void: Trade._branch(g, s))
	ok(b.has.get("wood", 0) == 1 and Trade.of(g, s).has.wood < 2.5, "it buys what lies about")
	Trade.of(g, s).has.wood = 0.3
	Trade._ours(g, func() -> void: Trade._branch(g, s))
	ok(b.has.wood == 0 and Trade.of(g, s).has.wood > 0.3, "and sells when it is wanted")
	var home := 0.0
	for i in 40:
		g.time += Data.DAY
		Trade._ours(g, func() -> void: Trade._day(g))
	ok(g.market.book.get("Houses in other towns", 0.0) > 5, "every five days something comes home")
	eq(Trade.age(g, s), 0, "with today's prices")
	Trade.close_branch(g, s)
	ok(Trade.branches(g).is_empty() and home == 0.0, "and it can be closed")

func test_carts_of_others() -> void:
	var g := traders()
	g.goal = 9
	var all := Trade.towns(g)
	Trade.push(g, all[0], "hide", 20)
	Trade.push(g, all[1], "hide", -20)
	var x: Array = []
	Trade._ours(g, func() -> void: x.append_array(Trade.errand(g, [all[0], all[1]])))
	eq([x[0].id, x[1].id, x[2]], [all[0].id, all[1].id, "hide"], "from plenty to want")
	var had: float = Trade.of(g, all[1]).has.hide
	var m := Afoot.add(g, "cart", all[0].id, all[1].id, {"goods": {"hide": 8}, "house": "ox"})
	ok(Afoot.name_of(g, m).contains(MartLore.HOUSES.ox.name), "a cart of a great house")
	Afoot._arrive(g, m)
	ok(Trade.of(g, all[1]).has.hide > had, "what it brings is there")

func test_trade_through_a_save() -> void:
	var g := traders()
	var at := two_towns(g, "wood")
	var l := Trade.make(g, [g.disciples[1].id], [at[0].id, at[1].id], 40, true, true)
	Trade.set_out(g, l)
	SaveGame.store(g, "user://trade.save")
	var b: Dictionary = SaveGame.load_game("user://trade.save")
	Sim.upgrade(b)
	eq([b.trade.lines.size(), b.trade.lines[0].trip, b.region.trips.size()], [1, l.trip, g.region.trips.size()], "still on the road")
	for i in 480 * 4:
		if b.event: b.event = {}
		Sim.step(b)
	ok(b.trade.runs + b.trade.seen.size() > 0, "and it goes on")
	b.erase("trade")
	Sim.upgrade(b)
	Trade.daily(b)
	ok(b.trade.lines.is_empty(), "an older save starts without")
	for t: Dictionary in b.region.trips: if t.aim == "line":
		t.at = b.time
		Trade.stop(b, t, Region.site(b, t.site))
		eq(t.stage, "back", "a caravan nobody remembers goes home")

func test_trade_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for x: Array in TradeLore.NAME: said[x[1]] = true
	for m: Dictionary in TradeLore.MOMENTS.values(): for o: Array in m.opts:
		for x: Dictionary in ([o[1], o[4]] if o.size() == 6 else [o[1]]): said[Trade.fx_text(x)] = true
	var g := traders(291)
	var heard := func() -> void:
		for l: Dictionary in g.log.slice(-8): said[l.text] = true
		for x: Array in g.trade.log: said[x[1]] = true
	var at := two_towns(g, "rice")
	for k: String in TradeLore.MOMENTS: for i in 3: for again in 3:
		var goer: Dictionary = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and Region.can_go(d) == "")[0]
		var l := Trade.make(g, [goer.id], [at[0].id, at[1].id], 0, false, false)
		g.stock.spirit = 500
		l.purse = 60
		Trade.set_out(g, l)
		var t := Region.trip(g, l.trip)
		t.cargo = {"ore": 60}
		if again == 0:
			for j in 20: Trade.push(g, at[0], "ore", -9)
		Trade.stop(g, t, at[0])
		Trade._ours(g, func() -> void: for j in 5: Trade._robbers(g, t, at[1]))
		g.event = {"id": "trade", "cart": t.id, "m": k, "who": t.party[0].id, "house": "ox"}
		var v := Events.view(g)
		for x: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[x] = true
		Events.choose(g, i)
		Region._home(g, t)
		heard.call()
		for d: Dictionary in g.disciples:
			d.hp = Person.max_hp(d)
			for m: Dictionary in d.get("mem", []): said[m.text] = true
		g.event = {}
	g.stock.wood = 200
	Trade.of(g, at[0]).name = 50.0
	Trade.open_branch(g, at[0])
	Trade.of(g, at[0]).branch.till = 90.0
	Trade.close_branch(g, at[1])
	heard.call()
	Trade.of(g, at[1]).has.rice = 0.46
	at[1].hurt = g.time + 9999
	Trade.of(g, at[1]).luck.rice = 0.25
	for i in 4: Trade._ours(g, func() -> void: Trade._day(g))
	Trade.close_branch(g, at[0])
	heard.call()
	for id: String in MartLore.HOUSES: said[Afoot.name_of(g, {"kind": "cart", "sect": "", "house": id})] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(t == "" or not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- a hundred crafts ---

## A sect with one workshop for `k`, full stores, and somebody with `rounds` of practice.
func crafting(k: String, rounds := 0.0, s := 30) -> Dictionary:
	var g := village(s)
	g.goal = 8
	for res: String in g.stock: g.stock[res] = 600
	var r := near(g, "workshop")
	r.ware = k
	if rounds: g.disciples[1].hand = {k: rounds}
	return g

func workshop(g: Dictionary) -> Dictionary: return Wares.shops(g)[0]

func test_a_workshop_works() -> void:
	for k: String in WareLore.LIST:
		var g := crafting(k)
		var d: Dictionary = g.disciples[1]
		var r := workshop(g)
		eq(Wares.problem(g, r), "", "%s: there is something to do" % k)
		var before: Dictionary = g.stock.duplicate()
		var world: int = g.rng
		Wares._ours(g, func() -> void: Wares.finish(g, d, r, k))
		eq(g.rng, world, "crafts throw their own dice")
		eq(Wares.count(g, k), WareLore.LIST[k].out, "%s: as many as promised" % k)
		for res: String in WareLore.LIST[k]["in"]: eq(before[res] - g.stock[res], WareLore.LIST[k]["in"][res], "out of our own stores")
		ok(Wares.rounds(d, k) >= 1, "and the hand remembers it")
		for res: String in WareLore.LIST[k]["in"]: g.stock[res] = 1
		ok(Wares.problem(g, r) != "" and Wares.task(g, d).is_empty(), "nothing comes from nothing")
	var g := crafting("tea")
	g.wares.most.tea = 4
	Wares._ours(g, func() -> void: Wares.finish(g, g.disciples[1], workshop(g), "tea"))
	ok(Wares.problem(g, workshop(g)) != "", "enough is enough")
	var h := crafting("wine")
	workshop(h).erase("ware")
	h.stock.stone = 9000
	h.stock.wood = 9000
	ok(Wares.ware(h, workshop(h)) in ["china", "paper"], "it begins with what there is most of")

func test_people_at_the_bench() -> void:
	var g := crafting("tools")
	var r := workshop(g)
	for i in [1, 2]: ok(Wares.seat(g, g.disciples[i], r), "a bench of their own")
	ok(not Wares.seat(g, g.disciples[3], r), "and no third one")
	ok(Wares.task(g, g.disciples[3]).is_empty() and not Wares.task(g, g.disciples[1]).is_empty(), "a bench belongs to somebody")
	g.time = 9 * Data.DAY + 8 * Data.HOUR
	for d: Dictionary in g.disciples:
		d.food = 100
		d.rest = 100
		d.task = {}
	var seen := false
	for i in 480:
		if g.event: g.event = {}
		Sim.step(g)
		if g.disciples.any(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "make"): seen = true
	ok(seen, "somebody sits down to work")
	for i in 480 * 2:
		if g.event: g.event = {}
		Sim.step(g)
	ok(g.wares.made > 0, "and things get made: %d" % g.wares.made)
	ok(Brain.describe({"downed": false, "task": {"kind": "make", "path": []}}, g) != "", "one can say what they do")
	Sim.demolish(g, r.id)
	eq(Wares.bench(g, g.disciples[1]), -1, "without a workshop there is no bench")

func test_hands_and_teachers() -> void:
	var g := crafting("china", 60)
	var r := workshop(g)
	var good: Dictionary = g.disciples[1]
	var young: Dictionary = g.disciples[2]
	eq([Wares.rank(good, "china"), Wares.rank(young, "china")], [3, 0], "a master and a beginner")
	ok(Wares.aim(g, good, r, "china") > Wares.aim(g, young, r, "china") + 1.5, "one sees the difference")
	Wares.seat(g, good, r)
	eq(Wares.teacher(g, young, r, "china").id, good.id, "one learns from whoever sits there")
	Wares._ours(g, func() -> void: Wares.finish(g, young, r, "china"))
	var with: float = Wares.rounds(young, "china")
	Wares.seat(g, good, r)
	young.hand = {}
	Wares._ours(g, func() -> void: Wares.finish(g, young, r, "china"))
	ok(with > Wares.rounds(young, "china") + 0.7, "and learns faster")
	var v := Wares.aim(g, good, r, "china")
	r.pace = 2
	ok(Wares.aim(g, good, r, "china") > v and Wares.work_of(g, r) > WareLore.LIST.china.work, "care takes time")
	r.pace = 0
	ok(Wares.aim(g, good, r, "china") < v and Wares.work_of(g, r) < WareLore.LIST.china.work, "haste does not")
	for d: Dictionary in [good, young]:
		var sum := 0
		for x: int in Wares.odds(g, d, r, "china"): sum += x
		ok(absi(sum - 100) <= 2, "chances add up")
	var grand := {"skills": good.skills, "hand": {"china": 140.0}, "id": 999}
	r.pace = 1
	ok(Wares.odds(g, grand, r, "china")[4] in range(5, 45), "even a grandmaster seldom makes the best: %s" % str(Wares.odds(g, grand, r, "china")))

func test_our_seal() -> void:
	var g := crafting("silk")
	var plain := Wares.price(g, "silk", 2)
	for i in 40: Wares._spoken(g, "silk", 2)
	ok(g.wares.seal.silk > 8 and Wares.price(g, "silk", 2) > plain, "good work makes a name")
	eq(Wares.price(g, "silk", 1), WareLore.LIST.silk.base * Wares.mood_of(g, "silk"), "what has no seal is worth what it is")
	var v: float = g.wares.seal.silk
	g.wares.mark = 0
	for i in 6: Wares._spoken(g, "silk", 0)
	ok(g.wares.seal.silk < v - 5, "poor work under the seal ruins it")
	g.wares.seal.silk = 99.0
	Wares.seal(g, "silk", 500)
	eq(g.wares.seal.silk, 100.0, "there is an end to fame")
	g.wares.mode = {"up": "silk", "down": "tea", "until": g.time + 999}
	ok(Wares.price(g, "silk", 1) > WareLore.LIST.silk.base and Wares.price(g, "tea", 1) < WareLore.LIST.tea.base, "and fashions")

func test_wares_for_ourselves() -> void:
	for k: String in WareLore.LIST:
		var g := crafting(k)
		g.wares.have[k] = [0, 0, 20, 0, 0]
		g.wares.use[k] = true
		for d: Dictionary in g.disciples:
			d.rest = 40
			d.food = 40
			d.demon = 20.0
		var d: Dictionary = g.disciples[1]
		var was := [d.rest, d.food, d.demon, d.moods.size() if d.has("moods") else 0, Person.work_speed(d, "build"), g.fame, d.skills.lore]
		var fame: float = g.fame
		Wares._household(g)
		eq(Wares.count(g, k), 20 - Wares.need(g), "%s: a little every day" % k)
		var now := {"tea": d.rest > was[0], "china": d.food > was[1], "incense": d.demon < was[2], "tools": Person.work_speed(d, "build") > was[4], "silk": g.fame > fame}
		if now.has(k): ok(now[k], "%s does something for us" % k)
	var g := crafting("tools")
	g.disciples[1].kit = 0.1
	Wares._household(g)
	ok(not g.disciples[1].has("kit"), "tools wear out")

func test_selling_wares() -> void:
	var g := crafting("wine")
	g.wares.have.wine = [3, 6, 6, 2, 1]
	var had: float = g.stock.spirit + g.market.small
	Wares._ours(g, func() -> void: Wares._street(g))
	ok(g.stock.spirit + g.market.small > had and Wares.count(g, "wine") < 18, "somebody stands at the gate with a basket")
	eq(Wares.count(g, "wine", 3), 3, "but not for the best jars")
	g.wares.sell = false
	var n := Wares.count(g, "wine")
	Wares._ours(g, func() -> void: Wares._street(g))
	eq(Wares.count(g, "wine"), n, "unless we would rather keep them")
	# What we have promised is not sold.
	g.wares.orders = [{"id": 1, "k": "wine", "q": 2, "n": 5, "pay": 30, "site": Trade.towns(g)[0].id, "why": 0, "until": g.time + 5 * Data.DAY, "taken": true}]
	var free := 0
	for x: Array in Wares.spare(g): if x[1] >= 2: free += x[2]
	ok(Wares.count(g, "wine", 2) - free >= 5, "a promise stays on the shelf")

func test_a_shop_sells_our_wares() -> void:
	var g := street(301)
	for x: Dictionary in g.mart.shops.duplicate(): g.mart.shops.erase(x)
	with_shop(g, "tea", "sect", -1, "honest")
	g.wares.have.tea = [0, 0, 30, 0, 0]
	g.wares.full = {}
	Wares._ours(g, func() -> void: Wares._street(g))
	var with := 30 - Wares.count(g, "tea")
	g.mart.shops.clear()
	g.wares.have.tea = [0, 0, 30, 0, 0]
	g.wares.full = {}
	Wares._ours(g, func() -> void: Wares._street(g))
	ok(with > 30 - Wares.count(g, "tea"), "our own tea house takes our own tea")

func test_orders_for_wares() -> void:
	var g := crafting("tea", 60)
	g.wares.have.tea = [0, 0, 1, 0, 0]
	for s: Dictionary in Trade.towns(g): s.known = true
	for i in 40: if g.wares.orders.is_empty(): Wares._ours(g, func() -> void: Wares._order(g))
	ok(g.wares.orders.size() > 0, "somebody wants something")
	var o: Dictionary = g.wares.orders[0]
	ok(o.pay > Wares.price(g, o.k, o.q) * o.n, "and pays more than the street")
	Wares.take_order(g, o)
	ok(not Wares.deliver(g, o), "not without the goods")
	g.wares.have[o.k][o.q] = o.n
	var had: int = g.stock.spirit
	ok(Wares.deliver(g, o) and g.stock.spirit > had and g.wares.seal[o.k] > 0, "sent off, paid, and talked about")
	var b := {"id": 77, "k": "tea", "q": 2, "n": 9, "pay": 30, "site": Trade.towns(g)[0].id, "why": 0, "until": g.time, "taken": true}
	g.wares.orders = [b]
	g.wares.seal.tea = 40.0
	g.wares.have.tea = [0, 0, 0, 0, 0]
	Wares._ours(g, func() -> void: Wares._order(g))
	ok(g.wares.seal.tea < 35 and not g.wares.orders.has(b), "a broken promise is remembered")

func test_wares_on_a_caravan() -> void:
	var g := traders(302)
	var at := two_towns(g, "wood")
	g.wares.have.china = [0, 0, 12, 0, 0]
	for k: String in Market.GOODS: g.stock[k] = 0
	g.stock.spirit = 0
	var goer := [g.disciples[1].id]
	eq(Trade.problem(g, goer, [at[0].id], 0), "", "porcelain is something to trade with")
	var l := Trade.make(g, goer, [at[0].id, at[1].id], 0, true, false)
	ok(Trade.set_out(g, l), "off it goes")
	var t := Region.trip(g, l.trip)
	var n := 0
	for id: String in t.wares: n += t.wares[id]
	ok(n > 0 and n <= Wares.PACK and n + Wares.count(g, "china") == 12, "on their backs: %d" % n)
	g.trade.last = g.time
	Trade.stop(g, t, at[0])
	Trade.stop(g, t, at[1])
	var left := 0
	for id: String in t.wares: left += t.wares[id]
	ok(left < n and g.wares.sold > 0, "sold where people like it")
	Region._home(g, t)
	eq(Wares.count(g, "china"), 12 - n + left, "and the rest comes home")
	ok(l.book.any(func(b: Dictionary) -> bool: return b.wares.size() > 0), "it stands in the book")
	var s: Dictionary = at[0]
	var one := Wares.price_at(g, s, "china", 2)
	Wares._fill(g, str(s.id), "china", 9)
	ok(Wares.price_at(g, s, "china", 2) < one, "nobody needs forty bowls")

func test_moments_in_the_workshop() -> void:
	for m: String in WareLore.MOMENTS: for i in 3: for luck in 3:
		var g := crafting("china", 25, 303)
		g.wares.rng = 991 * luck + i
		g.wares.have.china = [4, 4, 4, 0, 0]
		g.wares.seal.china = 30.0
		g.event = {"id": "ware", "m": m, "k": "china", "who": g.disciples[1].id}
		var v := Events.view(g)
		ok(v.options.size() == 3 and not "%s" in v.text, "%s has three answers" % m)
		Tray.begin(g)
		eq(Tray.kind(g), "home", "it can wait")
		Events.choose(g, i)
		ok(g.event.is_empty() and Wares.count(g, "china") >= 0 and g.wares.have.china.min() >= 0 and g.stock.spirit >= 0, "%s, answer %d" % [m, i])
	var g := crafting("china", 25)
	g.event = {"id": "ware", "m": "cup", "k": "china", "who": 99999}
	eq(Events.view(g).options.size(), 1, "whoever it was about is gone")
	Events.choose(g, 0)
	ok(g.event.is_empty(), "and over")
	g.stock.spirit = 0
	g.event = {"id": "ware", "m": "widow", "k": "china", "who": g.disciples[1].id}
	ok(not Events.view(g).options[0][2], "one cannot pay with nothing")
	Events.choose(g, 0)
	ok(not g.event.is_empty(), "so it stays open")

func test_the_fair_of_crafts() -> void:
	var won := 0
	for i in 30:
		var g := crafting("paper", 60, 304)
		g.wares.rng = 7919 * i + 3
		g.wares.have.paper = [0, 0, 0, 2, 0]
		g.wares.fair = -99999
		Wares._ours(g, func() -> void: Wares._moment(g))
		eq(g.event.get("m", ""), "fair", "the fair is on")
		eq(Events.view(g).options.size(), 3, "three ways to go about it")
		Events.choose(g, 0)
		eq(Wares.count(g, "paper"), 1, "the piece stays there")
		if g.wares.seal.paper > 8: won += 1
	ok(won > 4 and won < 27, "sometimes one wins: %d of 30" % won)
	var g := crafting("paper")
	g.wares.fair = -99999
	Wares._ours(g, func() -> void: Wares._moment(g))
	ok(g.event.get("m", "") != "fair", "nothing to show, nothing to win")

func test_pieces_and_secrets() -> void:
	var g := crafting("tools", 60)
	var d: Dictionary = g.disciples[1]
	g.wares.have.tools[4] = 2
	Wares._ours(g, func() -> void: for i in 2: Wares._piece(g, d, "tools"))
	eq(g.wares.pieces.size(), 2, "two pieces with names")
	var id: String = g.sects.keys().filter(func(o: String) -> bool: return Wares.give_problem(g, o) == "")[0]
	var rel: float = g.sects[id].rel
	ok(Wares.give_piece(g, g.wares.pieces[0], id) and g.sects[id].rel > rel, "a gift")
	var had: int = g.stock.spirit
	Wares.sell_piece(g, g.wares.pieces[0])
	ok(g.stock.spirit > had and g.wares.pieces.is_empty(), "and a sale")
	var v := Wares.price(g, "tools", 2) + Wares.aim(g, d, workshop(g), "tools")
	for i in 2: ok(Wares.find_secret(g, "tools", "Somebody"), "a secret")
	ok(not Wares.find_secret(g, "tools", "Somebody"), "there are only two")
	ok(Wares.price(g, "tools", 2) + Wares.aim(g, d, workshop(g), "tools") > v, "worth knowing")

func test_wares_through_a_save() -> void:
	var g := crafting("incense", 25)
	Wares.seat(g, g.disciples[1], workshop(g))
	g.wares.have.incense = [1, 2, 3, 0, 0]
	SaveGame.store(g, "user://wares.save")
	var b: Dictionary = SaveGame.load_game("user://wares.save")
	Sim.upgrade(b)
	eq([Wares.count(b, "incense"), Wares.rank(b.disciples[1], "incense"), Wares.at_bench(b, workshop(b)).size()], [6, 2, 1], "all still there")
	for i in 480 * 3:
		if b.event: b.event = {}
		Sim.step(b)
	b.erase("wares")
	Sim.upgrade(b)
	Wares.daily(b)
	eq(Wares.total(b), 0, "an older save starts without")
	# Caravans that were on the road before there were crafts.
	var o := traders(305)
	var at := two_towns(o, "wood")
	var l := Trade.make(o, [o.disciples[1].id], [at[0].id], 30, false, false)
	Trade.set_out(o, l)
	var t := Region.trip(o, l.trip)
	t.erase("wares")
	Trade.stop(o, t, at[0])
	Region._home(o, t)
	eq(l.runs, 1, "come home all the same")

func test_crafts_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for k: String in WareLore.LIST:
		var x: Dictionary = WareLore.LIST[k]
		for t: String in [x.name, x.use + ".", x.said, "%s workshop" % x.name, "Everybody wants %s now. Nobody wants to be seen with %s." % [x.name.to_lower(), "tea"]]: said[t] = true
		for o: Array in WareLore.SECRETS[k]:
			said["%s has found something out that nobody else knows: %s." % ["Shen Wuyi", Wares._low(o[0])]] = true
			for t: String in [o[0], o[3], "%s: %s" % [x.name, o[0]]]: said[t] = true
		for a: String in Wares.FIRST: said["%s %s" % [a, Wares.LAST[k]]] = true
	for x: Array in WareLore.QUALITY + WareLore.HANDS + WareLore.SHOW: said[x[0]] = true
	for x: Array in WareLore.WAYS: for t: String in [x[0], x[3] + "."]: said[t] = true
	for x: Array in WareLore.FAME: said[x[1]] = true
	for m: Dictionary in WareLore.MOMENTS.values(): for o: Array in m.opts: for x: Dictionary in ([o[1], o[4]] if o.size() == 6 else [o[1]]): said[Wares.fx_text(x, "china")] = true
	var g := crafting("china", 36, 306)
	for s: Dictionary in Trade.towns(g): s.known = true
	var d: Dictionary = g.disciples[1]
	for m: String in WareLore.MOMENTS.keys() + ["fair"]: for i in 3: for again in 3:
		g.stock.spirit = 300
		g.wares.secret.china = []
		g.wares.have.china = [3, 3, 3, 3, 0]
		g.event = {"id": "ware", "m": m, "k": "china", "who": d.id}
		var v := Events.view(g)
		for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[t] = true
		Events.choose(g, i)
		for l: Dictionary in g.log.slice(-4): said[l.text] = true
	d.hand.china = 13.5
	for i in 30: Wares.practise(g, d, "china", 3)
	g.wares.have.china[4] = 1
	Wares._piece(g, d, "china")
	Wares.give_piece(g, g.wares.pieces[0], g.sects.keys().filter(func(o: String) -> bool: return Wares.give_problem(g, o) == "")[0])
	for i in WareLore.ORDERS.size():
		var o := {"id": 77, "k": "china", "q": 2, "n": 3, "pay": 30, "site": Trade.towns(g)[i].id, "why": i, "until": g.time + i % 2 * 999, "taken": true}
		g.wares.orders = [o]
		said[Wares.order_text(g, o)] = true
		said["%d %s, %s or better, for %d spirit stones" % [o.n, Wares.ware_name(o.k).to_lower(), Wares.quality(o.q).to_lower(), o.pay]] = true
		g.wares.have.china = [0, 0, i, 0, 0]
		said[Wares.deliver_problem(g, o)] = true
		if not Wares.deliver(g, o): Wares._ours(g, func() -> void: Wares._order(g))
	g.wares.orders = []
	for i in 9: Wares._ours(g, func() -> void: Wares._order(g))
	g.wares.mode = {}
	Wares._ours(g, func() -> void: Wares._day(g))
	for l: Dictionary in g.log.slice(-20): said[l.text] = true
	for x: Array in g.wares.log: said[x[1]] = true
	for m: Dictionary in d.mem: said[m.text] = true
	for res: String in g.stock:
		g.stock[res] = 0
		said[Wares.problem(g, workshop(g))] = true
	said[WaresPage.pieces({"tea": 3, "china": 2})] = true
	for k: String in WareLore.LIST: said["%s make %d pieces, worth %.1f each when they are ordinary." % [WaresPage.cost(k), 4, 1.2]] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(t == "" or not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- silver and paper ---

## A sect with a market street, a spirit vault, and money in the chest.
func banking(s := 41) -> Dictionary:
	var g := street(s)
	near(g, "bank")
	g.stock.spirit = 400
	g.goal = 8
	for t: Dictionary in Trade.towns(g): t.known = true
	return g

func asking(k := "rogue", pledge := "oath", ref := "") -> Dictionary:
	return {"id": 90, "k": k, "ref": ref, "who": "Shen Wuyi", "why": 0, "sum": 20, "days": 8, "pledge": pledge, "of": 0 if pledge == "oath" else 6, "luck": 0, "until": 999999}

func test_our_notes() -> void:
	var g := banking()
	ok(Bank.open(g) and Bank.house(g).size() > 0, "a vault")
	var world: int = g.rng
	g.bank.trust = 60.0
	var had: int = g.stock.spirit
	for i in 12:
		g.event = {}
		g.bank.heat = 0.0
		Bank._ours(g, func() -> void: Bank._notes(g))
	eq(g.rng, world, "it throws its own dice")
	ok(g.bank.paper > 15 and g.bank.paper <= Bank.most(g), "people leave stones with us: %.0f" % g.bank.paper)
	ok(absf((g.stock.spirit - had) - g.bank.paper) < 8, "and every note has its stone in the chest")
	var full := Bank.aim(g)
	g.stock.spirit = 1
	ok(Bank.aim(g) < full - 20 and Bank.back(g) > 0.05, "nobody trusts an empty chest")
	var paper: float = g.bank.paper
	ok(not Bank._redeem(g, 9) and g.stock.spirit == 0 and g.bank.paper == paper - 1, "one cannot pay what one has not got")
	g.stock.spirit = 400
	ok(Bank._redeem(g, 9) and g.stock.spirit == 391, "stones for paper")
	Sim.demolish(g, Bank.house(g).id)
	for i in 30: Bank._ours(g, func() -> void: Bank._notes(g))
	ok(g.bank.paper < 1, "who closes the vault has to pay everybody")

func test_a_note_is_worth_our_strength() -> void:
	var g := banking()
	var was := Bank.aim(g)
	g.disciples[1].stage = Data.STAGES.size() - 2
	ok(Bank.aim(g) > was + 5, "the qi of the strongest is in it")
	eq(Bank.seems(g, asking()) % 10, 0, "without a keeper one guesses")
	g.disciples[2].job = {"id": "keeper", "pay": 5, "until": 999999}
	eq(Bank.seems(g, asking()), Bank.sure(g, asking()), "a keeper knows")

func test_lending() -> void:
	var g := banking()
	g.bank.trust = 80.0
	var town: Dictionary = Trade.towns(g)[0]
	var sect: String = g.sects.keys()[0]
	g.sects[sect].rel = 20
	for o: Dictionary in [asking(), asking("town", "wood", str(town.id)), asking("shop", "ore", str(g.mart.shops[0].id) if g.mart.shops else "0"), asking("sect", "herbs", sect)]:
		if o.k == "shop" and g.mart.shops.is_empty():
			with_shop(g, "tea")
			o.ref = str(g.mart.shops[0].id)
		var v := Bank.sure(g, o)
		ok(Bank.sure(g, o, 0) > v and Bank.sure(g, o, 2) < v, "%s: kind terms come back sooner" % o.k)
		var had: int = g.stock.spirit
		g.bank.asks = [o]
		ok(Bank.lend(g, o, 1, false) and g.stock.spirit == had - 20 and o.owe == 24, "%s: lent" % o.k)
		g.bank.paper = 0.0
		Bank._ours(g, func() -> void: Bank._paid(g, o))
		ok(g.stock.spirit >= had + 3 and g.bank.loans.is_empty(), "%s: and paid back" % o.k)
		g.bank.asks = [o]
		Bank.lend(g, o, 1, false)
		var stock: int = g.stock.get(o.pledge, 0)
		Bank._lost(g, o)
		ok(g.bank.mark if o.pledge == "oath" else g.stock[o.pledge] == stock + 6, "%s: the pledge is ours" % o.k)
		g.bank.asks = [o]
		Bank.lend(g, o, 1, false)
		Bank.forgive(g, o)
		ok(g.bank.loans.is_empty(), "%s: or it is let go" % o.k)
	var o := asking()
	g.bank.asks = [o]
	g.bank.paper = 0.0
	var had: int = g.stock.spirit
	ok(Bank.lend(g, o, 1, true) and g.stock.spirit == had and g.bank.paper == 20, "in notes it costs nothing today")
	o.due = g.time
	o.luck = -200
	Bank._ours(g, func() -> void: Bank._loans(g))
	Bank._ours(g, func() -> void: Bank._loans(g))
	if g.bank.loans: ok(o.more == 1 and o.owe > 24, "they ask for time once")
	g.bank.trust = 0.0
	g.bank.paper = 300.0
	var p := asking()
	g.bank.asks = [p]
	ok(Bank.lend_problem(g, p, true) != "" and not Bank.lend(g, p, 1, true), "there is an end to paper")

func test_owing_a_house() -> void:
	var g := banking()
	var had: int = g.stock.spirit
	ok(Bank.borrow(g, "ox", 30) and g.stock.spirit == had + 30 and not Bank.borrow(g, "ox", 10), "one debt to a house")
	var o := Bank.debt(g, "ox")
	ok(o.owe > 31 and o.owe < 45, "it costs something")
	var credit: float = g.bank.credit
	ok(Bank.repay(g, o) and g.bank.credit > credit, "who pays is trusted")
	Bank.borrow(g, "ox", 40)
	g.bank.veins.ox.ours = 10
	g.stock.spirit = 0
	g.stock.ore = 60
	Bank.debt(g, "ox").until = g.time
	Bank._owed(g)
	ok(g.bank.owed.is_empty() and g.bank.veins.ox.ours < 10 and g.bank.credit < credit, "they come and take what there is")
	for k: String in g.stock: ok(g.stock[k] >= 0, "but not more than there is: %s" % k)
	g.mart.houses.bell = -50
	ok(Bank.borrow_problem(g, "bell") != "", "nobody lends to an enemy")

func test_shares_in_a_vein() -> void:
	var g := banking()
	var had: int = g.stock.spirit
	ok(Bank.deal(g, "lamp", true) and g.bank.veins.lamp.ours == 10, "ten of them")
	ok(Bank.deal(g, "lamp", false) and g.stock.spirit < had and g.bank.veins.lamp.ours == 0, "buying and selling on one day only costs")
	ok(not Bank.deal(g, "lamp", false), "nothing to sell")
	g.stock.spirit = 9999
	for i in 9: Bank.deal(g, "lamp", true)
	eq(g.bank.veins.lamp.ours, Bank.OF, "there is an end to it")
	ok(Bank.seat(g, "lamp")[0] == 50 and Bank.pays(g, "lamp") > 3, "the first chair")
	eq(Bank.war_problem(g, "lamp"), "", "may begin a price war")
	Bank.begin_war(g, "lamp", "lamp")
	ok(Bank.pull(g, "ore").size() == 1 and Bank.war_odds(g, "lamp") > 50 and absi(Bank.war_odds(g, "lamp") + Bank.war_odds(g, "bell") - 100) < 2, "everything they sell is cheap")
	g.time = g.bank.war.until
	Bank._ours(g, func() -> void: Bank._war(g))
	ok(g.bank.war.is_empty(), "and it ends")
	for i in 200:
		g.time += Data.DAY
		Bank._ours(g, func() -> void: Bank._veins(g))
	for id: String in g.bank.veins: ok(Bank.share(g, id) > 0.5 and Bank.share(g, id) < 20, "%s keeps to reason: %.1f" % [id, Bank.share(g, id)])

func test_a_hoard() -> void:
	var g := banking()
	g.stock.spirit = 900
	var had := 900
	for i in 10: ok(Bank.hoard(g, "rice"), "load by load")
	ok(Bank.hoard_problem(g, "ore") != "", "one thing at a time")
	for i in 10: Bank.release(g)
	ok(g.stock.spirit < had and g.bank.hoard.is_empty(), "it brings nothing on the same day: %d" % g.stock.spirit)
	for i in 10: Bank.hoard(g, "rice")
	var calm := Market.aim(g, "rice")
	g.virtue = 0
	for i in 6: Bank._ours(g, func() -> void: Bank._hoard(g))
	ok(Market.aim(g, "rice") > calm and g.virtue < 0, "it gets dear, and people go hungry")
	var rice: int = g.stock.rice
	ok(Bank.fetch(g) and g.stock.rice > rice, "a load comes home")
	g.bank.hoard = {"res": "ore", "lots": 12, "paid": 0.0, "dear": 0.0, "by": "lamp", "since": g.time}
	g.stock.ore = 400
	ok(not Bank.release(g) and not Bank.hoard(g, "ore"), "that one is not ours")
	var n := 0
	while g.bank.hoard and n < 9:
		ok(Bank.flood(g), "we open our stores")
		n += 1
	eq(n, 4, "and it breaks")

func test_the_ebb() -> void:
	var g := banking()
	g.goal = 5
	g.bank.heat = 90.0
	g.bank.paper = 60.0
	g.bank.trust = 70.0
	Bank.borrow(g, "sail", 20)
	Bank.deal(g, "bell", true)
	var before := 0.0
	for id: String in g.bank.veins: before += Bank.share(g, id)
	var days := 0
	while not Bank.ebbing(g) and days < 90:
		g.time += Data.DAY
		g.event = {}
		Bank._ours(g, func() -> void: Bank._tide(g))
		days += 1
	ok(Bank.ebbing(g) and days >= 5, "it comes, after signs, in %d days" % days)
	var after := 0.0
	for id: String in g.bank.veins: after += Bank.share(g, id)
	ok(after < before * 0.75, "shares fall")
	ok(Bank.debt(g, "sail").is_empty() or Bank.debt(g, "sail").until <= g.time + 2 * Data.DAY, "debts are called in")
	ok(Bank.back(g) > 0.18 and Bank.borrow_problem(g, "ox") != "", "everybody wants stones")
	Bank._ours(g, func() -> void: Bank._moment(g))
	eq(g.event.get("m", ""), "queue", "and stands at the gate")
	Events.choose(g, 0)
	ok(g.bank.paper < 45, "they are paid")
	for i in 6:
		g.time += Data.DAY
		Bank._ours(g, func() -> void: Bank._tide(g))
	ok(not Bank.ebbing(g) and g.bank.heat < 20, "the tide comes back")

func test_an_escort_talisman() -> void:
	var g := traders(302)
	var at := two_towns(g, "wood")
	for t: Array in [["", 0], ["ox", 1]]:
		g.stock.spirit = 500
		var l := Trade.make(g, [g.disciples[1].id], [at[0].id], 60, false, false)
		l.cover = t[0]
		ok(Trade.set_out(g, l), "off")
		var trip := Region.trip(g, l.trip)
		ok(g.stock.spirit == 440 if not t[0] else g.stock.spirit < 440, "it costs something")
		var had: float = trip.purse
		trip.purse *= 0.6
		Bank.make_good(g, trip, had - trip.purse)
		ok(trip.purse > had * 0.85 if t[0] else trip.purse < had * 0.65, "the house makes it good")
		Bank.make_good(g, trip, 10)
		ok(trip.purse < had, "once")
		Region._home(g, trip)

func test_moments_at_the_vault() -> void:
	for m: String in BankLore.MOMENTS.keys() + ["war"]: for i in 3: for luck in 3:
		var g := banking(43)
		g.bank.rng = 991 * luck + i
		g.bank.paper = 40.0
		g.bank.trust = 30.0
		g.bank.mark = true
		g.bank.hoard = {"res": "rice", "lots": 9, "paid": 40.0, "dear": 0.0, "by": "", "since": g.time}
		g.event = {"id": "bank", "m": m, "house": "ox"}
		var v := Events.view(g)
		ok(v.options.size() == 3 and not "%s" in v.text, "%s has three answers" % m)
		ok(Tray.kind(g) != "", "it can wait")
		Events.choose(g, i)
		ok(g.event.is_empty() and g.stock.spirit >= 0 and g.bank.paper >= 0, "%s, answer %d" % [m, i])
	var g := banking()
	g.event = {"id": "bank", "m": "bowl"}
	eq(Events.view(g).options.size(), 1, "no hoard, no bowl")
	Events.choose(g, 0)
	ok(g.event.is_empty(), "over")

func test_the_vault_through_a_save() -> void:
	var g := banking()
	Bank.borrow(g, "ox", 20)
	Bank.deal(g, "ox", true)
	Bank.hoard(g, "wood")
	SaveGame.store(g, "user://bank.save")
	var b: Dictionary = SaveGame.load_game("user://bank.save")
	Sim.upgrade(b)
	eq([b.bank.owed.size(), b.bank.veins.ox.ours, b.bank.hoard.lots], [1, 10, 1], "all still there")
	for i in 480 * 4:
		if b.event: b.event = {}
		Sim.step(b)
	b.erase("bank")
	Sim.upgrade(b)
	Bank.daily(b)
	ok(b.bank.owed.is_empty(), "an older save starts without")

func test_the_vault_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for list: Array in [BankLore.TRUST, BankLore.CREDIT]: for x: Array in list: said[x[1]] = true
	for x: Array in BankLore.TERMS: for t: String in [x[0], x[4] + "."]: said[t] = true
	for x: Array in BankLore.PAYS: said[x[0]] = true
	for x: Array in BankLore.SEATS: for t: String in [x[1], "From %d shares: %s" % [x[0], x[2]]]: said[t] = true
	for x: Dictionary in BankLore.VEINS.values(): for t: String in [x.name, x.text]: said[t] = true
	for x: Array in BankLore.LUCK: for h: Dictionary in MartLore.HOUSES.values(): said[x[0] % h.name] = true
	for x: String in BankLore.OMENS: said[x + "."] = true
	for x: Dictionary in BankLore.ASKS.values(): for t: String in x.why: said[Items.cap(t) + "."] = true
	var g := banking()
	var read := func(e: Dictionary) -> void:
		g.event = e
		var v := Events.view(g)
		for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[t] = true
	for m: String in BankLore.MOMENTS.keys() + ["war"]: for i in 3: for again in 3:
		g.stock.spirit = 400
		g.bank.paper = 40.0
		g.bank.trust = 30.0
		g.bank.mark = true
		g.bank.war = {}
		g.bank.hoard = {"res": "rice", "lots": 9, "paid": 40.0, "dear": 0.0, "by": "", "since": g.time}
		read.call({"id": "bank", "m": m, "house": "ox"})
		Events.choose(g, i)
		for l: Dictionary in g.log.slice(-2): said[l.text] = true
	for by: String in ["", "lamp"]:
		g.bank.hoard = {"res": "ore", "lots": 12, "paid": 0.0, "dear": 0.2, "by": by, "since": g.time}
		for x: Array in Bank.pull(g, "ore"): said[x[0]] = true
	said[Bank.hoard_problem(g, "ore")] = true
	for o: Dictionary in [asking(), asking("town", "wood", str(Trade.towns(g)[0].id)), asking("sect", "herbs", g.sects.keys()[0])]:
		o.who = Trade.towns(g)[0].name if o.k == "town" else Sects.ALL[o.ref].name if o.k == "sect" else o.who
		g.stock.spirit = 400
		for x: Array in Bank.reasons(g, o, 2): said[x[0]] = true
		said["Pledge: %s" % Bank.pledge_text(o)] = true
		for how in 3:
			g.bank.asks = [o]
			Bank.lend(g, o, 1, false)
			match how:
				0: Bank._ours(g, func() -> void: Bank._paid(g, o))
				1: Bank._lost(g, o)
				2: Bank.forgive(g, o)
			for l: Dictionary in g.log.slice(-2): said[l.text] = true
	g.stock.spirit = 400
	Bank.borrow(g, "ox", 30)
	Bank.repay(g, Bank.debt(g, "ox"))
	Bank.borrow(g, "ox", 30)
	g.stock.spirit = 0
	Bank.debt(g, "ox").until = g.time
	Bank._owed(g)
	g.stock.spirit = 900
	Bank.make_good(g, {"cover": "ox", "purse": 0.0}, 12)
	for id: String in ["ox", "bell"]: for i in 5: Bank.deal(g, id, true)
	said[Bank.share_problem(g, "sail", false)] = true
	g.bank.hoard = {}
	g.bank.war = {}
	g.bank.heat = 99.0
	for i in 60:
		g.time += Data.DAY
		g.event = {}
		for t: Array in Bank.why(g): said[t[0]] = true
		said[Bank.heat_text(g)] = true
		if i % 9 == 0: Bank._ours(g, func() -> void: Bank._ruin(g))
		Bank._ours(g, func() -> void: Bank._day(g))
		for l: Dictionary in g.log.slice(-6): said[l.text] = true
		for x: Array in g.bank.log: said[x[1]] = true
	Bank.make_good(g, {"cover": "ox", "purse": 0.0}, 12)
	said["The talisman burned, but The Grey Ox carters pays nobody while the tide is out."] = true
	said["The Nine Bells has closed its doors. Its creditors opened them again the next day, with new people behind the counter. Our shares brought 12 spirit stones."] = true
	said["The Nine Bells came for what we owe, and carried it out of our stores: 10 wood."] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\\n", " / "), "  =>  ", zh.replace("\\n", " / "))
		ok(t == "" or not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- wealth into the Dao ---

func infused(k: String, q := 2, n := 1) -> Dictionary:
	var g := banking()
	near(g, "workshop")
	g.dao.have[k][q] = n
	return g

func points(list: Array, what: String) -> int:
	for x: Array in list: if x[0] == what: return x[1]
	return 0

func test_spirit_goods_are_made() -> void:
	for k: String in DaoLore.LING:
		var g := crafting(k, 20.0)
		var d: Dictionary = g.disciples[1]
		var r := workshop(g)
		d.stage = 2
		Wares._ours(g, func() -> void: Wares.finish(g, d, r, k))
		eq(Ling.count(g, k), 0, "%s: ordinary work stays ordinary" % k)
		r.ling = true
		eq(Ling.problem(g, r), "", "%s: it can be done" % k)
		var before: Dictionary = g.stock.duplicate()
		var world: int = g.rng
		Wares._ours(g, func() -> void: Wares.finish(g, d, r, k))
		eq(g.rng, world, "its own dice")
		eq(Ling.count(g, k), DaoLore.LING[k].out, "%s: as many as promised" % k)
		for res: String in DaoLore.LING[k]["in"]: eq(before[res] - g.stock[res], DaoLore.LING[k]["in"][res], "%s: paid in %s" % [k, res])
		d.stage = 0
		var had := Wares.count(g, k)
		Wares._ours(g, func() -> void: Wares.finish(g, d, r, k))
		eq(Ling.count(g, k), DaoLore.LING[k].out, "no Qi, no spirit goods")
		ok(Wares.count(g, k) > had, "but the round is not lost")
		d.stage = 2
		g.dao.have[k][1] = Ling.KEEP
		ok(Ling.problem(g, r) != "", "enough is enough")

func test_spirit_goods_help() -> void:
	var g := infused("incense")
	var d: Dictionary = g.disciples[1]
	d.stage = 3
	d.law = "tide"
	d.qi = Cultivation.need(d)
	g.virtue = 0
	eq(points(Cultivation.odds(g, d, false).why, "Soul calming incense"), 9, "incense at the breakthrough")
	g.dao.use.incense = false
	eq(points(Cultivation.odds(g, d, false).why, "Soul calming incense"), 0, "unless it is forbidden")
	g.dao.use.incense = true
	Cultivation.attempt(g, d, false)
	eq(Ling.count(g, "incense"), 0, "and it burns")
	g = infused("tea")
	d = g.disciples[1]
	for o: Dictionary in g.disciples: o.insight = 95.0
	d.stage = 2
	d.insight = 20.0
	d.toxin = 30.0
	Ling.share_out(g)
	eq(d.insight, 28.0, "tea finds whoever needs it")
	eq(d.toxin, 22.0, "and washes a little")
	g = infused("wine")
	d = g.disciples[1]
	for o: Dictionary in g.disciples: o.stage = 0
	d.stage = 2
	d.law = "tide"
	d.qi = 0.0
	d.demon = 0.0
	d.hp = 5.0
	Ling.share_out(g)
	ok(d.qi > 0 and d.hp > 5 and d.demon > 0, "wine warms, and wakes something")
	g = infused("china", 4, 3)
	eq(Ling.bottled(g, 1), 2, "a jade bottle keeps a pill")
	eq(Ling.bottled(g, 3), 3, "but it does no wonders")
	eq(Ling.count(g, "china"), 1, "one bottle a time")
	g = infused("tools", 4, 9)
	g.stock.ore = 900
	g.stock.wood = 900
	g.stock.hide = 900
	var plain := 0.0
	var iron := 0.0
	var smith: Dictionary = g.disciples[1]
	for i in 9: iron += Items.craft(g, smith, "weapon").get("tier", 0)
	eq(Ling.count(g, "tools"), 0, "spirit iron goes into the fire")
	for i in 9: plain += Items.craft(g, smith, "weapon").get("tier", 0)
	ok(iron > plain, "and makes better blades (%.0f, %.0f)" % [iron, plain])
	g = infused("tea", 4, 4)
	var first := Ling.price(g, "tea", 4)
	g.stock.spirit = 0
	for i in 4: ok(Ling.sell(g, "tea", 4), "sold")
	ok(not Ling.sell(g, "tea", 4), "until there is none")
	ok(Ling.price(g, "tea", 4) < first * 0.65, "the fourth brings less")
	ok(g.stock.spirit >= int(first * 2), "and there are stones for it")

func facing() -> Dictionary:
	var g := banking()
	near(g, "altar")
	var d: Dictionary = g.disciples[1]
	d.stage = 6
	d.law = "tide"
	d.qi = Cultivation.need(d)
	d.hp = Person.max_hp(d)
	d.demon = 0.0
	g.enemies = []
	g.virtue = 0
	return g

func test_wealth_burns_for_heaven() -> void:
	var g := facing()
	var d: Dictionary = g.disciples[1]
	g.dao.offer = 2
	eq(points(Trib.wards(g, d, false), "Stones burnt on the altar"), 10, "stones soften it")
	g.dao.offer = 3
	g.stock.spirit = 200
	eq(points(Trib.wards(g, d, false), "Stones burnt on the altar"), 0, "only those we have")
	g.dao.offer = 2
	d.robe = 10
	eq(points(Trib.wards(g, d, false), "Ice silk robe"), 10, "a robe")
	ok(Trib.ready(g, d), "ready")
	Trib.start(g, d, false)
	eq(g.stock.spirit, 80, "they are gone")
	eq(g.dao.offer, 0, "and the altar is empty")
	var t: Dictionary = g.trib
	ok(Trib.expected(g, t, "burn")[1] < Trib.expected(g, t, "guard")[1], "burning takes the most out of a strike")
	Trib.strike(g, "burn")
	eq(g.stock.spirit, 65, "fifteen")
	Trib.strike(g, "burn")
	eq(g.stock.spirit, 35, "then thirty")
	Trib.strike(g, "burn")
	eq(g.trib.wave, 2, "and what one does not have cannot burn")
	eq(g.stock.spirit, 35, "nothing is taken for nothing")

func test_heaven_keeps_accounts() -> void:
	var g := facing()
	var d: Dictionary = g.disciples[1]
	eq(Reckon.weighed(g, d).size(), 0, "nothing for or against us")
	g.virtue = 100
	eq(Reckon.weighed(g, d)[0][1], 6, "virtue carries")
	g.virtue = -100
	eq(Reckon.weighed(g, d)[0][1], -12, "and the lack of it weighs twice as much")
	g.virtue = 0
	g.dao.hunger = 9.0
	eq(points(Reckon.weighed(g, d), "People went hungry for our rice"), -3, "hunger is remembered")
	g.dao.hunger = 0.0
	g.bank.hoard = {"res": "rice", "lots": 10, "paid": 40.0, "dear": 0.3, "by": "", "since": g.time}
	Reckon._ours(g, func() -> void: Reckon._day(g))
	eq(g.dao.hunger, 1.0, "a day of it")
	g.bank.hoard = {}
	for i in 5: Reckon._ours(g, func() -> void: Reckon._day(g))
	eq(g.dao.hunger, 0.0, "and it is forgotten slowly")

func test_an_oath_of_our_own() -> void:
	var g := banking()
	var me := Myself.of(g)
	var plain := Bank.can_borrow(g, "ox")
	var most := Bank.on_oath(g, "ox")
	ok(most > plain, "an oath is worth more")
	ok(Bank.owes(g, "ox", 40, true) < Bank.owes(g, "ox", 40, false), "and costs less")
	ok(not Bank.borrow(g, "ox", most), "but only on oath")
	ok(Bank.borrow(g, "ox", most, true), "sworn")
	g.stock.spirit = 3
	g.stock.ore = 500
	Bank.debt(g, "ox").until = g.time
	Bank._owed(g)
	eq(g.stock.ore, 500, "nobody comes to our stores")
	ok(g.dao.sworn.size() > 0, "the oath stays")
	g.virtue = 0
	eq(points(Reckon.weighed(g, me), "We broke a heart oath"), -15, "it waits for the master")
	eq(points(Reckon.weighed(g, g.disciples[-1]), "We broke a heart oath"), -4 if not Myself.is_me(g.disciples[-1]) else -15, "and stands behind everybody else")
	eq(Bank.on_oath(g, "bell"), 0, "nobody believes a second one")
	ok(not Reckon.atone(g), "not for nothing")
	g.stock.spirit = 900
	ok(Reckon.atone(g), "paid after all")
	ok(g.dao.sworn.is_empty(), "free")

func test_who_breaks_an_oath() -> void:
	for i in 3:
		var g := banking()
		var o := asking()
		g.bank.asks = [o]
		Bank.lend(g, o, 1, false)
		Bank._lost(g, o)
		eq(g.dao.broken.size(), 1, "it is written down")
		g.time = g.dao.broken[0].at + 1
		g.event = {}
		Reckon._ours(g, func() -> void: Reckon._moment(g))
		eq(g.event.get("m", ""), "breaker", "the oath was waiting")
		var v := Events.view(g)
		ok("Shen Wuyi" in v.text and v.options.size() == 3, "three answers")
		var n: int = g.disciples.size()
		var had: int = g.stock.spirit
		var virtue: float = g.virtue
		Events.choose(g, i)
		ok(g.event.is_empty(), "answered")
		if i == 0: ok(g.virtue > virtue, "mercy")
		if i == 1: ok(g.stock.spirit > had and g.virtue < virtue, "what was sworn was sworn")
		if i == 2: ok(g.disciples.size() in [n, n + 1], "perhaps one more of us")
	var g := banking()
	Reckon._do(g, {"m": "breaker", "name": "Shen Wuyi", "sum": 20}, {"join": 1})
	eq(g.disciples[-1].name, "Shen Wuyi", "they join under their own name")
	ok(g.disciples[-1].scars.has("demon"), "with a mark")

func test_the_vault_breathes() -> void:
	var g := banking()
	var seats: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type in Data.SEATS and r.done)
	var hall: Dictionary = seats[0] if seats else near(g, Data.SEATS[0])
	var d: Dictionary = g.disciples[1]
	d.law = "tide"
	g.dao.seat = []
	var before := Cultivation.qi_rate(g, d, hall)
	g.dao.seat = [hall.x + 3, hall.y]
	eq(Reckon.vault_qi(g, hall), 14, "four hundred stones breathe")
	ok(Cultivation.qi_rate(g, d, hall) > before, "and whoever sits close by breathes with them")
	ok(absf(Cultivation.qi_rates(g, d, [hall])[0] - Cultivation.qi_rate(g, d, hall)) < 0.0001, "both ways of counting agree")
	g.dao.seat = [hall.x + 20, hall.y]
	eq(Reckon.vault_qi(g, hall), 0, "but not from far away")
	g.stock.spirit = 1000
	eq(Reckon.lure(g), 0.75, "and others hear of it")
	g.stock.spirit = 100
	eq(Reckon.lure(g), 1.0, "nobody walks far for a hundred")

func test_red_dust() -> void:
	var g := banking()
	var d: Dictionary = g.disciples[1]
	d.stage = 2
	d.law = "tide"
	d.qi = 0.0
	d.demon = 0.0
	d.job = {"id": "trader"}
	for i in 20: Reckon._dust(g)
	ok(d.dust > 40, "the counter leaves dust (%.0f)" % d.dust)
	ok(points(Reckon.qi(d), "Red dust") < 0 and points(Reckon.weighed(g, d), "Red dust") < 0, "it holds back")
	ok(Reckon.tongue(d) > 0, "but one learns to talk")
	for o: Dictionary in g.disciples: eq(Reckon.way(o), 0, "nobody walks the Way of trade unasked")
	d.way = "sword"
	eq(Reckon.way(d), 0, "the way of a fighter is something else")
	eq(Reckon._merchant(g).id, d.id, "somebody hears two sounds")
	g.event = {"id": "dao", "m": "abacus", "who": d.id}
	ok(d.name in Events.view(g).text, "by name")
	Events.choose(g, 0)
	eq(Reckon.way(d), 1, "a Way of trade")
	ok(points(Reckon.qi(d), "The Way of trade") > 0, "now it carries")
	for i in 130: Reckon._dust(g)
	eq(Reckon.way(d), 4, "to the open hand")
	d.demon = 0.0
	g.bank.hoard = {"res": "rice", "lots": 10, "paid": 40.0, "dear": 0.3, "by": "", "since": g.time}
	Reckon._dust(g)
	ok(d.demon > 0, "whoever trades as a Way cannot starve people")
	var o: Dictionary = g.disciples[2]
	o.dust = 10.0
	o.job = {}
	for i in 12: Reckon._dust(g)
	eq(o.dust, 0.0, "it falls away when one stops")

func test_beasts_and_storms() -> void:
	var seen := {}
	for i in 12:
		var g := traders(60 + i)
		g.time += 20 * Data.DAY
		var at := two_towns(g, "rice")
		var folk: Array = g.disciples.slice(1, 3)
		var t := {"party": folk, "cargo": {"rice": 40, "ore": 20}, "wares": {}, "purse": 10.0, "well": true, "ride": "", "line": -1}
		var had := Trade.worth(g, t)
		var rice: int = t.cargo.rice
		if i % 2: Trade._ours(g, func() -> void: Reckon.beasts(g, t, at[0]))
		else: Trade._ours(g, func() -> void: Reckon.storm(g, t, at[0]))
		if t.well: seen["%d won" % (i % 2)] = 1
		else:
			seen["%d lost" % (i % 2)] = 1
			ok(Trade.worth(g, t) < had, "something is gone")
			if i % 2: ok(t.cargo.get("rice", 0) <= rice * 0.4, "beasts eat")
		eq(t.purse, 10.0, "neither wants the purse")
	ok(seen.size() >= 3, "both can go both ways %s" % str(seen))

func test_moments_of_the_dao() -> void:
	for m: String in DaoLore.MOMENTS: for i in 3: for again in 4:
		var g := infused("tea")
		g.stock.spirit = 500
		g.virtue = 30
		g.trade.lines = [{"id": 1}]
		g.event = {"id": "dao", "m": m}
		if m == "breaker": g.event.merge({"name": "Shen Wuyi", "sum": 20})
		if m == "abacus": g.event.who = g.disciples[1].id
		g.dao.rng = 77 + again * 131
		var v := Events.view(g)
		ok(v.options.size() == 3 and "%s" not in v.text and "%s" not in v.options[i][1], "%s: three answers" % m)
		var world: int = g.rng
		Events.choose(g, i)
		ok(g.event.is_empty(), "%s: answered" % m)
		eq(g.rng, world, "with its own dice")
		ok(g.stock.spirit >= 0 and g.virtue <= 100, "%s: nothing out of bounds" % m)

func test_the_dao_through_a_save() -> void:
	var g := infused("silk", 3, 2)
	g.disciples[1].robe = 13
	g.disciples[1].dust = 33.0
	SaveGame.store(g, "user://dao.bin")
	var o: Dictionary = SaveGame.load_game("user://dao.bin")
	Sim.upgrade(o)
	eq(str(o.dao), str(g.dao), "all of it")
	eq(o.disciples[1].robe, 13, "the robe")
	o.erase("dao")
	Sim.upgrade(o)
	ok(o.has("dao") and Ling.count(o, "silk") == 0, "and older saves begin with nothing")

func test_the_dao_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for k: String in DaoLore.LING:
		said[Ling.name_of(k)] = true
		said[DaoLore.LING[k].how + "."] = true
		for q in 5: said[Ling.does(k, q) + "."] = true
	for x: Array in DaoLore.WAY: for t: String in ["%s: %s" % [x[0], x[2]], x[0]]: said[t] = true
	for x: Array in DaoLore.DUST: said["%s, 40 of 100" % x[1]] = true
	for m: String in DaoLore.MOMENTS: for i in 3: for again in 4:
		var g := infused("tea")
		g.virtue = 30
		g.trade.lines = [{"id": 1}]
		g.event = {"id": "dao", "m": m}
		if m == "breaker": g.event.merge({"name": "Shen Wuyi", "sum": 20})
		if m == "abacus": g.event.who = g.disciples[1].id
		g.dao.rng = 77 + again * 131
		var v := Events.view(g)
		for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[t] = true
		Events.choose(g, i)
		for l: Dictionary in g.log.slice(-2): said[l.text] = true
	var g := banking()
	g.dao.hunger = 9.0
	g.dao.sworn = {"house": "ox", "owe": 40, "at": 0}
	g.disciples[1].dust = 60.0
	g.dao.offer = 1
	g.disciples[1].robe = 5
	g.dao.have.incense[2] = 2
	for v: int in [60, -60]:
		g.virtue = v
		for x: Array in Reckon.wards(g, g.disciples[1]) + Reckon.qi(g.disciples[1]): said[x[0]] = true
	Reckon.forsworn(g, "bell", 30)
	g.stock.spirit = 900
	Reckon.atone(g)
	g.dao.offer = 1
	Reckon.begun(g)
	g.dao.seat = [1, 1]
	Reckon._ours(g, func() -> void: Reckon._day(g))
	g.disciples[1].barter = 1
	g.disciples[1].deals = 50.0
	Reckon._step(g, g.disciples[1])
	for l: Dictionary in g.log.slice(-9): said[l.text] = true
	for i in 12:
		g.time += 20 * Data.DAY
		var at := two_towns(g, "rice")
		var t := {"party": g.disciples.slice(1, 3), "cargo": {"rice": 40}, "wares": {}, "purse": 10.0, "well": true, "ride": "", "line": -1}
		if i % 2: Trade._ours(g, func() -> void: Reckon.beasts(g, t, at[0]))
		else: Trade._ours(g, func() -> void: Reckon.storm(g, t, at[0]))
		for l: Dictionary in g.log.slice(-1): said[l.text] = true
	for x: Array in g.dao.log + g.trade.log: said[x[1]] = true
	for k: String in Trib.STANCES: for t: String in Trib.STANCES[k]: said[t] = true
	said["3 to 4 damage. Costs 15"] = true
	said["Sell one, coarse 粗品, for 3.0"] = true
	said["2 spirit stones, 5 ore, 3 wood make 1 pieces: spirit iron"] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\\n", " / "), "  =>  ", zh.replace("\\n", " / "))
		ok(t == "" or not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- a lighter hand ---

func test_pages_stand_together() -> void:
	var said := {}
	for id: String in Index.STRIP:
		ok(Index.GROUPS.has(id), "a strip has a heading: " + id)
		ok(Index.STRIP[id].size() <= 7, "and is not too long: " + id)
		for k: String in Index.STRIP[id]:
			ok(Index.LIST.has(k) and Index.LIST[k][1] == id and not said.has(k), "every page stands in one strip: " + k)
			said[k] = true
	eq(said.size(), Index.LIST.size(), "and none is left out")
	ok(Index.GROUPS.size() <= 13, "a dozen headings are enough")
	var g := game(71)
	g.goal = 5
	Index.turn_up(g, "plan")
	Index.looked(g, "plan")
	g.index.next = g.time + 99999
	Index.hourly(g)
	ok(Index.known(g, "roads") and not "roads" in g.index.fresh, "what belongs to a page one knows joins it without a word")
	ok(Index.unseen(g, "roads") and not Index.unseen(g, "plan"), "though the strip shows what is new")
	eq(Index.door(g, "plan"), "plan", "a heading opens where one was last")
	Index.looked(g, "stores")
	g.time += 5
	Index.looked(g, "roads")
	eq(Index.door(g, "plan"), "roads", "and remembers it")
	eq(Index.door(g, "beast"), "", "and an empty one leads nowhere")

func test_somebody_steps_in() -> void:
	var g := staffed(72, 14)
	g.goal = 5
	g.standing.aide = -1
	for d: Dictionary in g.disciples: d.stage = maxi(d.stage, 1)
	Steward._aided(g)
	ok(Steward.aide(g).is_empty(), "nobody steps in where letters are not kept")
	g.tray.on = true
	var few: Array = g.disciples.slice(6)
	var all: Array = g.disciples
	g.disciples = all.slice(0, 6)
	Steward._aided(g)
	ok(Steward.aide(g).is_empty(), "with a few people the master does it")
	g.disciples = all
	var d: Dictionary = few[0]
	d.law = ""
	d.qi = 60.0
	Steward._aided(g)
	var by := Steward.aide(g)
	ok(not by.is_empty() and not Myself.is_me(by), "with many somebody begins to sort the letters")
	ok(d.law != "", "and small matters are settled")
	ok(Steward.did(g).size() > 0, "and written down")
	by.downed = true
	Steward._aided(g)
	eq(g.standing.aide, by.id, "nobody takes the place of somebody who is only ill")
	by.downed = false
	Steward.alone(g)
	Steward._aided(g)
	ok(Steward.aide(g).is_empty(), "the master can say no, and is not asked again")
	Steward.set_aide(g, by.id)
	g.disciples.erase(by)
	Steward._aided(g)
	ok(not Steward.aide(g).is_empty(), "whoever leaves is followed by somebody else")
	var h: Dictionary = Person.folk(g)[0]
	h.rank = Data.RANKS.size() - 2
	if Lives.may_rise(g, h):
		Steward._aided(g)
		eq(h.rank, Data.RANKS.size() - 2, "only the master makes an elder")

# --- the first days ---

func opened(k: int) -> Dictionary:
	var g := Sim.new_game(k, "Cloudroot")
	Karma.begin(g)
	Tray.begin(g)
	First.begin(g)
	return g

## Lives through the first days with the answers `how` (scene: option). Returns the scenes that came.
func lived(g: Dictionary, how: Dictionary, days := 4.5) -> Array:
	var came := []
	while g.time < days * Data.DAY:
		if g.event:
			if g.event.id == "first":
				came.append(g.event.m)
				var v := First.view(g)
				ok(not v.text.contains("{") and v.options.size() >= 2, "a scene can be read: " + g.event.m)
				Events.choose(g, how.get(g.event.m, 0))
			g.event = {}
		Sim.step(g)
	return came

func test_first_days_are_told() -> void:
	var g := opened(341)
	eq(g.first.who.size(), 3, "three founders")
	ok(g.first.who.values().all(func(id: int) -> bool: return not Myself.is_me(Person.any(g, id))), "and the master is none of them")
	ok(First.who(g, "c").roots.values().max() >= 84, "one of them is gifted")
	var a := First.who(g, "a")
	ok(float(a.bonds.values().min()) < 0, "and two of them do not get on")
	var raid: int = g.next_raid
	var n: int = g.disciples.size()
	eq(lived(g, {"night": 1}), ["gate", "words", "stranger", "night", "stone", "wakes"], "six scenes, one after another")
	eq(First.scene(g), "name", "and one that comes much later")
	eq(g.disciples.size(), n + 1, "whoever was carried in stays")
	eq(g.raids, 0, "the dogs are no attack on the sect")
	eq(g.next_raid, raid, "and the first real one comes when it would have come")

func test_first_days_the_other_way() -> void:
	for k in 4:
		var g := opened(350 + k)
		eq(lived(g, {"stranger": 2, "night": 0, "alone": k % 2, "stone": 1, "token": k % 3}), ["gate", "words", "stranger", "alone", "stone", "token"], "whoever is turned away sends word")
		eq(g.fallen.size(), 0, "nobody dies of it")
		ok(g.enemies.is_empty(), "and the dogs are gone")
	var g := opened(355)
	var came := lived(g, {"night": 2})
	ok("token" in came and not "wakes" in came, "whoever was sold does not wake up here")
	ok(g.virtue < 0, "and it is written down")
	eq(g.first.stranger.key in FirstLore.STRANGERS, true, "though we never learn who it was")

func test_first_days_differ() -> void:
	var seen := {}
	for k in 12:
		var g := opened(360 + k)
		seen[str(g.first.past.values()) + g.first.stranger.key] = true
		for p: String in ["a", "b", "c"]: eq(Cast.of(g, First.who(g, p)).k, g.first.past[p], "their past is the one they carry on with")
	ok(seen.size() >= 8, "hardly two beginnings are alike (%d)" % seen.size())
	var old := game(372)
	ok(not First.on(old), "older games know nothing of it")
	First.step(old)
	ok(old.event.is_empty(), "and are left alone")
	var g := opened(373)
	g.disciples.erase(First.who(g, "b"))
	g.time = 8 * Data.HOUR
	First.step(g)
	ok(not First.on(g), "it does not go on without one of them")

func test_first_days_through_a_save() -> void:
	var g := opened(374)
	g.time = 7 * Data.HOUR
	First.step(g)
	eq(g.event.get("m", ""), "gate", "the first scene")
	SaveGame.store(g, "user://first.save")
	var back := SaveGame.load_game("user://first.save")
	Sim.upgrade(back)
	eq(First.view(back), First.view(g), "reads the same after a save")
	Events.choose(back, 0)
	ok(First.has(back, "slip"), "and goes on")
	eq(First.odds(back, "stone", FirstLore.SCENES.stone.opts[0]), 95, "what was found helps later")

func test_the_name_comes_back() -> void:
	for i in 3:
		var g := opened(376 + i)
		eq(lived(g, {"night": 1}).size(), 6, "the first days pass")
		# What happens in between is told elsewhere: the clock goes on to the day before.
		g.next_raid += 20 * Data.DAY
		g.next_event += 20 * Data.DAY
		g.karma.next += 20 * Data.DAY
		g.time = 12 * Data.DAY
		eq(lived(g, {"name": i}, 13.5), ["name"], "the other half turns up, last of all")
		ok(not First.on(g), "and then it is over")
		ok(g.first.fight.is_empty(), "and what was put aside for the dogs is back in its place")

func test_first_days_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	for k in 9:
		var g := opened(380 + k)
		for part: String in ["a", "b", "c"]:
			g.first.past[part] = FirstLore.FOUNDERS[part].keys()[k % 3]
		g.first.stranger.key = FirstLore.STRANGERS.keys()[k % 3]
		for m: String in FirstLore.SCENES:
			g.event = {"id": "first", "m": m}
			var v := First.view(g)
			for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[t] = true
			for o: Array in FirstLore.SCENES[m].opts:
				said[First._fill(g, o[2])] = true
				if o.size() > 3: said[First._fill(g, o[5])] = true
	for t: String in ["Grey dogs come through the broken gate.", "A grey dog comes through the broken gate.", "The first days on the mountain", "It was in my hand", "I held the shadow of a sword", "They carried me in, and did not ask", "They took me in", "The master took my side", "The master took the other side", "The master asked me first"]: said[t] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- crises ---

## A sect of sixteen or so, in which any of the six could happen.
func pressed(k: int) -> Dictionary:
	var g := staffed(k, 16)
	g.time = maxi(g.time, 22 * Data.DAY)
	Karma.begin(g)
	g.karma.next = g.time + 90 * Data.DAY
	g.next_raid = g.time + 60 * Data.DAY
	g.next_event = g.time + 60 * Data.DAY
	for r: String in ["rice", "herbs", "meals", "spirit"]: g.stock[r] = 200
	for d: Dictionary in g.disciples: d.stage = maxi(d.stage, 1)
	g.disciples[3].stage = 4
	Crisis.begin(g, true)
	return g

func crisis(g: Dictionary, k: String) -> void:
	var a := Crisis.about(g, k)
	ok(not a.is_empty(), "%s can happen" % k)
	g.event = {"id": "crisis", "m": k, "who": a.get("who", -1), "sect": a.get("sect", ""), "n": a.get("n", 0)}

func test_a_crisis_is_heard_coming() -> void:
	var g := pressed(401)
	g.time = g.time / Data.DAY * Data.DAY + 10 * Data.HOUR
	var due: int = g.crisis.next
	Crisis.hourly(g)
	ok(g.crisis.now.is_empty(), "nothing yet")
	g.time = due - Data.DAY - (due - Data.DAY) % Data.DAY + 10 * Data.HOUR
	Crisis.hourly(g)
	ok(not g.crisis.now.is_empty(), "somebody notices something")
	ok(g.event.is_empty(), "a day before anything has to be decided")
	eq(g.log[-1].tone, "bad", "and it is not good news")
	g.time = g.crisis.next - g.crisis.next % Data.DAY + Data.DAY + 9 * Data.HOUR
	Crisis.hourly(g)
	eq(g.event.get("id", ""), "crisis", "then it is here")
	eq(Tray.kind(g), "", "and cannot wait on the desk")
	ok(g.crisis.next > g.time + 14 * Data.DAY, "the next one is far off")
	eq(Crisis.view(g).options.size(), 3, "three answers")

func test_every_crisis_costs_something() -> void:
	for k: String in CrisisLore.LIST:
		for i in 3:
			for seed_ in 2:
				var g := pressed(410 + seed_)
				crisis(g, k)
				var before := {"folk": Person.everyone(g).size(), "stock": g.stock.duplicate(), "virtue": g.virtue}
				var v := Crisis.view(g)
				ok(not v.text.contains("{") and not v.title.contains("{") and v.options[i][1].length() > 5, "%s %d can be read" % [k, i])
				ok(v.options[i][2], "%s %d can be done" % [k, i])
				Events.choose(g, i)
				ok(g.event.is_empty(), "and is done")
				var x := {"folk": Person.everyone(g).size(), "yokes": g.karma.yokes.filter(func(y: Dictionary) -> bool: return y.v < 1 or y.k == "raid").size()}
				var hurt: bool = x.folk < before.folk or x.yokes > 0 or g.virtue < before.virtue or ["rice", "herbs", "spirit"].any(func(r: String) -> bool: return g.stock[r] < before.stock[r]) or g.disciples.any(func(d: Dictionary) -> bool: return d.demon > 0 or d.scars or d.hp < Person.max_hp(d) * 0.5)
				ok(hurt or k in ["demand", "mouth"] and i == 2 or k == "mouth", "%s %d has its price" % [k, i])
				for n in 60: Sim.step(g)
				ok(not g.lost, "and the sect goes on")

func test_what_a_crisis_leaves_behind() -> void:
	var g := pressed(420)
	crisis(g, "flood")
	var n := Person.everyone(g).size()
	Events.choose(g, 0)
	eq(Person.everyone(g).size(), n + 3, "three stay")
	eq(g.crisis.later.size(), 1, "and it is not the last we hear of it")
	var rice: int = g.stock.rice
	g.time = g.crisis.later[0].at + Data.DAY - g.crisis.later[0].at % Data.DAY + 9 * Data.HOUR
	g.next_raid = g.time + 9 * Data.DAY
	Crisis.hourly(g)
	eq(g.stock.rice, rice + 20, "somebody remembers the cook")
	ok(g.crisis.later.is_empty(), "once")
	g = pressed(421)
	crisis(g, "demand")
	var sect: String = g.event.sect
	Events.choose(g, 1)
	eq(War.foe(g), sect, "whoever says no is at war")
	g = pressed(422)
	crisis(g, "split")
	n = Person.everyone(g).size()
	var gone: int = g.event.n
	Events.choose(g, 0)
	eq(Person.everyone(g).size(), n - gone - 1, "as many go as stood there")
	g = pressed(423)
	crisis(g, "mouth")
	var d := Person.any(g, g.event.who)
	var stage: int = d.stage
	Events.choose(g, 1)
	eq(d.stage, stage - 1, "a whole stage")

func test_crises_do_not_run_out_or_pile_up() -> void:
	var g := game(430)
	ok(not g.has("crisis"), "a quiet game knows none")
	Crisis.hourly(g)
	ok(g.event.is_empty(), "and is left alone")
	g = pressed(431)
	g.crisis.seen = ["vein", "plague", "split", "flood"]
	g.time = g.crisis.next - Data.HOUR
	g.time += 10 * Data.HOUR - g.time % Data.DAY
	Crisis.hourly(g)
	ok(g.crisis.now.is_empty(), "four are enough for one game")
	g.endless = true
	g.time = maxi(g.time, g.crisis.next)
	g.time += Data.DAY + 10 * Data.HOUR - g.time % Data.DAY
	Crisis.hourly(g)
	ok(not g.crisis.now.is_empty(), "unless it has no end")

func test_crisis_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	var g := pressed(440)
	for k: String in CrisisLore.LIST:
		crisis(g, k)
		var v := Crisis.view(g)
		for t: String in [v.title, v.text] + v.options.map(func(o: Array) -> String: return o[0]) + v.options.map(func(o: Array) -> String: return o[1]): said[t] = true
		said[Crisis._fill(g, CrisisLore.LIST[k].omen, g.event)] = true
		for o: Array in CrisisLore.LIST[k].opts:
			said[Crisis._fill(g, o[1], g.event)] = true
			if o.size() > 2: said[Crisis._fill(g, o[3], g.event)] = true
	for k: String in CrisisLore.ECHO: said[Crisis._fill(g, CrisisLore.ECHO[k][1], {"who": -1, "sect": g.sects.keys()[0]})] = true
	said["What we did when it mattered"] = true
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- a breakthrough that is watched ---

func gated(k: int) -> Dictionary:
	var g := staffed(k, 8)
	g.next_raid = g.time + 30 * Data.DAY
	g.next_event = g.time + 30 * Data.DAY
	var d: Dictionary = g.disciples.filter(func(o: Dictionary) -> bool: return not Myself.is_me(o))[0]
	d.stage = 3
	d.law = "ember"
	d.qi = Cultivation.need(d)
	d.food = 90.0
	d.rest = 90.0
	return g

func _candidate(g: Dictionary) -> Dictionary: return g.disciples.filter(func(o: Dictionary) -> bool: return Cultivation.can_break(o))[0]

func test_a_breakthrough_is_watched() -> void:
	var ends := {}
	for k in 6:
		var g := gated(460 + k)
		var d := _candidate(g)
		ok(Vigil.begin(g, d, false), "they sit down")
		ok(not Vigil.begin(g, d, false), "once")
		ok(not World.room_at(g, g.vigil.at), "under the open sky")
		ok(g.vigil.eyes.size() >= 1, "and somebody comes")
		var sat := false
		var n := 0
		while Vigil.on(g) and n < 400:
			Sim.step(g)
			g.event = {}
			n += 1
			if Vigil.on(g) and g.vigil.until and not sat:
				sat = true
				if k % 2: ok(Vigil.help(g, "lend") or Vigil.barred(g, "lend") != "", "the master can help")
		ok(sat, "they got to their place")
		ok(g.has("done_vigil"), "and it was decided")
		ends[g.done_vigil.won] = true
		eq(d.stage, 4 if g.done_vigil.won else 3, "what is told is what happened")
		ok(not g.disciples.any(func(o: Dictionary) -> bool: return o.task.get("kind", "") in ["vigil", "witness"]), "and everybody goes back to work")
	ok(ends.size() >= 1, "it is open")

func test_help_at_the_gate() -> void:
	var g := gated(470)
	var d := _candidate(g)
	Vigil.begin(g, d, false)
	g.vigil.until = int(g.time) + 30
	var me := Myself.of(g)
	me.qi = Cultivation.need(me) * 0.8
	var before := Vigil.chance(g)
	var had: float = me.qi
	ok(Vigil.help(g, "lend"), "Qi can be lent")
	eq(me.qi, had * 0.5, "for half of one's own")
	ok(Vigil.chance(g) > before or before >= 90, "and it helps")
	ok(not Vigil.help(g, "speak"), "but only one thing")
	g = gated(471)
	d = _candidate(g)
	Vigil.begin(g, d, false)
	Cast.of(g, d).trust = 0.0
	ok(Vigil.gain(g, "speak") < 0, "a stranger's voice does harm")
	Cast.of(g, d).trust = 60.0
	ok(Vigil.gain(g, "speak") >= 10, "a friend's does not")
	for o: Dictionary in g.disciples: o.bonds.erase(d.id)
	ok(Vigil.barred(g, "call") != "", "nobody to call")
	var o: Dictionary = g.disciples.filter(func(x: Dictionary) -> bool: return x.id != d.id and not Myself.is_me(x))[0]
	o.bonds[d.id] = 70.0
	eq(Vigil.gain(g, "call"), 7, "a friend is worth more than a hall")

func test_a_vigil_is_broken_off() -> void:
	var g := gated(472)
	var d := _candidate(g)
	Vigil.begin(g, d, false)
	var qi: float = d.qi
	g.raiding = true
	Vigil.step(g)
	g.raiding = false
	ok(not Vigil.on(g), "nobody sits still in a raid")
	eq(d.qi, qi, "and nothing is lost")
	eq(d.stage, 3, "nothing won either")
	Vigil.begin(g, d, false)
	SaveGame.store(g, "user://vigil.save")
	var back := SaveGame.load_game("user://vigil.save")
	Sim.upgrade(back)
	ok(Vigil.on(back), "it goes on after a save")
	for i in 300:
		Sim.step(back)
		back.event = {}
	ok(back.has("done_vigil"), "to the end")

func test_vigil_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said: Array = Vigil.WAITING.duplicate()
	for k: String in VigilBar.WHAT: said.append_array(VigilBar.WHAT[k].map(func(t: String) -> String: return t.replace("%s", "Suyin")))
	said.append_array(["Suyin at the gate of Foundation", "You can do one thing for them, once", "They are looking for a quiet place", "Somebody is at the gate already", "I was there when it happened", "Suyin held on to me when it broke", "Standing by, and hardly breathing", "Gu Suyin opened their eyes and got up. It has to wait for a quieter day."])
	for t: String in said: ok(not latin.search(Zh.of(t)), "in Chinese: %s => %s" % [t, Zh.of(t)])
	Zh.turn(false)

# --- everybody has a life ---

## A street with shops, and the villages awake.
func peopled(s := 36) -> Dictionary:
	var g := street(s)
	for k: String in ["tea", "herb", "grain", "yard"]: with_shop(g, k)
	Hearth.begin(g)
	g.folks.next = 1 << 40
	g.next_raid = g.time + 200 * Data.DAY
	g.next_event = 1 << 40
	return g

func family(g: Dictionary, more := {}) -> Dictionary:
	var o := {}
	Hearth._ours(g, func() -> void: o.merge(Hearth._add(g, Hearth._places(g)[0], "farmer")))
	o = g.folks.homes[-1]
	o.merge(more, true)
	Hearth.town(g, o).known = true
	return o

func young_of(g: Dictionary, o: Dictionary, years: int, gift := 0) -> Dictionary:
	var k := {}
	Hearth._ours(g, func() -> void: k.merge(Hearth._kin(g, o, "child", years)))
	k = o.kin[-1]
	k.gift = gift
	return k

func test_customers_have_homes() -> void:
	var g := peopled()
	eq(g.folks.homes.size(), Hearth.HOMES, "families in the villages")
	ok(g.folks.homes.all(func(o: Dictionary) -> bool: return Town.is_town(Hearth.town(g, o))), "each lives somewhere")
	ok(not Hearth.open(g), "we know none of them yet")
	var o := family(g, {"wish": {"k": "tea", "until": g.time + 9 * Data.DAY}})
	var was: float = o.regard
	Hearth.arrived(g, o)
	ok(o.regard > was and o.wish.is_empty() and o.seen == 1, "they found what they came for")
	eq(o.mem[0][1], HearthLore.MEM.found, "and remember it")
	ok(Hearth.open(g), "now we know somebody")
	o.wish = {"k": "beast", "until": g.time + 9 * Data.DAY}
	was = o.regard
	Hearth.arrived(g, o)
	ok(o.regard < was, "nobody sells it here")
	eq(g.folks.asked.get("beast", 0), 1, "and we hear what was asked for")
	# They come up the road on their own feet.
	Mart._ground(g)
	for i in 30:
		Mart._ours(g, func() -> void: Mart._comes(g))
		if g.mart.folk.any(func(u: Dictionary) -> bool: return u.has("home")): break
	var them: Array = g.mart.folk.filter(func(u: Dictionary) -> bool: return u.has("home"))
	ok(not them.is_empty(), "one of them is on the road")
	if them:
		var u: Dictionary = them[0]
		var home := Hearth.home(g, u.home)
		var seen: int = home.seen
		for i in 900: if not u.has("said"): Mart.step(g)
		eq(home.seen, seen + 1, "they were here")
		ok(u.get("said", "") != "", "and said something: %s" % u.get("said", ""))

func test_families_rise_and_fall() -> void:
	var g := peopled(37)
	while Mart.room_left(g) < 1: g.mart.shops.pop_back()
	var o := family(g, {"seen": 1, "regard": 30.0, "purse": 90.0})
	for i in 60:
		if o.shop >= 0: break
		o.purse = 90.0
		Hearth._ours(g, func() -> void: Hearth._shop(g, o))
	ok(o.shop >= 0, "whoever has done well asks for a plot")
	var a: Dictionary = g.mart.asks.filter(func(x: Dictionary) -> bool: return x.id == o.shop)[0]
	eq(a.person.name, o.who.name, "it is them behind the counter")
	eq(a.k, "grain", "and they sell what they know")
	ok(Mart.admit(g, a), "they get it")
	eq(o.mem[0][1], HearthLore.MEM.shop, "they remember")
	Mart.close(g, a, "nobody came")
	Hearth._ours(g, func() -> void: Hearth._shop(g, o))
	eq(o.shop, -1, "the shutters are down")
	ok(o.mem.any(func(m: Array) -> bool: return m[1] == HearthLore.MEM.shut), "and that stays as well")
	# A hungry town empties purses.
	var s := Hearth.town(g, o)
	Trade.of(g, s).has.rice = 0.2
	ok(Hearth.fortune(g, o).any(func(x: Array) -> bool: return x[1] < -2), "rice is dear at home")
	ok(Hearth.change(g, s) < 0, "and people leave")
	Trade.of(g, s).has.rice = 1.2
	ok(Hearth.change(g, s) > 0, "a full jar brings them back")

func test_a_house_goes_on() -> void:
	var g := peopled(38)
	var o := family(g, {"seen": 2, "regard": 50.0, "kin": []})
	Hearth.remember(g, o, "They helped us", 20)
	var k := young_of(g, o, 24)
	var old: String = Lives.short(o.who)
	Hearth._ours(g, func() -> void: Hearth._heir(g, o))
	eq(Lives.short(o.who), k.name, "the child sits at the head of the table")
	ok(o.mem.any(func(m: Array) -> bool: return m[1] == "They helped us"), "and remembers what the old one did")
	ok(o.mem.any(func(m: Array) -> bool: return old in m[1]), "and the old one")
	eq(o.regard, 40.0, "a little of it is lost on the way")
	Hearth._ours(g, func() -> void: Hearth._heir(g, o))
	ok(Hearth.home(g, o.id).is_empty(), "without children the house stands empty")

func test_a_child_keeps_their_word() -> void:
	var g := peopled(39)
	while Admission.free_beds(g) < 3: near(g, "dorm")
	var o := family(g, {"seen": 1, "regard": 10.0, "kin": []})
	var k := young_of(g, o, 14, 88)
	var e := Hearth.about(g, "gift")
	ok(not e.is_empty(), "somebody can hear the stones")
	e.home = o.id
	e.kid = k.name
	g.event = e
	eq(Tray.kind(g), "matter", "it can wait on the desk")
	Events.choose(g, 1)
	ok(g.event.is_empty() and not o.wait.is_empty(), "when they are grown")
	var n: int = g.disciples.size()
	g.time = o.wait.at - o.wait.at % Data.DAY + Data.DAY + 10 * Data.HOUR
	Hearth.hourly(g)
	eq(g.event.get("m", ""), "child_comes", "and there they are")
	Events.choose(g, 0)
	eq(g.disciples.size(), n + 1, "one more of us")
	var d: Dictionary = g.disciples[-1]
	eq(d.name, "%s %s" % [o.fam, k.name], "with the name of the family")
	ok(d.roots.values().max() >= 88 and Lives.age(g, d) >= 18, "gifted, and grown")
	eq(Hearth.ours(g, o).size(), 1, "the family knows where they are")
	ok("for years" in Renown.why(d), "and so does the sheet: %s" % Renown.why(d))
	# The other way: a childhood up here goes by faster.
	var o2 := family(g, {"seen": 1, "kin": []})
	var k2 := young_of(g, o2, 14, 80)
	g.event = {"id": "hearth", "m": "gift", "home": o2.id, "kid": k2.name, "rival": -1, "one": -1, "elder": "", "town": "Salt Bridge", "new": ""}
	Events.choose(g, 0)
	eq(k2.at, "us", "they live here")
	n = g.disciples.size()
	g.time += 3 * Data.DAY
	Hearth._ours(g, func() -> void: Hearth._ready(g, o2))
	eq(g.disciples.size(), n, "still a child")
	g.time += 2 * Data.DAY
	Hearth._ours(g, func() -> void: Hearth._ready(g, o2))
	eq(g.disciples.size(), n + 1, "and now not any more")

func test_a_village_on_the_road() -> void:
	var g := peopled(40)
	g.trade.runs = 5
	g.folks.built_at = g.time - 30 * Data.DAY
	for r: String in ["wood", "rice"]: g.stock[r] = 300
	var n: int = g.region.sites.size()
	var towns := Trade.towns(g).size()
	for i in 3:
		g.folks.built_at = g.time - 30 * Data.DAY
		var e := Hearth.about(g, "settle")
		ok(not e.is_empty(), "they would like to stay")
		g.event = e
		ok(e.new in Events.view(g).options[0][1] or "village" in Events.view(g).options[0][1], "it says so")
		Events.choose(g, i % 2)
	eq(g.region.sites.size(), n + 3, "three villages")
	eq(Trade.towns(g).size(), towns + 3, "that buy and sell")
	var s: Dictionary = g.region.sites[n]
	ok(s.known and s.id == n and Hearth.known(g).any(func(o: Dictionary) -> bool: return o.site == s.id), "with people we know")
	ok(Hearth.about(g, "settle").is_empty(), "and that is enough")
	for i in 5: Sim.dailies().map(func(f: Callable) -> void: f.call(g))
	SaveGame.store(g, "user://hearth.save")
	var b: Dictionary = SaveGame.load_game("user://hearth.save")
	Sim.upgrade(b)
	eq(b.folks.homes.size(), g.folks.homes.size(), "all of it goes through a save")
	eq(Region.site(b, n).name, s.name, "the village too")
	Hearth.daily(b)

func test_matters_of_the_villages() -> void:
	for k: String in HearthLore.LIST:
		for i in 3:
			var g := peopled(41)
			for r: String in ["wood", "rice", "herbs", "spirit", "meals"]: g.stock[r] = 200
			while Admission.free_beds(g) < 3: near(g, "dorm")
			var o := family(g, {"seen": 3, "regard": 40.0, "purse": 30.0, "kin": []})
			var o2 := family(g, {"seen": 1})
			for years: int in [6, 14, 25]: young_of(g, o, years, 80)
			Hearth._ours(g, func() -> void: Hearth._kin(g, o, "parent", 70))
			g.trade.runs = 5
			g.folks.built_at = g.time - 30 * Data.DAY
			if k == "patron": o.purse = 90.0
			if k == "ruin": o.low = 4
			if k == "harvest": Trade.of(g, Hearth.town(g, o)).has.rice = 0.2
			if k == "gambler" or k == "trust": ok(Mart.has(g, ["herb"]), "a street")
			var e := {"id": "hearth", "m": k, "home": o.id, "kid": o.kin[1 if k != "fever" else 0].name, "rival": o2.id if k == "feud" else -1, "one": g.disciples[1].id if k in ["fever", "last"] else -1, "elder": o.kin[-1].name, "town": Hearth.town(g, o).name, "new": "Pear Bend"}
			if k != "child_comes": ok(not Hearth.about(g, k).is_empty(), "%s can happen" % k)
			g.event = e
			var v := Events.view(g)
			ok(not "{" in v.title + v.text + str(v.options), "%s says everything: %s" % [k, v.options])
			ok(v.options[i][2], "%s can be answered" % k)
			var was: float = o.regard
			Events.choose(g, i)
			ok(g.event.is_empty(), "%s is answered" % k)
			ok(Hearth.home(g, o.id).is_empty() or o.regard != was, "%s %d is not forgotten" % [k, i])
			g.time += 20 * Data.DAY
			for x: Dictionary in g.folks.later.duplicate(): Hearth._echo(g, x)

func test_the_villages_change_nothing_else() -> void:
	var g := peopled(42)
	var keep: int = g.rng
	Hearth.daily(g)
	g.folks.next = 0
	g.time = g.time - g.time % Data.DAY + 10 * Data.HOUR
	Hearth.hourly(g)
	eq(g.rng, keep, "their dice are their own")

func test_a_fever_comes_at_night() -> void:
	var g := peopled(44)
	g.folks.homes = []
	var o := family(g, {"kin": []})
	young_of(g, o, 6)
	g.raid_warned = false
	g.guests = []
	g.folks.next = 0
	for k: String in Hearth.matters(): if k != "fever": g.folks.did[k] = g.time
	g.time = g.time - g.time % Data.DAY + Data.DAY + 9 * Data.HOUR
	Hearth.hourly(g)
	ok(g.event.is_empty(), "not in the morning")
	g.time += 9 * Data.HOUR
	Hearth.hourly(g)
	eq(g.event.get("m", ""), "fever", "with the lanterns")
	# It is another family's turn after a while, and not before.
	g.event = {}
	young_of(g, family(g, {"kin": []}), 6)
	for days: int in [10, Hearth.REST]:
		for k: String in Hearth.matters(): if k != "fever": g.folks.did[k] = 1 << 40
		g.folks.next = 0
		g.time = g.folks.did.fever - g.folks.did.fever % Data.DAY + days * Data.DAY + 19 * Data.HOUR
		Hearth.hourly(g)
		eq(g.event.is_empty(), days == 10, "after %d days" % days)

func test_the_villages_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	var g := peopled(43)
	while Admission.free_beds(g) < 3: near(g, "dorm")
	var o := family(g, {"seen": 3, "regard": 40.0, "kin": []})
	var o2 := family(g, {"seen": 1})
	young_of(g, o, 14, 80)
	var s := Hearth.town(g, o)
	var e := {"id": "hearth", "m": "", "home": o.id, "kid": o.kin[0].name, "rival": o2.id, "one": g.disciples[1].id, "elder": o.kin[0].name, "town": s.name, "new": "Pear Bend"}
	for k: String in HearthLore.LIST:
		e.m = k
		g.event = e
		var v := Hearth.view(g)
		said[v.title] = 1
		said[v.text] = 1
		for x: Array in v.options:
			said[x[0]] = 1
			said[x[1]] = 1
		for x: Array in HearthLore.LIST[k].opts:
			for i: int in [2, 3, 7, 8]: if i < x.size() and x[i]: said[Hearth._fill(g, x[i], e)] = 1
	for k: String in HearthLore.ECHO: said[Hearth._fill(g, HearthLore.ECHO[k][1], e)] = 1
	for k: String in HearthLore.SAID: for x: String in HearthLore.SAID[k]: said[x.format({"fam": o.fam, "town": s.name, "kid": o.kin[0].name})] = 1
	for k: String in HearthLore.MEM: said[HearthLore.MEM[k] % o.kin[0].name if "%s" in HearthLore.MEM[k] else HearthLore.MEM[k]] = 1
	for x: Array in HearthLore.LIVES + HearthLore.REGARD + HearthLore.GROWS: said[x[1] + "."] = 1
	for k: String in HearthLore.WORK:
		said["%s at %s" % [HearthLore.WORK[k].name, s.name]] = 1
	for k: String in HearthLore.KIN: said["%s, 9 years old" % HearthLore.KIN[k]] = 1
	for x: String in HearthLore.VILLAGES: said[x] = 1
	for x: String in ["There is not enough rice", "Nobody goes hungry", "Trouble in the place", "The beasts have been there", "Our house there gives work", "Our carts come and go", "It is under our wing", "We keep the peace there",
		"Rice is dear at home", "There is nothing to work with", "The work goes well", "People are leaving the town", "The town is growing", "Our house there buys from them", "Their shop in our street", "A run of good luck", "A run of bad luck",
		"%s has grown. They have built a second row of houses, and are arguing about a name for the street." % s.name, "People are leaving %s. The last ones out have tied the shutters down." % s.name,
		"%s from %s has done well, and would like a shop in our street." % [o.who.name, s.name], "%s of %s has died. %s has taken over the house" % [Lives.short(o.who), s.name, o.kin[0].name],
		"There is nobody at home any more", "Somebody from home was in the street, and had brought buns", "They have only just had something from us", "Send them a sack of rice, 8 rice", "A day in the villages",
		"%s did not live through the fever" % o.kin[0].name, "Word from %s: %s did not live through the fever." % [s.name, o.kin[0].name], "Their family at %s has known us for years" % s.name, "The towns round us do well", "The towns round us are poor",
		"Nobody has come up our road yet. Open a market street, and people from the villages will come to buy.", "Families", "Towns", "These people have homes, children and debts. They remember how they were treated here, and so will their children.",
		"They asked, and nobody sells it", "They are not well", "People we know", "All 19 families", "They get by. They speak well of us.", "42 years old", "Fewer", "The %s family" % o.fam, "Looks for this in our street: Herb shop", "The house", "How it goes with them", "What they remember", "Far away", "Lives with us", "Has moved out",
		"A town that is fed grows, buys more, and sends more people up our road. A hungry one empties.", "It stands on our road. It is growing.", "480 people", "480 people. It is growing.", "Why people come and go", "People we know there", "What things cost there",
		"Somebody from the villages", "It has settled itself in the meantime.", "Townspeople 众生"] + Index.LIST.hearth.slice(2) + Steward.LESSONS.hearth.slice(0, 2): said[x] = 1
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

# --- 3.7: the town below the mountain ---

## A sect with a street and a gate, and `n` families who live below it.
func below(s := 51, n := 0) -> Dictionary:
	var g := peopled(s)
	g.goal = 12
	Sim.pay(g, {"wood": -400, "stone": -400, "spirit": -200, "herbs": -100, "rice": -300})
	ok(Roads.raise(g), "a gate")
	if n:
		var o := family(g, {"seen": 2, "regard": 20.0})
		g.below.state = 1
		g.below.first = o.id
		var at := Below.suggest(g)
		ok(at.has_area(), "somewhere to live")
		ok(Below.mark(g, at), "shown to them")
		Hearth._ours(g, func() -> void:
			for i in n - 1: Below.settle(g, Hearth._add(g, Hearth._places(g)[0], "farmer")))
		eq(Below.homes(g).size(), n, "%d houses" % n)
		for x: Dictionary in g.below.houses: x.until = 0
	return g

func test_a_town_is_founded() -> void:
	var g := below(51)
	eq(g.below.state, 0, "nobody has asked")
	ok(Below.about(g, "cart", {}).is_empty() == g.folks.homes.all(func(o: Dictionary) -> bool: return o.seen == 0) or Renown.grade(g) > 0, "strangers do not come with a bed")
	var o := family(g, {"seen": 2, "regard": 20.0})
	var e := Hearth.about(g, "cart")
	ok(not e.is_empty(), "somebody comes with a cart")
	e.home = o.id
	g.event = e
	Events.choose(g, 0)
	eq(g.below.state, 1, "they are waiting to be shown a place")
	ok(not Below.stands(g), "there is no town yet")
	var gate := Roads.gate_rect(g)
	ok(Below.field_problem(g, Rect2i(gate.position - Vector2i(5, 4), Below.FIELD)) != "", "not in our gate")
	var s := Below.suggest(g)
	eq(Below.field_problem(g, s), "", "there is a place")
	ok(Below.mark(g, s), "it is theirs")
	ok(Below.stands(g) and Below.lives(o), "the first family lives there")
	var x := Below.house_of(g, o)
	ok(s.encloses(Below.rect(x)), "on the land that was marked out")
	ok(g.floors.has(Below.door(g, x)), "with the door to a lane")
	ok(World.path(g, Vector2(Below.door(g, x)), Roads.root(g)).size() > 0, "one can walk up to the gate")
	ok(Roads.net(g).has(Below.door(g, x)), "all the way on a road")
	ok(World.place_problem(g, "dorm", x.x, x.y) != "", "nobody builds on top of them")
	eq(Hearth.where(g, o), g.below.name, "that is where they are from now")
	var was := Vector2i(x.x, x.y)
	ok(not Sim._paintable(g, "gravel", was) and not Sim._paintable(g, "lantern", was) and Sim._paintable(g, "wall", was), "nobody paves a kitchen")
	Below.give_way(g, [was])
	ok(Vector2i(x.x, x.y) != was and Below.at(g, Vector2i(x.x, x.y)).get("id", -1) == x.id, "whoever is in the way of a wall moves over")
	# Whoever is not shown a place finds one.
	var h := below(52)
	h.below.state = 1
	h.below.first = family(h, {"seen": 1}).id
	h.below.at = h.time - 4 * Data.DAY
	Below.hourly(h)
	ok(Below.stands(h), "nobody sits on a cart for ever")

func test_a_town_lives() -> void:
	var g := below(53, 5)
	var keep: int = g.rng
	var poor := Below.glad(g)
	for i in 12:
		g.time += Data.DAY
		Below.daily(g)
	eq(g.rng, keep, "its dice are its own")
	ok(Below.glad(g) < poor, "without a well and a school they grumble: %.0f" % Below.glad(g))
	var few := Below.chance(g)
	for k: String in BelowLore.NEEDS:
		eq(Below.need_problem(g, k), "", "the town could use a %s" % k)
		ok(Below.provide(g, k), k)
		ok(Below.need_problem(g, k) != "", "one thing after another")
	eq(g.below.houses.filter(func(x: Dictionary) -> bool: return x.k != "home").size(), 5, "five buildings")
	g.time += 3 * Data.DAY
	for o: Dictionary in Below.families(g): o.purse = 70.0
	for i in 30:
		g.time += Data.DAY
		g.stock.spirit += 5
		for k: String in ["well", "school"]: if Below.enough(g, k) == 0: Below.provide(g, k)
		Hearth.daily(g)
		Below.daily(g)
	ok(Below.chance(g) > few, "now people want to live here: %d%% against %d%%" % [Below.chance(g), few])
	print("    ", Below.appeal(g), Below.homes(g).size(), " rent %.1f cost %.1f " % [Below.rent(g), Below.upkeep(g)], Below.brings(g), " hands %d" % Below.hands(g))
	ok(Below.glad(g) > 58, "and are glad they came: %.0f" % Below.glad(g))
	ok(Below.homes(g).size() > 8, "the town has grown: %d" % Below.homes(g).size())
	ok(Below.homes(g).any(func(x: Dictionary) -> bool: return x.tier >= 1), "huts have become houses")
	ok(Below.rent(g) > 0 and Below.upkeep(g) > 0, "there is rent, and there are costs")
	ok(Below.brings(g).size() > 0 and Below.hands(g) > 0 and Below.customers(g) > 0, "they bring what they make, lend a hand and buy")
	var seen := {}
	for x: Dictionary in g.below.houses: for p: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
		ok(not seen.has(Vector2i(x.x, x.y) + p) and not g.floors.has(Vector2i(x.x, x.y) + p), "every house has its own ground")
		seen[Vector2i(x.x, x.y) + p] = true
	ok(Below.strollers(g) is Array, "people in the lanes")
	g.time = g.time - g.time % Data.DAY + 12 * Data.HOUR
	ok(Below.strollers(g).size() > 3, "and there they are")
	SaveGame.store(g, "user://below.save")
	var b: Dictionary = SaveGame.load_game("user://below.save")
	Sim.upgrade(b)
	Hearth.begin(b)
	eq(Below.homes(b).size(), Below.homes(g).size(), "it is all still there tomorrow")
	Below.daily(b)

func test_nobody_stays_where_life_is_hard() -> void:
	var g := below(54, 6)
	g.below.rent = 2
	g.below.scorn = g.time
	g.below.gate = "none"
	for o: Dictionary in Below.families(g): o.regard = -30.0
	for i in 20:
		g.time += Data.DAY
		Below.daily(g)
	ok(Below.homes(g).size() < 4, "they leave: %d" % Below.homes(g).size())
	ok(g.folks.homes.any(func(o: Dictionary) -> bool: return o.mem.any(func(m: Array) -> bool: return m[1] == BelowLore.MEM.left)), "and do not forget why")

func _raid_on(how: String, walls := false) -> Dictionary:
	var g := below(55, 9)
	Below.provide(g, "well")
	for o: Dictionary in Below.families(g): o.kin.append({"name": "Pear", "r": "parent", "born": g.time - 61 * Data.YEAR, "gift": 0, "at": ""})
	g.below.stance = how
	g.raids = 4
	g.raid_kind = "beast"
	g.next_raid = g.time + Data.HOUR * 3
	for i in 30 * Data.HOUR:
		if g.event: Events.choose(g, 0)
		Sim.step(g)
		if g.raids > 4 and not g.raiding and not g.below.raid: break
	return g

func test_the_town_is_reached_first() -> void:
	var lost := {}
	for how: String in ["in", "hold", "shut"]:
		var g := _raid_on(how)
		ok(not g.raiding and g.below.raid.is_empty(), "it is over: %s" % how)
		var ash: int = Below.homes(g).filter(func(x: Dictionary) -> bool: return x.ash).size()
		lost[how] = [ash, g.below.dead.size()]
		var o := Below.speaker(g)
		ok(o.mem.any(func(m: Array) -> bool: return m[1] == BelowLore.MEM[how]), "they remember it: %s" % how)
		if how == "in": eq(g.below.dead.size(), 0, "whoever is inside is safe")
		if how == "shut": ok(g.time - g.below.scorn < Data.DAY * 2 and o.regard < 10, "nobody forgets a shut gate")
	print("    houses burnt and people dead: ", lost)

func test_raiders_burn_houses() -> void:
	var g := below(56, 9)
	g.below.raid = {"at": g.next_raid, "how": "shut", "begun": true, "lost": 0, "dead": 0}
	for o: Dictionary in Below.families(g): for i in 4: o.kin.append({"name": "Pear%d" % i, "r": "child", "born": g.time - 9 * Data.YEAR, "gift": 0, "at": ""})
	g.raiding = true
	var e := {"id": 1, "aim": "town", "plain": "people", "atk": 60.0, "pos": Vector2.ZERO, "cool": 0, "kind": "Ash wolf", "human": false}
	for i in 60:
		var to: Variant = Below.mark_for(g, e)
		if to == null: break
		e.pos = Vector2(to)
		Below.sacks(g, e)
	eq(g.below.raid.lost, Below._limit(g), "they burn some, and then have had enough")
	ok(g.below.dead.size() > 0, "behind a shut gate people die")
	g.raiding = false
	Below._raids(g)
	ok(Hearth.about(g, "ash").size() > 0, "afterwards somebody asks about beams")
	g.event = Hearth.about(g, "ash")
	Events.choose(g, 0)
	ok(Below.homes(g).all(func(x: Dictionary) -> bool: return not x.ash), "and there are roofs again")

func test_the_master_is_asked_what_to_do() -> void:
	var g := below(57, 6)
	g.next_raid = g.time + 10 * Data.HOUR
	g.raid_warned = true
	Below.hourly(g)
	eq(g.event.get("m", ""), "below_raid", "the town has come up")
	eq(Tray.kind(g), "", "this cannot wait")
	var rice: int = g.stock.rice
	var v := Events.view(g)
	eq(v.options.size(), 3, "three ways")
	Events.choose(g, 0)
	eq(g.below.raid.how, "in", "the gate is open")
	ok(g.stock.rice < rice, "they have to eat")
	Below.hourly(g)
	ok(g.event.is_empty(), "nobody asks twice")
	# Whoever says the same thing twice is not asked again.
	g.below.raid = {}
	g.next_raid += 1
	Below.hourly(g)
	Events.choose(g, 0)
	eq(g.below.stance, "in", "twice is an order")
	# A standing order spares the question.
	var h := below(57, 6)
	h.below.stance = "hold"
	h.next_raid = h.time + 10 * Data.HOUR
	h.raid_warned = true
	Below.hourly(h)
	ok(h.event.is_empty() and h.below.raid.how == "hold", "the order stands")

func test_children_of_the_town() -> void:
	var g := below(58, 3)
	ok(Below.provide(g, "school"), "a school")
	g.time += 3 * Data.DAY
	ok(Below.works(g, "school"), "with a roof on")
	near(g, "outer")
	var o := Below.speaker(g)
	o.glad = 90.0
	o.kin = []
	var kid := young_of(g, o, 9)
	var big := young_of(g, o, 20)
	var n: int = g.outer.n
	Hearth._ours(g, func() -> void: for i in 900: Below._children(g, o))
	ok(kid.gift >= 72, "a teacher sees who hears the stones")
	eq(big.at, "own", "the others find work")
	eq(g.outer.n, n + 1, "in the outer court")

func test_matters_of_the_town() -> void:
	for k: String in BelowLore.LIST:
		for i in BelowLore.LIST[k].opts.size():
			var g := below(59, 0 if k == "cart" else 8)
			if k == "cart": family(g, {"seen": 3, "regard": 40.0})
			for n: String in BelowLore.NEEDS: if n != "clinic" and k != "cart": Below.provide(g, n)
			for x: Dictionary in g.below.houses: x.until = 0
			for r: String in ["wood", "rice", "herbs", "spirit", "meals"]: g.stock[r] = 200
			if k == "ash": for x: Dictionary in Below.homes(g).slice(0, 3): x.ash = true
			var e := Hearth.about(g, k)
			if k == "below_raid": e = {"id": "hearth", "m": k, "home": Below.speaker(g).id, "kid": "", "rival": -1, "one": -1, "elder": "", "town": g.below.name, "new": ""}
			ok(not e.is_empty(), "%s can happen" % k)
			if e.is_empty(): continue
			g.event = e
			var v := Events.view(g)
			ok(not "{" in v.title + v.text + str(v.options), "%s says everything: %s" % [k, v.options])
			ok(v.options[i][2], "%s can be answered" % k)
			Events.choose(g, i)
			ok(g.event.is_empty(), "%s is answered" % k)
			ok(not "{" in g.log[-1].text, g.log[-1].text)
			if k == "head" and i == 1: eq(g.below.head.home, e.rival, "the other one")
			if k == "flock" and i == 0: eq(Below.homes(g).size(), 10, "two huts more")

func test_the_town_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := {}
	var g := below(61, 8)
	var o := Below.speaker(g)
	var fam: String = o.fam
	var town: String = g.below.name
	var e := {"id": "hearth", "m": "", "home": o.id, "kid": "", "rival": Below.families(g)[1].id, "one": g.disciples[1].id, "elder": "", "town": town, "new": ""}
	for k: String in BelowLore.LIST:
		e.m = k
		g.event = e
		var v := Hearth.view(g)
		said[v.title] = 1
		said[v.text] = 1
		for x: Array in v.options:
			said[x[0]] = 1
			said[x[1]] = 1
		for x: Array in BelowLore.LIST[k].opts:
			for i: int in [2, 3, 7, 8]: if i < x.size() and x[i]: said[Hearth._fill(g, x[i], e)] = 1
	for k: String in BelowLore.SAID: for x: String in BelowLore.SAID[k]: said[x] = 1
	for x: String in BelowLore.MEM.values(): said[x % o.kin[0].name if "%s" in x else x] = 1
	for x: Array in BelowLore.SIZES + BelowLore.GLAD: said[x[1]] = 1
	for x: Array in BelowLore.GLAD: said[x[1] + "."] = 1
	for x: Array in BelowLore.RENT: said[x[0]] = 1
	for x: String in BelowLore.HOUSES + BelowLore.GATE.values() + BelowLore.STANCE.values() + BelowLore.NAMES + BelowPage.TABS + Below.HAS.values() + Below.SHORT.values() + Below.LACKS.values(): said[x] = 1
	for n: Dictionary in BelowLore.NEEDS.values():
		said[n.name] = 1
		said[n.text] = 1
	# What the rules themselves have to say, by looking for every sentence in them.
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for f: String in ["res://sim/below.gd", "res://ui/below_page.gd"]:
		for line: String in FileAccess.get_file_as_string(f).split("\n"):
			if line.strip_edges().begins_with("##") or line.strip_edges().begins_with("#"): continue
			for m in quoted.search_all(line):
				var t := m.get_string(1)
				if not " " in t or t.begins_with("res:") or t.contains("%+") or t == "%s %s": continue
				t = t.replace("%.1f", "3.4").replace("%d", "7").replace("%%", "%").strip_edges()
				said[t.replace("%s", fam)] = 1
	for x: String in Index.LIST.below.slice(2) + Steward.LESSONS.foot.slice(0, 2) + ["%s at %s" % [HearthLore.WORK[o.work].name, town], "Tap where the town should stand, outside the walls. The houses will stand along its lanes.", "Settle them here", "Land for the town", "What they think of the town", "The town below the gate", "Build it, 26 timber, 5 herbs", "Make it larger, 54 timber, 5 spirit stones"]: said[x] = 1
	for t: String in said:
		var zh := Zh.of(t)
		if OS.get_environment("SAID"): print(t.replace("\n", " / "), "  =>  ", zh.replace("\n", " / "))
		ok(not latin.search(zh), "in Chinese: %s => %s" % [t, zh])
	Zh.turn(false)

func test_what_was_said_at_the_gate_holds() -> void:
	var g := below(62, 6)
	g.raids = 4
	g.raid_kind = "beast"
	g.next_raid = g.time + 5 * Data.HOUR
	g.raid_warned = true
	Below.hourly(g)
	eq(g.event.get("m", ""), "below_raid", "they ask")
	Events.choose(g, 2)
	var how := ""
	for i in 12 * Data.HOUR:
		if g.event: Events.choose(g, 0)
		Sim.step(g)
		if g.below.raid.get("begun", false):
			how = g.below.raid.how
			break
	eq(how, "shut", "and the answer stands when they come")
	ok(g.enemies.any(func(e: Dictionary) -> bool: return e.aim == "town"), "some of them go for the houses")
	ok(g.enemies.size() < 3 or g.enemies.any(func(e: Dictionary) -> bool: return e.aim != "town"), "and some for us")

# --- the master's hand 御物 ---

func hand_ready(g: Dictionary) -> Dictionary:
	for d: Dictionary in g.disciples:
		d.task = {}
		d.food = 95.0
		d.rest = 95.0
		d.loyal = 90.0
		d.mood = 80.0
	g.time = 9 * Data.HOUR
	return g.disciples[1]

func test_hand_places() -> void:
	var g := rich()
	var d := hand_ready(g)
	for t: String in Hand.ROOMS:
		var r := put(g, t)
		var o := Hand.at_room(g, d, r)
		ok(o.has("kind") and Hand.NAMES.has(o.kind), "%s means something" % t)
		eq(Board.KINDS.has(o.like), true, "%s is like a paper on the board" % t)
		ok(o.no == "" or o.no is String, "%s says why not" % t)
	var yard: Dictionary = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "yard")[0]
	d.skills.combat = 1.0
	var low: int = Hand.at_room(g, d, yard).fit
	d.skills.combat = 14.0
	ok(Hand.at_room(g, d, yard).fit > low + 20, "a better hand gets a better number")
	yard.done = false
	yard.progress = 0.2
	eq(Hand.at_room(g, d, yard).kind, "build", "an unfinished house wants builders")
	var field: Dictionary = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "field")[0]
	field.growth = 0.4
	eq(Hand.at_room(g, d, field).no, "It is still growing", "green rice is left alone")
	field.growth = 1.0
	eq(Hand.at_room(g, d, field).no, "", "ripe rice is not")
	g.stock.rice = 0
	eq(Hand.at_room(g, d, g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "kitchen")[0]).no, "There is no rice", "nothing to cook")
	eq(Hand.at_room(g, d, {"id": 1, "type": "tower", "done": true, "x": 0, "y": 0}), {}, "a tower needs nobody")

func test_hand_works_on() -> void:
	var g := rich()
	var d := hand_ready(g)
	var tree: Dictionary = g.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "tree" and n.regrow <= g.time and World.reachable(g, n.x, n.y))[0]
	var said := {}
	for i in 40:
		said = Hand.drop(g, d, Hand.at_node(g, d, tree))
		if said.yes: break
		d.refused = 0
	ok(said.yes, "somebody loyal goes to the tree")
	eq([d.task.kind, d.task.node], ["gather", tree.id], "and takes the axe")
	ok(d.pos.distance_to(Vector2(tree.x, tree.y)) < 2, "standing beside it")
	var kinds := {}
	var fell := 0
	for i in 5 * Data.HOUR:
		var was: int = d.task.get("node", -1)
		Sim.step(g)
		if g.event: Events.choose(g, 0)
		kinds[d.task.get("kind", "")] = true
		if was >= 0 and d.task.get("node", -1) != was: fell += 1
	ok(fell >= 2, "one tree after another (%d)" % fell)
	ok(d.has("led"), "for half a day")
	ok(not kinds.has("meditate") and not kinds.has("chat"), "and nothing else in between")
	d.led.until = g.time
	d.task = {}
	ok(not Hand.again(g, d) and not d.has("led"), "then they are free again")

func test_hand_can_be_refused() -> void:
	var g := rich()
	var d := hand_ready(g)
	var r := put(g, "yard")
	var o := Hand.at_room(g, d, r)
	var willing := Hand.odds(g, d, o)
	ok(willing >= 75, "an ordinary wish is mostly granted: %d" % willing)
	d.loyal = 5.0
	d.mood = 20.0
	d.refused = 2
	var sour := Hand.odds(g, d, o)
	ok(sour < willing - 35, "but not by somebody who has had enough: %d" % sour)
	var at: Vector2 = d.pos
	var no := {}
	for i in 60:
		no = Hand.drop(g, d, o)
		if not no.yes: break
		d.erase("led")
		d.pos = at
		d.task = {}
	ok(not no.yes and no.line != "", "they say why")
	ok(d.pos == at and not d.has("led"), "and stay where they were")
	ok(d.refused >= 3, "asking again is harder")
	var me := Myself.here(g)
	if me: eq(Hand.odds(g, me, Hand.at_room(g, me, r)), 100, "nobody refuses themselves")
	d.downed = true
	ok(Hand.problem(g, d) != "", "the fallen are not picked up")
	d.downed = false
	Combat._spawn(g, "beast")
	ok(Hand.problem(g, d) != "", "nor anybody in a fight")

func test_hand_brings_people_together() -> void:
	var g := rich()
	var d := hand_ready(g)
	var o: Dictionary = g.disciples[2]
	o.stage = d.stage
	eq(Hand.at_person(g, d, d), {}, "not with themselves")
	eq(Hand.at_person(g, d, o).kind, "chat", "two people talk")
	o.hp = Person.max_hp(o) * 0.4
	eq(Hand.at_person(g, d, o).kind, "treat", "the hurt are cared for")
	o.hp = Person.max_hp(o)
	d.stage = o.stage + 3
	eq(Hand.at_person(g, d, o).kind, "teach", "juniors are taught")
	d.stage = o.stage
	Person.change_bond(g, d, o, -80)
	if Lives.age(g, d) >= 16 and Lives.age(g, o) >= 16: eq(Hand.at_person(g, d, o).kind, "spar", "rivals cross swords")
	for i in 40:
		d.refused = 0
		if Hand.drop(g, d, Hand.at_person(g, d, o)).yes: break
	eq(d.task.get("with", -1), o.id, "and they turn to each other")
	var c := World.center(g)
	Hand.drop(g, d, Hand.at_ground(g, c))
	eq(d.pos, Vector2(c), "on bare ground they are only set down")

func test_hand_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said: Array = Hand.NAMES.values()
	var file := FileAccess.get_file_as_string("res://sim/hand.gd")
	for m in RegEx.create_from_string('(?:return|no = |line": )"([A-Z][^"]+)"').search_all(file): said.append(m.get_string(1))
	for m in RegEx.create_from_string('\\["([A-Z][^"]+)", -?[0-9]+\\]').search_all(file): said.append(m.get_string(1))
	said.append_array(["Yes, master.", "At once.", "Gladly.", "Nobody is hurt", "Enough hands are at it", "They have no time now"])
	ok(said.size() > 30, "%d things are said" % said.size())
	for t: String in said: ok(not latin.search(Zh.of(t)), "in Chinese: %s => %s" % [t, Zh.of(t)])
	Zh.turn(false)

func test_hand_points_at_the_land() -> void:
	var g := rich()
	for d: Dictionary in g.disciples:
		hand_ready(g)
		d.prio.gather = 2
	var c := World.center(g)
	var trees: Array = g.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "tree" and Hand.may_mark(g, n) and World.reachable(g, n.x, n.y))
	trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.y).distance_to(c) > Vector2(b.x, b.y).distance_to(c))
	var ids: Array = trees.filter(func(n: Dictionary) -> bool: return Vector2(n.x, n.y).distance_to(c) < 30).slice(0, 4).map(func(n: Dictionary) -> int: return n.id)
	eq(ids.size(), 4, "four trees that nobody would choose first")
	var gone := Hand.point(g, ids, [], [])
	ok(gone.size() >= 1, "somebody goes at once")
	ok(ids.has(Person.find(g, gone[0]).task.node), "to one of them")
	var taken: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("node", -1) >= 0).map(func(d: Dictionary) -> int: return d.task.node)
	eq(taken.size(), taken.reduce(func(a: Dictionary, x: int) -> Dictionary: return a.merged({x: 1}), {}).size(), "each to another")
	for i in Data.DAY * 2:
		if g.event: Events.choose(g, 0)
		Sim.step(g)
		if Hand.marks(g).is_empty(): break
	ok(Hand.marks(g).is_empty(), "all are cut in two days, %d left" % Hand.marks(g).size())
	Hand.point(g, trees.slice(-2).map(func(n: Dictionary) -> int: return n.id), [], [])
	Hand.unmark(g, Hand.marks(g).keys())
	eq(Hand.marks(g).size(), 0, "and a sign can be taken away")
	var f := put(g, "field")
	hand_ready(g)
	for d: Dictionary in g.disciples: for k: String in ["load", "loads", "led"]: d.erase(k)
	f.growth = 0.5
	Hand.point(g, [], [f.id], [])
	ok(not f.has("wish"), "green rice is not marked")
	f.growth = 1.0
	var reaper := Hand.point(g, [], [f.id], [])
	ok(f.has("wish") and reaper.size() == 1 and Person.find(g, reaper[0]).task.kind == "farm", "ripe rice is, and somebody comes")
	f.growth = -1.0
	Hand.errand(g, g.disciples[0])
	ok(not f.has("wish"), "the sign goes when it is done")
	Goods.fresh(g)
	g.goods.heaps.append({"id": 77, "x": c.x + 3, "y": c.y + 3, "res": {"wood": 5}, "since": g.time})
	hand_ready(g)
	var porter := Hand.point(g, [], [], [77])
	eq(Person.find(g, porter[0]).task.get("heap", -1) if porter else -1, 77, "goods that are tapped are fetched")
	var kept: Dictionary = bytes_to_var(var_to_bytes(g))
	ok(kept.goods.heaps[-1].has("wish"), "and the save remembers")

## A roof that stands open calls louder from day to day, or it would wait behind every chat of a small sect.
func test_an_open_roof_calls() -> void:
	var g := Sim.new_game(5, "Roof")
	var r := {"done": false, "since": g.time}
	ok(is_equal_approx(Works.call_for(g, r), 1.6), "a new roof calls as it always did")
	g.time += Data.DAY
	var later := Works.call_for(g, r)
	ok(later > 1.6, "after a day it calls louder (%.2f)" % later)
	g.time += Data.DAY * 9
	ok(is_equal_approx(Works.call_for(g, r), 1.6 * 1.8), "but never without end")
	ok(is_equal_approx(Works.call_for(g, {"done": false}), 1.6), "and an old save is no trouble")
	while Person.folk(g).size() < 18: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	ok(is_equal_approx(Works.call_for(g, r), 1.6), "a large sect needs no such call")

## Beginners leave the raiders to those who can deal with them.
func test_beginners_stay_back() -> void:
	var g := game(4)
	while g.disciples.size() < 12: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.stage = 0
		d.traits.erase("timid")
		d.hp = Person.max_hp(d)
		Person.set_focus(d, "balanced")
	var folk: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not Myself.is_me(d))
	var new_: Dictionary = folk[-1]
	ok(Combat.wants_to_fight(g, new_), "while all are beginners, beginners fight")
	for i in Combat.ENOUGH:
		folk[i].stage = 3
		folk[i].hp = Person.max_hp(folk[i])
	g.time += 40
	ok(not Combat.wants_to_fight(g, new_), "they stay back once there are others")
	ok(Combat.wants_to_fight(g, folk[0]), "and the others stand")
	eq(Battle.line(g).size(), g.disciples.filter(func(d: Dictionary) -> bool: return d.stage > 1 or Myself.is_me(d)).size(), "so nobody counts them for the enemy")
	g.battle.stations[new_.id] = "gate"
	ok(Combat.wants_to_fight(g, new_), "a place in the plan is an order")
	g.battle.stations.clear()
	Person.set_focus(new_, "guard")
	ok(Combat.wants_to_fight(g, new_), "and so is the watch")
	Person.set_focus(new_, "balanced")
	g.band = {"kind": "thief", "seen": true}
	ok(Combat.wants_to_fight(g, new_), "thieves are everybody's business")
	g.band = {}
	folk[0].downed = true
	g.time += 40
	ok(Combat.wants_to_fight(g, new_), "and when the strong fall, all come")

## An audience does not wait half the day for whoever has the longest way.
func test_court_begins_in_time() -> void:
	var g := game(5)
	while g.disciples.size() < 9: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var spot := Sim.suggest(g, "great", "timber")
	g.rooms.append({"id": 9998, "type": "great", "mat": "timber", "x": spot.x, "y": spot.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 1})
	var on := {"kind": "talk", "a": -1, "b": -1, "rule": "", "until": g.time}
	g.court.on = on
	var there := Vector2(World.room_rect(Court.hall(g)).get_center())
	for d: Dictionary in g.disciples:
		d.pos = there
		d.task = {"kind": "court", "path": [], "room": 9998, "left": 99, "pos": Vector2i(there)}
	ok(not Court._awaited(g), "with everybody there it begins")
	var far := func(n: int) -> void:
		for i in n:
			g.disciples[i].pos = Vector2(1, 1)
			g.disciples[i].task.path = [Vector2i(2, 2)]
	far.call(2)
	ok(not Court._awaited(g), "nobody waits for the last two of nine")
	on.a = g.disciples[1].id
	ok(Court._awaited(g), "but for whoever it is about")
	on.a = -1
	far.call(5)
	ok(Court._awaited(g), "and for the greater part")
	g.time += Court.LATE * Data.HOUR
	ok(not Court._awaited(g), "though not for ever")
	# A talk is for whoever set out to hear it, also for those the hall did not wait for.
	g.time -= Court.LATE * Data.HOUR
	for d: Dictionary in g.disciples:
		d.pos = there
		d.heard = 0
		d.task = {"kind": "court", "path": [], "room": 9998, "left": 99, "pos": Vector2i(there)}
	far.call(2)
	g.disciples[8].task = {}
	Court._close(g)
	ok(g.disciples[0].heard > g.time and g.disciples[7].heard > g.time, "those on the path have the talk as well")
	ok(g.disciples[8].heard <= g.time, "whoever was not coming does not")

## A step in many small parts is the same step.
func test_step_in_parts() -> void:
	for many: bool in [false, true]:
		var ends := []
		for sliced: bool in [false, true]:
			var g := game(11)
			if many: for i in 40: g.disciples.append(Person.create(g, Vector2(World.center(g)) + Vector2(i % 8, i / 8)))
			g.time = Data.DAY - 90
			for i in 220:
				if sliced:
					var n := 0
					while not Sim.part(g, 0): n += 1
					if many and i == 5: ok(n > 40, "put down after every one of them (%d)" % n)
				else: Sim.step(g)
				if g.event: Events.choose(g, 0)
			ends.append([g.time, g.seed, hash(var_to_str(g))])
		eq(ends[1], ends[0], "%s: the same world in the end" % ("a crowd" if many else "a few"))
	var g := game(3)
	var now: int = g.time
	ok(not Sim.part(g, 0), "begun")
	Sim.through(g)
	eq(g.time, now + 1, "brought to its end")
	ok(Sim._turn.is_empty(), "with nothing left over")
	Sim.part(g, 0)
	var other := game(4)
	Sim.step(other)
	ok(Sim._turn.is_empty(), "another game does not take up the step of this one")
	# What the master begins between two parts stays in their hand.
	Sim.part(g, 0)
	g.event = {"id": "talk", "mine": true}
	while not Sim.part(g, 0): pass
	eq(g.event.get("id", ""), "talk", "and is not laid in the tray")

## A save that is packed piece by piece is the same file, and nobody can be caught halfway into it.
func test_save_in_pieces() -> void:
	var g := game(5)
	for i in 30: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var p := "user://pieces.save"
	SaveGame.begin(g)
	var raw := PackedByteArray()
	var n := 0
	while raw.is_empty():
		raw = SaveGame.more(0)
		n += 1
	ok(n > 30, "in many pieces (%d)" % n)
	ok(raw == var_to_bytes(g), "the same bytes")
	ok(not SaveGame.packing(), "and done")
	ok(SaveGame._put(raw, p) and SaveGame._read(p).disciples.size() == g.disciples.size(), "it can be read")
	SaveGame.begin(g)
	for i in 12: SaveGame.more(0)
	g.disciples.pop_back()
	Sim.say(g, "Somebody left while the save was being packed.")
	raw = PackedByteArray()
	while raw.is_empty(): raw = SaveGame.more(0)
	ok(raw == var_to_bytes(g), "what changes meanwhile makes it begin again")
	SaveGame.begin(g)
	SaveGame.more(0)
	SaveGame.drop()
	ok(not SaveGame.packing(), "given up")
	DirAccess.remove_absolute(p)

## After something is built only what is different is worked out again. It has to come to the same as starting from nothing.
func test_land_worked_over() -> void:
	var g := game(8)
	for t: String in ["dorm", "warehouse" if Data.ROOMS.has("warehouse") else "kitchen", "yard"]: put(g, t)
	var c := World.center(g)
	var look := func() -> Array:
		var f := QiFlow.field(g)
		var ways := []
		for i in 24:
			var to := c + Vector2i((i * 7) % 31 - 15, (i * 11) % 27 - 13)
			ways.append(World.path(g, Vector2(c), to))
			ways.append(Roads._line(g, c, to))
		return [f.box, f.qi, f.from, f.springs, f.house, Goods.reach(g).duplicate(), Precinct.plot(g).map(func(n: Dictionary) -> int: return n.id), Slope.edges(g).duplicate(), ways]
	var forget := func() -> void:
		QiFlow._kept = []
		QiFlow._land = []
		QiFlow._way = []
		Goods._reach = []
		Goods._plain = []
		Precinct._plots = []
		Slope._edge = []
		Roads._for = []
		Roads._grid = null
		World._astar = null
		World._for = -1
		Crowd._of = []
	for k in 7:
		match k:
			1: for i in 9: g.floors[c + Vector2i(4 + i, 6)] = "path"
			2: for i in 7: g.walls[c + Vector2i(3 + i, 9)] = true
			3: g.rooms[0].x += 1
			4: for i in 7: g.walls.erase(c + Vector2i(3 + i, 9))
			5: for i in 4: g.floors.erase(c + Vector2i(4 + i, 6))
			6: g.nodes.remove_at(10)
		g.edit_n += 1
		var one: Array = look.call()
		forget.call()
		var two: Array = look.call()
		ok(one == two, "the same after change %d" % k)

## The strongest come first, and people keep apart by name.
func test_strongest_first() -> void:
	var g := game(9)
	for i in 30: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var all: Array = Person.strongest(g.disciples.duplicate())
	for i in all.size() - 1: if Person.might(all[i]) < Person.might(all[i + 1]): ok(false, "in order")
	eq(all.size(), g.disciples.size(), "everybody is in it")
	var names := {}
	for d: Dictionary in g.disciples: names[d.name] = true
	eq(names.size(), g.disciples.size(), "no two of one name")

# --- 3.9: what happens is seen in the valley ---

func _played(id: String, more := {}, small := true) -> Dictionary:
	var g := staffed(71, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	g.time = 10 * Data.HOUR
	for d: Dictionary in g.disciples: d.merge({"food": 90.0, "rest": 90.0, "task": {}}, true)
	_asked(g, id, more)
	if not g.event.has("who"): g.event.who = g.disciples[0].id
	Tray.lay(g, small)
	return g

func test_scene_quarrel() -> void:
	var g := staffed(71, 8)
	var a: Dictionary = g.disciples[1]
	var b: Dictionary = g.disciples[2]
	g = _played("quarrel", {"who": a.id, "other": b.id})
	a = Person.find(g, a.id)
	b = Person.find(g, b.id)
	eq(g.scenes.size(), 1, "a quarrel is a scene")
	var s: Dictionary = g.scenes[0]
	ok(s.kind == "pair" and s.hot, "with two in it, and loud")
	for i in 400: if not Scenes.there(g, s): Sim.step(g)
	ok(Scenes.there(g, s), "they walk up to each other")
	ok(a.pos.distance_to(b.pos) < 1.5, "and stand face to face")
	ok(not Steward.asks(g).any(func(x: Dictionary) -> bool: return x.to == -34), "the desk does not call the master for it")
	# Somebody else goes between them.
	var c: Dictionary = g.disciples[3]
	ok(Scenes.under(g, c, Vector2(s.at)) == s and Scenes.under(g, a, Vector2(s.at)).is_empty(), "a third can be set down among them, not one of the two")
	var o := Scenes.offer(g, c, s)
	ok(o.fit >= 5 and o.fit <= 95, "with a chance to make peace")
	ok(Scenes.send(g, c, s) != "", "they do what they can")
	ok(g.scenes.is_empty() and g.tray.list.is_empty() and g.event.is_empty(), "and it is over")
	ok(a.task.get("kind", "") != "row", "everybody goes back to their day")
	# Pulled apart.
	g = _played("quarrel", {"who": a.id, "other": b.id})
	ok(Scenes.part(g, g.scenes[0]) and g.scenes.is_empty(), "or they are pulled apart")
	# Left alone.
	g = _played("quarrel", {"who": a.id, "other": b.id})
	for i in Scenes.SOON * Data.HOUR + 40: Sim.step(g)
	ok(not g.scenes.any(func(x: Dictionary) -> bool: return x.id == "quarrel" and x.since < 11 * Data.HOUR), "or it settles itself before the day is over")

func test_scene_stranger() -> void:
	var new := Person.create(game(72), Vector2.ZERO)
	new.id = 7001
	var g := _played("wanderer", {"recruit": new}, false)
	var s: Dictionary = g.scenes[0]
	eq(s.kind, "gate", "a stranger waits at the gate")
	eq(Scenes.callers(g).size(), 1, "and can be seen")
	for i in 900: if s.guests[0].path: Sim.step(g)
	ok(s.guests[0].pos.distance_to(Vector2(s.at)) < 1.5, "they walk up to it")
	ok(not g.guests.has(s.guests[0]), "without keeping other things from happening")
	eq(Scenes.lead(g, s, Vector2(World.center(g))).i, 0, "led in, they stay")
	var c := Vector2(World.center(g))
	var out := Vector2(Scenes.threshold(g)) + (Vector2(Scenes.threshold(g)) - c).normalized() * 6
	eq(Scenes.lead(g, s, out).i, 2, "led out, they go")
	eq(Scenes.lead(g, s, Vector2(s.at)).way, 0, "set down where they stood, nothing changes")
	var at: Vector2 = s.guests[0].pos
	ok(Scenes.settle(g, s, 0), "the hand answers")
	ok(g.disciples.any(func(d: Dictionary) -> bool: return d.id == 7001 and d.pos == at), "they are one of us, and stand where they stood")
	ok(g.scenes.is_empty() and g.guests.is_empty(), "and are no guest any more")
	g = _played("refugees", {}, false)
	eq(Scenes.callers(g).size(), 3, "families come together")
	g.stock.rice = 0
	ok(Scenes.lead(g, g.scenes[0], c).no != "", "nobody is fed from an empty store")
	ok(not Scenes.settle(g, g.scenes[0], 0) and g.tray.list.size() == 1, "and the question stays")
	ok(Scenes.settle(g, g.scenes[0], 1), "they can be sent on")
	eq(g.guests.size(), 3, "and walk away")
	for i in 1200: Sim.step(g)
	ok(g.guests.is_empty(), "out of the valley")

func test_scene_find() -> void:
	var g := _played("herbs")
	var s: Dictionary = g.scenes[0]
	eq(s.thing, "flowers", "flowers glow where they were seen")
	var d: Dictionary = g.disciples[4]
	var r := Hand.drop(g, d, Scenes.offer(g, d, s))
	if not r.yes:
		d.loyal = 100
		for i in 40: if not r.yes: r = Hand.drop(g, d, Scenes.offer(g, d, s))
	ok(r.yes and g.scenes.is_empty(), "whoever is set down there climbs for them")
	ok(g.log.any(func(l: Dictionary) -> bool: return l.who == d.id), "and nobody else")
	# Saved and loaded, the scene still belongs to its letter.
	g = _played("herbs")
	SaveGame.store(g, "user://scene.bin")
	var h: Dictionary = SaveGame.load_game("user://scene.bin")
	Sim.upgrade(h)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://scene.bin"))
	Sim.step(h)
	eq(h.scenes.size(), 1, "it is still there after loading")
	ok(Scenes.settle(h, h.scenes[0], 1) and h.scenes.is_empty(), "and can be answered")
	h.erase("scenes")
	Sim.upgrade(h)
	eq(h.scenes, [], "an old save has none")

func test_scene_small_things_are_seen() -> void:
	var g := staffed(73, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	g.karma.on = true
	g.time = 10 * Data.HOUR + 1
	g.next_event = 0
	g.heard = -99999
	for i in 12 * Data.DAY:
		for k: String in ["rice", "meals"]: g.stock[k] = 200
		g.next_raid = g.time + 99999
		Sim.step(g)
		if g.event: Events.choose(g, 0)
		g.event = {}
		g.enemies.clear()
		if g.scenes.any(func(s: Dictionary) -> bool: return Scenes.letter(g, s.sid).get("small", false)): break
	ok(g.scenes.any(func(s: Dictionary) -> bool: return Scenes.letter(g, s.sid).get("small", false)), "small matters are played out where they can be seen")
	ok(g.scenes.size() <= Scenes.MOST, "not too many at once")

func test_scenes_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["Let them see to it", "Send them there", "Leave them to it", "Not now", "Having words with Lin Yun" , "Time has settled it"]
	for k: String in Scenes.SAY: said += Scenes.SAY[k]
	for x: String in said:
		var t := Zh.of(x).replace("Lin Yun", "")
		ok(latin.search(t) == null, "%s has its Chinese: %s" % [x, t])
	Zh.turn(false)

# --- 4.0, the master's hand in the big moments ---

func _fray(s := 5) -> Dictionary:
	var g := raid(s)
	var c := Vector2(World.center(g))
	while g.disciples.size() < 9: g.disciples.append(Person.create(g, c))
	for d: Dictionary in g.disciples: d.merge({"hp": 9999.0, "pos": c + Vector2(d.id % 3, d.id % 2), "ill": {}, "food": 90.0, "rest": 90.0}, true); d.prio.guard = 3
	for e: Dictionary in g.enemies: e.hp = 99999.0; e.max_hp = 99999.0
	g.battle.auto = false
	for i in 80: Sim.step(g)
	return g

func test_baton_lines() -> void:
	var g := _fray()
	ok(Battle.on(g), "a battle")
	var f := Zhen.of(g, "us")
	ok(not f.is_empty(), "somebody stands in a formation")
	var c := Vector2(World.center(g))
	var spot := Vector2(-1, -1)
	for y in range(-7, 8): for x in range(-7, 8):
		var p := c + Vector2(x, y)
		if spot.x < 0 and p.distance_to(f.at) > 5 and Baton.line_problem(g, p - Vector2(1.5, 0), p + Vector2(1.5, 0)) == "" and World.path(g, f.at, Vector2i(p)): spot = p
	ok(spot.x >= 0, "there is room for a line")
	var n := Baton.line(g, spot - Vector2(1.5, 0), spot + Vector2(1.5, 0), f.who.duplicate())
	eq(n, f.who.size(), "the whole team takes the line")
	ok(not g.battle.auto, "the master has spoken")
	var before: float = f.at.distance_to(spot)
	for i in 160: Sim.step(g)
	f = Zhen.of(g, "us")
	ok(f.at.distance_to(spot) < minf(1.0, before), "and forms up on it")
	ok(absf(f.way.dot(Vector2.RIGHT)) < 0.3, "with its front to the line")
	Battle.order(g, "charge")
	eq(Baton.told(g), [], "an order for everybody takes it back")
	eq(g.battle.order, "charge", "and holds")
	ok(Baton.line(g, spot, spot + Vector2(20, 0)) >= 0, "a line without a team asks the nearest")
	for t: Dictionary in Baton.told(g): for id: int in t.who: eq(Baton.told(g).filter(func(o: Dictionary) -> bool: return id in o.who).size(), 1, "nobody is told two things")

func test_baton_sends_a_team() -> void:
	var g := _fray(6)
	var f := Zhen.of(g, "us")
	var e: Dictionary = g.enemies[-1]
	var other: Dictionary = g.enemies[0]
	ok(Baton.send(g, f.who, e), "a team is sent onto somebody")
	for id: int in f.who:
		eq(Baton.mark(g, id).id, e.id, "each of them knows whom")
		eq(Combat._pick(g, Person.find(g, id), Person.find(g, id).pos).id, e.id, "and goes for nobody else")
	var hp: float = e.hp
	for i in 200: Sim.step(g)
	ok(e.hp < hp, "they reach them")
	g.enemies.erase(e)
	Baton.tick(g)
	eq(Baton.told(g), [], "it is over when they are down")
	ok(not Baton.send(g, f.who, e) and Baton.send(g, [f.who[0]], other), "only somebody who is there")

func test_baton_reads_signs() -> void:
	var line := PackedVector2Array()
	var ring := PackedVector2Array()
	var wave := PackedVector2Array()
	for i in 40:
		line.append(Vector2(i * 6, i * 2 + sin(i) * 2))
		ring.append(Vector2.from_angle(i * TAU / 38) * Vector2(90, 70))
		wave.append(Vector2(i * 7, sin(i * 0.33) * 45))
	eq(Baton.read(line), "sword", "a straight cut")
	eq(Baton.read(ring), "bell", "a ring")
	var back := ring.duplicate()
	back.reverse()
	eq(Baton.read(back), "bell", "either way round")
	eq(Baton.read(wave), "spring", "a wave")
	var tail := PackedVector2Array([ring[0] - Vector2(0, 90), ring[0] - Vector2(0, 45)])
	tail.append_array(ring)
	eq(Baton.read(tail), "bell", "a ring with a tail is still a ring")
	var hook := PackedVector2Array([Vector2(100, 330)])
	for i in 41: hook.append(Vector2(216, 430) + Vector2.from_angle(PI + i * TAU / 40) * Vector2(116, 90))
	eq(Baton.read(hook), "bell", "or with a hook")
	eq(Baton.read(PackedVector2Array([Vector2.ZERO, Vector2(3, 3), Vector2(5, 5), Vector2(6, 6)])), "", "a touch is nothing")

func test_baton_casts() -> void:
	var g := _fray(7)
	var a: Dictionary = g.enemies[0]
	for e: Dictionary in g.enemies: e.pos = a.pos + Vector2(9, 9)
	a.pos -= Vector2(9, 9)
	var hp: float = a.hp
	var far: float = g.enemies[-1].hp
	ok(Baton.cast(g, "sword", [a.pos - Vector2(3, 0), a.pos + Vector2(3, 0)]), "a cut is drawn")
	ok(a.hp < hp and g.enemies[-1].hp == far, "and takes who stands on it, and nobody else")
	ok(not Baton.cast(g, "bell", [a.pos, a.pos, a.pos]), "once in a raid")
	g.battle.used = false
	for e: Dictionary in g.enemies: e.cool = 0
	var p: Vector2 = a.pos
	ok(Baton.cast(g, "bell", [p + Vector2(-2, -2), p + Vector2(2, -2), p + Vector2(2, 2), p + Vector2(-2, 2)]), "a ring is drawn")
	ok(a.cool > g.enemies[-1].cool and g.enemies[-1].cool > 0, "it holds everybody, those inside for longer")

func test_hands_on_iron_and_lightning() -> void:
	eq(Baton.timing(0.0), 1.0, "on the beat")
	eq(Baton.timing(-0.5), 0.0, "far too early")
	ok(Baton.timing(0.12) > Baton.timing(0.2), "nearer is better")
	var hurt := [0, 0]
	for i in 2:
		var g := staffed(9)
		var d: Dictionary = g.disciples[0]
		for k in 40:
			g.trib = {"who": d.id, "hp": 9999.0, "max_hp": 9999.0, "qi": 100, "wave": 5, "temper": 0, "stage": 6, "ward": 0, "ready": 0, "result": "", "last": ""}
			Trib.strike(g, "endure", float(i))
			hurt[i] += 9999 - g.trib.hp
	ok(hurt[1] < hurt[0] * 0.76 and hurt[1] > hurt[0] * 0.64, "a caught bolt takes a third less")
	var took := [0, 0]
	var g := staffed(9)
	put(g, "forge")
	for i in 2:
		for k in 300:
			var it := Items.make(g, "weapon", "sword", 4)
			it.forged = 8
			for r: String in ["ore", "spirit"]: g.stock[r] = 999
			if Arms.temper_problem(g, it) == "" and Arms.temper(g, it, float(i)) > 0: took[i] += 1
	ok(took[1] > took[0], "good blows help the iron: %s" % str(took))

func test_the_bell_calls() -> void:
	var g := staffed(9, 8)
	ok(Baton.ring_problem(g) != "" and Baton.ring(g) == 0, "without a bell nobody hears it")
	put(g, "bell")
	g.disciples[1].task = {"kind": "sleep", "pos": Vector2i(g.disciples[1].pos), "left": 99, "path": [], "room": -1}
	var n := Baton.ring(g)
	ok(n >= 6, "they come: %d" % n)
	eq(g.disciples[1].task.kind, "muster", "those asleep as well")
	ok(Baton.ring_problem(g) != "", "once a day")
	for i in 100: Sim.step(g)
	ok(not g.disciples.any(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "muster" and d.task.left > 0 and d.task.path.is_empty() and d.task.left > Data.HOUR), "and go back to work after a while")

func test_baton_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	for x: String in ["Draw a sign", "Ring the bell and call everyone", "Drag one of ours onto an enemy, and the team follows. Rest a finger on the ground and draw a line, and they form up on it.",
		"The air did not take that. A cut is straight, a ring closes, a wave goes up and down.", "That one. Come on!", "The gate is shut", "Nobody can stand there", "On the beat!", "Almost!", "Too early", "Too late", "Caught!",
		"Tap as the ring closes, and catch the bolt", "Strike as the rings close", "Draw the beam back and let it go", "Everybody heard that", "There is no bell to ring", "They are too far away to hear it",
		"The bell calls once a day, or nobody comes any more", "The bell calls. 12 drop what they are doing and come.", "The bell called, and everyone was there", "the bell calls", Brain.DOING.muster]:
		ok(latin.search(Zh.of(x)) == null, "%s has its Chinese: %s" % [x, Zh.of(x)])
	Zh.turn(false)

## A scene of the story and a sudden revelation keep a word of their own under "scene": they must not be taken for one in the valley.
func test_scene_and_story_side_by_side() -> void:
	var g := staffed(73, 8)
	g.tray = Tray.fresh()
	Tray.begin(g)
	var two := Person.folk(g).slice(0, 2)
	g.event = {"id": "quarrel", "who": two[0].id, "other": two[1].id}
	Tray.lay(g, true)
	eq(g.scenes.size(), 1, "the quarrel is in the yard")
	g.tray.list.push_front({"e": {"id": "story", "beat": "scene", "scene": "mask", "who": two[0].id, "bad": false}, "until": g.time + Data.DAY})
	var sid: int = g.scenes[0].sid
	ok(not Scenes.letter(g, sid).is_empty(), "the quarrel's own letter is found behind the story")
	Scenes.sweep(g)
	eq(g.scenes.size(), 1, "and it goes on")
	g.event = {"id": "dawn", "who": two[0].id, "scene": "Snow falls upward."}
	Scenes.sweep(g)
	ok(Scenes.now(g).is_empty(), "a revelation is no scene in the valley")
	eq(g.scenes.size(), 1, "and disturbs none")
	# A game saved by 3.9.0 or 4.0.0 has the number under the old name.
	var e: Dictionary = Scenes.letter(g, sid).e
	e.erase("staged")
	e.scene = sid
	Sim.upgrade(g)
	ok(not Scenes.letter(g, sid).is_empty(), "a game saved before this keeps its quarrel")
	eq(g.event.scene, "Snow falls upward.", "and the revelation its words")
	g.scenes.clear()
	Scenes.stage(g, g.event)
	eq(g.scenes.size(), 0, "a revelation has a page of its own")

# --- 4.1, the long road ---

func test_goals_open_side_by_side() -> void:
	var g := game(5)
	g.goal = 3
	eq(Goals.all_open(g), [3], "at first there is one thing at a time")
	g.goal = Goals.FREE
	Goals.fit(g)
	ok(Goals.all_open(g).size() >= 4, "then several are open")
	g.stock.spirit = 0
	g.tasks_done = 3
	ok(Goals.met(g, 12), "the missions are done")
	Goals.step(g)
	ok(Goals.reached(g, 12) and not Goals.reached(g, 8) and g.goal == 9, "and count before the library")
	eq(Goals.lead(g), 9 if Goals.is_open(g, 9) else 8, "something else is spoken of")
	Goals.point(g, 18)
	eq(Goals.now(g)[0], "A voice among the sects", "the master points at another")
	eq(Goals.gift(g, 18).spirit, 12, "the plain gift")
	g.time += Data.DAY
	eq(Goals.gift(g, 18).spirit, 24, "what the heart is set on is worth more")
	g.sects.reed.ally = true
	Goals.step(g)
	ok(Goals.reached(g, 18) and g.paths.eye == -1, "reached, and the finger comes down")
	Goals.point(g, 22)
	eq(g.paths.eye, -1, "nobody points at what is not open yet")
	# Two at once: one in an hour.
	g.crafted = 1
	put(g, "library")
	var n: int = g.goal
	Goals.step(g)
	eq(g.goal, n + 1, "each has its own hour")
	Goals.step(g)
	eq(g.goal, n + 2, "and the next in the next")
	# However one gets there, something is always open until all is done.
	for s in 12:
		var x := game(s)
		x.goal = Goals.FREE
		Goals.fit(x)
		while x.goal < Goals.LIST.size():
			var open := Goals.all_open(x)
			if open.is_empty():
				ok(false, "a dead end at %d" % x.goal)
				break
			Goals._reach(x, Rng.pick(x, open))
		ok(x.goal == Goals.LIST.size() and Goals.lead(x) == -1, "every order leads to the end")
	# A sect from before this.
	var old := game(9)
	old.goal = 14
	old.erase("paths")
	Sim.upgrade(old)
	ok(Goals.reached(old, 13) and not Goals.reached(old, 14) and Goals.lead(old) == 14, "an old sect goes on where it was")

func test_burden() -> void:
	var g := staffed(41, 12)
	g.goal = 12
	g.burden.next = 0
	eq(Burden.form(g), 2, "twelve people have small troubles")
	Burden.begin(g, "road")
	g.stock.rice = 100
	Burden._toll(g, 1.0)
	eq(int(g.stock.rice), 92, "rice goes out of the gate")
	eq(Burden.have(g, 1), 0, "none yet")
	g.region.done += 1
	eq(Burden.have(g, 1), 1, "one journey of two")
	Burden.hourly(g)
	ok(Burden.on(g), "not yet")
	g.region.done += 1
	var fame: float = g.fame
	Burden.hourly(g)
	ok(not Burden.on(g) and g.fame > fame, "two are enough")
	ok(g.burden.next > g.time + 3 * Data.DAY, "and there is a breather")
	# Paid.
	Burden.begin(g, "watched")
	g.stock.spirit = 0
	ok(not Burden.pay(g), "nobody takes promises")
	g.stock.spirit = 100
	var p := Burden.price(g)
	ok(Burden.pay(g) and not Burden.on(g), "paid")
	eq(int(g.stock.spirit), 100 - p[1], "what was asked")
	# Left alone.
	Burden.begin(g, "watched")
	g.stock.wood = 100
	g.time += 7 * Data.DAY
	Burden.hourly(g)
	ok(g.burden.now.worse, "halfway it gets worse")
	g.time += 6 * Data.DAY
	Burden.hourly(g)
	ok(not Burden.on(g) and g.stock.wood < 100, "and in the end it takes its toll")
	# Every one of them can come, cost and be ended each way.
	for k: String in Burden.LIST:
		for i in 2:
			Burden.begin(g, k)
			Burden._toll(g, 1.0)
			g.burden.now.base[Burden.LIST[k].ways[i][0]] = -99
			ok(Burden.way(g, i) != "" and not "%" in Burden.way(g, i), Burden.way(g, i))
			Burden.hourly(g)
			ok(not Burden.on(g), "%s ends by way %d" % [k, i])
	# It comes by itself, by day, when it is quiet, and a larger sect has larger troubles.
	var big := staffed(42, 26)
	big.goal = 12
	big.burden.next = 0
	big.time = 10 * Data.HOUR
	Burden.hourly(big)
	ok(Burden.on(big) and Burden.what(big).form == 3, "twenty-six people have the troubles of a sect of courts")
	var keep: int = big.rng
	Burden._press(big)
	eq(big.rng, keep, "its dice are its own")
	var old := game(3)
	old.erase("burden")
	Sim.upgrade(old)
	ok(not Burden.on(old) and old.burden.next > old.time, "an old sect gets a few days")

func test_long_road_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["The long road 长路", "%d goals reached" % 12, "Set our hearts on it", "It will weigh on us for %d more days." % 5]
	for k: String in Burden.LIST:
		var x: Dictionary = Burden.LIST[k]
		said += [x.name, x.omen, x.cost, x.fail, x.pay[2], "%s: it is getting worse. Nobody has done anything about it yet." % x.name] + x.ends
		for w: Array in x.ways: said.append(w[2] % w[1] if "%d" in w[2] else w[2])
	for s: String in said:
		var t := Zh.of(Sim.plain(s))
		ok(latin.search(t) == null, "%s has its Chinese: %s" % [s.left(40), t])
	Zh.turn(false)

func test_no_army_against_a_handful() -> void:
	for n: int in [20, 55]:
		var came := 0
		for s in 6:
			var g := staffed(50 + s, n)
			g.goal = 18
			g.time = 50 * Data.DAY
			g.host.next = 0
			g.hard = 2
			g.sects.iron.rel = -90.0
			g.sects.iron.power = 9999.0
			for i in 60:
				g.raid_warned = false
				Campaign.daily(g)
				if Campaign.now(g): break
			if Campaign.now(g): came += 1
		ok(came == 0 if n < 50 else came > 0, "%d people: an army came %d times of 6" % [n, came])

# --- 4.2, people you know ---

func test_room_for_friends() -> void:
	var g := staffed(61, 14)
	var a: Dictionary = g.disciples[0]
	a.traits = []
	var n := Person.room(a)
	ok(n in [3, 4], "a few, and not everybody")
	for i in range(1, 12): for k in 30: Person._bond(g, a, g.disciples[i], 2.0)
	eq(Person.friends(a), n, "slow friendships stop when there is no room")
	ok(a.bonds[g.disciples[11].id] == 39.0, "the others are on good terms")
	var late: Dictionary = g.disciples[11]
	late.traits = []
	Person._bond(g, a, late, 30.0)
	ok(a.bonds[late.id] >= 40 and Person.friends(a) == n, "something great makes its own room")
	a.partner = g.disciples[10].id
	g.disciples[10].partner = a.id
	Person._bond(g, a, g.disciples[10], 5.0)
	eq(Person.friends(a), n + 1, "whoever shares the lamp takes nobody's place")
	# A sect from before.
	for x: Dictionary in g.disciples: for y: Dictionary in g.disciples: if x.id < y.id:
		x.bonds[y.id] = 41.0 + (x.id * 7 + y.id) % 50
		y.bonds[x.id] = x.bonds[y.id]
	g.erase("duels")
	g.time = 5 * Data.DAY
	Sim.upgrade(g)
	for d: Dictionary in g.disciples:
		if Myself.is_me(d): continue
		var own: int = d.bonds.keys().filter(func(id: int) -> bool: return d.bonds[id] >= 40 and not Person.tied(d, Person.any(g, id)) and not Myself.is_me(Person.any(g, id))).size()
		ok(own <= Person.room(d), "%s keeps %d of them" % [d.name, own])
		for id: int in d.bonds: ok(is_equal_approx(d.bonds[id], Person.any(g, id).bonds[d.id]), "both feel the same")

func test_friends_of_a_very_old_sect() -> void:
	var g := staffed(65, 8)
	g.time = 5 * Data.DAY
	g.erase("duels")
	for x: Dictionary in g.disciples:
		for k: String in ["partner", "master", "parents"]: if not Myself.is_me(x): x.erase(k)
		for y: Dictionary in g.disciples: if x.id != y.id: x.bonds[y.id] = 50.0
	Rivalry.fresh(g)
	for d: Dictionary in g.disciples: if not Myself.is_me(d): ok(Person.friends(d) <= Person.room(d) + 1, "the clean-up gets through")

func test_rivalry() -> void:
	var g := staffed(62, 14)
	g.goal = 9
	g.raid_warned = false
	g.raiding = false
	g.enemies = []
	var a: Dictionary = g.disciples[2]
	var b: Dictionary = g.disciples[3]
	for d: Dictionary in g.disciples: d.rank = 0
	var r := Rivalry.start(g, a, b)
	eq(Rivalry.other(g, a).id, b.id, "each has the other in mind")
	ok(Cultivation._own_last(g, a).any(func(x: Array) -> bool: return x[1] == 10 and x[0].contains(Lives.short(b))), "and it makes them work")
	# Nobody near the master: it runs its course by itself.
	g.event = {}
	for i in 4:
		g.time = r.at
		Rivalry.daily(g)
		ok(g.event.is_empty(), "nobody is bothered with it")
	ok(Rivalry.of(g, a.id).is_empty() and g.duels.past.size() >= 1, "and comes to an end")
	# Somebody near: the master is asked, and has a say.
	g.duels.list = []
	g.duels.next = g.time + 99 * Data.DAY
	Cast.of(g, a).eye = true
	for want: Array in [["friend", 3], ["foe", -5], ["even", 0]]:
		for d: Dictionary in [a, b]: d.feud = -1
		a.bonds[b.id] = 0.0
		b.bonds[a.id] = 0.0
		r = Rivalry.start(g, a, b)
		for i in 4:
			g.event = {}
			g.time = r.at
			Rivalry.daily(g)
			ok(str(g.event.get("id", "")).begins_with("race_"), "beat %d is a scene" % i)
			ok(Scenes.kind(g, g.event) == "pair", "of two people")
			if i < 3: continue
			r.lean = want[1]
			Events.choose(g, 2)
		eq(g.duels.past[-1][2], want[0], "it ends as it has to")
		ok(a.feud == b.id if want[0] == "foe" else a.feud < 0, "and a feud is a feud")
	ok(Person.friends(a) <= Person.room(a) + 1, "friends have room")
	# Every answer of every scene can be given and read.
	for id: String in Tales.LIST:
		if not id.begins_with("race_"): continue
		for i in 3:
			g.duels.list = []
			for d: Dictionary in [a, b]: d.feud = -1
			r = Rivalry.start(g, a, b)
			g.stock.meals = 9
			g.event = {"id": id, "who": a.id, "other": b.id}
			var v := Tales.view(g)
			ok(v.options[i][1] != "" and not "{" in v.text, v.options[i][1])
			Tales.choose(g, i)
			ok(Rivalry.of(g, a.id).is_empty() == (id == "race_last"), "%s %d" % [id, i])

func test_murmur() -> void:
	var g := staffed(63, 30)
	for d: Dictionary in g.disciples: d.rank = 0
	ok(Crowd.many(g), "a crowd")
	var d: Dictionary = g.disciples[5]
	var n: int = g.log_n
	Rivalry.murmur(g, "pill", "%s refined a gathering pill." % d.name, "info", d.id)
	Rivalry.murmur(g, "layer", "%s reached layer 2." % d.name, "small", d.id)
	Rivalry.murmur(g, "layer", "%s reached layer 3." % d.name, "small", d.id)
	eq(g.log_n, n, "nothing is said")
	ok(d.story[-1].text.contains("layer 3"), "but it is in their life")
	Rivalry.dawn(g)
	eq(g.log[-1].text, "Yesterday on the mountain: 2 a layer further, 1 pill from the fire.", "one line in the morning")
	Rivalry.dawn(g)
	eq(g.log_n, n + 1, "and only one")
	Cast.of(g, d).eye = true
	Rivalry.murmur(g, "pill", "%s refined a gathering pill." % d.name, "info", d.id)
	eq(g.log_n, n + 2, "whoever is near the master is told of by name")

func test_people_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["Yesterday on the mountain: 2 a layer further, 11 pills from the fire, 1 new friendships.", "Yesterday on the mountain: 1 new friendships, 1 arts begun, 1 marks set, 1 small wishes fulfilled, 1 new robes, 1 pills from the fire, 1 gone for a walk of several days.", "Measuring themselves by each other 较劲", "Keeping score", "Choose people to keep near"]
	for k: String in Rivalry.OVER: said.append("It is about this: %s." % Rivalry.OVER[k])
	for id: String in Tales.LIST: if id.begins_with("race_"):
		said += [Tales.LIST[id].title, Tales.LIST[id].text.format({"who": "云", "other": "海"})]
		for o: Dictionary in Tales.LIST[id].options:
			said.append(o.label.format({"who": "云", "other": "海"}))
			for x: Dictionary in [o, o.get("win", {})]: for k: String in ["pair", "mine"]: if x.has(k): said.append(x[k][0])
	for s: String in said:
		var t := Zh.of(Sim.plain(s))
		ok(latin.search(t) == null, "%s has its Chinese: %s" % [s.left(40), t])
	Zh.turn(false)

func test_rivalry_is_saved() -> void:
	var g := staffed(64, 14)
	Rivalry.start(g, g.disciples[2], g.disciples[3])
	var at := "user://test_rivalry.bin"
	for i in 2:
		ok(SaveGame.store(g, at), "it is saved")
		g = SaveGame.load_game(at)
		Sim.upgrade(g)
		eq(Rivalry.of(g, g.disciples[2].id).get("b", -1), g.disciples[3].id, "and they still keep score, after %d times" % (i + 1))
		ok(g.sects.iron.rel is int or g.sects.iron.rel is float, "nobody else is touched by it")
	DirAccess.remove_absolute(at)

# --- 4.3, a weapon of one's own ---

func _armed(seed_: int, n := 14) -> Dictionary:
	var g := staffed(seed_, n)
	g.goal = maxi(g.goal, 12)
	g.raiding = false
	g.raid_warned = false
	g.enemies = []
	for k: String in ["ore", "wood", "spirit"]: g.stock[k] = 500
	return g

func _bound(g: Dictionary, d: Dictionary, kind := "sword", tier := 2) -> Dictionary:
	var it := Items.make(g, "weapon", kind, tier, "", 1, "metal")
	Items.wear(g, d, it)
	d.arms[kind] = 60.0
	it.held = [d.id, 20]
	ok(Pact.bind(g, d), "they can be bound: %s" % Pact.problem(g, d))
	return it

func test_everybody_is_armed() -> void:
	var g := _armed(71)
	g.smith.weapon = 1
	g.vault = []
	for d: Dictionary in g.disciples: d.gear.erase("weapon")
	var smith: Dictionary = g.disciples[0]
	smith.skills.craft = 8.0
	var n := Smithy.bare(g).size()
	ok(n >= 13, "everybody stands there with empty hands")
	var spare := Items.craft(g, smith, "weapon")
	ok(not spare.loan, "the spare for the racks comes first")
	g.vault.append(spare)
	var ore: int = g.stock.ore
	ok(Items.wanted(g, "weapon"), "and the smiths go on")
	for i in n: if Smithy.next(g): Items.craft(g, smith, "weapon")
	eq(Smithy.bare(g).size(), 0, "until everybody has one")
	eq(ore - int(g.stock.ore), n, "for one ore each")
	ok(not Items.wanted(g, "weapon") and Items.craft(g, smith, "weapon").is_empty(), "and then they stop")
	for d: Dictionary in g.disciples: if not Myself.is_me(d): eq(d.gear.weapon.kind, Smithy.suits(g, d), "it is the kind that suits them")
	# Somebody who was asked for a weapon makes that one, whoever stands there with empty hands.
	g.disciples[3].gear.erase("weapon")
	g.disciples[3].bag = []
	var m := Board.make(g, Board.BOSS, "craft", "weapon", 1, 2)
	Board.post(g, m)
	smith.mission = m.id
	ok(Smithy.next(g) and not Items.craft(g, smith, "weapon").loan, "an order goes first")
	smith.mission = -1
	# It never eats the last of the stores.
	g.disciples[3].gear.erase("weapon")
	g.stock.ore = Smithy.KEEP
	ok(Smithy.next(g).is_empty(), "not with the last ore")
	g.stock.ore = 99
	g.smithy.arm = false
	ok(Smithy.next(g).is_empty(), "nor when we said no")

func test_a_pact_grows() -> void:
	var g := _armed(72)
	var d: Dictionary = g.disciples[2]
	var it := Items.make(g, "weapon", "spear", 0, "", 1, "")
	Items.wear(g, d, it)
	ok(Pact.problem(g, d) != "", "plain iron binds nobody")
	it = _bound(g, d, "spear")
	var was: float = Items.stats(it, d).attack
	for i in 400: if it.bound.lv < 3: Pact.live(g, d, "drill")
	eq(it.bound.lv, 3, "it grows with the days")
	eq(it.bound.moves, ["drill"], "and learns from them")
	ok(Items.stats(it, d).attack > was, "it hits harder")
	ok(d.sum.get("crit", 0.0) > 0, "and the move counts")
	for i in 60: if it.bound.lv < 6: Pact.slew(g, d)
	eq(it.bound.moves[1], "slain", "the next one comes from what came next")
	for i in 99: Pact.live(g, d, "storm")
	eq(it.bound.lv, Pact.TOP, "there is an end to it")
	eq(it.bound.moves.size(), 3, "with three moves")
	ok(Pact.cry(g, d) in Pact.MOVES.keys().map(func(k: String) -> String: return Pact.MOVES[k][0]), "its moves are called out")
	# In another hand it is only half itself, and nobody reaches for it. Its own person does not lay it down.
	var o: Dictionary = g.disciples[3]
	ok(Items.stats(it, o).attack < Items.stats(it, d).attack * 0.6, "a stranger gets little out of it")
	ok(not Items.better(d, Items.make(g, "weapon", "sword", 4, "", 3, "metal")), "no prettier one takes its place")
	ok(not Items.better(o, it), "nobody else wants it")
	Sim.upgrade(g)
	ok(Pact.of(d) == it, "it outlasts a new version")

func test_a_weapon_mourns() -> void:
	var g := _armed(73)
	var d: Dictionary = g.disciples[2]
	var o: Dictionary = g.disciples[3]
	d.partner = o.id
	o.partner = d.id
	o.gear.erase("weapon")
	var it := _bound(g, d, "saber", 3)
	for i in 500: if it.bound.lv < 6: Pact.live(g, d, "drill")
	g.raiding = true
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	Person.remove(g, d, true)
	ok(not it.has("bound") and it.past.lv == 6 and it.grief.foe == "iron", "it mourns, and knows whom it hates")
	ok(o.gear.get("weapon", {}) == it or it in o.bag, "the one they loved has it now")
	Items.wear(g, o, it)
	o.arms.saber = 16.0
	it.held = [o.id, 20]
	ok(Pact.problem(g, o).contains("mourns"), "not while it mourns")
	Pact.slew(g, o)
	ok(not it.has("grief"), "one of theirs falls, and it is quiet")
	eq(Pact.problem(g, o), "", "those who were close need less")
	ok(Pact.bind(g, o), "and it lets them")
	eq(it.bound.lv, 4, "much of it is still there")
	eq(it.bound.moves.size(), 1, "and the first move")
	g.raiding = false

func test_forged_by_hand() -> void:
	var g := _armed(74)
	put(g, "forge")
	var d: Dictionary = g.disciples[2]
	g.arms.stuff = {"meteor": 1}
	var p := {"who": d.id, "kind": "halberd", "stuff": "meteor"}
	eq(Smithy.problem(g, p), "", "the anvil is free")
	var sums := [0, 0]
	for i in 30:
		for k in 2:
			g.smithy.day = -1
			g.arms.stuff = {"meteor": 1}
			sums[k] += Smithy.forge(g, p, float(k), float(k), 0.5).tier
	ok(sums[1] > sums[0] + 20, "good hands make better things (%s)" % [sums])
	g.smithy.day = -1
	g.arms.stuff = {"meteor": 1}
	var it := Smithy.forge(g, p, 1, 1, 0.5)
	ok(it.water == 1 and it.stuff == "meteor" and it.kind == "halberd", "it is what we made of it")
	ok(Smithy.problem(g, p) != "" and Smithy.forge(g, p, 1, 1, 1).is_empty(), "once a day")
	eq([Smithy.water(0.1), Smithy.water(0.5), Smithy.water(1.0)], [0, 1, 2], "the water decides")
	it.tier = 3
	eq(Smithy.storm(g, it.duplicate(true), [0.0, 0.1, 0.0]), 0, "heaven may win")
	var hurt := it.duplicate(true)
	Smithy.storm(g, hurt, [0, 0, 0])
	ok(hurt.tier == 2 and hurt.words.size() <= Arms.room_for(2), "then it is less")
	Smithy.storm(g, it, [1.0, 1.0, 0.9])
	ok(it.storm and it.forged >= 4 and it.tier == 3, "or it is more")
	d.gear.erase("weapon")
	Smithy.hand_over(g, it, d.id)
	ok(d.gear.weapon == it and not it in g.vault, "it goes to whom it was made for")
	for n: String in Arms.notes(it): ok(n != "", n)

func test_weapons_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["Unarmed", "Peerless grade dharma treasure", "Bind the two to each other 结契", "At the anvil", "Arm everybody with simple weapons", "It mourns 云.", "Your arms are tired. Tomorrow", "Yesterday on the mountain: 3 armed by our forge."]
	for k: String in Pact.MOVES: said += [Pact.MOVES[k][0], Pact.MOVES[k][2] + ".", "云 and 剑 have learned a move together: %s. %s." % [Pact.MOVES[k][0], Pact.MOVES[k][2]]]
	for w: Array in Smithy.WATER: said += ["%s. %s." % [w[1], w[3]], "%s: %s" % [w[1], Arms.line_of({"tier": 2}, w[4])]]
	for s: String in said:
		var t := Zh.of(s)
		ok(latin.search(t) == null, "%s has its Chinese: %s" % [s.left(50), t])
	Zh.turn(false)

# --- 4.4, weapon against weapon ---

func test_weapon_rings() -> void:
	var kinds := []
	for f: String in Clash.FAM:
		kinds += Clash.FAM[f].kinds
		ok(Clash.beats(f, Clash.FAM[f].beats) and not Clash.beats(Clash.FAM[f].beats, f), "%s beats one and is not beaten by it" % f)
		eq(Clash.answer(Clash.FAM[f].beats), f, "and is the answer to it")
	kinds.sort()
	var all: Array = Arms.MANNER.keys()
	all.sort()
	eq(kinds, all, "every kind has its family")
	ok(Clash.edge("spear", "sword") > 1 and Clash.edge("sword", "spear") < 1 and Clash.edge("sword", "claw") == 1 and Clash.edge("fist", "sword") == 1, "only weapons count against weapons")
	for s: String in Sects.ALL: ok(Clash.carried(game(), s) != "", "%s carries something" % s)

func _clashing(seed_: int, kind: String, n := 6) -> Dictionary:
	var g := _armed(seed_)
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.raiding = true
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	var c := Vector2(World.center(g))
	for i in n:
		var d: Dictionary = g.disciples[i]
		d.pos = c + Vector2(i * 0.5, 0)
		d.hp = Person.max_hp(d)
		d.task = {"kind": "fight", "path": [], "room": -1, "left": 1, "pos": Vector2i.ZERO}
		Items.wear(g, d, Items.make(g, "weapon", kind, 1, "", 1, "metal"))
		g.enemies.append({"id": 9000 + i, "kind": "Iron Lotus blade", "el": "metal", "pos": c + Vector2(i * 0.5, 1.5), "hp": 5000.0, "max_hp": 5000.0, "atk": 6.0, "human": true, "path": [], "cool": 0, "aim": "people", "loot": {}, "item": {}})
	for i in range(n, g.disciples.size()): g.disciples[i].task = {}
	g.battle.auto = false
	return g

func test_great_moves() -> void:
	for f: String in Clash.FAM:
		var g := _clashing(80, Clash.FAM[f].kinds[0])
		ok(not Clash.cast(g, f), "%s has to be earned" % f)
		for i in 60: if not Clash.ready(g, f): Clash.blow(g, g.disciples[i % 6])
		ok(Clash.ready(g, f), "%s is ready after enough blows" % f)
		for d: Dictionary in g.disciples: d.hp *= 0.5
		var hp: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0)
		var own: float = g.disciples[0].hp
		ok(Clash.cast(g, f) and not Clash.ready(g, f), "%s is made, once" % f)
		if f == "sound": ok(g.disciples[0].hp > own, "the song heals")
		else: ok(g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) < hp, "%s hurts" % f)

func test_their_move_can_be_broken() -> void:
	var g := _clashing(81, "spear")
	for i in 400: if not Clash.state(g).coming:
		Clash.blow(g, g.enemies[i % 6])
		Clash.tick(g)
	eq(Clash.state(g).coming.get("fam", ""), "edge", "six swords draw together")
	Clash.state(g).us.long = 1.0
	ok(Clash.cast(g, "long"), "spears answer")
	ok(Clash.state(g).coming.is_empty() and Clash.state(g).broke == 1, "and it is broken")
	Clash.state(g).coming = {"fam": "edge", "at": int(g.time)}
	var hp: float = g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0)
	Clash.tick(g)
	ok(g.disciples.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp, 0.0) < hp, "unanswered, it lands")
	g.battle.erase("clash")
	Clash.tick(g)
	ok(g.battle.has("clash"), "a fight from before this version goes on")
	# Left alone they use what they have.
	g.battle.auto = true
	Clash.state(g).us.long = 1.0
	g.time = int(g.time / 10) * 10
	Clash.tick(g)
	eq(Clash.state(g).us.long, 0.0, "nobody has to tell them")

func test_looking_for_a_weapon() -> void:
	var g := _armed(82)
	g.event = {}
	ok(Hunt.start(g, "pearblossom", "tomb"), "somebody has heard of it")
	eq(g.event.id, "seek", "we are told")
	ok(Events.view(g).options.size() == 1, "and can remember it")
	Events.choose(g, 0)
	var n := Hunt.now(g)
	ok(Hunt.here(g, n.site), "it is somewhere")
	var d: Dictionary = g.disciples[2]
	var low := Hunt.likes(g, d)
	d.arms.spear = 90.0
	ok(Hunt.likes(g, d) > low + 30, "it likes a hand that knows")
	eq(Hunt.best(g)[0].id, d.id, "we see whom it would like")
	ok(Region.send(g, [d.id], n.site), "they can be sent: %s" % Region.problem(g, [d.id], Region.site(g, n.site), "journey"))
	var t: Dictionary = g.region.trips[-1]
	ok(Hunt.arrive(g, t, Region.site(g, n.site)), "they arrive")
	eq(Events.view(g).options.size(), 2, "one may reach for it")
	Events.choose(g, 1)
	ok(Hunt.now(g) and t.finds.is_empty(), "they may leave it")
	for i in 40:
		if t.finds: break
		Hunt.now(g).tried = []
		Hunt.reach_for(g, t, d)
	var it: Dictionary = t.finds[0][1]
	ok(it.famed == "pearblossom" and it.chose == d.id and Hunt.now(g).is_empty(), "it came")
	ok("pearblossom" in g.arms.famed and "pearblossom" not in Hunt.unmet(g), "there is only one")
	# Three refusals, and it is gone.
	Hunt.start(g, "noedge", "keeper")
	g.event = {}
	for x: Dictionary in g.disciples: x.arms = {}
	for i in 30:
		if Hunt.now(g).is_empty(): break
		Hunt.reach_for(g, t, g.disciples[i % g.disciples.size()])
	ok(Hunt.now(g).is_empty(), "it does not wait for ever")
	# In the hand of a rival.
	ok(Hunt.start(g, "butcher", "rival"), "a rival has one")
	g.event = {}
	var who: String = Hunt.now(g).sect
	g.sects[who].rel = 10.0
	g.stock.spirit = 500
	eq(Hunt.buy_problem(g), "", "they might sell")
	g.raid_sect = who
	g.enemies = [{"id": 1, "human": true, "hp": 10.0, "max_hp": 10.0, "atk": 1.0, "pos": Vector2.ZERO}]
	Hunt.arm(g)
	eq(g.enemies[0].get("famed", ""), "butcher", "or bring it")
	Hunt.fell(g, g.enemies[0], d)
	ok(g.vault.any(func(x: Dictionary) -> bool: return x.get("famed", "") == "butcher") and Hunt.now(g).is_empty(), "and lose it")
	g.enemies = []
	# Nobody went: it goes its own way.
	Hunt.start(g, "", "tomb")
	g.time = Hunt.now(g).until
	Hunt.daily(g)
	ok(Hunt.now(g).is_empty() or Hunt.now(g).from == "rival", "a cold trail ends, or ends with somebody else")
	g.erase("seek")
	Sim.upgrade(g)
	ok(g.has("seek"), "older saves begin to listen")

func test_clash_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var said := ["They draw together: Forest of Spears", "They carry: blades. Good against them: long arms.", "They draw together for A Thousand Leaves. Long arms could break it.", "Forest of Spears breaks A Thousand Leaves before it has begun.",
		"A Thousand Leaves of theirs comes down on us.", "云 reaches for it", "48%: it goes with them", "Waiting at Gate of Hammers", "The trail is warm for 3 days", "The trail is warm for 1 day"]
	for f: String in Clash.FAM: said += [Clash.FAM[f].name, Clash.FAM[f].move, "%s: %s. %s." % [Clash.FAM[f].move, Clash.FAM[f].does, Clash.FAM[f].why]]
	for k: String in Hunt.TELL: said.append(Hunt.TELL[k][0] % ("Iron Lotus" if k == "rival" else "Gate of Hammers"))
	for k: String in Arms.FAMED: if Arms.FAMED[k][2] == "weapon": said += [Arms.FAMED[k][0], "云 would not go with 云. Somebody else may try, and they have learned something.", "Word of %s: %s" % [Arms.FAMED[k][0], Hunt.TELL.rival[0] % "Iron Lotus"]]
	for s: String in said:
		var t := Zh.of(s)
		ok(latin.search(t) == null, "%s has its Chinese: %s" % [s.left(60), t])
	Zh.turn(false)

func test_what_is_worth_words() -> void:
	var g := staffed(83, 30)
	var far: Dictionary = g.disciples[12]
	far.rank = 0
	far.erase("mine")
	g.cast.near = [] if g.get("cast", {}).has("near") else []
	var line := {"tone": "good", "who": far.id, "text": "x"}
	ok(Crowd.many(g) and not Tray._close(g, far.id), "a big sect, and somebody we hardly know")
	ok(not Hush.words(g, line, 99, 99), "their good news is a sign over their head")
	ok(Hush.words(g, line, 0.1, 0), "unless it answers the player's own hand")
	ok(Hush.words(g, {"tone": "bad", "who": -1, "text": "x"}, 99, 0), "a threat is always told")
	ok(not Hush.words(g, {"tone": "good", "who": -1, "text": "x"}, 99, 2), "good news waits its turn")
	ok(Hush.words(g, {"tone": "good", "who": -1, "text": "x"}, 99, 20), "and then is told")
	far.rank = 2
	ok(Hush.words(g, line, 99, 99), "elders are known to everybody")
	ok(Hush.words(staffed(84, 5), {"tone": "good", "who": -1, "text": "x"}, 99, 20), "small sects hear it all")

func test_seals_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	for s: String in ["Touch it again.", "Rest a finger on a seal, and it says what it does.", "A touch does it.", "On the shelf", "Raise the last formation.", "90 spirit stones now.", "Danger 30%.", "Their flags.", "Everyone who can walk goes home.", "What the whole line does.", "Every blow with such a weapon fills the ring.", "Light closes over the whole sect for 5 spirit stones.", "云 could not hold Gate of Hammers, and is limping home."]:
		ok(latin.search(Zh.of(s)) == null, "%s: %s" % [s, Zh.of(s)])
	Zh.turn(false)

# --- another life ---

## A sect worth remembering, and the world a hundred years after it.
func _lived(seed_: int, fell := false) -> Dictionary:
	var g := _armed(seed_)
	g.sect = "Old Pine"
	g.goal = 12
	g.lost = fell
	g.sects.reed.rel = 60.0
	g.sects.iron.rel = -60.0
	var d: Dictionary = Person.folk(g)[0]
	d.stage = 5
	Myself.of(g).bonds[d.id] = 90.0
	g.vault.append(Arms.famous(g, "pearblossom", Items.make(g, "weapon", "spear", 4)))
	return Bygone.will(g)

func _again(seed_: int, w: Dictionary, life := "") -> Dictionary:
	var g := game(seed_)
	Bygone.begin(g, w, life)
	return g

func test_what_a_sect_leaves_behind() -> void:
	var w := _lived(301)
	eq(w.sect, "Old Pine", "its name")
	ok(w.stood and not _lived(301, true).stood, "whether it stands")
	eq(w.friend[0], "reed", "its friend")
	eq(w.foe[0], "iron", "its enemy")
	eq(w.blade.get("famed", ""), "pearblossom", "its best weapon")
	ok(w.souls.size() > 0 and w.souls[0].stage == 5, "whoever was closest comes first")
	ok(var_to_bytes(w).size() < 60000, "it is small: %d" % var_to_bytes(w).size())
	var young := game(302)
	ok(not Bygone.ready(young), "a sect of one day leaves nothing")
	var was := Cycle.path
	Cycle.path = "user://wills_test.save"
	DirAccess.remove_absolute(Cycle.path)
	Cycle.keep(young)
	eq(Cycle.wills().size(), 0, "and nothing is written")
	for i in 8:
		var g := staffed(310 + i, 3)
		g.goal = 9
		Cycle.keep(g)
		Cycle.keep(g)
	eq(Cycle.wills().size(), Bygone.KEEP, "the last few are kept, each once")
	Cycle._read = ""
	eq(Cycle.wills().size(), Bygone.KEEP, "and read again")
	DirAccess.remove_absolute(Cycle.path)
	Cycle.path = was
	Cycle._read = ""

func test_the_old_sect_is_still_there() -> void:
	var g := _again(303, _lived(301))
	var b: Dictionary = g.bygone
	eq(Sects.ALL[b.sect].name, "Old Pine", "one of the great sects carries our old name")
	ok(b.sect not in ["reed", "iron"], "friend and enemy are still themselves")
	ok(g.region.sites.any(func(s: Dictionary) -> bool: return s.sect == b.sect and s.name == "Old Pine"), "on the map as well")
	ok(g.sects.reed.rel > 30 and g.sects.iron.rel < -30, "old friends and old enemies remember")
	var back: Dictionary = bytes_to_var(var_to_bytes(g))
	Sects.wake(back)
	eq(Sects.ALL[b.sect].name, "Old Pine", "also after saving")
	var fell := _again(304, _lived(301, true))
	eq(fell.bygone.sect, "", "a fallen one is gone")
	eq(Region.site(fell, fell.bygone.site).name, "Ruins of Old Pine", "but for its ruins")
	fell.goal = 3
	for i in 6 * 480:
		if fell.event: Events.choose(fell, 0)
		Sim.step(fell)
	ok(Region.site(fell, fell.bygone.site).known, "a dream shows the way")
	ok(not game(305).has("bygone"), "a new world has no past")

func test_the_tomb_gives_one_thing_at_a_time() -> void:
	var g := _again(306, _lived(301))
	var b: Dictionary = g.bygone
	var s := Region.site(g, b.site)
	s.known = true
	var d: Dictionary = Person.folk(g)[0]
	var t := {"id": 9001, "party": [d], "own": false, "finds": [], "site": s.id, "stage": "out", "aim": "journey"}
	g.region.trips.append(t)
	eq(Bygone.risk(g), 0, "the first visit is safe")
	ok(Bygone.arrive(g, t, s), "they stand before the door")
	eq(Events.view(g).options.size(), 4, "three things, or none")
	Events.choose(g, 0)
	ok(t.finds.size() == 1 and t.finds[0][1].name == Arms.FAMED.pearblossom[0], "the old blade is on its way home")
	ok("blade" in b.signs and Myself.of(g).past.step >= 1, "a sign, and a memory")
	ok("pearblossom" in g.arms.famed, "there is only one of it")
	eq(Bygone.risk(g), 30, "the next visit is not")
	b.key = true
	eq(Bygone.risk(g), 10, "unless you know the way")
	g.event = {}
	ok(Bygone.arrive(g, t, s) and Events.view(g).options.size() == 3, "two are left")
	Events.choose(g, 2)
	eq(b.visits, 1, "a closed door costs nothing")
	# The roof comes down sooner or later, and then what was reached for is gone.
	var falls := 0
	var n := _again(400, _lived(301))
	for i in 40:
		n.bygone.merge({"visits": 2, "dug": [], "signs": []}, true)
		var p: Dictionary = Person.folk(n)[0]
		p.hp = 50.0
		Bygone._take(n, {"id": 1, "party": [p], "finds": []}, "seal")
		if "seal" not in n.bygone.signs:
			falls += 1
			ok(p.hp >= 4 and "seal" in n.bygone.dug, "they live, it does not")
	ok(falls > 10 and falls < 32, "about half the time: %d of 40" % falls)

func test_old_faces_come_back() -> void:
	var g := _again(307, _lived(301), "debt")
	var b: Dictionary = g.bygone
	ok(b.souls.size() > 0 and b.wait.size() == b.souls.size(), "they wait to be born")
	ok(b.wait.all(func(x: Dictionary) -> bool: return x.t.person.id == x.t.id), "each under a number of this world")
	g.event = {"id": "bygone", "tale": "dream"}
	Events.choose(g, 1)
	eq(Souls.sought(g).size(), 1, "we know where to look for the first")
	var t: Dictionary = Souls.sought(g)[0]
	Souls.fetch(g, t)
	var d := Person.any(g, t.life.who)
	if d.is_empty(): for c: Dictionary in g.children: if c.id == t.life.who: d = c
	ok(d.past.id == t.id, "they come home")
	if not g.disciples.has(d):
		g.children.erase(d)
		g.disciples.append(d)
	Souls.stir(g, d, 100)
	ok(d.bonds.get(Myself.of(g).id, 0.0) > 30, "and know their master: %s" % d.bonds.get(Myself.of(g).id, 0.0))
	g.event = {}
	b.dreamt = true
	Bygone.daily(g)
	ok("face" in b.signs, "which is a sign")
	ok(b.souls.size() >= mini(Bygone.SOULS * 2, b.will.souls.size()), "unfinished business brings twice as many")

func test_the_old_house_is_decided() -> void:
	for fell: bool in [false, true]:
		for i in 3:
			var g := _again(320 + i, _lived(301, fell))
			var b: Dictionary = g.bygone
			b.dreamt = true
			for k: String in ["blade", "seal"]: Bygone.sign_(g, k)
			Bygone.daily(g)
			ok(g.event.is_empty(), "two signs are not enough")
			Bygone.sign_(g, "book")
			Bygone.daily(g)
			eq(g.event.get("tale", ""), "house", "three are")
			eq(Events.view(g).options.size(), 3, "three ways")
			var stone: int = g.stock.stone
			Events.choose(g, i)
			ok(b.done != "" and g.event.is_empty(), "it is settled: %s" % b.done)
			match b.done:
				"seat": ok(g.sects[b.sect].ally and g.sects[b.sect].rel > 60, "they are ours")
				"foe": ok(g.sects[b.sect].rel < -40, "they are not")
				"banner": eq(Region.site(g, b.site).owner, "us", "the banner flies")
				"stones": ok(g.stock.stone >= stone + 180, "good stones")
			Bygone.daily(g)
			ok(g.event.is_empty(), "once")
			ok(not Bygone.here(g, b.site), "and the tomb is closed")

func test_fates_change_how_a_life_is_played() -> void:
	var w := _lived(301)
	var plain := _again(330, w)
	for k: String in Bygone.LIVES:
		var g := _again(330, w, k)
		for x: String in Bygone.LIVES[k].do: eq(Fate.sum(g, x) - Fate.sum(plain, x), float(Bygone.LIVES[k].do[x]), "%s: %s" % [k, x])
	eq(Person.everyone(_again(330, w, "many")).size(), Person.everyone(plain).size() + 3, "three more")
	var few := staffed(331, 20)
	var beds := Events.beds(few)
	Bygone.begin(few, w, "few")
	ok(Events.beds(few) == mini(beds, 12), "never more than twelve")
	few.gate = {"people": [Admission.applicant(few)], "trials": 1, "seen": {}, "taken": 0}
	if Person.everyone(few).size() >= 12: eq(Admission.admit_problem(few), "A handful was the promise", "and we say why")
	var lone := _again(332, w, "lone")
	var me := Myself.of(lone)
	var d: Dictionary = Person.folk(lone)[0]
	ok(Bygone.hit(lone, me) > 1.5 and Bygone.hit(lone, d) < 1.0, "one peak above the others")
	ok(Bygone.qi(lone, me) == 100 and Bygone.qi(lone, d) == -20, "in learning too")
	var war := _again(333, w, "war")
	ok(Bygone.gap(war) < 0.6 and Bygone.gap(plain) == 1.0, "attacks come sooner")
	var had: int = war.stock.spirit
	Bygone.held(war)
	ok(war.stock.spirit > had, "and feed us")
	var three := Bygone.deal()
	ok(three.size() == 3 and three[0] != three[1] and three[1] != three[2], "three are dealt")

func test_another_life_in_chinese() -> void:
	Zh.turn(true)
	var latin := RegEx.create_from_string("[A-Za-z]")
	var all := []
	for l: Dictionary in Bygone.LIVES.values(): all.append_array([l.name, l.text, l.text + "."])
	for t: Dictionary in Bygone.THINGS.values(): all.append(t.name)
	for t: Dictionary in Bygone.SIGNS.values(): all.append_array([t.name, t.how, t.how + ".", "%s. That is 2 of 3 signs of who you were." % t.name, "%s. Nobody could doubt it now." % t.name])
	for fell: bool in [false, true]:
		var g := _again(340, _lived(301, fell))
		g.bygone.will.sect = "古松"
		g.bygone.will.master = "云"
		g.bygone.will.blade.name = "霜"
		for tale: String in ["dream", "tomb", "house"]:
			g.bygone.visits = 1
			g.event = {"id": "bygone", "tale": tale, "trip": -1}
			var v := Events.view(g)
			all.append_array([v.title, v.text])
			for o: Array in v.options: all.append_array([o[0], o[1]])
	for s: String in all: ok(latin.search(Zh.of(s)) == null, "%s: %s" % [s, Zh.of(s)])
	Zh.turn(false)
