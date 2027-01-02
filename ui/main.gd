extends Node
## Wires the simulation to the screen: time, camera, touch, saving.

const SPEEDS := [0, 1, 2, 5]
## How long a day lasts at normal speed. Steps of the world per second; a day is Data.DAY of them.
const PACES := [["Short days", 10.0], ["Long days", 4.0], ["Very long days", 2.5]]
var pace := 1
var g: Dictionary = {}
var speed := 1
var before_pause := 1
var _debt := 0.0
var _save_in := 20.0
var valley := Valley.new()
var hud := Hud.new()
var cam := Camera2D.new()
var palm := Palm.new()
var scenes := ScenePlay.new()
var baton := BatonPlay.new()
var hands := HandsPlay.new()
var sfx := Sound.new()
var voice := Voice.new()
var updater := Updater.new()
var playing := false
var _touch := {}
var _moved := 0.0
var _down_at := 0
var _drag_ghost := false
var free_hand := false  ## buildings no longer fall into the outlines of the plan
var _glide := Vector2.ZERO
var config := ConfigFile.new()
var casting := {}  ## {id, k}: someone is about to cast a spell, and the next tap says where
var waiting := false  ## the days run fast until something comes up
var _wait_for := {}
var court_rect := Rect2i()  ## the court a finger is drawing
var posing := false  ## a picture is being made: the view belongs to whoever paints it
var tool := ""  ## what a finger lays down in free building; "" when not painting
var mirror := false
var plain := "auto"  ## simple effects: "on", "off", or whenever the phone cannot keep up
var _linger := 0.0  ## seconds in which the world still runs slowly
var _linger_rest := 0.0
var _seen := [0, -1, 0]  ## enemies, fallen and people on the ground, one picture ago
var _slow := 0.0  ## how long a fight has been stuttering
var _walks := true  ## the view keeps to whoever leads a journey, until a finger moves it
var _fought := false
var _away := false  ## the view is on somebody else's mountain
var _follow := -1.0  ## seconds the view has kept to a fight; below zero once a finger has moved it
var _painting := false  ## a second finger cancels the stroke
var _paint_from := Vector2i.ZERO
var aim := Vector2i(-1, -1)  ## where the last stroke ended

var _kept := -1  ## the last day a morning was kept of
var _dome := -1  # whether the great formation was up a moment ago, -1 when nobody has looked yet

func _ready() -> void:
	get_tree().root.size_changed.connect(_fit)
	config.load("user://settings.cfg")
	Guard.begin("%s, Android %s, %s, %s" % [OS.get_model_name(), OS.get_version(), RenderingServer.get_video_adapter_name(), DisplayServer.screen_get_size()] if OS.has_feature("android") else OS.get_name())
	sfx.music = config.get_value("sound", "music", true)
	sfx.effects = config.get_value("sound", "effects", true)
	sfx.ambience = config.get_value("sound", "ambience", true)
	for k: String in ["music_vol", "effects_vol", "ambience_vol"]: sfx.set(k, clampf(float(config.get_value("sound", k, sfx.get(k))), 0, 1))
	pace = clampi(int(config.get_value("play", "pace", 1)), 0, PACES.size() - 1)
	Look.scale = 1.15 if config.get_value("play", "large", false) else 1.0
	Zh.turn(config.get_value("play", "chinese", true))
	Engine.max_fps = Look.SAVING if config.get_value("play", "saver", false) else Look.SMOOTH
	plain = config.get_value("play", "plain", "auto")
	SaveGame.spot = clampi(int(config.get_value("play", "place", 0)), 0, SaveGame.SPOTS - 1)
	WarLight.simple = plain == "on" or Guard.careful
	Impact.force = clampf(float(config.get_value("play", "blows", 1.0)), 0, 1)
	Impact.flashes = bool(config.get_value("play", "flashes", true))
	if not Guard.careful: add_child(sfx)
	add_child(Studio.new())
	add_child(voice)
	add_child(updater)
	voice.spoke.connect(valley.speak)
	valley.voice = voice
	add_child(valley)
	add_child(cam)
	hud.main = self
	valley.paper = hud.draft
	add_child(hud)
	palm.setup(self)
	scenes.setup(self)
	baton.setup(self)
	hands.h = hud
	valley.scenes = scenes
	valley.raid_at.connect(func(p: Vector2) -> void:
		speed = 1
		cam.position = p
		_follow = 0.0
		sfx.play("bad")
		hud.toast("Attackers have entered the valley", "bad"))
	valley.moment.connect(func(x: Dictionary) -> void:
		if posing or not playing: return
		hud.moment.begin(x, {} if x.foe else Person.any(g, x.who))
		sfx.play("might_" + x.k, 1.0, -3)
		sfx.play("thunder", 0.6, -11))
	valley.blow.connect(func(w: int, with: String) -> void:
		var s := valley.impact.sound(w, with)
		if s: sfx.play("hit", s[0], s[1])
		if w >= 2 and Impact.force > 0 and speed == 1: Input.vibrate_handheld(18 if w == 2 else 45))
	valley.sound.connect(func(c: String) -> void: sfx.play(c, 1.6, -14))
	valley.burst_at.connect(func(k: String) -> void:
		var s: Array = {"rise": ["rise", 1.25, -16.0], "great": ["rise", 0.85, -7.0], "broke": ["bad", 0.8, -8.0], "strike": ["thunder", randf_range(0.85, 1.1), -4.0], "ascend": ["gong", 1.0, -5.0], "dawn": ["gong", 1.7, -9.0]}[k]
		sfx.play(s[0], s[1], s[2])
		if k in ["ascend", "dawn"]: sfx.play("rise", 0.7, -8.0))
	_fit()
	if Guard.careful: voice.config = config
	else:
		if config.get_value("voice", "on", false): Guard.mark("language model")
		voice.setup(config)
	Guard.mark("reading the save")
	_open(SaveGame.load_game())
	hud.show_title(not g.is_empty())
	Guard.mark("title")
	updater.changed.connect(hud.updates._changed)
	updater.setup(config)
	if g.is_empty(): _open(Sim.new_game(int(Time.get_unix_time_from_system()) % 100000, "Cloudroot"))

func _fit() -> void:
	var s := get_tree().root.size
	var wide := s.x > s.y
	get_tree().root.content_scale_size = Vector2i(936, 432) if wide else Vector2i(432, 936)
	hud.set_wide.call_deferred(wide)

func _open(game: Dictionary) -> void:
	SaveGame.drop()
	_save_in = 20
	_dome = -1
	if game.is_empty(): return
	g = game
	hud.draft.on = false
	Draft.forget()
	voice.forget()
	_seen = [0, -1, 0]
	Sects.wake(g)
	if Karma.on(g): Crisis.begin(g, true)
	Hearth.begin(g)
	hud.g = g
	Zh.leave([g.sect, g.me.name] + Bygone.names(g) + ([g.story.name] if g.story.on else []))
	_look()
	cam.zoom = Vector2(1.1, 1.1)

## Lays out the ground we stand on now: our valley, or the mountain our people are fighting for.
func _look() -> void:
	_away = War.on(g)
	valley.show_game(g)
	cam.position = Art.iso((g.away.stand if _away else Vector2(World.center(g))) + Vector2(1, 1))
	_follow = 0.0 if _away else -1.0
	_walks = true

## Goes to another save place. Whatever stood here has been saved already.
func use_place(i: int) -> void:
	SaveGame.spot = i
	_kept = -1
	save_settings()

func open_place(i: int) -> void:
	use_place(i)
	_open(SaveGame.load_game())

func begin(sect: String, hard := 1, place := -1, how := {}) -> void:
	if place >= 0: use_place(place)
	SaveGame.forget_days()
	_kept = -1
	var made := Sim.new_game(how.seed if how.get("seed", -1) >= 0 else randi() % 1000000, sect, Heaven.hardness(how, hard))
	Heaven.begin(made, how)
	Karma.begin(made)
	Tray.begin(made)
	First.begin(made)
	Crisis.begin(made)
	Hearth.begin(made)
	_open(made)
	resume()
	save()

func resume() -> void:
	Guard.mark("playing, day %d" % (int(g.time / Data.DAY) + 1))
	playing = true
	speed = 1
	hud.enter_game()

## Saves at once.
func save_now() -> void:
	SaveGame.drop()
	_save_in = 20
	if playing: _saved(SaveGame.store(g))

## Saves. A large sect is packed over the next few pictures, so that no tap makes the game stand still.
func save() -> void:
	if not Crowd.many(g): save_now()
	elif playing:
		SaveGame.drop()
		_save_in = 0.0

func _saved(fine: bool, raw := PackedByteArray()) -> void:
	if not fine: hud.toast("Could not save. Is the phone's storage full?", "bad")
	elif int(g.time / Data.DAY) != _kept and not g.lost:
		if _kept >= 0: SaveGame.keep_day(g, SaveGame.at(), raw)
		_kept = int(g.time / Data.DAY)

## A little of the save. The world waits meanwhile, and whatever the master touches makes it begin again.
func _pack() -> void:
	if Sim.halfway(): Sim.part(g, Time.get_ticks_usec() + 5000)
	else:
		if not SaveGame.packing(): SaveGame.begin(g)
		var raw := SaveGame.more(Time.get_ticks_usec() + 5000)
		if raw.is_empty(): return
		_save_in = 20
		_saved(SaveGame._put(raw, SaveGame.at()), raw)
		hud.codex.look(g)

## Goes back to an earlier save. The one we leave is kept beside it, as the save before.
func back_to(old: Dictionary) -> void:
	SaveGame.store(old)
	_kept = int(old.time / Data.DAY)
	_open(old)

const RUSH := 60.0  ## steps a second while waiting for news

## Runs the days quickly until something needs the master: a new matter on the desk, an attack, an event, or the third day.
func wait() -> void:
	if g.enemies or War.on(g): return
	waiting = true
	speed = maxi(1, speed)
	_wait_for = {"keys": Steward.left(g).map(func(a: Dictionary) -> String: return a.key), "warned": g.raid_warned, "until": g.time + 3 * Data.DAY, "folk": Person.everyone(g).size()}

func _news() -> bool:
	if g.event or g.trib or g.bout or g.enemies or g.guests or g.lost or War.on(g) or g.time >= _wait_for.until: return true
	if g.raid_warned and not _wait_for.warned or Person.everyone(g).size() < _wait_for.folk: return true
	return Steward.left(g).any(func(a: Dictionary) -> bool: return not a.key in _wait_for.keys)

func set_speed(s: int) -> void:
	waiting = false
	if s == 0 and speed != 0: before_pause = speed
	speed = s

## Steps of the world in one second of play.
func steps() -> float:
	# On foot in a strange place nobody waits for the days: a step is a step, at any length of day.
	if Roam.walking(g): return 13.0 * [0.0, 1.0, 1.6, 2.2][speed]
	return RUSH if waiting else PACES[pace][1] * SPEEDS[speed] * (0.22 if _linger > 0 or baton.slow() else 1.0)

## The world runs slowly for so many seconds: the last blow of a fight, somebody falling, a new stage.
func linger(seconds: float) -> void:
	waiting = false
	_linger = maxf(_linger, seconds)

## What is worth slowing down for is seen by what has changed since the last picture.
func _weigh(dt: float) -> void:
	_linger = maxf(0, _linger - dt)
	var now := [g.enemies.size(), g.fallen.size(), g.disciples.filter(func(d: Dictionary) -> bool: return d.downed).size() if g.enemies or _seen[0] > 0 else 0]
	if _seen[1] >= 0 and playing:
		if now[0] == 0 and _seen[0] > 0: linger(1.3)
		elif now[1] > _seen[1]: linger(1.6)
		elif now[2] > _seen[2] and _linger_rest <= 0:
			# In a big fight not everybody who goes down stops the clock.
			linger(0.6)
			_linger_rest = 6.0
	_linger_rest = maxf(0, _linger_rest - dt)
	_seen = now

func save_settings() -> void:
	config.set_value("sound", "music", sfx.music)
	config.set_value("sound", "effects", sfx.effects)
	config.set_value("sound", "ambience", sfx.ambience)
	for k: String in ["music_vol", "effects_vol", "ambience_vol"]: config.set_value("sound", k, sfx.get(k))
	config.set_value("play", "pace", pace)
	config.set_value("play", "large", Look.scale > 1)
	config.set_value("play", "chinese", Zh.on)
	config.set_value("play", "saver", Engine.max_fps == Look.SAVING)
	config.set_value("play", "plain", plain)
	config.set_value("play", "blows", Impact.force)
	config.set_value("play", "flashes", Impact.flashes)
	config.set_value("play", "place", SaveGame.spot)
	config.save("user://settings.cfg")

## A fight that stutters for a few seconds turns the lights down by itself, and says so.
func _watch(dt: float) -> void:
	if plain != "auto" or WarLight.simple or g.enemies.is_empty() or speed != 1: return
	_slow = clampf(_slow + (dt if dt > 0.046 else -dt), 0, 5)
	if _slow < 4: return
	WarLight.simple = true
	plain = "on"
	save_settings()
	hud.toast("Simpler effects are on, to keep the fight smooth. Chronicle turns them off.", "info")

## The great formation is heard whoever raises it, and when it breaks. Letting it down is quiet.
func _dome_sound() -> void:
	var now: bool = g.aegis.up
	if _dome == int(now): return
	if _dome >= 0:
		if now: sfx.play("aegis_raise", 1.0, -6)
		elif g.aegis.crack > g.time: sfx.play("aegis_break", 1.0, -4)
	_dome = int(now)

func _process(dt: float) -> void:
	if g.is_empty(): return
	if War.on(g) != _away:
		hud.close_sheet()
		_look()
		_touch.clear()
		_glide = Vector2.ZERO
		if _away:
			speed = 1
			sfx.play("gong", 0.8, -4)
	var running: bool = playing and speed > 0 and not hud.draft.on and not hud.modal and g.trib.is_empty() and valley.ghost.is_empty() and tool == "" and casting.is_empty() and not hud.moment.on
	if playing: _save_in -= dt
	var packing := playing and _save_in <= 0 and Crowd.many(g)
	# A heavy blow holds everything for a blink, except the hand on the screen.
	valley.impact.even = speed == 1
	var held: bool = running and valley.impact.held()
	if running and not held: _debt = minf(_debt + dt * steps(), 12)
	if packing: _pack()
	elif running and not held:
		# Steps that take long are spread over the coming pictures instead of holding one up.
		# As long as we are not behind, they take no more than a third of a picture's time.
		var until := Time.get_ticks_usec() + int(clampf(3000 + 2000 * _debt, 5000, 9000))
		while _debt >= 1 and Time.get_ticks_usec() < until:
			if not Sim.part(g, until): break
			_debt -= 1
			if waiting and int(g.time) % 10 == 0 and _news():
				waiting = false
				speed = 1
				_debt = 0
				hud.toast("Something needs you", "good")
	if playing:
		Guard.beat(g)
		if _save_in <= 0 and not Crowd.many(g):
			save_now()
			hud.codex.look(g)
	_weigh(dt)
	if running: _watch(dt)
	voice.tick(g, dt, running)
	palm.tick(dt, _touch, _moved, _down_at)
	scenes.tick(dt, running)
	baton.tick(dt)
	hands.tick(dt)
	valley.tempo = clampf(steps() / 10.0, 0.25, 1.0) if running else 1.0
	valley.refresh(0.0 if hud.moment.on or held else dt, running)
	valley.shake = maxf(0, valley.shake - dt * 2)
	if posing: return
	sfx.listen(g, Art.ISO.affine_inverse() * cam.position / Art.T, 11.0 / cam.zoom.x, running, dt, playing)
	if playing: _dome_sound()
	if not _touch.is_empty() or g.enemies.is_empty(): _follow = -1.0
	elif _follow >= 0 and hud.orders.visible:
		# First where they came in, then with the fight, in the part of the screen the orders leave free.
		_follow += dt
		if _follow > 2.0:
			var all: Array = g.enemies + g.disciples.filter(func(d: Dictionary) -> bool: return d.task.get("kind", "") == "fight")
			var mid: Vector2 = all.reduce(func(v: Vector2, x: Dictionary) -> Vector2: return v + x.pos, Vector2.ZERO) / all.size()
			var low := Vector2.ZERO if hud.wide else Vector2(0, 90 / cam.zoom.y)
			cam.position = cam.position.lerp(Art.iso(mid + Vector2(0.5, 0.5)) + low, minf(1, dt * 1.5))
	# An ambush is worth looking at, wherever the view was.
	if g.raiding and not _fought and Roam.here(g):
		_walks = true
		_follow = 2.0
	_fought = g.raiding
	if Roam.walking(g) and _touch.is_empty() and _walks:
		# The lead stays in the part of the screen the bar leaves free.
		var l := Roam.lead(g)
		var low := Vector2.ZERO if hud.wide else Vector2(0, 60 / cam.zoom.y)
		cam.position = cam.position.lerp(Art.iso(l.pos + Vector2(0.5, 0.5)) + low, minf(1, dt * 2.5))
	if _touch.is_empty():
		cam.position += _glide * dt
		_glide = _glide.lerp(Vector2.ZERO, minf(1, dt * 6))
	var edge: float = g.w * Art.T
	cam.position = Art.ISO * (Art.ISO.affine_inverse() * cam.position).clamp(Vector2.ZERO, Vector2(edge, edge))
	cam.offset = Impact.quake(valley.shake)

## A touch in slanted world units, and the same point on the flat ground (32 to a tile).
func canvas_at(screen: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen

func world_at(screen: Vector2) -> Vector2:
	return Art.ground_at(canvas_at(screen)) * Art.T

var touched := -9999  ## when a finger last came down

func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: touched = Time.get_ticks_msec()
	if (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventKey) and SaveGame.packing():
		SaveGame.drop()
		_save_in = 0.3
	if posing: return
	if e is InputEventScreenTouch:
		if e.pressed:
			if not playing or hud.covers(e.position): return
			_touch[e.index] = e.position
			_glide = Vector2.ZERO
			if _touch.size() == 1:
				_moved = 0
				_down_at = Time.get_ticks_msec()
				palm.down()
				baton.down(e.position)
				var t := world_at(e.position) / Art.T
				_drag_ghost = not valley.ghost.is_empty() and Rect2(World.room_rect(valley.ghost)).grow(0.8).has_point(t)
				_painting = tool != ""
				if tool:
					_paint_from = Vector2i(t.floor())
					_plan(_paint_from)
			else:
				_moved = 99
				baton.cancel()
				_painting = false
				valley.paint_plan.clear()
		elif _touch.has(e.index):
			_touch.erase(e.index)
			if baton.busy():
				baton.release()
				return
			if palm.busy():
				palm.release()
				return
			if tool:
				if _touch.is_empty(): _lay()
				return
			if _touch.is_empty() and _moved < 14 and Time.get_ticks_msec() - _down_at < 500: _tap(e.position)
	elif e is InputEventScreenDrag and _touch.has(e.index):
		var old := _touch.duplicate()
		_touch[e.index] = e.position
		_moved += e.relative.length()
		if palm.busy() or _touch.size() == 1 and baton.move(e.position): return
		if _touch.size() >= 2:
			var k: Array = _touch.keys()
			var was: float = old[k[0]].distance_to(old[k[1]])
			var now: float = _touch[k[0]].distance_to(_touch[k[1]])
			var mid: Vector2 = (_touch[k[0]] + _touch[k[1]]) / 2
			_zoom(now / maxf(1, was), mid)
			cam.position -= e.relative / 2 / cam.zoom.x
		elif tool:
			if _painting: _plan(Vector2i((world_at(e.position) / Art.T).floor()))
		elif _drag_ghost:
			_ghost_to(world_at(e.position))
		elif _moved > 8:
			_walks = false
			cam.position -= e.relative / cam.zoom.x
			_glide = -e.velocity / cam.zoom.x * 0.6
	elif e is InputEventMouseButton and e.pressed and playing and not hud.covers(e.position):
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _zoom(1.1, e.position)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _zoom(1 / 1.1, e.position)

func _zoom(k: float, at: Vector2) -> void:
	var before := canvas_at(at)
	var z := clampf(cam.zoom.x * k, 0.25, 3.0)
	cam.zoom = Vector2(z, z)
	var centre := get_viewport().get_visible_rect().size / 2
	cam.position = before - (at - centre) / z

func zoom_step(k: float) -> void:
	_zoom(k, get_viewport().get_visible_rect().size * 0.5)

func _zoom_to(k: float) -> void:
	_glide = Vector2.ZERO
	if cam.zoom.x > k: cam.zoom = Vector2(k, k)

func center_sect() -> void:
	_glide = Vector2.ZERO
	cam.zoom = Vector2(1.1, 1.1)
	if Roam.walking(g):
		_walks = true
		focus_on(Roam.lead(g).pos, true)
	else:
		focus_on(g.away.stand if War.on(g) else Vector2(World.center(g)), true)

## The outline of a court, as drawn or as suggested.
func show_court(s: Rect2i) -> void:
	court_rect = s
	valley.paint_plan = Precinct.ring(s)
	valley.paint_ok = Precinct.problem(hud.draft.land(), s) == ""
	hud.paint_note()

var put_no := ""  ## what speaks against setting a court of the drawing down here

## A court of the drawing that is being moved, or a kept one that is being set down, with its middle under the finger.
func _carry_court(to: Vector2i) -> void:
	var size := Vector2i.ZERO
	var n := int(tool.get_slice("_", 1))
	if tool.begins_with("shift_"):
		var it := Draft.find(g, n)
		if it.is_empty(): return
		size = Vector2i(it.w, it.h)
	else: size = Vector2i(g.draft.kept[n].w, g.draft.kept[n].h)
	court_rect = Rect2i(to - size / 2, size)
	if tool.begins_with("shift_"): put_no = Precinct.problem(Draft.seen(g), court_rect, Draft.VIRTUAL - n)
	else: put_no = Draft.keep_problem(g, g.draft.kept[n], court_rect.position)
	valley.paint_plan = Precinct.ring(court_rect)
	valley.paint_ok = put_no == ""
	hud.paint_note()

func put_down() -> void:
	var n := int(tool.get_slice("_", 1))
	var was := tool
	var at := court_rect.position
	hud.cancel_place()
	if was.begins_with("shift_"):
		if not Draft.shift(g, n, at.x, at.y): hud.toast("Not everything in it fits there", "bad")
		hud.draft.pick(n)
	elif Draft.set_down(g, g.draft.kept[n], at): sfx.play("good", 0.75)

func _plan(to: Vector2i) -> void:
	if tool.begins_with("shift_") or tool.begins_with("kept_"):
		aim = to
		_carry_court(to)
		return
	aim = to
	if tool == "gate":
		valley.paint_plan.assign([to + Vector2i.LEFT, to, to + Vector2i.RIGHT])
		valley.paint_ok = Roads.gate_problem(g, to) == ""
		return
	if tool == "town":
		var s := Below.field_at(to)
		valley.paint_ok = Below.field_problem(g, s) == ""
		valley.paint_plan.clear()
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): valley.paint_plan.append(Vector2i(x, y))
		return
	if tool == "street":
		var at := Mart._site(g, maxi(2, g.mart.shops.size()), to, 2)
		valley.paint_ok = not at.is_empty()
		valley.paint_plan.assign(Mart.plots_at(g, at[0], at[1], Mart._full(g)) + Mart.lane_of(at[0], at[1]) if at else [to])
		return
	if tool.begins_with("court_"):
		var s := Rect2i(_paint_from, Vector2i.ZERO).expand(to)
		show_court(Rect2i(s.position, s.size + Vector2i.ONE))
		return
	valley.paint_plan = Sim.plan(hud.draft.land(), tool, _paint_from, to, mirror)
	if hud.draft.on and tool == "erase":
		valley.paint_plan.clear()
		var s := Rect2i(_paint_from, Vector2i.ZERO).expand(to)
		for y in range(s.position.y, s.end.y + 1): for x in range(s.position.x, s.end.x + 1): valley.paint_plan.append(Vector2i(x, y))
	valley.paint_ok = hud.draft.on or Sim.can_afford(g, Sim.plan_cost(tool, valley.paint_plan.size()))
	hud.paint_note()

func _lay() -> void:
	if tool == "gate" and valley.paint_plan:
		var no := Roads.gate_problem(g, aim)
		if no: hud.toast(no, "bad")
		elif Roads.move_gate(g, aim) if g.ways.gate else Roads.raise(g, aim): sfx.play("build")
		else: hud.toast("Costs %s" % Sim.cost_text(Roads.gate_cost(g)), "bad")
	elif tool == "town" and valley.paint_plan:
		# The outline stays until somebody says yes to it.
		hud.paint_note()
		return
	elif tool == "street" and valley.paint_plan:
		if Mart.lay(g, aim): sfx.play("build")
		else: hud.toast("There is no room for two shops here", "bad")
	elif tool.begins_with("court_") or tool.begins_with("shift_") or tool.begins_with("kept_"):
		# The outline stays until somebody says yes to it.
		hud.paint_note()
		return
	elif valley.paint_plan and hud.draft.on:
		if Draft.erase(g, valley.paint_plan) if tool == "erase" else Draft.add_way(g, tool, valley.paint_plan): sfx.play("tap", 0.7)
	elif valley.paint_plan:
		if Sim.paint(g, tool, valley.paint_plan): sfx.play("tap", 0.7)
		elif tool == "stream" and Sim.can_afford(g, Sim.plan_cost(tool, valley.paint_plan.size())): hud.toast("The water would cut a building off. Leave a way across.", "bad")
		else: hud.toast("Not enough materials for that many tiles", "bad")
	valley.paint_plan.clear()
	valley._slow = 0
	hud.paint_note()

func _ghost_to(w: Vector2) -> void:
	var s := Vector2(World.room_rect(valley.ghost).size)
	var p := Vector2i((w / Art.T - s / 2).round())
	valley.ghost.x = clampi(p.x, 0, g.w - int(s.x))
	valley.ghost.y = clampi(p.y, 0, g.h - int(s.y))
	if Layout.drawn(g) and not free_hand:
		var in_plan := Layout.snap(g, valley.ghost.type, Vector2i(valley.ghost.x, valley.ghost.y))
		valley.ghost.x = in_plan.x
		valley.ghost.y = in_plan.y
	elif not free_hand:
		var by_way := Roads.snap(g, valley.ghost.type, Vector2i(valley.ghost.x, valley.ghost.y), valley.ghost.get("id", -1))
		valley.ghost.x = by_way.x
		valley.ghost.y = by_way.y
	hud.ghost_moved()

## How near a finger has to come, in the picture. From far off everything is small, and a finger is as wide as ever.
func reach(near: float) -> float: return maxf(near, 26.0 / cam.zoom.x)

func _tap(screen: Vector2) -> void:
	var w := world_at(screen)
	var c := canvas_at(screen)
	if valley.ghost:
		_ghost_to(w)
		return
	if casting:
		hud.spell.fall(w / Art.T)
		return
	if hud.draft.on:
		hud.draft.tap(Vector2i((w / Art.T).floor()))
		return
	if Roam.walking(g):
		_stroll(w, c)
		return
	if scenes.tap(screen, c): return
	var best := reach(34.0) if not World.room_at(g, Vector2i(Art.ground_at(c).floor())) else 34.0
	var who := -1
	for d: Dictionary in g.disciples:
		if not valley.figs.has("d%d" % d.id): continue  # came through the gate since the last picture
		var at: Vector2 = valley.figs["d%d" % d.id].position - Vector2(0, 28)
		if at.distance_to(c) < best:
			best = at.distance_to(c)
			who = d.id
	if who >= 0:
		sfx.play("tap")
		hud.open_disciple(who)
		return
	for u: Dictionary in Mart.folk(g):
		if u.has("home") and valley.figs.has("k%d" % u.id) and (valley.figs["k%d" % u.id].position - Vector2(0, 28)).distance_to(c) < 26 and Hearth.home(g, u.home):
			sfx.play("tap")
			hud.hearth.open(u.home)
			return
	if Below.here(g):
		for id: String in valley.figs:
			if not id.begins_with("k9") or not valley.figs[id].has_meta("home") or (valley.figs[id].position - Vector2(0, 28)).distance_to(c) >= 26: continue
			sfx.play("tap")
			hud.hearth.open(valley.figs[id].get_meta("home"))
			return
	if palm.tap_heap(c): return
	for p: Dictionary in g.cell:
		if not War.on(g) and valley.figs.has("p%d" % p.id) and (valley.figs["p%d" % p.id].position - Vector2(0, 28)).distance_to(c) < reach(30):
			sfx.play("tap")
			hud.cell.show(p.id)
			return
	var spot := Vector2i((w / Art.T).floor())
	var out := valley.outline_at(spot) if not War.on(g) else {}
	if out:
		sfx.play("tap")
		if Goals.unlocked(g, out.type): hud.plan.build(out)
		else: hud.toast("Not learned yet", "info")
		return
	if maxi(absi(g.post.x - spot.x), absi(g.post.y - spot.y)) <= 1 and not World.room_at(g, spot):
		sfx.play("tap")
		if hud._sheet_kind != "board": hud.board.show()
		return
	for up: float in [0.0, 30.0, 58.0]:
		# the ground first, then walls and roofs standing in front of it
		var tile := Vector2i(Art.ground_at(c + Vector2(0, up)).floor())
		for r: Dictionary in g.rooms:
			if up > 0 and r.type in Data.OPEN_AIR: continue
			if World.room_rect(r).has_point(tile):
				sfx.play("tap")
				hud.open_room(r.id)
				return
	if Below.here(g):
		for up: float in [0.0, 24.0, 44.0]:
			var x := Below.at(g, Vector2i(Art.ground_at(c + Vector2(0, up)).floor()))
			if x.is_empty(): continue
			sfx.play("tap")
			if x.k == "home": hud.hearth.open(x.home)
			else: hud.below.show("Town")
			return
	if Precinct.home(g):
		for up: float in [0.0, 24.0, 44.0]:
			var tile := Vector2i(Art.ground_at(c + Vector2(0, up)).floor())
			for o: Dictionary in g.courts:
				if Vector2i(o.gate) == tile:
					sfx.play("tap")
					hud.precinct.open(o.id)
					return
	for s: Dictionary in Mart.shops_seen(g):
		if Rect2(Art.iso(Vector2(s.pos) + Vector2(0.5, 1.4)) - Vector2(34, 72), Vector2(68, 84)).has_point(c):
			sfx.play("tap")
			hud.mart.show()
			hud.mart.open(s.id)
			return
	for o: Dictionary in g.wonders:
		if absi(o.x - spot.x) <= 1 and absi(o.y - spot.y) <= 1:
			sfx.play("tap")
			hud.toast("%s. %s." % [Data.WONDERS[o.kind].name, Data.WONDERS[o.kind].desc])
			return
	for o: Dictionary in Giants.of(g):
		if Rect2(Art.iso(Vector2(o.x + 0.5, o.y + 0.5)) - Vector2(30, 120), Vector2(60, 130)).has_point(c):
			sfx.play("tap")
			hud.toast(Zh.of(Giants.LIST[o.k].name) + (": " if not Zh.on else "：") + Zh.of(Giants.LIST[o.k].text))
			return
	hud.close_sheet()

## A tap in a strange place: on a find or a person, to go and see; on one of ours, to look at them; anywhere else, to go there.
func _stroll(w: Vector2, c: Vector2) -> void:
	hud.close_sheet()
	_walks = true
	var best := 40.0
	var want := -1
	for x: Dictionary in Roam.things(g):
		if x.done or not (x.seen or x.get("told", false)): continue
		var at := Art.iso(Vector2(x.x + 0.5, x.y + 0.5))
		var far := minf(minf(at.distance_to(c), (at - Vector2(0, 30)).distance_to(c)), (at - Vector2(0, 62)).distance_to(c) + 6)
		if far < best:
			best = far
			want = x.id
	for u: Dictionary in g.guests:
		if u.stage != "folk" or not valley.figs.has("g%d" % u.id): continue
		if (valley.figs["g%d" % u.id].position - Vector2(0, 28)).distance_to(c) < minf(best, 28):
			sfx.play("tap")
			valley.speak(u.id, Town.chat(g, u), 5.0)
			return
	if want >= 0:
		sfx.play("tap")
		if not Roam.touch(g, want): hud.toast("There is no way through", "bad")
		return
	for d: Dictionary in g.disciples:
		if valley.figs.has("d%d" % d.id) and (valley.figs["d%d" % d.id].position - Vector2(0, 28)).distance_to(c) < 20:
			sfx.play("tap")
			hud.open_disciple(d.id)
			return
	if not Roam.go(g, Vector2i((w / Art.T).floor())): hud.toast("There is no way through", "bad")

## The tile in the middle of the picture.
func valley_center() -> Vector2: return Art.ISO.affine_inverse() * cam.position / Art.T

func focus_on(pos: Vector2, bare := false) -> void:
	# Keep the subject above the bottom sheet (or beside it in landscape).
	var view := get_viewport().get_visible_rect().size / cam.zoom.x
	cam.position = Art.iso(pos + Vector2(0.5, 0.5)) + (Vector2(view.x * 0.2, 0) if hud.wide else Vector2(0, view.y * (-0.06 if bare else 0.19)))

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			save_now()
			if what == NOTIFICATION_APPLICATION_PAUSED: Guard.mark("away")
		NOTIFICATION_APPLICATION_RESUMED: Guard.mark("back")
		NOTIFICATION_WM_CLOSE_REQUEST:
			save_now()
			Guard.mark("closed")
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if not hud.back():
				save_now()
				Guard.mark("closed")
				get_tree().quit()
