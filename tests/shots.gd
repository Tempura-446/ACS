extends SceneTree
## Drives the real interface with touches and saves screenshots: -s tests/shots.gd -- OUTDIR
var out := ""
var main: Node
var ok_wall := false

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	create_timer(110 if OS.get_cmdline_user_args().has("f") else 55).timeout.connect(func() -> void:
		printerr("TIMED OUT")
		quit(1))
	go(OS.get_cmdline_user_args()[1])

func wait(n := 12) -> void:
	for i in n: await process_frame

func shot(name: String) -> void:
	await wait(6)
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])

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
	await wait(30)
	await shot("01-title")
	await press("Found a new sect")
	await shot("02-name")
	seed(4)
	await press("Begin")
	await wait(30)
	await shot("03-start")
	if part == "a": await early()
	elif part == "b":
		await grow(24)
		await sheets()
	elif part == "d": await compound()
	elif part == "f":
		await grow(12)
		await voices(OS.get_environment("VOICE_MODEL"))
	elif part == "e":
		await grow(12)
		await world()
	else:
		await grow(16)
		await late()
	quit()

func early() -> void:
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
		main.g.fx.clear()
		if main.g.event: Events.choose(main.g, 0 if Events.view(main.g).options[0][2] else Events.view(main.g).options.size() - 1)
		if int(main.g.time) % 40 == 0: built = bot._manage(main.g, built)
	main.hud._seen_log = main.g.log_n
	main.set_speed(0)
	main.cam.position = Art.iso(Vector2(World.center(main.g)) + Vector2(0.5, 0.5))
	await wait(20)

func sheets() -> void:
	await shot("06-sect")
	await press("Qi sight")
	await wait(30)
	await shot("07-sight")
	await press("Qi sight")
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
	await press("Face the tribulation")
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
			var why := "unreachable" if not World.reachable(g, p.x, p.y) else ("ornament" if Sim.decor_at(g, p) else ("old place" if World.wonder_at(g, p) else ("room" if World.room_at(g, p) else "MISSING")))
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
	var tap_site := func(s: Dictionary) -> void: await touch(map.get_global_transform_with_canvas() * (Vector2(s.x, s.y) * map._k()))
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
