extends SceneTree
## Drives the real interface with touches and saves screenshots: -s tests/shots.gd -- OUTDIR
var out := ""
var main: Node

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	create_timer(55).timeout.connect(func() -> void:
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
	var at: Vector2 = root.canvas_transform * ((Vector2(gh.x, gh.y) + Vector2(1.5, 1.5)) * 32)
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
	main.cam.position = Vector2(22, 24) * 32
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
	if Trib.altar(main.g).is_empty(): main.g.rooms.append({"id": 9999, "type": "altar", "mat": "stone", "x": 20, "y": 20, "progress": 1.0, "done": true, "growth": -1.0, "cool": 0})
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
