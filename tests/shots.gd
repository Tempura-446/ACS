extends SceneTree
## Drives the real interface with touches and saves screenshots: -s tests/shots.gd -- OUTDIR
var out := ""
var main: Node
var ok_wall := false

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	create_timer(110 if OS.get_cmdline_user_args().has("f") else 70).timeout.connect(func() -> void:
		printerr("TIMED OUT")
		quit(1))
	go(OS.get_cmdline_user_args()[1])

func wait(n := 12) -> void:
	for i in n: await process_frame

func shot(name: String) -> void:
	# Only what is about to be saved gets drawn. Everything else runs unseen, which is several times faster here.
	RenderingServer.render_loop_enabled = true
	await wait(6)
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
	RenderingServer.render_loop_enabled = false

func touch(p: Vector2, to := Vector2.INF) -> void:
	var win: Vector2 = root.get_final_transform() * p
	var e := InputEventScreenTouch.new()
	e.position = win
	e.pressed = true
	Input.parse_input_event(e)
	await wait(2)
	if to != Vector2.INF:
		for i in 8:
			var d := InputEventScreenDrag.new()
			d.position = root.get_final_transform() * p.lerp(to, (i + 1) / 8.0)
			d.relative = (root.get_final_transform() * to - win) / 8
			Input.parse_input_event(d)
			await wait(1)
		win = root.get_final_transform() * to
	e = InputEventScreenTouch.new()
	e.position = win
	Input.parse_input_event(e)
	await wait(4)

func find(text: String) -> Control:
	var exact := _find(text, root, true)
	return exact if exact else _find(text, root, false)

func _find(text: String, n: Node, exact: bool) -> Control:
	for c in n.get_children():
		var f := _find(text, c, exact)
		if f: return f
	if (n is Button or n is Label) and n.is_visible_in_tree() and (n.text == text if exact else (n.text as String).begins_with(text)): return n
	return null

func press(text: String) -> void:
	var c := find(text)
	if c == null:
		printerr("NOT FOUND: ", text)
		return
	await touch(c.get_global_rect().get_center())

func go(part: String) -> void:
	main = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await wait(2)  # the game sets its own language as it starts
	Zh.turn(OS.get_environment("ZH") != "")
	main.pace = 0  # the tours were timed with short days
	main.hud.show_title(false)
	await wait(30)
	await shot("01-title")
	await press("Found a new sect")
	await shot("02-name")
	seed(4)
	await press("Begin")
	await wait(30)
	await shot("03-start")
	if OS.has_environment("WIDE"):
		root.size = Vector2i(936, 432)
		await wait(20)
	if part == "a": await early()
	elif part == "b":
		await grow(24)
		await sheets()
	elif part == "d": await compound()
	elif part == "f":
		await grow(12)
		await voices(OS.get_environment("VOICE_MODEL"))
	elif part == "g":
		await grow(20)
		await people()
	elif part == "h":
		await grow(20)
		await things()
	elif part == "i":
		await grow(20)
		await money()
	elif part == "j":
		await grow(20)
		await beyond()
	elif part == "k":
		await grow(20)
		await desk()
	elif part == "l":
		await grow(20)
		await seat()
	elif part == "m":
		await grow(20)
		await lights()
	elif part == "n":
		await grow(24)
		await ranks()
	elif part == "o":
		await grow(20)
		await relics()
	elif part == "p":
		await grow(20)
		await dawns()
	elif part == "q":
		await grow(20)
		await selves()
	elif part == "r":
		await grow(20)
		await ring()
	elif part == "s":
		await grow(20)
	elif part == "u":
		await grow(20)
		await realms()
	elif part == "v":
		await grow(20)
		await fires()
	elif part == "w":
		await grow(20)
		await beasts()
	elif part == "x":
		await grow(20)
		await whispers()
	elif part == "y":
		await grow(20)
		await depths()
	elif part == "z":
		await grow(20)
		await afterlife()
	elif part == "aa":
		await grow(20)
		await powers()
	elif part == "speed":
		await grow(20)
		await speed()
	elif part == "cc":
		await grow(20)
		await weathers()
	elif part == "dd":
		await grow(16)
		await abroad()
	elif part == "ff":
		await grow(16)
		await roads()
	elif part == "ee":
		await grow(16)
		await wilds()
	elif part == "gg":
		await grow(20)
		await building()
	elif part == "ll":
		await grow(20)
		await above()
	elif part == "lo":
		var g: Dictionary = main.g
		g.goal = 5
		g.standing.teach = true
		for id: String in ["world", "posts"]: g.lessons[id] = true
		g.lessons.quiet = ["air", "year", "roam", "anchors"]
		await wait(60)
		await shot("lo-note")
		main.hud.follow("", -33)
		await wait(30)
		await shot("lo-read")
	elif part == "ln":
		await grow(20)
		await beds()
	elif part == "lm":
		await grow(20)
		await islands()
	elif part == "hh":
		await grow(20)
		await great_hall()
	elif part == "ii":
		await grow(20)
		await guarded()
	elif part == "kk":
		await grow(20)
		await scrolled()
	elif part == "jj":
		await grow(20)
		await charted()
	elif part == "bb":
		await grow(20)
		await arrays()
	elif part == "t":
		await campaign()
		await command()
	elif part == "e":
		await grow(12)
		await world()
	else:
		await grow(16)
		await late()
	print("ENGLISH LEFT ", Zh.missed.size())
	for s: String in Zh.missed: print("ENGLISH ", s.c_escape(), " => ", Zh.missed[s].c_escape())
	quit()

func early() -> void:
	main.g.standing.teach = false
	main.hud._to(Goals.next(main.g).get("to", ""))
	await wait(4)
	await shot("03b-show")
	main.hud.cancel_place()
	await wait(8)
	for i in [1, 2, 4, 5]:
		main.g.goal = i
		main.hud._build_top()
		main.hud._build_nav()
		await wait(10)
		await shot("03c-goal%d" % i)
	main.g.goal = 0
	main.hud._build_top()
	main.hud._build_nav()
	await wait(8)
	await press("Build")
	await shot("04-build")
	await press("Dormitory")
	await shot("05-place")
	var gh: Dictionary = main.valley.ghost.duplicate()
	var at: Vector2 = root.canvas_transform * (Art.iso(Vector2(gh.x, gh.y) + Vector2(1.5, 1.5)))
	await touch(at, at + Vector2(-90, 60))
	print("ghost dragged: ", gh.x != main.valley.ghost.x or gh.y != main.valley.ghost.y)
	await press("Find a spot")
	await press("Build here")
	print("rooms after building by touch: ", main.g.rooms.size())

## Lets the bot carry the sect forward to look at later screens.
func grow(days: int) -> void:
	var bot := Bot.new()
	var built := 0
	while main.g.time < days * Data.DAY + 9 * Data.HOUR:
		Sim.step(main.g)
		while main.g.bout:
			Cup.act(main.g, "wait")
			Cup.close(main.g)
		main.g.fx.clear()
		if main.g.event: Events.choose(main.g, 0 if Events.view(main.g).options[0][2] else Events.view(main.g).options.size() - 1)
		if int(main.g.time) % 40 == 0: built = bot._manage(main.g, built)
	while main.g.disciples.size() < 4: main.g.disciples.append(Person.create(main.g, Vector2(World.center(main.g))))
	main.hud._seen_log = main.g.log_n
	main.g.standing.teach = false
	main.g.standing.report = "never"
	main.g.report = {}
	main.set_speed(0)
	main.cam.position = Art.iso(Vector2(World.center(main.g)) + Vector2(0.5, 0.5))
	await wait(20)

func sheets() -> void:
	await shot("06-sect")
	await press("Build")
	await press("Qi sight")
	main.hud.close_sheet()
	await wait(30)
	await shot("07-sight")
	main.valley.want_sight = false
	await press("Disciples")
	await shot("08-people")
	main.hud.open_disciple(main.g.disciples[1].id)
	await shot("09-qi")
	await press("Work")
	await shot("10-work")
	await press("Life")
	await shot("11-life")
	await press("Stores")
	await shot("12-stores")
	await press("Chronicle")
	await shot("13-log")
	main.hud.close_sheet()

func late() -> void:
	main.g.event = {"id": "wanderer", "who": main.g.disciples[0].id, "recruit": Person.create(main.g, Vector2(22, 22))}
	await wait(20)
	await shot("14-event")
	await press("Take them in")
	print("event resolved by touch: ", main.g.event.is_empty(), ", disciples ", main.g.disciples.size())
	main.g.next_raid = main.g.time
	main.set_speed(1)
	await wait(90)
	await shot("15-raid")
	main.g.enemies = []
	main.g.next_raid = main.g.time + 9999
	if Trib.altar(main.g).is_empty(): main.g.rooms.append({"id": 9999, "type": "altar", "mat": "stone", "x": World.center(main.g).x - 2, "y": World.center(main.g).y - 2, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	var d: Dictionary = main.g.disciples[0]
	if not d.law: d.law = "tide"
	d.stage = 6
	d.qi = Cultivation.need(d)
	d.hp = Person.max_hp(d)
	d.downed = false
	main.set_speed(0)
	main.hud._tab = "Qi"
	main.hud.open_disciple(d.id)
	await shot("16-ready")
	await reach("Prepare the golden core")
	await reach("Face the tribulation")
	await wait(20)
	await press("Embrace")
	await wait(40)
	await shot("17-tribulation")
	print("strike by touch: ", main.g.trib.get("wave", 0))
	main.g.trib = {}
	main.hud.close_modal()
	main.g.time += 13 * Data.HOUR
	await shot("18-night")
	root.size = Vector2i(1404, 648)
	await wait(20)
	await shot("19-landscape")
	main.hud.open_disciple(d.id)
	await shot("20-landscape-sheet")
	main.save()
	print("saved and readable: ", not SaveGame.load_game().is_empty())

## A mirrored walled compound, drawn with real drags, then seen from far away.
func compound() -> void:
	var g: Dictionary = main.g
	g.goal = 12
	g.nodes = g.nodes.filter(func(n: Dictionary) -> bool: return n.kind != "crystal")
	for r: String in g.stock: g.stock[r] = 5000
	var c := World.center(g)
	for spec: Array in [["dorm", "brick", -11, -6], ["dorm", "brick", 9, -6], ["library", "jade", -7, -6], ["library", "jade", 5, -6], ["alchemy", "timber", -11, 0], ["kitchen", "timber", 9, 0], ["yard", "bronze", -8, 0], ["garden", "timber", 5, 0], ["field", "timber", -11, 7], ["field", "timber", 8, 7]]:
		if Sim.build(g, spec[0], spec[1], c.x + spec[2], c.y + spec[3]): g.rooms[-1].merge({"done": true, "progress": 1.0, "growth": 0.8}, true)
	main.mirror = true
	main.hud.start_paint("wall")
	main.cam.zoom = Vector2(0.3, 0.3)
	main.cam.position = Art.iso(Vector2(c) + Vector2(3, 5))
	await wait(4)
	var drag := func(tool: String, a: Vector2i, b: Vector2i) -> void:
		main.hud.start_paint(tool)
		await wait(2)
		var m: Transform2D = root.canvas_transform
		await touch(m * (Art.iso(Vector2(c + a) + Vector2(0.5, 0.5))), m * (Art.iso(Vector2(c + b) + Vector2(0.5, 0.5))))
	await drag.call("wall", Vector2i(-12, -7), Vector2i(12, 5))
	await drag.call("erase", Vector2i(-1, 5), Vector2i(1, 5))
	await drag.call("slate", Vector2i(-11, -6), Vector2i(11, 4))
	await drag.call("jade", Vector2i(-3, -6), Vector2i(3, 11))
	await drag.call("carpet", Vector2i(-1, -6), Vector2i(1, 6))
	for d: Array in [["pagoda", 4, 7], ["pagoda", 13, 6], ["blossom", 4, -8], ["lion", 2, 6], ["basin", 3, 0], ["brazier", 2, -6]]:
		await drag.call(d[0], Vector2i(d[1], d[2]), Vector2i(d[1], d[2]))
	# Every tile of the ring must be wall, unless it is the gate or a wall cannot stand there.
	ok_wall = g.walls.size() >= 50
	for y in range(-7, 6):
		for x in range(-12, 13):
			if absi(x) != 12 and y not in [-7, 5] or (y == 5 and absi(x) <= 1): continue
			var p := c + Vector2i(x, y)
			if g.walls.has(p): continue
			var why := "unreachable" if not World.reachable(g, p.x, p.y) else ("ornament" if Sim.decor_at(g, p) else ("old place" if World.wonder_at(g, p) else ("room" if World.room_at(g, p) else ("the mission board" if g.post == p else "MISSING"))))
			print("no wall at %s: %s" % [Vector2i(x, y), why])
			if why == "MISSING": ok_wall = false
	print("long wall drag complete: ", ok_wall, "\nwalls %d floors %d ornaments %d" % [g.walls.size(), g.floors.size(), g.decor.size()])
	await shot("21-painting")
	main.hud.cancel_place()
	main.set_speed(0)
	await wait(25)
	await shot("22-compound")
	main.cam.zoom = Vector2(1.0, 1.0)
	main.cam.position = Art.iso(Vector2(c) + Vector2(-3, 0))
	await shot("23-close")

## Roofs, talk, visitors, weather, and the lands beyond.
func world() -> void:
	var g: Dictionary = main.g
	g.enemies = []
	g.raiding = false
	g.next_raid = g.time + 99999
	var r: Dictionary = g.rooms.filter(func(x: Dictionary) -> bool: return x.type == "dorm")[0]
	var d: Dictionary = g.disciples[0]
	var far: Array = g.disciples.slice(1)
	for o: Dictionary in far: o.pos = Vector2(World.center(g)) + Vector2(3, 9)
	d.pos = Vector2(r.x + 6, r.y + 6)
	d.task = {}
	main.cam.zoom = Vector2(1.6, 1.6)
	main.cam.position = Art.iso(Vector2(r.x + 1, r.y + 1))
	await wait(40)
	await shot("30-roof-solid")
	d.pos = Vector2(r.x - 1, r.y - 1)
	await wait(40)
	print("roof fades: ", main.valley._veil[r.id] > 0.9)
	g.fx.append({"pos": d.pos, "kind": "say", "who": d.id, "text": "Ask the mountain. It likes you."})
	Guests.arrive(g, Guests.stranger(g, "reed"), "Envoy", {})
	g.guests[-1].pos = Vector2(r.x + 5, r.y + 3)
	await shot("31-roof-faded")
	g.guests = []
	main.hud._tab = "Life"
	main.hud.open_disciple(d.id)
	await shot("32-mind")
	main.hud.close_sheet()
	await press("World")
	await shot("33-world")
	var map: Control = main.hud.modal.find_children("*", "RegionMap", true, false)[0] if main.hud.modal.find_children("*", "RegionMap", true, false) else null
	if map == null: map = _map(main.hud.modal)
	var tap_site := func(s: Dictionary) -> void: await touch(map.get_global_transform_with_canvas() * map.to_view(Vector2(s.x, s.y)))
	await tap_site.call(g.region.sites[1])
	await shot("34-sect")
	var near: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return s.known and s.kind != "seat" and s.ready <= g.time)[0]
	await tap_site.call(near)
	for o: Dictionary in g.disciples:
		if not Region.can_go(o) and main.hud._party.size() < 2: await press(o.name.get_slice(" ", 1))
	await shot("35-party")
	var c := find("Set out")
	if c:
		var sc: ScrollContainer = main.hud.modal.get_meta("info").get_parent()
		sc.ensure_control_visible(c)
		await wait(4)
	await press("Set out")
	print("party sent by touch: ", g.region.trips.size() > 0)
	await shot("36-travelling")
	var t: Dictionary = g.region.trips[0]
	main.hud.close_modal()
	Tales.begin(g, Tales.pool(g, near.kind, near), {"trip": t.id, "site": near.id, "sect": near.sect})
	await wait(20)
	await shot("37-tale")
	await press(Events.view(g).options[0][0])
	print("tale resolved by touch: ", g.event.is_empty())
	while Sim.weather(g) != "rain": g.time += Data.DAY
	main.valley.want_sight = true
	main.cam.position = Art.iso(Vector2(g.wonders[0].x, g.wonders[0].y))
	await wait(30)
	await shot("38-rain-spring")
	main.valley.want_sight = false
	main.cam.zoom = Vector2(0.3, 0.3)
	main.cam.position = Art.iso(Vector2(World.center(g)))
	await wait(30)
	var from := Time.get_ticks_usec()
	for i in 20:
		main.valley._slow = 0
		main.valley.refresh(0.016, true)
	print("full valley refresh %d ms, %d trees and stones" % [(Time.get_ticks_usec() - from) / 20000, g.nodes.size()])
	await shot("39-far")
	main.set_speed(3)
	main.cam.zoom = Vector2(1.4, 1.4)
	for i in 500:
		await process_frame
		if main.hud.modal and g.event: Events.choose(g, Events.view(g).options.size() - 1)
		if main.hud.modal and g.event.is_empty(): main.hud.close_modal()
		if main.valley._talk and i > 60: break
	print("overheard: ", main.valley._talk)
	if main.valley._talk and main.valley.figs.has("d%d" % main.valley._talk.keys()[0]): main.cam.position = main.valley.figs["d%d" % main.valley._talk.keys()[0]].position
	main.set_speed(0)
	await shot("40-talk")
	main.hud._tab = "Work"
	main.hud.open_disciple(g.disciples[0].id)
	await shot("41-why")
	main.hud.close_sheet()
	root.size = Vector2i(1404, 648)
	await wait(20)
	main.hud._site = 1
	main.hud.show_world()
	await shot("42-world-wide")

## Scrolls the sheet or dialog until something is in view, then taps it.
func reach(text: String) -> void:
	await wait(14)
	var c := find(text)
	if c == null:
		printerr("NOT FOUND: ", text)
		return
	var up: Node = c.get_parent()
	while up and not up is ScrollContainer: up = up.get_parent()
	if up: (up as ScrollContainer).ensure_control_visible(c)
	await wait(4)
	if up and c.get_global_rect().end.y > main.hud.nav.global_position.y and main.hud.sheet.is_ancestor_of(c): printerr("UNDER THE BAR: ", text)
	await touch(c.get_global_rect().get_center())

func calm(g: Dictionary) -> void:
	g.next_raid = g.time + 99999
	g.next_thief = g.time + 99999
	g.next_event = g.time + 99999
	g.enemies = []
	g.event = {}
	g.goal = maxi(g.goal, 12)
	for t: Dictionary in g.region.trips: g.disciples += t.party
	g.region.trips = []
	for d: Dictionary in g.disciples:
		d.hp = Person.max_hp(d)
		d.downed = false

## Missions, talking, refusing, contest.
func people() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.stock.spirit = 40
	for m: Dictionary in g.board.duplicate(): Board.remove(g, m)
	var d: Dictionary = g.disciples[1]
	Board.post(g, Board.make(g, d.id, "spar", g.disciples[0].id, 1, 0))
	await press("Missions")
	await press("Write a mission")
	await shot("60-compose")
	await reach("Stand watch")
	await reach("Pin it to the board")
	print("pinned by touch: ", g.board.any(func(m: Dictionary) -> bool: return m.official and m.kind == "watch"))
	await shot("61-board")
	main.hud.close_sheet()
	main.hud._tab = "Talk"
	main.hud.open_disciple(d.id)
	await reach("Praise")
	await shot("62-talk")
	await reach("Give a task")
	await wait(4)
	await reach(d.name)
	await shot("63-ask")
	d.loyal = 0.0
	var tries := 0
	while tries < 12 and not find("Let it go"):
		tries += 1
		if main.hud.modal: main.hud.close_modal()
		main.hud.board._ask(d, false)
		await wait(3)
	print("refused at last: ", find("Let it go") != null)
	await shot("64-refused")
	await reach("Let it go")
	d.loyal = 60.0
	d.stage = maxi(d.stage, 5)
	d.hp = Person.max_hp(d)
	d.path = ""
	d.rank = 1
	main.hud._tab = "Qi"
	main.hud.open_disciple(d.id)
	await shot("65-fork")
	await reach("The Sword Path")
	print("path chosen by touch: ", d.path)
	main.hud._tab = "Talk"
	await wait(12)
	await reach("Raise to core disciple")
	print("promoted by touch: ", d.rank == 2)
	d.born = g.time - 26 * Data.YEAR
	var o: Dictionary = g.disciples[0]
	o.born = d.born
	Lives.wed(g, d, o, true)
	Lives._child(g, d, o)
	g.children[0].since = g.time - 7 * Data.DAY
	d.demon = 44.0
	main.hud._tab = "Life"
	main.hud.open_disciple(d.id)
	await shot("66-life")
	main.hud.close_sheet()
	g.cup.next = g.time + 1000
	g.cup.who = -1
	g.fair.kind = ""
	main.hud._site = -1
	await press("World")
	await shot("67-news")
	await reach("%s %d" % [Lives.short(d), Person.might(d)])
	print("champion chosen by touch: ", g.cup.who == d.id)
	main.hud.close_modal()
	g.event = {}
	g.cup.next = g.time
	Cup.daily(g)
	await wait(20)
	await shot("68-bout")
	var n := 0
	while g.bout and not g.bout.result and n < 40:
		n += 1
		await press("Feint")
	await shot("69-bout-over")
	await press("Continue")
	print("contest played by touch: ", g.bout.is_empty())
	main.hud._new_sect(true)
	await shot("70-new-sect")
	main.hud._new_sect(true, 2)
	await wait(2)

## Posts, wages, halls, orders, prices, caravans.
func money() -> void:
	var g: Dictionary = main.g
	calm(g)
	for res: String in g.stock: g.stock[res] = 120
	for t: String in ["yard", "market", "library", "forge"]:
		if Halls.has_room(g, t): continue
		var p := Sim.suggest(g, t, "timber")
		g.rooms.append({"id": g.next_id, "type": t, "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
	for d: Dictionary in g.disciples:
		d.job = {}
		d.loyal = 95.0
	g.market.orders = []
	var d: Dictionary = g.disciples[0]
	Halls.take_post(g, d, "alchemist")
	Halls.take_post(g, g.disciples[1], "trader")
	d.hall = "cauldron"
	d.merit = {"cauldron": 9.0}
	g.halls.cauldron.head = -1
	while g.market.orders.size() < 3: Market._ask(g)
	await press("Missions")
	await press("Posts")
	await shot("81-posts")
	await reach("Gate guard")
	await wait(12)
	await shot("82-post")
	var more: Control = null
	for n: Node in _all(main.hud.modal): if n is Button and n.text == "+": more = n
	for i in 9: await touch(more.get_global_rect().get_center())
	print("pay set by touch: ", g.posts.guard.pay)
	await wait(12)
	var free: Array = g.disciples.filter(func(x: Dictionary) -> bool: return x.job.is_empty())
	await reach(free[0].name)
	await wait(6)
	await shot("83-offer")
	var tries := 0
	while Halls.holders(g, "guard").is_empty() and tries < 9:
		tries += 1
		main.hud.halls._offer(free[0], "guard")
		await wait(4)
	await shot("84-signed")
	print("someone signs: ", Halls.holders(g, "guard").size() == 1)
	main.hud.close_modal()
	await reach("Halls")
	await shot("85-halls")
	await reach("Medicine Hall 丹堂")
	await wait(12)
	await shot("86-hall")
	await reach("Make head")
	print("head made by touch: ", g.halls.cauldron.head >= 0)
	main.hud.close_modal()
	await reach("Orders")
	await shot("87-orders")
	await reach("Accept")
	print("order accepted by touch: ", g.market.orders.any(func(o: Dictionary) -> bool: return o.taken))
	g.disciples[1].job.ask = 7
	main.hud._tab = "Work"
	main.hud.open_disciple(g.disciples[1].id)
	await wait(8)
	await shot("88-work")
	await reach("Agree to 7")
	print("raise by touch: ", g.disciples[1].job.wage == 7)
	g.wars.append({"a": "iron", "b": "kite", "until": g.time + 9999})
	Market.daily(g)
	Market.daily(g)
	await press("Stores")
	await reach("Market")
	await shot("89-market")
	await reach("Timber, 10 for %.1f" % Market.price(g, "wood"))
	await wait(12)
	await shot("90-good")
	main.hud.close_modal()
	await reach("The lender")
	await wait(6)
	await shot("91-books")
	main.hud.close_sheet()
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "village")[0]
	s.known = true
	main.hud._site = s.id
	main.hud._aim = "trade"
	main.hud._party = [g.disciples[-1].id]
	main.hud.show_world()
	await wait(6)
	await shot("92-caravan")
	await reach("Set out")
	print("caravan sent by touch: ", g.region.trips.any(func(t: Dictionary) -> bool: return t.aim == "trade" and t.cargo))
	main.hud.close_modal()
	var r: Dictionary = g.rooms.filter(func(x: Dictionary) -> bool: return x.type == "market")[0]
	main.cam.zoom = Vector2(1.7, 1.7)
	main.cam.position = Art.iso(Vector2(r.x + 1.5, r.y + 1.5))
	await wait(30)
	await shot("93-market-street")

## The gate, gatherings, the master's heart, and play without an end.
func beyond() -> void:
	var g: Dictionary = main.g
	calm(g)
	for r: String in g.stock: g.stock[r] = 150
	for i in 3:
		var p := Sim.suggest(g, "dorm", "timber")
		g.rooms.append({"id": g.next_id, "type": "dorm", "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
	g.time = 25 * Data.DAY
	Admission.daily(g)
	await wait(20)
	g.time += 9 * Data.HOUR
	await wait(12)
	print("the goal strip fits: ", main.hud.top.size.y < 240 and main.hud.alerts.position.y < 260)
	await shot("A1-gate-alert")
	await press("The gate is open")
	await wait(12)
	await shot("A2-gate")
	var who: Dictionary = g.gate.people[0]
	await reach(who.name)
	await wait(8)
	for t: String in Admission.TESTS: await reach(Admission.TESTS[t].name)
	await wait(8)
	await shot("A3-applicant")
	var n: int = g.disciples.size()
	await reach("Take them in")
	print("admitted by touch: ", g.disciples.size() == n + 1)
	main.hud.close_modal()
	g.gate = {}
	g.goal = 9
	g.fame = 40
	g.fair = {"at": g.time + 3 * Data.DAY, "kind": "pills", "host": "reed", "party": [], "ours": false, "last": ""}
	main.hud._site = -1
	await press("World")
	await wait(8)
	await shot("A4-invitation")
	await reach("%s %d" % [Lives.short(g.disciples[0]), Fairs.skill(g.disciples[0], "alchemy")])
	print("delegate chosen by touch: ", g.fair.party.size() == 1)
	main.hud.close_modal()
	main.set_speed(0)
	Fairs._begin(g, "pills", "reed", -1, g.disciples[0].id)
	await wait(20)
	await shot("A5-fair")
	await reach("Sit in on the talks")
	await wait(20)
	await shot("A6-fair-after")
	print("gathering by touch: ", g.event.get("left", 0) == 1)
	g.event = {}
	main.hud.close_modal()
	for s: String in ["reed", "kite"]: Master.meet(g, s)
	g.me.hearts[0].bond = 85.0
	g.me.hearts[0].state = "lover"
	g.disciples[1].rank = 3
	g.disciples[1].stage = 5
	g.disciples[1].born = g.time - 30 * Data.YEAR
	await press("Disciples")
	await wait(6)
	await shot("A7-disciples")
	await reach(g.me.name)
	await wait(6)
	await shot("A8-you")
	await reach("Heart")
	await wait(6)
	await reach(Master.them(g, g.me.hearts[0]).name)
	await wait(10)
	await shot("A9-heart")
	var was: int = g.me.acted
	await reach("Ask them to marry")
	print("proposal by touch: ", g.me.acted != was, " ", g.me.hearts[0].state)
	await wait(10)
	await shot("B1-answer")
	main.hud.close_modal()
	main.hud.close_sheet()
	Endless.begin(g)
	Endless.daily(g)
	g.goal = Goals.LIST.size()
	Goals.step(g)
	var d: Dictionary = g.disciples[0]
	d.stage = 10
	d.law = "tide"
	d.path = "heart"
	main.hud._tab = "Qi"
	main.hud.open_disciple(d.id)
	await wait(20)
	await shot("B2-endless")
	g.won = true
	g.endless = false
	g.erase("won_seen")
	main.hud.close_sheet()
	await wait(20)
	await shot("B3-won")
	await reach("Go on without an end")
	print("endless by touch: ", g.endless)
	main.hud.show_title(true)
	await wait(6)
	await press("Found a new sect")
	await wait(6)
	await reach("Endless")
	await wait(6)
	await shot("B4-new")

func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children(): out += _all(c)
	return out

## Gear, arts, crafts, land, beasts and the new rooms.
func things() -> void:
	var g: Dictionary = main.g
	calm(g)
	for res: String in g.stock: g.stock[res] = 200
	var d: Dictionary = g.disciples[0]
	d.gear = {}
	for x: Array in [["weapon", "sword", 3], ["armor", "robe", 1], ["beast", "crane", 2]]: Items.receive(g, d, Items.make(g, x[0], x[1], x[2]))
	var secret := Items.make(g, "charm", "mirror", 4)
	secret.hidden = true
	d.bag = [secret]
	g.vault = [Items.make(g, "weapon", "fan", 4), Items.make(g, "armor", "mail", 0), Items.make(g, "charm", "gourd", 2)]
	Arts.shelve(g, Arts.invent(g, "heart", "fire", 4, d.name))
	Arts.shelve(g, Arts.invent(g, "form", "water", 3, ""))
	d.law = "ember"
	Arts.learn(g, d, g.shelf[-2])
	for i in g.disciples.size() - 1: Items.receive(g, g.disciples[i + 1], Items.make(g, "beast", ["tortoise", "wolf", "lynx", "boar"][i % 4], 1 + i % 3))
	main.hud._tab = "Gear"
	main.hud.open_disciple(d.id)
	await shot("71-gear")
	await reach("Something wrapped in cloth")
	await shot("72-secret")
	await reach("Leave it")
	await reach(g.vault[0].name)
	await reach("Give it to")
	print("given by touch: ", d.gear.weapon.tier == 4)
	await press("Stores")
	await shot("73-goods")
	await press("Pills")
	await shot("74-pills")
	await press("Armoury")
	await shot("75-armoury")
	await reach("Fine work")
	print("fine work set by touch: ", g.smith.fine == 1)
	await press("Arts")
	await shot("76-arts")
	main.hud.close_sheet()
	var at := World.center(g) + Vector2i(-6, 7)
	for t: String in ["infirmary", "forge", "loom", "treasury", "den", "stage"]:
		var p := Sim.suggest(g, t, "timber")
		g.rooms.append({"id": g.next_id, "type": t, "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
		var a := Studio.me.inside(g.rooms[-1])
		at = p
	var sheet := Control.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	var y := 4.0
	var bg := ColorRect.new()
	bg.color = Color("667f3a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.add_child(bg)
	for i in 6:
		var pic := TextureRect.new()
		pic.texture = Studio.me.inside(g.rooms[-6 + i])
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.position = Vector2(4 + i % 2 * 212, 4 + i / 2 * 290)
		pic.scale = Vector2(0.95, 0.95) if g.rooms[-6 + i].type != "stage" else Vector2(0.8, 0.8)
		sheet.add_child(pic)
	main.hud.add_child(sheet)
	await wait(30)
	await shot("77-rooms")
	sheet.queue_free()
	for i in g.disciples.size():
		g.disciples[i].pos = Vector2(g.post) + Vector2(-2 + i * 1.3, 2 + i % 2)
		g.disciples[i].task = {}
	main.cam.zoom = Vector2(1.8, 1.8)
	main.cam.position = Art.iso(Vector2(g.post) + Vector2(1, 1))
	g.fx.append({"pos": g.disciples[0].pos, "kind": "art", "text": "Crimson Phoenix Blade", "el": "fire", "power": "sweep"})
	await wait(1)
	await shot("78-board-beasts")
	main.cam.zoom = Vector2(1.0, 1.0)
	main.cam.position = Art.iso(Vector2(at))
	await wait(20)
	await shot("79-new-rooms")
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind == "vein")[0]
	s.known = true
	s.visits = 1
	s.owner = ""
	main.hud._site = s.id
	main.hud.show_world()
	await wait(6)
	await reach("Raise our banner")
	print("claimed by touch: ", s.owner == "us")
	s.threat = {"sect": "iron", "until": g.time + 900}
	main.hud._aim = ""
	main.hud._site_panel()
	await shot("80-land")
	main.hud.close_modal()
	await wait(20)
	await press("%s is threatened" % s.name)
	print("alert opens the place: ", main.hud.modal != null and main.hud._site == s.id)
	main.hud.close_modal()
	main.hud.close_sheet()
	main.cam.zoom = Vector2(1.6, 1.6)
	main.cam.position = Art.iso(Vector2(g.post) + Vector2(0.5, 0.5))
	for x: Dictionary in g.disciples: x.pos = Vector2(World.center(g)) + Vector2(12, -12)
	await wait(30)
	await touch(root.canvas_transform * Art.iso(Vector2(g.post) + Vector2(0.5, 0.5)))
	print("tapping the board opens it: ", main.hud._sheet_kind == "board")

func _map(n: Node) -> Control:
	for c in n.get_children():
		if c is RegionMap: return c
		var x := _map(c)
		if x: return x
	return null

## The optional model, from choosing its file to words over people's heads. Needs VOICE_MODEL=/path/to/model.gguf.
func voices(file: String) -> void:
	Engine.max_fps = 30  # a phone draws with its own chip; here drawing would steal the model's processor time
	var v: Voice = main.voice
	var g: Dictionary = main.g
	g.next_raid = g.time + 99999
	main.hud.show_voices()
	await shot("50-voices-off")
	v.take_file("res://project.godot")
	print("wrong file refused: ", v.state.begins_with("That is not"))
	v.take_file(file)
	var from := Time.get_ticks_msec()
	while v.state in ["copying", "loading"]: await process_frame
	print("voice %s after %d s, guard cleared: %s" % [v.state, (Time.get_ticks_msec() - from) / 1000, not v.config.get_value("voice", "loading", true)])
	main.hud.close_modal()
	main.cam.zoom = Vector2(1.5, 1.5)
	var worst := 0.0
	var seen := {}
	from = Time.get_ticks_msec()
	while (v.used < 1 or not seen.has("said")) and Time.get_ticks_msec() - from < 30000:
		if main.hud.modal and g.event: Events.choose(g, 0)
		if main.hud.modal: main.hud.close_modal()
		var d: Dictionary = g.disciples[0]
		var o: Dictionary = g.disciples[1]
		for x: Dictionary in [d, o]:
			x.food = 90.0
			x.rest = 90.0
		if d.task.get("kind", "") != "chat" and v._queue.is_empty() and v._job.is_empty():
			o.task = {}
			o.pos = d.pos + Vector2(5, 3)
			Brain._start(g, d, "chat", Vector2i(o.pos), 26, {"with": o.id, "tries": 0})
		main.set_speed(1)
		main.cam.position = Art.iso(d.pos)
		var t := Time.get_ticks_usec()
		await process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)
		for id: int in main.valley._talk:
			var said: String = main.valley._talk[id][0]
			if said == "…" and not seen.has("wait"):
				seen.wait = true
				await shot("51-thinking")
			if v.heard and v.heard[0].contains(said) and not seen.has("said"):
				seen.said = true
				await shot("52-said")
	print("written %d, refused %d, last %d ms, longest frame %d ms, thinking shown %s, said %s" % [v.used, v.refused, v.last_ms, worst, seen.has("wait"), seen.has("said")])
	main.set_speed(0)
	main.hud.show_voices()
	await shot("53-voices-on")
	v._store("loading", true)
	var again := Voice.new()
	again.setup(v.config)
	print("a load that never came back is not retried: ", not again.on and again.model == null)
	v.remove_file()
	print("file removed: ", not v.has_file(), ", off: ", not v.active())

func shut() -> void:
	main.hud.close_modal()
	main.hud.close_sheet()
	await wait(8)

## The morning desk, standing orders and explanations.
func desk() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.hard = 2
	g.disciples[0].rank = 0
	Halls.take_post(g, g.disciples[1], "guard")
	g.disciples[1].job.ask = 6
	g.stock.spirit = 90
	g.standing.report = "new"
	g.next_raid = g.time + 9 * Data.HOUR
	g.raid_warned = true
	g.plan = "purse"
	g.want = {"id": "drought", "from": g.time - 10, "until": g.time + 3 * Data.DAY}
	g.report = {"at": 0, "keys": []}
	Steward._lay(g)
	print("report asks to be shown: ", g.report.show)
	await wait(20)
	await shot("C1-desk")
	await reach("Agree")
	print("raise settled by touch: ", g.disciples[1].job.ask == 0)
	await reach("Standing orders")
	await wait(8)
	await shot("C2-orders")
	await reach("Off")
	print("order switched by touch: ", g.standing.values().count(true) == 1)
	await shut()
	g.enemies = []
	g.raid_warned = false
	g.next_raid = g.time + 9999
	g.want = {}
	g.standing.teach = true
	g.lessons.erase("world")
	g.lessons.at = -99999
	g.goal = 4
	await wait(12)
	await shot("C3-lesson")
	main.hud._to(Goals.next(main.g).get("to", ""))
	await wait(4)
	await wait(12)
	await shot("C4-shown")
	await shut()
	g.standing.teach = false
	main.hud.codex.show()
	await wait(8)
	await shot("C5-lessons")
	await shut()
	await shot("C6-calm")

## An heir, a new master, returning people, and the second mountain.
func seat() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.goal = 20
	for r: String in g.stock: g.stock[r] = 150
	while g.disciples.size() < 9: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		Admission.season(d, 5 - i / 3)
		d.rank = 3 - i / 3
		d.path = ["sword", "body", "heart"][i % 3]
		d.job = {}
		d.mission = -1
		d.loyal = 95.0
		d.declined = -99999
		d.born = g.time - (26 + i) * Data.YEAR
	g.me.born = g.time - 69 * Data.YEAR
	main.hud.me.show()
	await wait(8)
	await shot("D1-me")
	await reach("Nobody is named")
	await wait(10)
	await shot("D2-heirs")
	await reach(Heir.candidates(g)[0].name)
	await wait(10)
	await shot("D3-heir")
	for i in 20:
		if g.me.heir >= 0: break
		var c: Dictionary = Heir.candidates(g)[0]
		c.declined = -99999
		main.hud.me._heir_card(c)
		await reach("Ask them")
	print("heir named by touch: ", g.me.heir >= 0)
	await wait(8)
	await shot("D4-named")
	await shut()
	var was: String = g.me.name
	Heir.succeed(g, "age")
	await wait(16)
	await shot("D5-seat")
	await reach("Take the seat")
	print("a new master: ", was != g.me.name, " ", g.event.is_empty())
	await shut()
	main.hud.me.show()
	await wait(10)
	await shot("D6-new-me")
	await shut()
	var s: Dictionary = g.region.sites.filter(func(x: Dictionary) -> bool: return Region.LAND.has(x.kind))[0]
	s.owner = "us"
	s.known = true
	main.hud._site = s.id
	main.hud.show_world()
	await wait(8)
	await reach("Found a daughter house here")
	await wait(10)
	await shot("D7-found")
	for d: Dictionary in [Peak.heads(g)[0], g.disciples[-1], g.disciples[-2]]: await reach(Lives.short(d))
	await wait(6)
	await reach("Found the house")
	await wait(12)
	print("founded by touch: ", not g.peak.is_empty())
	await shot("D8-house")
	await reach("Send a cart" if find("Send a cart") else Peak.ACTS.cart[0])
	await shut()
	main.hud.show_world()
	await wait(8)
	await shot("D9-map")
	await shut()
	for t: String in ["foe", "friend", "caught"]:
		g.exiles = []
		var d: Dictionary = g.disciples.filter(func(o: Dictionary) -> bool: return not o.get("spouse", false))[-1]
		Saga.leave(g, d, "kite", "friend" if t == "friend" else "foe")
		Person.remove(g, d, false)
		g.event = {"id": "saga", "tale": t, "x": d.id, "recruit": g.exiles[-1].person}
		await wait(14)
		await shot("E-" + t)
		g.event = {}
		await shut()

## Light and weather: the great moments on the map.
func lights() -> void:
	var g: Dictionary = main.g
	calm(g)
	main.cam.zoom = Vector2(1.2, 1.2)
	var at := Vector2(World.center(g))
	main.cam.position = Art.iso(at) - Vector2(0, 120)
	main.hud.visible = false
	for k: String in ["rise", "great", "broke", "strike", "ascend"]:
		main.valley.burst(k, at, Look.EL.fire.lightened(0.3) if k == "great" else Color("ffe9a8"))
		var e: Dictionary = main.valley.light.live[-1]
		e.age = {"rise": 0.35, "great": 0.6, "broke": 0.35, "strike": 0.08, "ascend": 1.6}[k]
		await process_frame
		RenderingServer.render_loop_enabled = true
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/F-%s.png" % [out, k])
		RenderingServer.render_loop_enabled = false
		while main.valley.light.live: await process_frame
	main.hud.visible = true
	var d: Dictionary = g.disciples[0]
	d.stage = 6
	d.qi = 9999
	main.valley.light.storm = {}
	d.law = d.law if d.law else "tide"
	var p := Sim.suggest(g, "altar", "timber")
	g.rooms.append({"id": g.next_id, "type": "altar", "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	g.next_id += 1
	g.trib = {}
	Trib.start(g, d, false)
	main.cam.position = Art.iso(d.pos) - Vector2(0, 100)
	await wait(50)
	await shot("F-trib")
	main.hud.modal.visible = false
	await shot("F-storm")
	main.hud.modal.visible = true
	await press("Endure")
	print("the dialog steps aside for the strike: ", main.hud.modal == null, " and time stands still: ", g.trib.wave == 1)
	var now: int = g.time
	main.set_speed(2)
	await create_timer(0.4).timeout
	var still: bool = g.time == now
	await create_timer(1.5).timeout
	print("still ", still, ", dialog back: ", find("Strike 2 of 9") != null)

## The two ladders, a page pulled all the way up, and a tree with someone behind it.
func ranks() -> void:
	var g: Dictionary = main.g
	g.event = {}
	g.enemies.clear()
	var d: Dictionary = g.disciples[0]
	for i in 6: g.vault.append(Items.make(g, "weapon", ["sword", "spear", "fan"][i % 3], [4, 3, 2, 2, 1, 0][i], "", [2, 1, 3, 0, 2, 1][i]))
	main.hud.open_disciple(d.id)
	await wait(12)
	await shot("N1-stage")
	await press("See all the realms")
	await shot("N2-realms")
	main.hud.close_modal()
	main.hud._tab = "Gear"
	main.hud._tall = true
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	await shot("N3-gear-tall")
	main.hud.close_sheet()
	main.hud.stores.show("Armoury")
	await wait(8)
	await shot("N4-armoury")
	await press("How things are ranked")
	await shot("N5-ranks")
	main.hud.close_modal()
	main.hud.close_sheet()
	var tree := {}
	for n: Dictionary in g.nodes:
		if n.kind == "tree" and World.reachable(g, n.x - 1, n.y - 1) and (tree.is_empty() or Vector2(World.center(g)).distance_to(Vector2(n.x, n.y)) < Vector2(World.center(g)).distance_to(Vector2(tree.x, tree.y))): tree = n
	d.pos = Vector2(tree.x - 1, tree.y - 1)
	d.task = {}
	main.cam.position = Art.iso(d.pos)
	main.cam.zoom = Vector2(1.4, 1.4)
	g.fx.append({"kind": "layer", "pos": d.pos, "who": d.id, "el": "water", "text": Cultivation.han(d)})
	await wait(20)
	await shot("N6-tree")
	await press("Chronicle")
	await wait(10)
	await press("Settings")
	await wait(5)
	await press("Long days")
	await wait(10)
	await shot("N7-pace")
	print("longer days by touch: ", main.pace == 1)
	main.hud.close_sheet()
	main.hud.close_modal()
	g.enemies.clear()
	g.raiding = false
	g.next_raid = g.time + 9999
	g.next_event = g.time + 9999
	main.set_speed(1)
	var from: int = g.time
	var at := Time.get_ticks_msec()
	await create_timer(5).timeout
	var ran := (Time.get_ticks_msec() - at) / 1000.0
	print("a day now takes %d seconds" % roundi(Data.DAY / ((g.time - from) / ran)))
	main.set_speed(0)

## Every painting on one board, then the page, the stories, a trail and a spirit.
func relics() -> void:
	var g: Dictionary = main.g
	g.event = {}
	g.enemies.clear()
	g.goal = maxi(g.goal, 9)
	var board := GridContainer.new()
	board.columns = 4
	var back := ColorRect.new()
	back.color = Look.INK
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.z_index = 90
	main.hud.root.add_child(back)
	back.add_child(board)
	for id: String in Relics.LEGEND.keys() + Relics.MYTH.keys(): board.add_child(RelicArt.make(g, id, 104))
	for f: Array in [["dragon", 0], ["dragon", 4], ["fox", 0], ["fox", 4], ["bird", 0], ["bird", 4]]:
		var t := TextureRect.new()
		t.texture = RelicArt.walker(f[0], f[1])
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		board.add_child(t)
	await wait(20)
	await shot("O1-paintings")
	back.queue_free()
	var d: Dictionary = g.disciples[0]
	for id: String in ["snowless", "ninetail", "blankbook"]: Relics.win(g, id, "Found by %s at the Old Reed Shrine" % d.name)
	Items.wear(g, d, Relics.piece(g, "snowless"))
	Items.wear(g, d, Relics.piece(g, "ninetail"))
	Relics.entry(g, "ninetail").grown = 27.0
	d.gear.beast.tier = 3
	g.vault.append(Relics.piece(g, "blankbook"))
	Relics.daily(g)
	await wait(20)
	await shot("O2-wakes")
	if g.event.get("id", "") == "relic": Events.choose(g, 0)
	main.hud.close_modal()
	Relics.rumour(g, "lastgate")
	await wait(20)
	await shot("O3-rumour")
	await press("Mark it on the map")
	main.hud.treasure.show()
	main.hud._tall = true
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	await shot("O4-page")
	main.hud.treasure.open("blankbook")
	await wait(12)
	await press("Sit down and talk")
	await wait(12)
	await shot("O5-spirit")
	main.hud.treasure.open(Relics.with(g, "sect")[0])
	await wait(12)
	await shot("O6-theirs")
	main.hud.treasure.open("lastgate")
	await wait(12)
	await press("Show it on the map")
	await wait(12)
	await shot("O7-map")
	main.hud.close_modal()
	main.hud.open_disciple(d.id)
	main.hud._tab = "Gear"
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	await shot("O8-gear")
	main.hud.close_sheet()
	main.hud._tall = false
	d.pos = Vector2(World.center(g))
	d.task = {}
	Items.wear(g, g.disciples[1], Relics.piece(g, "dragonling"))
	if g.disciples.size() > 2: Items.wear(g, g.disciples[2], Relics.piece(g, "embers"))
	for i in mini(3, g.disciples.size()):
		g.disciples[i].pos = Vector2(World.center(g)) + Vector2(i * 2 - 2, 2 - i * 2)
		g.disciples[i].task = {}
		g.disciples[i].gear.beast.tier = 3
	main.cam.position = Art.iso(d.pos)
	main.cam.zoom = Vector2(1.5, 1.5)
	await wait(40)
	await shot("O9-walk")

## The world opens for a moment.
func dawns() -> void:
	var g: Dictionary = main.g
	g.event = {}
	g.enemies.clear()
	var d: Dictionary = g.disciples[0]
	d.stage = maxi(d.stage, 3)
	d.law = d.law if d.law else "tide"
	d.pos = Vector2(World.center(g))
	main.cam.position = Art.iso(d.pos) - Vector2(0, 60)
	g.event = Dawn.begin(g, d, Rng.pick(g, Dawn.SCENES.train).format({"n": Lives.short(d)}))
	await wait(20)
	await shot("P1-dawn")
	await press("Let it stay with them")
	await wait(2)
	g.fx.append({"kind": "dawn", "pos": d.pos, "who": d.id, "el": "fire"})
	await wait(2)
	for e: Dictionary in main.valley.light.live: e.age = 1.5
	main.hud.toasts.visible = false
	await wait(1)
	await shot("P2-light")
	main.hud.open_disciple(d.id)
	main.hud._tab = "Life"
	main.hud._tall = true
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	await shot("P3-life")
	print("gift kept: ", d.traits)

## One person on one page, and a stranger at the gate.
func selves() -> void:
	var g: Dictionary = main.g
	g.event = {}
	var d: Dictionary = g.disciples[0]
	d.traits = ["prodigy", "warm", "farsight"]
	d.skills.merge({"combat": 13.0, "arts": 9.0, "guard": 11.0, "step": 6.0, "qisense": 15.0, "talk": 7.0, "alchemy": 12.0}, true)
	d.flair.merge({"combat": 2, "qisense": 3, "alchemy": 1, "cook": 1}, true)
	d.demon = 62.0
	d.kills = 14
	Titles.did(d, "record")
	Titles.daily(g)
	d.feud = g.disciples[1].id
	Stats.daily(g)
	main.hud.open_disciple(d.id)
	main.hud._tab = "Self"
	main.hud._tall = true
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	main.hud.toasts.visible = false
	await shot("Q1-self")
	for i in 2:
		var up: Node = main.hud.body
		while not up is ScrollContainer: up = up.get_parent()
		up.scroll_vertical += 520
		await wait(4)
		await shot("Q%d-self" % (i + 2))
	for i in range(1, 4): Person.change_bond(g, d, g.disciples[i % g.disciples.size()], [0, -60, 75, 30][i]) if g.disciples[i % g.disciples.size()].id != d.id else null
	if g.disciples.size() > 2:
		d.partner = g.disciples[2].id
		g.disciples[2].partner = d.id
	var top: Node = main.hud.body
	while not top is ScrollContainer: top = top.get_parent()
	top.scroll_vertical = 0
	await wait(3)
	await press("Ties")
	await wait(12)
	await shot("Q7-ties")
	main.hud.ties.person(d, TiesPage.all(g, d)[0])
	await wait(12)
	await shot("Q8-pair")
	main.hud.close_modal()
	main.hud._tab = "Life"
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(12)
	await shot("Q9-life")
	main.hud._tab = "Self"
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(6)
	main.hud.stats._six(d, "sense")
	await wait(12)
	await shot("Q4-sense")
	main.hud.close_modal()
	await wait(8)
	main.hud.stats._skill(d, "qisense")
	await wait(12)
	await shot("Q5-skill")
	main.hud.close_modal()
	main.hud.close_sheet()
	for i in 3:
		Callings._record(g, d, 9.0)
		Sim.say(g, ["%s and the Mist lynx looked at each other for a long time. The lynx left." % d.name, "The roof of the kitchen was killed by snow."][i % 2], "good", d.id)
	d.roots.water = 88
	Items.receive(g, d, Items.make(g, "weapon", "sword", 3, "", 2, "water"))
	g.vault.append(Items.make(g, "armor", "robe", 2, "", 1, "water"))
	g.vault.append(Items.make(g, "armor", "mail", 2, "", 1, "fire"))
	Arts.tally(g, d)
	main.hud.open_disciple(d.id)
	main.hud._tab = "Gear"
	main.hud._tall = true
	await wait(14)
	await shot("S1-gear")
	main.hud.stores._item(g.vault[-2])
	await wait(12)
	await shot("S2-give")
	main.hud.close_modal()
	main.hud._tab = "Self"
	main.hud.stats.compare(d, g.disciples[2])
	await wait(12)
	await shot("R1-compare")
	var cs: ScrollContainer = main.hud.modal.get_meta("body").get_parent()
	cs.scroll_vertical = 700
	await wait(4)
	await shot("R1b-compare")
	main.hud.stats.titles(d)
	await wait(12)
	await shot("R2-titles")
	if g.children:
		var kid: Dictionary = g.children[0]
		var ma := Person.any(g, kid.parents[0])
		ma.parents = [d.id] if ma.id != d.id else [g.disciples[1].id, g.disciples[2].id]
		Lives.born(g, ma, d).parents = kid.parents
		Kin.daily(g)
		main.hud.ties.tree(ma.id)
		await wait(12)
		await shot("R3-tree")
	main.hud.stats.ask_order("wit", func(_k: String) -> void: pass)
	await wait(12)
	await shot("R4-sort")
	main.hud.close_modal()
	main.hud._sort = "s_combat"
	main.hud.close_sheet()
	main.hud.show_people()
	await wait(12)
	await shot("R5-people")
	g.posts.chronicler.seats = 1
	main.hud._open_sheet("posts", "Posts", func() -> String: return "", main.hud.halls.posts)
	await wait(12)
	await shot("Q11-posts")
	main.hud.ties.annals()
	await wait(12)
	await shot("Q10-annals")
	main.hud.close_sheet()
	g.gate = {"people": range(6).map(func(_i: int) -> Dictionary: return Admission.applicant(g)), "seen": {}, "trials": 4, "taken": 0, "until": g.time + Data.DAY}
	var a: Dictionary = g.gate.people[0]
	Admission.test(g, a.id, "bout")
	main.hud.me.applicant(a)
	await wait(14)
	await shot("Q6-gate")

## Elements in a fight: the desk, the ring, the valley, a place on the map and the contest.
func ring() -> void:
	var g: Dictionary = main.g
	calm(g)
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		d.law = ["tide", "blade", "ember", "greenwood"][i % 4]
		d.downed = false
		d.hp = Person.max_hp(d)
		d.prio.guard = 3
		d.pos = Vector2(World.center(g)) + Vector2(i % 3, i / 3)
	Arts.shelve(g, Arts.invent(g, "form", "water", 2, "", "strike"))
	g.disciples[0].forms = {g.shelf[-1]: 60.0}
	g.vault.append(Items.make(g, "weapon", "sword", 2, "", 2, "water"))
	g.raid_kind = "rival"
	g.raid_sect = "cinder"
	g.plan = "purse"
	g.raid_warned = true
	g.next_raid = g.time + 9 * Data.HOUR
	main.hud.desk.show()
	await wait(14)
	await shot("T1-desk")
	main.hud._tab = "Self"
	main.hud.open_disciple(g.disciples[0].id)
	main.hud._tab = "Self"
	main.hud._rebuild(main.hud._sheet_sig.call())
	await wait(10)
	seek("Strikes with")
	await wait(6)
	await shot("T1b-self")
	Ladder.ring(main.hud, "fire")
	await wait(12)
	await shot("T2-ring")
	main.hud.close_modal()
	main.hud.stats.compare(g.disciples[0], g.disciples[1])
	await wait(8)
	var cs: ScrollContainer = main.hud.modal.get_meta("body").get_parent()
	cs.scroll_vertical = 330
	await wait(4)
	await shot("T3-compare")
	main.hud.close_modal()
	g.bout = {"who": g.disciples[0].id, "round": 0, "result": "", "foes": [{"sect": "cinder", "name": "Feiyan, the Unbeaten", "look": 12, "might": 30.0}]}
	Cup._open(g)
	main.hud._show_bout()
	await wait(12)
	await shot("T4-bout")
	g.bout = {}
	main.hud.close_modal()
	main.hud.show_world()
	main.hud._site = g.region.sites.filter(func(s: Dictionary) -> bool: return s.sect == "cinder")[0].id
	main.hud._party = [g.disciples[0].id]
	main.hud._site_panel()
	await wait(12)
	await shot("T5-place")
	seek("They are fire")
	await wait(6)
	await shot("T5b-place")
	await shut()
	g.next_raid = g.time
	Combat.step(g)
	for e: Dictionary in g.enemies: e.pos = Vector2(World.center(g)) + Vector2(3, g.enemies.find(e))
	g.fx = [{"pos": Vector2(World.center(g)) + Vector2(2, 1), "kind": "raid"}]
	main.speed = 1
	await wait(40)
	await shot("T6-fight")
	await wait(25)
	await shot("T7-fight")

## Scrolls until something that begins with these words can be seen.
func seek(words: String) -> void:
	for c: Node in main.hud.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or not c.is_visible_in_tree() or not c.text.begins_with(words): continue
		var up: Node = c
		while up and not up is ScrollContainer: up = up.get_parent()
		if up: up.ensure_control_visible(c)

## Commanding a battle: the plan, the orders, the account.
func command() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.hard = 1
	g.time = maxi(g.time, 30 * Data.DAY + 10 * Data.HOUR)
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		d.downed = false
		d.stage = maxi(d.stage, 3)
		d.hp = Person.max_hp(d)
		d.prio.guard = 3
		d.pos = Vector2(World.center(g)) + Vector2(i % 3, i / 3)
	g.raid_kind = "rival"
	g.raid_sect = "reed"
	g.plan = "purse"
	g.raid_warned = true
	g.next_raid = g.time + 9 * Data.HOUR
	g.sects.reed.seen = {"tortoise": 2.0}
	g.battle.known = {"tortoise": 34.0, "sword": 12.0}
	Battle.prepare(g)
	main.hud._tall = true
	main.hud.battle.show()
	await wait(14)
	await shot("U1-plan")
	seek("Where they stand")
	await wait(6)
	await shot("U2-stations")
	shut()
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	Combat._spawn(g, "rival")
	for i in g.enemies.size(): g.enemies[i].pos = Vector2(World.center(g)) + Vector2(4 + i % 3, 1 + i / 3)
	Battle.order(g, "hold")
	main.speed = 1
	main.cam.position = Art.iso(Vector2(World.center(g)) + Vector2(3, 3))
	for i in 14: Sim.step(g)
	await wait(6)
	main._follow = 2.0
	await wait(70)
	await shot("U3-fight")
	Battle.order(g, "protect", g.disciples[0].id)
	main.hud.battle.refresh()
	await wait(20)
	await shot("U4-orders")
	for i in 600:
		if g.raiding: Sim.step(g)
	calm(g)
	await wait(6)
	main.hud.battle.report()
	await wait(12)
	await shot("U5-report")
	main.hud.close_modal()
	Look.scale = 1.15
	main.hud.root.theme = Look.theme()
	main.hud._build_top()
	main.hud._build_nav()
	main.hud.battle.show()
	await wait(14)
	await shot("U6-large")
	Look.scale = 1.0
	shut()
	var u: Updater = main.updater
	u.found = {"version": "9.9.0", "notes": "- Sect wars. Lead five banners across the ridge.\n- Secret realms.", "size": 171 << 20, "url": "", "sum": "x"}
	for s: String in ["found", "fetching", "ready"]:
		u.state = s
		main.hud.updates.show()
		await wait(10)
		await shot("U7-update-" + s)
	u.state = "found"
	main.hud.show_title(true)
	await wait(10)
	await shot("U8-title")

## A war: the sect's page, the march, the foot of the mountain, the fight there, and the terms.
func campaign() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.hard = 1
	g.time = maxi(g.time, 30 * Data.DAY + 10 * Data.HOUR)
	while g.disciples.size() < 8: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.stage = maxi(d.stage, 4)
		if not d.law: d.law = "ember"
		d.hp = Person.max_hp(d)
	for res: String in ["rice", "spirit"]: g.stock[res] = maxi(g.stock[res], 90)
	g.battle.known = {"tortoise": 34.0, "sword": 12.0}
	g.sects.moss.power = 270.0
	g.standing.teach = false
	g.sects.moss.seen = {"tortoise": 2.0}
	g.sects.moss.came = {"night": 1.0}
	g.sects.moss.struck = g.time - Data.DAY
	Region.site(g, 10).owner = "moss"
	main.hud._site = War.seat(g, "moss").id
	main.hud.show_world()
	await wait(12)
	seek("March on their")
	await wait(6)
	await shot("W1-sect")
	main.hud.war.show("moss")
	main.hud.war._who = g.disciples.slice(0, 5).map(func(d: Dictionary) -> int: return d.id)
	await wait(14)
	await shot("W2-march")
	seek("Provisions")
	await wait(6)
	await shot("W3-provisions")
	War.march(g, main.hud.war._who, "moss")
	shut()
	var t: Dictionary = g.region.trips[-1]
	War.arrive(g, t)
	War.hourly(g)
	await wait(20)
	await shot("W4-foot")
	main.hud.close_modal()
	t.watch = "path"
	War.choose(g, 0)
	main.speed = 0
	await wait(20)
	main.cam.zoom = Vector2(0.42, 0.42)
	main.cam.position = Art.iso(Vector2(27, 27))
	main._follow = -1.0
	await wait(20)
	await shot("W5-mountain")
	main.cam.zoom = Vector2(1.0, 1.0)
	for i in 34: Sim.step(g)
	main._follow = 2.1
	main.speed = 1
	await wait(60)
	await shot("W6-fight")
	main.speed = 0
	for i in 900: if War.on(g): Sim.step(g)
	main.speed = 0
	await wait(30)
	await shot("W7-report")
	main.hud.close_modal()
	g.battle.unseen = false
	g.sects.moss.power = 40.0
	g.feud = {"sect": "moss", "by": "us", "since": g.time, "until": g.time + 999, "score": 2, "ask": "terms", "won": true}
	War.hourly(g)
	await wait(20)
	await shot("W8-terms")
	main.hud.close_modal()
	g.event = {}
	g.feud.ask = ""
	g.region.trips.append({"id": 99999, "party": [g.disciples.pop_back()], "site": War.seat(g, "moss").id, "stage": "lost", "start": g.time, "at": g.time + 8 * Data.DAY, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": false, "cargo": {}, "taking": 0.0, "captive": "moss"})
	main.hud._site = War.seat(g, "moss").id
	main.hud.show_world()
	await wait(12)
	seek("At war")
	await wait(8)
	await shot("W9-captive")
	main.hud.close_modal()
	for id: String in ["reed", "cinder", "kite", "iron"]:
		g.feud = {"sect": id, "by": "us", "since": g.time, "until": g.time + 999, "score": 0, "ask": "", "just": true}
		var who: Array = g.disciples.slice(0, 4)
		for d: Dictionary in who: g.disciples.erase(d)
		var x := {"id": g.next_id, "party": who, "site": War.seat(g, id).id, "stage": "out", "start": g.time, "at": g.time, "loot": {}, "finds": [], "road": false, "aim": "war", "own": false, "well": true, "cargo": {}, "taking": 0.0, "foe": id}
		g.next_id += 1
		g.region.trips.append(x)
		War.arrive(g, x)
		g.feud.ask = ""
		War.begin(g, x, "gate")
		await wait(20)
		main.cam.zoom = Vector2(0.42, 0.42)
		main._follow = -1.0
		main.cam.position = Art.iso(Vector2(27, 27))
		await wait(20)
		await shot("X-" + id)
		War.retreat(g)
		g.battle.unseen = false
		await wait(8)
		calm(g)

## A secret realm, from the signs in the air to the way home.
func realms() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.hard = 1
	g.time = maxi(g.time, 30 * Data.DAY + 10 * Data.HOUR)
	while g.disciples.size() < 8: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples:
		d.stage = maxi(d.stage, 4)
		if not d.law: d.law = "ember"
		d.hp = Person.max_hp(d)
	for el: String in Data.ELS:
		g.realm = {}
		Realm._stir(g)
		g.realm.el = el
		if el == "wood":
			main.hud._site = -1
			main.hud.show_world()
			await wait(20)
			await shot("U1-signs")
			main.hud.close_modal()
		g.realm.opens = g.time
		Realm.hourly(g)
		var ids: Array = g.disciples.slice(0, 4).map(func(d: Dictionary) -> int: return d.id)
		if el == "wood":
			main.hud._site = g.realm.site
			main.hud.show_world()
			await wait(20)
			await shot("U2-open")
			main.hud.realm.show()
			main.hud.realm._who = ids
			await wait(20)
			await shot("U3-party")
			shut()
		Realm.send(g, ids)
		Realm.arrive(g, g.region.trips[-1])
		await wait(24)
		await shot("U4-gate-" + el)
		# The first blessing, then the first door.
		Realm.act(g, "boon_" + g.realm.pick[0])
		main.hud.realm.inside()
		await wait(12)
		var r: Dictionary = g.realm
		if el != "wood": r.rival.state = "gone"
		var way: Array = Realm.ways(g)
		if el == "wood":
			# Through the first door with a finger on the map.
			var map: Control = main.hud.modal.find_children("*", "RealmMap", true, false)[0]
			await touch(map.get_global_transform_with_canvas() * (map.at(way[0]) * map.scale_to))
			await wait(20)
			print("chamber entered by touch: ", r.at == way[0])
			await shot("U5-chamber")
		r.at = r.rooms.size() - 1 if el in ["fire", "water"] else 4
		r.rooms[r.at].kind = "heart" if el in ["fire", "water"] else "guard"
		r.rooms[r.at].el = el
		r.mode = "room"
		r.air = 4
		main.hud.realm.inside()
		await wait(20)
		await shot("U6-room-" + el)
		main.hud.realm._do("fight")
		g.battle.auto = false
		await wait(10)
		main.speed = 0
		main.cam.zoom = Vector2(0.8, 0.8)
		main._follow = -1.0
		main.cam.position = Art.iso(Vector2(13.5, 13.5))
		await wait(16)
		await shot("U7-ground-" + el)
		main.cam.zoom = Vector2(1.1, 1.1)
		main._follow = 2.1
		for i in 200:
			if Realm.drawing(g): break
			Sim.step(g)
		main.speed = 1
		await wait(20)
		main.speed = 0
		await shot("U8-fight-" + el)
		for e: Dictionary in g.enemies: e.hp = 1.0
		for i in 900: if Realm.fighting(g): Sim.step(g)
		await wait(30)
		await shot("U9-after-" + el)
		if g.event and r.mode == "gift":
			Events.choose(g, 0)
			main.hud.realm.inside()
			await wait(12)
			await shot("UA-gift-" + el)
		if g.event: Realm.act(g, "out")
		g.event = {}
		main.hud.close_modal()
		await wait(8)
		calm(g)

## The pill furnace and the forge, by hand.
func fires() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.goal = maxi(g.goal, 12)
	g.time = maxi(g.time, 30 * Data.DAY + 10 * Data.HOUR)
	for t: String in ["alchemy", "forge"]:
		if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == t and r.done): g.rooms.append({"id": g.next_id + 700, "type": t, "mat": "timber", "x": 2, "y": 2 if t == "forge" else 7, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	for res: String in g.stock: g.stock[res] = maxi(g.stock[res], 60)
	for k: String in Furnace.SIMPLES: g.simples[k] = 2
	g.cores = {"fire": 1, "water": 2, "metal": 1}
	g.star = 3
	g.flames = ["plain", "fire", "water"]
	g.vault.append(Items.make(g, "weapon", "spear", 2))
	g.peddler = {"what": "dew", "price": 9, "n": 1, "until": g.time + 9999}
	var hud: Hud = main.hud
	hud.furnace.show()
	await wait(20)
	await shot("V1-pot")
	hud.furnace._p.merge({"kind": "try", "mix": ["ginseng", "crow"]}, true)
	await wait(20)
	await shot("V2-try")
	Furnace.light(g, hud.furnace._p)
	hud.close_sheet()
	await wait(20)
	await shot("V3-fire")
	for i in 3: hud.furnace._do(Furnace.right(g))
	await wait(26)
	await shot("V4-later")
	g.work.essence = 99.0
	g.work.dross = 0.0
	hud.furnace._do("open")
	await wait(20)
	await shot("V5-lid")
	if g.work.stage == "storm":
		g.work.grade = 3
		Furnace._finish(g, "One stroke, white from end to end. When they could see again, there was a line on the pill like a river on a map.")
		hud.furnace.fire()
		await wait(20)
		await shot("V6-done")
	hud.furnace._do("take")
	await wait(20)
	if g.elixirs:
		hud.furnace._give(g.elixirs[0])
		await wait(16)
		await shot("V7-give")
		hud.close_modal()
	hud.stores.show("Pills")
	await wait(16)
	await shot("V8-stores")
	g.peddler = {}
	hud.furnace.show(true)
	hud.furnace._p.merge({"core": "fire", "star": 2}, true)
	await wait(20)
	await shot("V9-forge")
	Furnace.light(g, hud.furnace._p)
	hud.close_sheet()
	await wait(16)
	for i in 2: hud.furnace._do("fan")
	await wait(26)
	await shot("VA-anvil")
	hud.furnace._do("auto")
	await wait(20)
	await shot("VB-piece")
	hud.furnace._do("take")
	hud.stores._item(g.vault[-1])
	await wait(16)
	await shot("VC-item")
	hud.close_modal()
	# Every fire's own colour.
	g.hearth = {}
	g.flames = Furnace.FLAMES.keys()
	for f: String in ["wood", "metal"]:
		g.flame = f
		g.hearth = {}
		Furnace.light(g, {"kind": "pill", "what": "qi", "mix": [], "who": Furnace.masters(g)[0].id})
		await wait(20)
		await shot("VD-" + f)
		Furnace.act(g, "auto")
		hud.furnace.fire()
		if g.work.stage == "storm": Furnace.act(g, "shelter")
		hud.furnace._do("take")
		await wait(6)

## Spirit beasts and formations.
func beasts() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	g.goal = maxi(g.goal, 14)
	g.time = maxi(g.time, 30 * Data.DAY + 10 * Data.HOUR)
	for res: String in g.stock: g.stock[res] = maxi(g.stock[res], 120)
	if Beasts.garden(g).is_empty():
		var c := World.center(g)
		for r in range(4, 16):
			for i in 16:
				var p := c + Vector2i((Vector2.from_angle(i * TAU / 16) * r).round())
				if Beasts.garden(g).is_empty() and Sim.build_problem(g, "den", "timber", p.x, p.y) == "": g.rooms.append({"id": g.next_id + 700, "type": "den", "mat": "timber", "x": p.x, "y": p.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
	for d: Dictionary in g.disciples: d.gear.erase("beast")
	for i in 5:
		var kind: String = Data.GEAR.beast.keys()[i]
		var b := Beasts.make(g, kind, [1, 2, 3, 1, 3][i])
		b.merge({"trust": [72.0, 48.0, 88.0, 20.0, 91.0][i], "gift": i % 3, "grown": 30.0, "like": g.disciples[i % g.disciples.size()].id}, true)
		if b.tier > 1:
			b.form = Beasts.FORMS.keys().filter(func(k: String) -> bool: return Beasts.FORMS[k].kind == kind)[i % 2]
			b.name = "%s the %s" % [Beasts.call_name(b), Beasts.FORMS[b.form].name]
		Beasts.join(g, b)
	Beasts.egg(g, "fire")
	Beasts.egg(g, "water").who = g.disciples[1].id
	g.eggs[1].heat = 60.0
	g.cores = {"wood": 1, "fire": 1, "metal": 2}
	var wolf: Dictionary = g.den[0]
	Beasts.entrust(g, g.den[2], g.disciples[0])
	main.playing = true
	hud.beasts.show()
	await wait(20)
	await shot("Y1-beasts")
	hud.beasts.show(wolf.id)
	await wait(16)
	await shot("Y2-wolf")
	wolf.grown = 45.0
	await wait(30)
	await shot("Y3-change")
	Beasts.change(g, wolf, "flame")
	Beasts.entrust(g, wolf, g.disciples[1])
	wolf.trust = 80.0
	await wait(30)
	down(hud)
	await wait(8)
	await shot("Y4-side")
	Beasts.bind(g, wolf)
	hud.close_sheet()
	var den := Beasts.garden(g)
	for c in hud.toasts.get_children(): c.queue_free()
	main.focus_on(Vector2(den.x + 1, den.y + 1), true)
	await wait(40)
	await shot("Y5-garden")
	var at := Vector2(den.x, den.y) + Vector2(9, 0)
	g.met = [{"x": at.x, "y": at.y, "who": "rival", "at": 1}]
	var els := ["metal", "fire", "metal", "metal", "fire"]
	for i in 5: Flags.plant(g, els[i], Flags._free(g, Vector2i((at + Vector2.from_angle(i * TAU / 5) * 5).round())))
	hud.start_paint("flag_fire")
	main.focus_on(at)
	await wait(20)
	await shot("Y6-plant")
	hud.cancel_place()
	Flags.light(g, Flags.figures(g)[0])
	main.focus_on(at, true)
	await wait(20)
	await shot("Y7-lit")
	# A raid inside the lines.
	g.raiding = true
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.begin(g)
	Combat._spawn(g, "rival")
	for e: Dictionary in g.enemies: e.pos = at + Vector2.from_angle(e.id) * 2.5
	for i in 4: g.disciples[i].pos = at + Vector2.from_angle(i * 1.5) * 1.5
	for i in 60:
		Sim.step(g)
		await wait(1)
	main.focus_on(at)
	await wait(3)
	await shot("Y7b-raid")
	main.speed = 0
	g.enemies.clear()
	g.raiding = false
	g.event = {}
	hud.close_modal()
	calm(g)
	g.sects.iron.flags = {}
	for f: Dictionary in g.flags: g.sects.iron.flags[Flags._mark(f)] = 1.4
	hud.flags.show()
	await wait(20)
	await shot("Y8-flags")
	down(hud)
	await wait(8)
	await shot("Y9-patterns")
	hud.close_sheet()
	g.event = {"id": "beast", "tale": "wounded", "kind": "wolf", "who": g.disciples[0].id}
	await wait(16)
	await shot("YA-wounded")
	g.event = {}
	hud.close_modal()
	# What a beast can become, side by side.
	hud._open_sheet("forms", "Forms", func() -> String: return "", func() -> void:
		var grid := GridContainer.new()
		grid.columns = 4
		for kind: String in Data.GEAR.beast:
			for f: String in [""] + Beasts.FORMS.keys().filter(func(k: String) -> bool: return Beasts.FORMS[k].kind == kind): grid.add_child(BeastView.make({"kind": kind, "form": f, "rise": ""}, 92))
			grid.add_child(BeastView.make({"kind": kind, "form": Beasts.FORMS.keys().filter(func(k: String) -> bool: return Beasts.FORMS[k].kind == kind)[0], "rise": "mind"}, 92))
		hud.body.add_child(grid)
		hud.body.add_child(hud.flow(Data.ELS.map(func(e: String) -> Control: return BeastView.egg(e)) + Data.ELS.map(func(e: String) -> Control: return BeastView.flag(e)))))
	await wait(16)
	await shot("YB-forms")
	hud.close_sheet()

func whispers() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	while g.disciples.size() < 8:
		var n := Person.create(g, Vector2(World.center(g)))
		n.stage = 2
		n.law = "blade"
		g.disciples.append(n)
	for d: Dictionary in g.disciples: Demonic.release(d)
	Demonic._forget(g)
	g.stock.herbs = 20
	g.stock.spirit = 30
	var d: Dictionary = g.disciples[3]
	d.stage = 4
	var o: Dictionary = g.disciples[1]
	d.bonds[o.id] = 40.0
	g.event = {"id": "dark", "tale": "book", "who": o.id}
	await wait(20)
	await shot("Z1-book")
	Events.choose(g, 1)
	hud.close_modal()
	Demonic.take(g, d, "voice")
	Demonic._sign(g, d)
	Demonic._sign(g, d)
	g.dark.cleared.append(Demonic.suspects(g).filter(func(x: Dictionary) -> bool: return x != d).map(func(x: Dictionary) -> int: return x.id)[0] if Demonic.suspects(g).size() > 2 else -1)
	Demonic.ask(g, d.id)
	hud.dark.show()
	await wait(20)
	await shot("Z2-hunt")
	await press("Watch them tonight")
	await wait(12)
	await shot("Z3-watch")
	hud.close_modal()
	Demonic.watch(g, d.id, o.id)
	g.dark.sure = d.id
	await wait(30)
	await shot("Z4-sure")
	hud.close_sheet()
	d.fell.depth = 46.0
	Demonic.confront(g, d.id)
	await wait(20)
	await shot("Z5-judge")
	Events.choose(g, 3)
	hud.close_modal()
	hud._tab = "Life"
	hud.open_disciple(d.id)
	await wait(20)
	await shot("Z6-person")
	d.fell.depth = 88.0
	g.event = {"id": "dark", "tale": "outbreak", "who": d.id}
	await wait(20)
	await shot("Z7-outbreak")
	g.event = {}
	hud.close_modal()
	d.fell.depth = 60.0
	hud.dark.show()
	await wait(20)
	down(hud)
	await wait(8)
	await shot("Z8-book")
	Demonic.turn(g)
	Demonic.take(g, g.disciples[4], "book", true)
	hud.dark.show()
	await wait(20)
	await shot("Z9-creed")
	down(hud)
	await wait(8)
	await shot("ZA-creed2")
	hud.close_sheet()
	hud.desk.show()
	await wait(16)
	await press("Whispers")
	await wait(10)
	print("whispers from the desk: ", hud._sheet_kind)
	hud._open_sheet("faces", "Faces", func() -> String: return "", func() -> void:
		var line: Array = []
		for i in 3:
			var x: Dictionary = g.disciples[i].duplicate(true)
			x.fell = {"since": 0, "depth": [10.0, 50.0, 90.0][i], "how": "voice", "known": true, "allowed": true}
			line.append(Portrait.make(x, 120))
		hud.body.add_child(hud.flow(line)))
	await wait(16)
	await shot("ZB-faces")
	hud.close_sheet()
	await press("World")
	await wait(30)
	await shot("ZC-world")
	hud.close_sheet()
	g.log = g.log.slice(-1)
	Goals.next(g)
	for a: Dictionary in Steward.asks(g): if a.key.begins_with("dark") or a.key.begins_with("sign") or a.key.begins_with("judge") or a.key.begins_with("deep"): print("ASK ", a.key)

func down(hud: Hud, to := 9999) -> void:
	var up: Node = hud.body
	while not up is ScrollContainer: up = up.get_parent()
	up.scroll_vertical = to

## Law trees, bodies, cores, talismans and treasures.
func depths() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	hud.close_modal()
	for l: String in Steward.LESSONS: g.lessons[l] = true
	for r: String in g.stock: g.stock[r] = 300
	for el: String in Data.ELS: g.cores[el] = 3
	g.star = 3
	for t: String in ["forge", "yard", "altar", "kitchen"]:
		if not g.rooms.any(func(r: Dictionary) -> bool: return r.type == t and r.done): g.rooms.append({"id": g.next_id + 700, "type": t, "mat": "timber", "x": 2, "y": 2, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
		g.next_id += 1
	while g.disciples.size() < 4: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	var d: Dictionary = g.disciples[0]
	d.stage = 6
	d.law = "ember"
	d.tree = []
	d.path = "body"
	Arts.tally(g, d)
	d.hp = Person.max_hp(d)
	d.qi = Cultivation.need(d) * 0.8
	hud._tab = "Qi"
	hud.open_disciple(d.id)
	await wait(20)
	await shot("deep-1-qi")
	for k: String in ["a1", "a2", "b1"]: Laws.set_mark(g, d, k)
	hud.law.show(d)
	await wait(20)
	await shot("deep-2-tree")
	g.pages = 3
	d.insight = 70
	hud.close_modal()
	hud._law_dialog(d)
	await wait(20)
	var up: Node = hud.modal.get_meta("body").get_parent()
	up.scroll_vertical = 9999
	await wait(6)
	await shot("deep-3-lost")
	Flesh.turn(d, true)
	d.flesh.ranks.merge({"skin": 3, "sinew": 1, "bone": 2, "blood": 2, "organs": 1}, true)
	d.flesh.xp = 999.0
	hud.law._part = "bone"
	hud.law.body(d)
	await wait(20)
	await shot("deep-4-body")
	hud.close_modal()
	Golden.take(g, d, "fire")
	d.prep.still = 3.4
	d.prep.shut = true
	g.pills.gold = 1
	hud.core.show(d.id)
	await wait(20)
	await shot("deep-5-core")
	down(hud)
	await wait(8)
	await shot("deep-6-core2")
	hud.talisman.show()
	await wait(20)
	await shot("deep-7-talismans")
	hud.talisman.desk("ward")
	await wait(20)
	await shot("deep-8-paper")
	# With a finger, stroke by stroke.
	var view: TalismanView = hud.talisman._view
	var lines: Array = Talisman.KINDS.ward.strokes.map(func(s: Array) -> PackedVector2Array: return Talisman.even(Talisman.line(s), 10))
	for i in lines.size():
		var at := func(p: Vector2) -> Vector2: return view.get_global_rect().position + p * view.size.x
		var e := InputEventScreenTouch.new()
		e.position = root.get_final_transform() * at.call(lines[i][0])
		e.pressed = true
		Input.parse_input_event(e)
		await wait(1)
		for k in range(1, 10):
			var m := InputEventScreenDrag.new()
			m.position = root.get_final_transform() * at.call(lines[i][k] + Vector2(sin(k * 1.9), cos(k * 1.3)) * 0.008)
			m.relative = Vector2.ONE
			Input.parse_input_event(m)
			await wait(1)
		var f := InputEventScreenTouch.new()
		f.position = root.get_final_transform() * at.call(lines[i][9])
		Input.parse_input_event(f)
		await wait(1)
		if i == 1: await shot("deep-9-half")
	await wait(12)
	print("drawn by finger: ", g.fu.have.ward)
	await shot("deep-A-judged")
	hud.close_modal()
	hud.refine.show()
	hud.refine._key = "wok"
	await wait(20)
	down(hud)
	await wait(8)
	await shot("deep-B-refine")
	print("begun: ", Fabao.begin(g, "wok", d.id))
	g.refine.have = 40.0
	Fabao.hourly(g)
	await wait(20)
	await shot("deep-C-rune")
	while g.refine:
		g.refine.have = 100.0
		Fabao.hourly(g)
		if g.refine: Fabao.choose(g, g.refine.offer[0])
	var it: Dictionary = g.vault[-1]
	Items.give(g, d, it)
	Fabao.bind(g, d, it)
	hud.close_sheet()
	hud.person.own_dialog(d, it)
	await wait(20)
	await shot("deep-D-treasure")
	hud.close_modal()
	hud.stores.show("Goods")
	await wait(20)
	await shot("deep-E-stores")
	hud.close_sheet()
	for k: String in Talisman.KINDS: g.fu.have[k] = [0, 2, 1, 0]
	d.prep.shut = false
	g.battle.auto = false
	g.raid_kind = "beast"
	g.next_raid = g.time
	main.speed = 0
	for i in 3: Sim.step(g)
	Talisman.throw(g, "ward")
	await wait(20)
	await shot("deep-F-battle")
	calm(g)
	d.qi = Cultivation.need(d)
	Trib.start(g, d, false, true)
	Trib.strike(g, "endure")
	await wait(20)
	await shot("deep-G-storm")
	g.trib = {}
	hud.close_modal()
	g.log = g.log.slice(-1)
	for a: Dictionary in Steward.asks(g): print("ASK ", a.key)

## Tablets, a child who remembers, a soul in a jar, the wrong face, and those who were not born people.
func afterlife() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	g.goal = 20
	for k: String in ["next_dream", "next_folk", "next_dawn", "next_realm", "next_sky", "next_leave"]: g[k] = g.time + 999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 200
	g.time = 40 * Data.DAY
	main.speed = 0
	while g.disciples.size() < 13:
		var x := Person.create(g, Vector2(World.center(g)))
		Admission.season(x, 2 + g.disciples.size() % 5)
		g.disciples.append(x)
	var spot := Sim.suggest(g, "ancestral", "timber")
	var r := {"id": g.next_id, "type": "ancestral", "mat": "timber", "x": spot.x, "y": spot.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
	g.next_id += 1
	g.rooms.append(r)
	for i in 7:
		var d: Dictionary = g.disciples[-1]
		Person.change_bond(g, d, g.disciples[0], 60)
		d.stage = mini(d.stage, 6)
		g.time += Data.DAY
		Person.remove(g, d, true)
		Souls.find(g, d.id).peace = 12.0 + i * 13
	g.husk.queue.clear()
	hud.open_room(r.id)
	await wait(20)
	await shot("after-1-hall")
	hud.close_sheet()
	main.focus_on(Vector2(r.x + 1, r.y + 1))
	await wait(30)
	await shot("after-2-yard")
	Souls.offer(g, g.tablets[-1].id, "paper")
	hud.soul.show()
	await wait(20)
	await shot("after-3-tablets")
	var t: Dictionary = g.tablets[2]
	Souls._reborn(g, t)
	if t.state != "born":
		t.state = "rest"
		g.children.clear()
		for o: Dictionary in g.disciples: o.partner = -1
		Souls._reborn(g, t)
	Souls.sign_of(g, t)
	Souls.sign_of(g, t)
	g.time += 6 * Data.DAY
	await wait(20)
	down(hud, 700)
	await wait(8)
	await shot("after-4-signs")
	hud.soul._send(Souls.left(g, t)[0])
	await wait(12)
	await shot("after-5-send")
	hud.close_modal()
	hud.close_sheet()
	g.event = {"id": "soul", "tale": "found" if Region.site(g, t.life.site).kind != "seat" else "robe", "t": t.id, "who": g.disciples[0].id, "face": t.life.child}
	await wait(20)
	await shot("after-6-child")
	Events.choose(g, 0)
	hud.close_modal()
	g.event = {}
	var old: Dictionary = g.disciples[1]
	old.stage = 8
	Person.remove(g, old, true)
	Husk.hourly(g)
	await wait(20)
	await shot("after-7-soul")
	Events.choose(g, 0)
	hud.close_modal()
	hud.soul.show()
	await wait(10)
	down(hud, 2000)
	await wait(8)
	await shot("after-8-jar")
	var host: Dictionary = g.disciples[2]
	Husk.seize(g, host, "Gu Canyang", -1, 7, 2)
	for i in 2: Husk._sign(g, host)
	Husk.ask(g, Husk.suspects(g)[0].id)
	hud.close_sheet()
	hud.soul.show()
	await wait(20)
	await shot("after-9-hunt")
	Husk.confront(g, host.id)
	await wait(20)
	await shot("after-A-caught")
	Events.choose(g, 2)
	hud.close_modal()
	hud._tab = "Life"
	hud.open_disciple(host.id)
	await wait(20)
	await shot("after-B-two")
	hud.close_sheet()
	for tale: String in ["treefolk", "herbling"]:
		Spirits._begin(g, {"id": "soul", "tale": tale})
		await wait(20)
		await shot("after-C-" + tale)
		Events.choose(g, 0)
		hud.close_modal()
	g.event = {"id": "soul", "tale": "dream", "t": Souls.here(g)[-1].id, "who": g.disciples[0].id, "kind": "road", "face": Souls.here(g)[-1].face}
	await wait(20)
	await shot("after-D-dream")
	Events.choose(g, 0)
	hud.close_modal()
	var c := Person.create(g, Vector2(World.center(g)))
	Souls._carry(g, Souls.here(g)[0], c)
	Admission.season(c, 2)
	g.disciples.append(c)
	Souls.stir(g, c, 60)
	hud._tab = "Life"
	hud.open_disciple(c.id)
	await wait(20)
	await shot("after-E-past")
	hud.close_sheet()
	hud.desk.show()
	await wait(20)
	await shot("after-F-desk")

## Each formation against another, lit, and the moment both strike as one.
func arrays() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	g.goal = 20
	g.time = 40 * Data.DAY + 12 * Data.HOUR
	for k: String in ["next_dream", "next_folk", "next_dawn", "next_realm", "next_sky", "next_leave", "next_event"]: g[k] = g.time + 999 * Data.DAY
	while g.disciples.size() < 7: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		Admission.season(d, 4 + i % 3)
		d.law = Data.LAWS.keys()[i % 5]
		d.hp = Person.max_hp(d)
		d.prio.guard = 3
	var c := Vector2(World.center(g))
	for form: String in Battle.FORMS:
		g.raiding = true
		g.raid_kind = "rival"
		g.raid_sect = "iron"
		g.enemies = []
		g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
		Battle.prepare(g)
		Battle.begin(g)
		g.battle.auto = false
		g.battle.known[form] = 60.0
		g.battle.form = form
		g.battle.order = "hold"
		while g.enemies.size() < 5: Combat._spawn(g, "rival")
		g.enemies = g.enemies.slice(0, 6)
		for x: Dictionary in g.enemies: x.erase("captain")
		Battle.captain(g)
		for i in g.enemies.size():
			var e: Dictionary = g.enemies[i]
			e.pos = c + Vector2(9, 0) + Vector2.from_angle(i * TAU / 6) * 2.4
			e.max_hp = 4000.0
			e.hp = 4000.0
			e.aim = "people"
		for d: Dictionary in g.disciples:
			d.pos = c + Vector2.from_angle(d.id) * 2
			d.hp = Person.max_hp(d)
			d.downed = false
		main.speed = 0
		var mid := c + Vector2(9, 0)
		for i in g.disciples.size(): g.disciples[i].pos = c + Vector2(4, i * 0.8 - 3)
		for i in 6:
			Sim.step(g)
			await wait(1)
		main.focus_on(mid - Vector2(2.5, 0), true)
		for x in hud.toasts.get_children(): x.queue_free()
		await wait(40)
		await shot("array-%s-1" % form)
		g.battle.joint = {"us": Battle.JOINT, "them": Battle.JOINT - 6.0}
		Sim.step(g)
		await wait(38)
		await shot("array-%s-2" % form)
		g.enemies.clear()
		g.raiding = false

## Spells, prisoners, incense and what the sect has sworn to do.
func powers() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	g.goal = 20
	g.time = 40 * Data.DAY + 10 * Data.HOUR
	for k: String in ["next_dream", "next_folk", "next_dawn", "next_realm", "next_sky", "next_leave", "next_event"]: g[k] = g.time + 999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 200
	main.speed = 0
	var d: Dictionary = g.disciples[0]
	Admission.season(d, 7)
	d.spells = {"rain": 4, "soul": 0}
	hud._tab = "Qi"
	hud.open_disciple(d.id)
	await wait(20)
	down(hud)
	await wait(8)
	await shot("pow-1-spells")
	hud.close_sheet()
	for r: Dictionary in g.rooms: if r.type == "field": r.growth = 0.4
	hud.spell.start(d, "rain")
	var field: Dictionary = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "field")[0]
	main.focus_on(Vector2(field.x + 1, field.y + 1), true)
	await wait(20)
	await shot("pow-2-aim")
	hud.spell.fall(Vector2(field.x + 1, field.y + 1))
	await wait(50)
	await shot("pow-3-rain")
	for i in 3:
		g.raid_sect = ["iron", "cinder", "iron"][i]
		g.band = {"kind": "rival" if i < 2 else "thief"}
		if i == 1: Goals.LIST.size()
		var e := {"id": 9000 + i, "human": true, "captain": i == 0, "name": "Captain", "pos": Vector2.ZERO}
		if i == 1:
			var spot := Sim.suggest(g, "cell", "timber")
			g.rooms.append({"id": g.next_id, "type": "cell", "mat": "timber", "x": spot.x, "y": spot.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
			g.next_id += 1
			g.cell[0].pos = Vector2(spot.x, spot.y) + Vector2(0.4, 1)
		for _k in 200:
			if g.cell.size() > i: break
			Captives.take(g, e, d)
	Captives.ask(g, g.cell[0])
	g.cell[1].trust = 62.0
	hud.cell.show()
	await wait(20)
	await shot("pow-4-cell")
	hud.close_sheet()
	main.focus_on(g.cell[0].pos, true)
	main.cam.zoom = Vector2(2, 2)
	await wait(60)
	await shot("pow-5-map")
	main.cam.zoom = Vector2(1.1, 1.1)
	var them: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")
	for i in 3:
		them[i].visits = 1
		them[i].known = true
		them[i].owner = ""
		if i: Faith.shelter(g, them[i])
		if i: for _k in 10: Faith.warm(g, them[i], 3 + i * 3)
	hud._site = them[0].id
	hud.show_world()
	await wait(20)
	await shot("pow-6-village")
	hud.close_modal()
	Faith.shelter(g, them[0])
	Faith.choose(g, d.id)
	d.force = 100.0
	g.faith.incense = 52.0
	g.faith.prayers = [{"id": 1, "kind": "drought", "site": them[1].id, "until": g.time + 30 * Data.HOUR}]
	hud.faith.show()
	await wait(20)
	await shot("pow-7-faith")
	down(hud)
	await wait(8)
	await shot("pow-8-miracles")
	hud.close_sheet()
	Quest._offer(g)
	hud.desk.show()
	await wait(20)
	await shot("pow-9-desk")
	Quest.swear(g, 0)
	await wait(20)
	await shot("pow-A-sworn")
	hud.close_sheet()
	hud.spell._sure(d, {"id": g.cell[0].id})
	await wait(20)
	await shot("pow-B-soul")
	hud.close_modal()
	for id: String in ["spell", "captive", "faith", "quest"]:
		hud.desk.teach(id)
		await wait(20)
		await shot("pow-C-" + id)
		hud.close_modal()

## Heat and cold, the year, what people want, and what every weapon looks like when it lands.
func weathers() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	calm(g)
	g.goal = 20
	g.time = (25 + 21) * Data.DAY + 12 * Data.HOUR
	for k: String in ["next_dream", "next_folk", "next_dawn", "next_realm", "next_sky", "next_leave", "next_event"]: g[k] = g.time + 999 * Data.DAY
	for res: String in g.stock: g.stock[res] = 60
	main.speed = 0
	var made := {}
	for type: String in ["cellar", "frost", "kiln"]:
		var spot := Sim.suggest(g, type, "stone")
		made[type] = {"id": g.next_id, "type": type, "mat": "stone", "x": spot.x, "y": spot.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0}
		g.rooms.append(made[type])
		g.next_id += 1
	for r: Dictionary in g.rooms: r.erase("air")
	for type: String in made:
		var r: Dictionary = made[type]
		main.focus_on(Vector2(r.x + 1, r.y + 1), true)
		main.cam.zoom = Vector2(2, 2)
		hud.open_room(r.id)
		await wait(40)
		await shot("yr-1-" + type)
		down(hud)
		await wait(8)
		await shot("yr-1-%s-b" % type)
		hud.close_sheet()
	main.cam.zoom = Vector2(1, 1)
	main.focus_on(Vector2(World.center(g)), true)
	main.valley.want_sight = true
	await wait(30)
	await shot("yr-2-sight")
	main.valley.want_sight = false
	hud.desk.show()
	await wait(20)
	await shot("yr-3-desk")
	hud.close_sheet()
	var d: Dictionary = g.disciples[0]
	d.plan = {"kind": "gate", "with": -1, "skill": "", "from": 0, "since": g.time, "step": 1, "best": 0.0, "moved": g.time}
	d.stage = 3
	d.warm = 1.0
	d.learnt = {"train": 0.5, "farm": -0.4, "chat": 0.3}
	d.scare = {"cold": 1.0, "fight": 0.6, "el_fire": 0.6}
	d.ill = {"kind": "chill", "until": g.time + 700}
	hud._tab = "Life"
	hud.open_disciple(d.id)
	await wait(20)
	await shot("yr-4-life")
	down(hud)
	await wait(8)
	await shot("yr-4-life-b")
	for n in 2:
		down(hud, 330 + n * 330)
		await wait(8)
		await shot("yr-4-life-c%d" % n)
	hud.close_sheet()
	for id: String in Year.LIST:
		g.event = {"id": "year", "what": id}
		await wait(20)
		await shot("yr-5-" + id)
		g.event = {}
		hud.close_modal()
		await wait(4)
	for id: String in ["air", "year", "plan"]:
		hud.desk.teach(id)
		await wait(20)
		await shot("yr-6-" + id)
		hud.close_modal()
	hud.show_log()
	await wait(20)
	await shot("yr-7-log")
	hud.close_sheet()
	await wait(4)
	var c := Vector2(World.center(g)) + Vector2(0, 3)
	main.focus_on(c + Vector2(1, 0), true)
	main.cam.zoom = Vector2(2.4, 2.4)
	var with := ["sword", "spear", "hammer", "fan", "flute", "fist", "claw", "knife"]
	for i in with.size():
		for beat in 3:
			main.valley.war.live.clear()
			main.valley.war.swing(Art.iso(c) * 1.0 - Vector2(0, 26), Art.iso(c + Vector2(2, 0)) - Vector2(0, 24), WarLight.ink(["metal", "wood", "earth", "fire", "water"][i % 5], false), with[i], 1.4)
			await wait([4, 9, 15][beat])
			await shot("yr-8-%s-%d" % [with[i], beat])

## What a big fight costs to work out and to draw, with full and with simple effects. Prints, takes no pictures.
func speed() -> void:
	var g: Dictionary = main.g
	calm(g)
	g.goal = 20
	var crowd := int(OS.get_environment("CROWD")) if OS.has_environment("CROWD") else 12
	while g.disciples.size() < crowd: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for d: Dictionary in g.disciples: Admission.season(d, 5)
	g.raiding = true
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.enemies = []
	g.band = {"kind": "rival", "seen": true, "next": 0, "waves": 0}
	Battle.prepare(g)
	Battle.begin(g)
	while g.enemies.size() < (14 if crowd < 50 else 30): Combat._spawn(g, "rival")
	Battle.captain(g)
	var c := Vector2(World.center(g))
	for e: Dictionary in g.enemies:
		e.pos = c + Vector2(4, 0) + Vector2.from_angle(e.id) * 2
		e.max_hp = 90000.0
		e.hp = 90000.0
	main.focus_on(c + Vector2(2, 0), true)
	var many := 90000.0 if crowd < 50 else 30000.0
	for plain: bool in [false, true]:
		WarLight.simple = plain
		var t := {"step": 0, "refresh": 0, "all": 0}
		var calls := 0.0
		var prims := 0.0
		for i in (90 if crowd < 50 else 30):
			for d: Dictionary in g.disciples:
				d.hp = Person.max_hp(d)
				d.downed = false
			if i % 30 == 5: g.battle.joint = {"us": Battle.JOINT, "them": Battle.JOINT}
			var a := Time.get_ticks_usec()
			Sim.step(g)
			var b := Time.get_ticks_usec()
			main.valley.refresh(1 / 60.0, true)
			t.refresh += Time.get_ticks_usec() - b
			t.step += b - a
			await wait(1)
			t.all += Time.get_ticks_usec() - a
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			prims += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		print("SPEED simple ", plain, " rules %.2f ms, figures %.2f ms, whole frame %.1f ms, draw calls %d, triangles %d, lights %d" % [t.step / many, t.refresh / many, t.all / many, calls * 1000 / many, prims * 1000 / many, main.valley.war.live.size()])

func _ready_party() -> void:
	var g: Dictionary = main.g
	g.standing.teach = false
	g.goal = maxi(g.goal, 9)
	g.event = {}
	for k: String in ["next_event", "next_raid", "next_thief", "next_dawn", "next_realm"]: g[k] = g.time + 999 * Data.DAY
	while g.disciples.size() < 5: g.disciples.append(Person.create(g, Vector2(World.center(g))))
	for res: String in g.stock: g.stock[res] = maxi(g.stock[res], 90)
	for d: Dictionary in g.disciples:
		d.hp = Person.max_hp(d)
		d.downed = false
	g.enemies.clear()
	g.raiding = false
	g.raid_warned = false
	g.battle.foe = {}
	g.trib = {}
	main.hud.close_modal()
	main.hud.close_sheet()

## Walks out of the gate and stands in a place of this kind of ground at once.
func _arrive(biome: String) -> void:
	var g: Dictionary = main.g
	var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "")
	if not Roam.on(g):
		var at: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return Lands.biome(s) == biome)[0]
		print("before: ", Roam.problem(g, them.slice(0, 3).map(func(d: Dictionary) -> int: return d.id), 6, 60), " ", g.disciples.size(), " ", them.size())
		print("sets out ", Roam.set_out(g, them.slice(0, 3).map(func(d: Dictionary) -> int: return d.id), at.id, 6, 60))
	else: Roam.depart(g, g.region.sites.filter(func(s: Dictionary) -> bool: return Lands.biome(s) == biome)[0].id)
	Roam.trip(g).road = false
	await wait(10)
	Roam.enter(g, g.roam.next)
	await wait(60)

func _meet(k: String, name: String, role := "") -> void:
	var g: Dictionary = main.g
	for x: Dictionary in Roam.things(g):
		if x.k != k or x.done or role and x.get("role", "") != role: continue
		Roam.meet(g, x)
		await wait(30)
		await shot(name)
		return
	print("nothing like ", k, role)

func _leave() -> void:
	main.g.event = {}
	main.hud.close_modal()
	await wait(6)

## 0.19: the outer court, setting out, and a town.
func abroad() -> void:
	_ready_party()
	var g: Dictionary = main.g
	var at := Sim.suggest(g, "outer", "timber")
	g.rooms.append({"id": g.next_id, "type": "outer", "mat": "timber", "x": at.x, "y": at.y, "progress": 1.0, "done": true, "growth": 0.0, "cool": 0})
	g.next_id += 1
	g.edit_n += 1
	Outer.join(g, 7)
	g.outer.head = g.disciples[0].id
	g.time = int(g.time / Data.DAY) * Data.DAY + 9 * Data.HOUR
	main.focus_on(Vector2(at) + Vector2(2, 2), true)
	await wait(400)
	await shot("dd-court")
	main.hud.outer.show()
	await wait(12)
	await shot("dd-outer")
	main.hud.close_sheet()
	main.hud.roam._who = g.disciples.slice(1, 4).map(func(d: Dictionary) -> int: return d.id)
	main.hud.roam.show()
	await wait(12)
	await shot("dd-setout")
	await scroll(600)
	await shot("dd-setout2")
	main.hud.close_sheet()
	await _arrive("town")
	await shot("dd-town")
	await _meet("keeper", "dd-shop", "store")
	await press("Sell")
	await shot("dd-sell")
	await press("Haggle")
	await shot("dd-haggle")
	await _leave()
	await _meet("keeper", "dd-inn", "inn")
	await _leave()
	Town.at(g).sale.at = g.time
	Town._lots(g, Roam.place(g), Town.at(g))
	await _meet("sale", "dd-sale")
	await _leave()
	await _meet("board", "dd-board")
	await _leave()
	main.hud.roam.roads()
	await wait(8)
	await shot("dd-roads")
	main.hud.close_modal()
	Roam.depart(g, Lands.roads(g, g.roam.site).filter(func(id: int) -> bool: return id >= 0)[0])
	await wait(20)
	main.hud.roam.show()
	await wait(8)
	await shot("dd-travel")
	main.hud.close_sheet()
	main.hud._site = -1
	main.hud.show_world()
	await wait(12)
	await shot("dd-map")
	await press("Closer")
	await wait(30)
	await shot("dd-map-near")
	var scroll_ := _map(main.hud.modal) as RegionMap
	var was: Vector2 = scroll_.middle
	var c: Vector2 = scroll_.get_global_rect().get_center()
	await touch(c, c + Vector2(90, -70))
	await wait(10)
	print("dragging moved the map: ", scroll_.middle.distance_to(was) > 5, " at ", scroll_.zoom)
	await shot("dd-map-moved")

## Who is on the roads of the world map, and the weather over them.
func roads() -> void:
	var g: Dictionary = main.g
	g.goal = maxi(g.goal, 9)
	g.event = {}
	for s: Dictionary in g.region.sites: s.known = true
	var kite := Afoot.seat(g, "kite")
	var iron := Afoot.seat(g, "iron")
	g.afoot.list = []
	Afoot.caravan(g, "reed")
	var cart := Afoot.add(g, "cart", g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")[0].id, kite, {"goods": {"ore": 6}, "might": 14.0})
	Afoot.add(g, "envoy", Afoot.seat(g, "moss"), -1, {"sect": "moss"})
	g.wars = [{"a": "iron", "b": "kite", "until": g.time + 9 * Data.DAY}]
	Afoot.add(g, "army", iron, kite, {"sect": "iron", "foe": "kite", "might": 25.0})
	var den: int = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "lair")[0].id
	Afoot.add(g, "tide", den, Lands.roads(g, den)[-1], {"beast": "Ash wolf", "way": [den], "left": 2, "might": 40.0})
	for m: Dictionary in g.afoot.list:
		m.start = g.time - 6 * Data.HOUR
		m.at = g.time + 6 * Data.HOUR
	cart.trouble = g.time + 22 * Data.HOUR
	main.hud._site = -1
	main.hud.show_world()
	await wait(12)
	await shot("ff-map")
	var map := main.hud.modal.get_meta("map") as RegionMap
	var at: Vector2 = map.get_global_transform_with_canvas() * map.to_view(Afoot.pos(g, cart))
	await touch(at, at)
	await wait(10)
	print("a cart chosen by touch: ", main.hud.afoot.pick == cart.id)
	main.hud._party = [g.disciples[0].id, g.disciples[1].id]
	main.hud._site_panel()
	map.look_at_place(Afoot.pos(g, cart), 2.0)
	await wait(10)
	await shot("ff-cart")
	(main.hud.modal.get_meta("info").get_parent() as ScrollContainer).scroll_vertical = 9999
	await wait(6)
	await press("Set out")
	print("sent by touch: ", g.region.trips.any(func(t: Dictionary) -> bool: return t.aim == "meet"))
	main.hud.afoot.choose(g.afoot.list[3].id)
	await wait(10)
	await shot("ff-army")
	var hurt: Dictionary = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "village")[0]
	hurt.hurt = g.time + 3 * Data.DAY
	main.hud._site = hurt.id
	main.hud.show_world()
	await wait(10)
	await shot("ff-hurt")
	g.afoot.list = []
	for t: float in [27.3, 8.4, 22.5]:
		g.time = int(t * Data.DAY)
		main.hud._site = -1
		RegionMap._last = {}
		main.hud.show_world()
		await wait(8)
		await shot("ff-sky-%d" % int(t))

## Each kind of ground, and what may be found on it.
func wilds() -> void:
	_ready_party()
	var g: Dictionary = main.g
	for b: String in ["bamboo", "pass", "gorge", "wood", "ruin", "mist"]:
		await _arrive(b)
		for x: Dictionary in Roam.things(g): Roam._show(g, x)
		await wait(20)
		await shot("ee-" + b)
		main.cam.zoom = Vector2(0.42, 0.42)
		main.cam.position = Art.iso(Vector2(g.w, g.h) / 2)
		main._walks = false
		await wait(20)
		await shot("ee-%s-wide" % b)
		main.cam.zoom = Vector2(1.1, 1.1)
		for k: String in ["cave", "stele", "den", "hermit", "shrine", "grave", "chest"]:
			if not main.has_meta(k) and Roam.things(g).any(func(x: Dictionary) -> bool: return x.k == k and not x.done):
				main.set_meta(k, true)
				await _meet(k, "ee-ev-" + k)
				await _leave()
		if b == "wood":
			Roam._brawl(g, "Ash wolf", 3, 0.7, Roam.lead(g).pos + Vector2(6, 2), {"why": "prowl"})
			for i in 60:
				if g.enemies and g.enemies[0].pos.distance_to(Roam.lead(g).pos) < 3: break
				await wait(5)
			await wait(30)
			await shot("ee-fight")
			for i in 4000:
				if not g.raiding: break
				Sim.step(g)
			await wait(10)

func scroll(by: int) -> void:
	var up: Node = main.hud.body
	while up and not up is ScrollContainer: up = up.get_parent()
	if up: (up as ScrollContainer).scroll_vertical = by
	await wait(4)

## The new valley from above, a building raised twice, and one carried to another place.
func building() -> void:
	calm(main.g)
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	for res: String in g.stock: g.stock[res] = 300
	hud.close_sheet()
	await wait(20)
	await shot("80-home")
	var old: Vector2 = main.cam.zoom
	main.cam.zoom = old * 0.28
	await wait(30)
	await shot("81-valley")
	main.cam.zoom = old
	g.goal = 11
	var r: Dictionary = g.rooms.filter(func(x: Dictionary) -> bool: return x.type == "hall" and x.done)[0]
	hud.open_room(r.id)
	await wait(20)
	await shot("82-room")
	await press("Raise it")
	r.up = 0.6
	await wait(20)
	await shot("83-raising")
	r.erase("up")
	var n := 0
	for x: Dictionary in g.rooms:
		x.grade = 2 + n % 2
		n += 1
	hud.close_sheet()
	await wait(40)
	await shot("84-grades")
	hud.open_room(r.id)
	await wait(20)
	await shot("85-highest")
	await scroll(400)
	await shot("86-lower")
	await press("Move it somewhere else")
	await shot("87-move")
	var spot := Vector2i(r.x, r.y)
	for y in range(r.y - 12, r.y + 12): for x in range(r.x - 12, r.x + 12): if spot == Vector2i(r.x, r.y) and Works.move_problem(g, r, x, y) == "": spot = Vector2i(x, y)
	main.valley.ghost.x = spot.x
	main.valley.ghost.y = spot.y
	hud.ghost_moved()
	main.focus_on(Vector2(spot) + Vector2(1.5, 1.5))
	await wait(20)
	await shot("88-there")
	await press("Move here")
	await wait(30)
	print("moved: ", r.x == spot.x and not r.done)
	await shot("89-moved")
	hud.show_build()
	await wait(20)

## The great hall: from the build menu to an audience.
func great_hall() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	g.standing.teach = false
	g.event = {}
	g.enemies.clear()
	g.next_raid = g.time + 90 * Data.DAY
	g.goal = 11
	for res: String in g.stock: g.stock[res] = 400
	hud.close_modal()
	g.rooms = g.rooms.filter(func(x: Dictionary) -> bool: return x.type != "great")
	hud.show_build()
	await wait(20)
	await shot("90-build")
	hud.close_sheet()
	var c := World.center(g)
	var best := Vector2i(-1, -1)
	for y in g.h: for x in g.w: if World.place_problem(g, "great", x, y) == "" and (best.x < 0 or Vector2(x, y).distance_to(Vector2(c)) < Vector2(best).distance_to(Vector2(c))): best = Vector2i(x, y)
	print("built: ", Sim.build(g, "great", "timber", best.x, best.y))
	var r := Court.hall(g)
	r.done = true
	r.progress = 1.0
	g.time = int(g.time / Data.DAY) * Data.DAY + 9 * Data.HOUR
	Court.hourly(g)
	hud.open_room(r.id)
	await wait(30)
	await shot("91-room")
	await press("Enter the hall")
	await shot("92-hall")
	for k: String in ["praise", "settle", "rule"]:
		if k == "settle":
			g.disciples[0].bonds[g.disciples[1].id] = -45.0
			g.disciples[1].bonds[g.disciples[0].id] = -45.0
		hud.court.kind = k
		hud.court.rule = "table"
		await wait(20)
		await shot("93-" + k)
	await scroll(500)
	await shot("94-lower")
	g.vault.append({"id": 9100, "slot": "charm", "kind": "x", "name": "Ninth Star", "tier": 4, "unique": Relics.with(g, "rumour")[0] if Relics.with(g, "rumour") else "x"})
	Court.hang(g, g.vault[-1].unique)
	g.court.rule = "blade"
	await wait(20)
	await shot("95-show")
	hud.court.kind = "talk"
	for d: Dictionary in g.disciples: d.task = {}
	print("begun: ", Court.begin(g, "talk"), " ", Court.problem(g))
	for i in 60: Sim.step(g)
	await wait(20)
	await scroll(0)
	await shot("96-on")
	hud.close_sheet()
	main.cam.zoom = Vector2.ONE * 1.4
	hud.toasts.visible = false
	main.focus_on(Vector2(best) + Vector2(-4, -5))
	for d: Dictionary in g.disciples: d.pos = Vector2(d.task.pos) if d.task.get("kind", "") == "court" else d.pos
	await wait(40)
	await shot("97-inside")
	g.court.on = {}
	for d: Dictionary in g.disciples:
		d.task = {}
		d.pos = Vector2(best) + Vector2(2, 9)
	main.valley.selected = -1
	await wait(40)
	await shot("98-outside")
	r.grade = 3
	await wait(40)
	await shot("99-immortal")

## The great formation from its heart to a raid beating on it, and a case in the discipline hall.
func guarded() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	g.standing.teach = false
	g.event = {}
	g.enemies.clear()
	g.next_raid = g.time + 90 * Data.DAY
	g.goal = 11
	for res: String in g.stock: g.stock[res] = 400
	hud.close_modal()
	var c := World.center(g)
	for type: String in ["great", "law"]:
		if g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done): continue
		var best := Vector2i(-1, -1)
		for y in g.h: for x in g.w: if World.place_problem(g, type, x, y) == "" and (best.x < 0 or Vector2(x, y).distance_to(Vector2(c)) < Vector2(best).distance_to(Vector2(c))): best = Vector2i(x, y)
		print("built: ", Sim.build(g, type, "timber", best.x, best.y))
		g.rooms[-1].merge({"done": true, "progress": 1.0}, true)
	hud.aegis.show()
	await wait(20)
	await shot("a0-heart")
	Aegis.lay(g)
	for i in 5:
		var want := Aegis.heart(g) + Vector2.from_angle(i * TAU / 5) * 11
		var at := Vector2i(-99, -99)
		for y in g.h: for x in g.w: if Vector2(x, y).distance_to(want) < Vector2(at).distance_to(want) and Aegis.problem(g, Vector2i(x, y)) == "": at = Vector2i(x, y)
		Sim.paint(g, "pillar", [at] as Array[Vector2i])
	g.aegis.power = 0.9
	await wait(20)
	await shot("a1-page")
	await scroll(700)
	await shot("a2-lower")
	hud.start_paint("pillar")
	await wait(30)
	main.cam.zoom = Vector2.ONE * 0.36
	main.cam.position = Art.iso(Aegis.heart(g)) + Vector2(0, 250)
	await wait(6)
	await shot("a3-place")
	hud.cancel_place()
	g.hard = 1
	g.raid_kind = "rival"
	g.raid_sect = "iron"
	g.raids = 4
	g.next_raid = g.time
	for i in 700:
		if g.event: g.event = {}
		Sim.step(g)
		if g.aegis.hits.size() > 4: break
	hud.toasts.visible = false
	main.speed = 0
	await wait(30)
	main.cam.zoom = Vector2.ONE * 0.36
	main.cam.position = Art.iso(Aegis.heart(g)) + Vector2(0, 150)
	await wait(6)
	await shot("a4-raid")
	# The dome takes the colour of its formation.
	var laid: String = g.charts.now
	for k: String in ["swords", "flame", "stars", "spring"]:
		if Charts.of(g, k).is_empty(): g.charts.known.append(Charts.copy(g, k))
		g.charts.now = k
		g.aegis.merge({"up": true, "power": 1.0}, true)
		await wait(6)
		await shot("a4-" + k)
	g.charts.now = laid
	main.cam.zoom = Vector2.ONE * 0.8
	main.cam.position = Art.iso(g.enemies[0].pos if g.enemies else Aegis.heart(g)) + Vector2(0, 60)
	await wait(6)
	await shot("a4-rim")
	print("strike: ", Aegis.back_problem(g))
	hud.battle.full = true
	await wait(20)
	await shot("a5-orders")
	hud.battle.show()
	await wait(20)
	await scroll(900)
	await shot("a6-plan")
	hud.close_sheet()
	g.enemies.clear()
	g.raiding = false
	g.next_raid = g.time + 90 * Data.DAY
	for d: Dictionary in g.disciples: d.loyal = 40.0
	Aegis.told(g, "iron")
	g.justice.cases = []
	g.court.rule = "table"
	g.sects.iron.rel = -40.0
	for k: String in ["theft", "leak"]:
		var one := Justice.accuse(g, k)
		if one: for i in 3: Justice.probe(g, one, {}, 9)
	hud.justice.show()
	await wait(20)
	await shot("b0-case")
	if g.justice.cases: hud.justice.open_case = g.justice.cases[0].id
	await wait(20)
	await scroll(560)
	await shot("b1-judge")
	if g.justice.cases:
		Justice.judge(g, g.justice.cases[0], "wall")
		g.justice.past[0].wrong = true
	g.justice.cases = []
	await scroll(0)
	await wait(20)
	await shot("b2-after")
	hud.aegis.show()
	await wait(20)
	await scroll(9000)
	await shot("b3-seen")
	hud.close_sheet()
	var r := Justice.hall(g)
	main.cam.zoom = Vector2.ONE * 1.6
	main.focus_on(Vector2(r.x, r.y) + Vector2(1, 1))
	for i in 3: g.disciples[i].pos = Vector2(r.x + i, r.y + 2)
	await wait(40)
	await shot("b4-inside")

## Formation charts: one of three, the seller, what a high one takes, and the places to look.
func charted() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	g.standing.teach = false
	g.event = {}
	g.enemies.clear()
	g.next_raid = g.time + 90 * Data.DAY
	g.goal = 11
	for res: String in g.stock: g.stock[res] = 300
	hud.close_modal()
	var c := World.center(g)
	var best := Vector2i(-1, -1)
	for y in g.h: for x in g.w: if World.place_problem(g, "great", x, y) == "" and (best.x < 0 or Vector2(x, y).distance_to(Vector2(c)) < Vector2(best).distance_to(Vector2(c))): best = Vector2i(x, y)
	if Court.hall(g).is_empty():
		print("built: ", Sim.build(g, "great", "timber", best.x, best.y))
		g.rooms[-1].merge({"done": true, "progress": 1.0}, true)
	hud.aegis.show()
	await wait(20)
	Aegis.lay(g)
	Charts.find(g, "realm")
	hud.aegis.show()
	await wait(20)
	await shot("c0-aegis")
	hud.charts.show()
	await wait(20)
	await shot("c1-choose")
	Charts.take(g, g.charts.offers[0].id, 0)
	for i in 200: if g.charts.ware.is_empty(): Charts.daily(g)
	g.charts.offers = []
	for k: String in Charts.KINDS: if Charts.of(g, k).is_empty() and g.charts.known.size() < 9: g.charts.known.append(Charts.copy(g, k))
	for i in 9: g.charts.known[i].merge({"quirk": Charts.QUIRKS.keys()[i], "whole": i % 3}, true)
	g.sects.kite.rel = 80.0
	g.charts.scraps = 4
	g.charts.jade = 1
	for el: String in Data.ELS: g.cores[el] = 1
	await wait(20)
	await scroll(0)
	await shot("c2-seller")
	await scroll(1100)
	await shot("c3-known")
	g.charts.ware = {"what": "herb", "key": "dew", "price": 12, "until": g.time + Data.DAY}
	await scroll(0)
	await wait(20)
	await shot("c8-herb")
	g.charts.ware = {"what": "core", "key": "fire", "price": 16, "until": g.time + Data.DAY}
	await wait(20)
	await shot("c9-core")
	for x: Dictionary in g.charts.known: if Charts.tier(x) == 2 and x.kind == "swords": _chart_goods(g, x)
	await scroll(9000)
	await shot("c4-where")
	await scroll(2600)
	await shot("c5-more")
	hud._confirm("Lay the %s?" % Charts.KINDS.swords.name, "%s draws it, and succeeds in %d of 100 tries. If it fails, half of the materials burn, %s is hurt, and the next try is surer. Jade and star sand are not lost." % [g.disciples[0].name, 61, Lives.short(g.disciples[0])], "Lay it", func() -> void: pass)
	await wait(20)
	await shot("c6-sure")
	hud.close_modal()
	hud.close_sheet()
	for t: Array in [["failed", 0], ["well", 1]]: Charts._scrap(g, t[1] + 1)
	Charts.give(g, "jade")
	Sim.say(g, "The %s lies under the great hall%s." % [Charts.KINDS.void.name, ", drawn as if in one breath. It bears a tenth more"], "good")
	Sim.say(g, "The last line would not close. Half of what the %s needed is ash, and we know better how not to do it." % Charts.KINDS.stars.name, "bad")
	await wait(10)
	await shot("c7-said")

func _chart_goods(g: Dictionary, x: Dictionary) -> void:
	for k: String in x.bill.herbs: g.simples[k] = 9
	for k: String in x.bill.cores: g.cores[k] = 9

## The long scroll: a new sect, a chapter, a scene, what we know, a card, the last gate and the endings.
func scrolled() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	Cycle.path = "user://cycle_shots.save"
	DirAccess.remove_absolute(Cycle.path)
	Cycle._read = ""
	g.standing.teach = false
	g.event = {}
	g.enemies.clear()
	g.next_raid = g.time + 90 * Data.DAY
	g.next_event = g.time + 90 * Data.DAY
	g.goal = 14
	for res: String in g.stock: g.stock[res] = 300
	hud.close_modal()
	hud.story.show()
	await wait(20)
	await shot("d0-none")
	Story.begin(g, "plain", ["fight"], {"master": "Old Master", "look": 9}, "turned")
	hud.desk.show()
	await wait(20)
	await shot("d1-desk")
	hud.sheet.hide()
	Story._open(g)
	await wait(30)
	await shot("d2-chapter")
	Events.choose(g, 0)
	hud.close_modal()
	for id: String in ["well", "letter"]:
		g.event = {"id": "story", "beat": "scene", "scene": id, "who": g.disciples[0].id, "bad": false}
		await wait(30)
		await shot("d3-" + id)
		Events.choose(g, 0)
		hud.close_modal()
		await wait(30)
		await shot("d4-" + id)
		g.event = {}
		hud.close_modal()
	g.story.clues = []
	Story._hear(g)
	Story._hear(g)
	Story._clue(g)
	Story._clue(g)
	for i in 3: Story._act(g)
	Fate.take(g, {"id": "rivers", "great": true})
	Fate.take(g, {"id": "years", "great": false})
	hud.story.show()
	await wait(20)
	await shot("d5-story")
	for i in 4:
		await scroll(620 * (i + 1))
		await wait(8)
		await shot("d5-story%d" % (i + 1))
	hud.sheet.hide()
	Story._due(g)
	await wait(30)
	await shot("d6-fate")
	g.event = {}
	hud.close_modal()
	Story.accuse(g, "turned")
	await wait(30)
	await shot("d7-named")
	g.event = {}
	hud.close_modal()
	for ch in range(2, 6):
		g.story.chapter = ch - 1
		Story._open(g)
		await wait(30)
		await shot("d8-chapter%d" % ch)
		g.event = {}
		hud.close_modal()
	for beat: String in ["heart", "eve", "last"]:
		g.story.chapter = 4 if beat == "heart" else 5
		g.story.heart = 6
		g.event = {"id": "story", "beat": beat}
		await wait(30)
		await shot("d9-" + beat)
		g.event = {}
		hud.close_modal()
	for how: String in ["friend", "fall"]:
		g.story.merge({"ending": "", "told": false, "written": false}, true)
		Story.finish(g, how)
		await wait(30)
		await shot("e0-" + how)
		hud.close_modal()
	hud.story.show()
	await wait(20)
	await shot("e1-after")
	hud._new_sect(true)
	await wait(20)
	await shot("e2-new")
	DirAccess.remove_absolute(Cycle.path)

# --- the star terrace and the upper realm ---

func _terrace() -> Dictionary:
	_ready_party()
	var g: Dictionary = main.g
	g.goal = 20
	for d: Dictionary in g.disciples.slice(0, 5):
		d.stage = 9
		d.hp = Person.max_hp(d)
	var at := Sim.suggest(g, "stars", "stone")
	var r := {"id": g.next_id, "type": "stars", "mat": "stone", "x": at.x, "y": at.y, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0, "grade": 2}
	g.rooms.append(r)
	g.next_id += 1
	g.edit_n += 1
	Stars.hourly(g)
	for x: Dictionary in g.stars.list.slice(0, 2): x.known = true
	return r

func above() -> void:
	var g: Dictionary = main.g
	var hud: Hud = main.hud
	var r := _terrace()
	main.focus_on(Vector2(r.x + 1, r.y + 1), true)
	await wait(60)
	await shot("ll-terrace")
	hud.open_room(r.id)
	await wait(12)
	await shot("ll-room")
	hud.stars.show("Sky")
	await wait(12)
	await shot("ll-sky")
	await scroll(500)
	await shot("ll-sky2")
	Upper._build(g)
	Endless.ascend(g, g.disciples[4].merged({"stage": Endless.TOP}, true))
	Upper.sync(g)
	Upper._arrive(g, g.upper.folk[2])
	g.upper.gifts = {"river": 0, "lamp": 0}
	g.upper.jade = 9
	hud.close_modal()
	hud.stars._who = Upper.able(g).slice(0, 3).map(func(d: Dictionary) -> int: return d.id)
	for t: String in ["Gate", "Those above", "Brought home"]:
		hud.stars.show(t)
		await wait(12)
		await shot("ll-" + t.replace(" ", "-").to_lower())
	hud.show_world()
	await wait(20)
	await shot("ll-world")

func islands() -> void:
	var g: Dictionary = main.g
	_terrace()
	Upper.set_out(g, Upper.able(g).slice(0, 4).map(func(d: Dictionary) -> int: return d.id), 5, 20)
	g.time = Roam.trip(g).at
	g.upper.heaven = 3
	Region.hourly(g)
	for id: int in [0, 1, 2, 4, 5, 7, 12]:
		if id:
			g.roam.wish = true
			Roam.trip(g).party = War.restore(g)
			Roam.enter(g, Upper.FIRST + id)
		main.valley.g = g
		main.focus_on(Roam.lead(g).pos, true)
		for x: Dictionary in Roam.things(g): Roam._show(g, x)
		await wait(24)
		await shot("lm-%d" % id)
		for k: String in ["risen", "warden", "throne", "trove"]:
			if not main.has_meta("up" + k) and Roam.things(g).any(func(x: Dictionary) -> bool: return x.k == k and not x.done):
				main.set_meta("up" + k, true)
				await _meet(k, "lm-ev-" + k)
				await _leave()
	Roam._brawl(g, "Mist lynx", 3, 0.8, Roam.lead(g).pos + Vector2(4, 2), {"why": "prowl"})
	await wait(40)
	await shot("lm-fight")

## People asleep: in a dormitory, a long house, a healing house, and on the ground.
func beds() -> void:
	_ready_party()
	var g: Dictionary = main.g
	var folk: Array = Person.folk(g)
	var n := 0
	for t: Array in [["long", 3], ["dorm", 1], ["infirmary", 1]]:
		var at := Sim.suggest(g, t[0], "timber")
		var r := {"id": g.next_id, "type": t[0], "mat": "timber", "x": at.x, "y": at.y, "progress": 1.0, "done": true, "growth": 0.0, "cool": 0, "grade": t[1]}
		g.next_id += 1
		g.rooms.append(r)
		g.edit_n += 1
		for i in (3 if t[0] != "infirmary" else 0):
			var d: Dictionary = folk[n % folk.size()]
			n += 1
			d.pos = Vector2(r.x + 1 + i % 2, r.y + 1)
			Beds.go(g, d)
			d.task.merge({"room": r.id, "bed": i * 2, "path": [], "stage": "work"}, true)
		main.valley.selected = r.id
		main.cam.zoom = Vector2(2.2, 2.2)
		main.focus_on(Vector2(r.x, r.y) + Vector2(Data.ROOMS[t[0]].w, Data.ROOMS[t[0]].h) / 2, true)
		await wait(50)
		await shot("ln-" + t[0])
	var last: Dictionary = folk[n % folk.size()]
	last.pos = Vector2(World.center(g)) + Vector2(0, 2)
	Beds.go(g, last)
	last.task.merge({"room": -1, "path": [], "stage": "work"}, true)
	last.task.erase("bed")
	main.focus_on(last.pos, true)
	await wait(40)
	await shot("ln-ground")
