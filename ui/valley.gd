class_name Valley
extends Node2D
## Draws the sect. Reads the game, never changes it (except draining its effect queue).

const T := Art.T
var g: Dictionary
var growth := Node2D.new()
var tiles := Node2D.new()
var lush := PackedFloat32Array()
var _grounds_sig := ""
var _slow := 0.0
var paint_plan: Array[Vector2i] = []
var paint_ok := true
var floor_layer := Node2D.new()
var actors := Node2D.new()
var over := Node2D.new()
var glow := Node2D.new()
var tint := CanvasModulate.new()
var ground := ColorRect.new()
var figs := {}
var selected := -1
var sight := 0.0
var want_sight := false
var ghost := {}
var ghost_ok := false
var _floats: Array[Dictionary] = []
var _bolts: Array[Dictionary] = []
var _grain: NoiseTexture2D
var _glow_tex: GradientTexture2D
var shake := 0.0
signal raid_at(pos: Vector2)
signal sound(clip: String)

func _init() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	_grain = NoiseTexture2D.new()
	_grain.noise = noise
	_grain.seamless = true
	_grain.width = 256
	_grain.height = 256
	var grad := Gradient.new()
	grad.colors = [Color(1, 0.75, 0.4, 0.55), Color(1, 0.6, 0.25, 0.0)]
	_glow_tex = GradientTexture2D.new()
	_glow_tex.gradient = grad
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	_glow_tex.width = 96
	_glow_tex.height = 96

func _ready() -> void:
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	growth.draw.connect(_draw_growth)
	tiles.draw.connect(_draw_tiles)
	add_child(growth)
	add_child(tiles)
	add_child(floor_layer)
	actors.y_sort_enabled = true
	add_child(actors)
	glow.material = CanvasItemMaterial.new()
	(glow.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.draw.connect(_draw_glow)
	add_child(glow)
	var mist := ColorRect.new()
	mist.position = Vector2(-10, -10) * T
	mist.size = Vector2(World.SIZE + 20, World.SIZE + 20) * T
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mist.material = ShaderMaterial.new()
	(mist.material as ShaderMaterial).shader = preload("res://ui/mist.gdshader")
	(mist.material as ShaderMaterial).set_shader_parameter("grain", _grain)
	add_child(mist)
	over.draw.connect(_draw_over)
	add_child(over)
	add_child(tint)

func show_game(game: Dictionary) -> void:
	g = game
	for f: Node in figs.values(): f.queue_free()
	figs = {}
	_floats.clear()
	_bolts.clear()
	selected = -1
	ghost = {}
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/ground.gdshader")
	m.set_shader_parameter("grain", _grain)
	m.set_shader_parameter("tiles", Vector2(g.w, g.h))
	ground.material = m
	ground.size = Vector2(g.w, g.h) * T
	_grounds_sig = ""
	_slow = 0.0

## Repaints what only changes when something is built: spirit grass, undergrowth, floors and walls.
func _grounds() -> void:
	var sig := "%d %d %s" % [g.edit_n, g.rooms.size(), g.rooms.map(func(r: Dictionary) -> bool: return r.done)]
	if sig == _grounds_sig: return
	_grounds_sig = sig
	lush.resize(g.w * g.h)
	lush.fill(0.0)
	for r: Dictionary in g.rooms:
		if not r.done: continue
		var k := clampf(0.55 + FengShui.score(g, r).score / 90.0, 0.0, 1.0)
		var rect := World.room_rect(r)
		for y in range(maxi(0, rect.position.y - 3), mini(g.h, rect.end.y + 3)):
			for x in range(maxi(0, rect.position.x - 3), mini(g.w, rect.end.x + 3)):
				var dx := maxi(maxi(rect.position.x - x, x - rect.end.x + 1), 0)
				var dy := maxi(maxi(rect.position.y - y, y - rect.end.y + 1), 0)
				var v := k * clampf(1.15 - Vector2(dx, dy).length() / 3.2, 0, 1)
				lush[y * g.w + x] = maxf(lush[y * g.w + x], v)
	var img := Image.create(g.w, g.h, false, Image.FORMAT_RGBA8)
	for i: int in g.w * g.h:
		var kind: int = g.terrain[i]
		img.set_pixel(i % g.w, i / g.w, Color(float(kind == World.ROCK), float(kind == World.WATER), g.vein[i], lush[i]))
	img.resize(g.w * 3, g.h * 3, Image.INTERPOLATE_CUBIC)
	(ground.material as ShaderMaterial).set_shader_parameter("map", ImageTexture.create_from_image(img))
	growth.queue_redraw()
	tiles.queue_redraw()

func _draw_growth() -> void:
	if g.is_empty() or lush.size() != g.w * g.h: return
	var busy := {}
	for n: Dictionary in g.nodes: busy[Vector2i(n.x, n.y)] = true
	for o: Dictionary in g.decor: busy[Vector2i(o.x, o.y)] = true
	for r: Dictionary in g.rooms:
		var rect := World.room_rect(r)
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x): busy[Vector2i(x, y)] = true
	for i: int in g.w * g.h:
		var p := Vector2i(i % g.w, i / g.w)
		if g.terrain[i] != World.GRASS or busy.has(p) or g.floors.has(p) or g.walls.has(p): continue
		var h := hash(p)
		var at := (Vector2(p) + Vector2(0.3 + (h % 41) / 100.0, 0.55 + (h / 41 % 37) / 100.0)) * T
		if lush[i] > 0.42:
			if h % 10 < 4: Art.sprite(growth, "reed", at)
		elif h % 100 < 58:
			Art.sprite(growth, ["tuft0", "tuft1", "tuft2", "tuft3", "tuft0", "tuft1", "bush0", "bush1", "tuft3", "bush2"][h / 100 % 10], at, 0.9)
			if h / 1000 % 3 == 0: Art.sprite(growth, "tuft1", at + Vector2(9, 7), 0.8)

func _draw_tiles() -> void:
	if g.is_empty(): return
	for p: Vector2i in g.floors: Art.tile(tiles, "fl_" + ("jadeway" if g.floors[p] == "jade" else g.floors[p]), Vector2(p) * T)
	for p: Vector2i in g.floors:
		# a dark kerb where the paving meets wild ground
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if g.floors.has(p + d) and g.floors[p + d] == g.floors[p]: continue
			var o := Vector2(p) * T
			var a := o + Vector2(T if d == Vector2i.RIGHT else 0.0, T if d == Vector2i.DOWN else 0.0)
			var b := a + (Vector2(0, T) if d.x else Vector2(T, 0))
			tiles.draw_line(a, b, Color("b98a3a") if g.floors[p] == "carpet" else Color("241c1a", 0.8), 2)
	var cap := Color("8a7a9c")
	for p: Vector2i in g.walls:
		var o := Vector2(p) * T
		if not g.walls.has(p + Vector2i.DOWN):
			tiles.draw_rect(Rect2(o + Vector2(0, 18), Vector2(T, 14)), cap.darkened(0.58))
			tiles.draw_rect(Rect2(o + Vector2(0, 30), Vector2(T, 2)), Color("17110d"))
			for x: float in [7, 23]: tiles.draw_rect(Rect2(o + Vector2(x, 20), Vector2(2, 9)), cap.darkened(0.72))
	for p: Vector2i in g.walls:
		var o := Vector2(p) * T
		var l := 0.0 if g.walls.has(p + Vector2i.LEFT) else 1.5
		var r := 0.0 if g.walls.has(p + Vector2i.RIGHT) else 1.5
		var down: bool = g.walls.has(p + Vector2i.DOWN)
		var up: bool = g.walls.has(p + Vector2i.UP)
		tiles.draw_rect(Rect2(o + Vector2(0, -4 if not up else 0), Vector2(T, (T if down else 20.0) + (4 if not up else 0))), Color("1d1622"))
		tiles.draw_rect(Rect2(o + Vector2(l, -2.5 if not up else 0.0), Vector2(T - l - r, (T if down else 18.5) + (2.5 if not up else 0.0))), cap)
		if not up: tiles.draw_rect(Rect2(o + Vector2(l, -2.5), Vector2(T - l - r, 2.5)), cap.lightened(0.4))
		if l: tiles.draw_rect(Rect2(o + Vector2(l, 0), Vector2(2.5, T if down else 18.5)), cap.lightened(0.25))
		tiles.draw_rect(Rect2(o + Vector2(11, 5), Vector2(10, 7)), cap.darkened(0.2))

func _fig(id: String, layer: Node2D, fn: Callable) -> Figure:
	if not figs.has(id):
		var f := Figure.make(fn)
		layer.add_child(f)
		figs[id] = f
	return figs[id]

func refresh(dt: float, moving: bool) -> void:
	if g.is_empty(): return
	var seen := {}
	_slow -= dt
	var full := _slow <= 0
	if full:
		_slow = 0.35
		_grounds()
	# Hundreds of trees rarely change, so they are only checked a few times a second.
	for o: Dictionary in (g.decor if full else []):
		var id := "o%d_%d" % [o.x, o.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.sprite(ci, o.kind, Vector2.ZERO, 1.5 if o.kind == "pagoda" else 1.15))
		f.position = Vector2(o.x + 0.5, o.y + 0.85) * T
		f.show_as(o.kind)
	for n: Dictionary in (g.nodes if full else []):
		var id := "n%d" % n.id
		seen[id] = true
		var grown: bool = n.regrow <= g.time
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.node(ci, n.kind, n.id, ci.key[0], ci.key[1]))
		f.position = Vector2(n.x + 0.5, n.y + 0.85) * T
		f.show_as([grown, lush[n.y * g.w + n.x] > 0.42])
	for r: Dictionary in g.rooms:
		var id := "r%d" % r.id
		seen[id] = true
		var f := _fig(id, floor_layer, func(ci: Figure) -> void: Art.room(ci, r))
		f.position = Vector2(r.x, r.y) * T
		f.show_as([r.done, snappedf(r.growth, 0.1)])
	for d: Dictionary in g.disciples:
		var id := "d%d" % d.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Art.oval(ci, Vector2(0, 1), Vector2(9, 3.4), Color(0, 0.08, 0.1, 0.35))
			ci.draw_texture_rect(Studio.me.picture(d, ci.key[1]), Rect2(-32, -58, 64, 64), false))
		f.show_as([Studio.look_key(d), _pose(d)])
		var lying: bool = d.downed or (d.task.get("kind", "") == "sleep" and d.task.path.is_empty())
		_place(f, d.pos, dt, fresh, moving and not lying and not d.task.is_empty() and not d.task.path.is_empty(), lying)
	for e: Dictionary in g.enemies:
		var id := "e%d" % e.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Art.sprite(ci, Art.FOE[e.kind], Vector2.ZERO, 0.95 if e.human else 1.0))
		f.show_as(e.kind)
		_place(f, e.pos, dt, fresh, moving and not e.path.is_empty(), false)
	for id: String in figs.keys():
		if not seen.has(id) and (full or id[0] not in ["n", "o"]):
			figs[id].queue_free()
			figs.erase(id)
	for x: Dictionary in g.fx: _effect(x)
	g.fx.clear()
	for f in _floats: f.age += dt
	_floats = _floats.filter(func(f: Dictionary) -> bool: return f.age < 1.1)
	for b in _bolts: b.age += dt
	_bolts = _bolts.filter(func(b: Dictionary) -> bool: return b.age < 0.25)
	sight = move_toward(sight, float(want_sight or not ghost.is_empty()), dt * 4)
	(ground.material as ShaderMaterial).set_shader_parameter("sight", sight)
	tint.color = sky()
	shake = maxf(0, shake - dt * 2)
	over.queue_redraw()
	glow.queue_redraw()

func _pose(d: Dictionary) -> String:
	if d.downed or d.task.is_empty() or (d.task.kind != "fight" and not d.task.path.is_empty()): return "stand"
	return {"fight": "fight", "train": "fight", "meditate": "sit", "study": "sit", "eat": "sit", "rest": "sit"}.get(d.task.kind, "stand")

func _place(f: Figure, pos: Vector2, dt: float, snap: bool, walking: bool, lying: bool) -> void:
	var to := (pos + Vector2(0.5, 0.8)) * T
	var step := to - f.position
	f.position = to if snap or step.length() > 160 else f.position.lerp(to, 1 - exp(-dt * 12))
	if absf(step.x) > 1: f.scale.x = signf(step.x)
	f.bob = f.bob + dt * 11 if walking else 0.0
	f.rotation = PI / 2 * f.scale.x if lying else sin(f.bob) * 0.09
	f.modulate = Color(1, 1, 1, 0.9) if lying else Color.WHITE

func night() -> float:
	var h := Brain.hour(g)
	return clampf(1.0 - smoothstep(4.5, 7.0, h) + smoothstep(18.5, 21.5, h), 0, 1)

func sky() -> Color:
	var c := Color.WHITE.lerp(Color(0.42, 0.52, 0.80), night())
	var h := Brain.hour(g)
	var gold := maxf(0, 1 - absf(h - 18.3) / 1.6) + maxf(0, 1 - absf(h - 6.3) / 1.3)
	c = c.lerp(Color(1.0, 0.82, 0.66), gold * 0.6)
	if Cultivation.season(g)[0] == "Winter": c = c.lerp(Color(0.88, 0.95, 1.05), 0.4)
	return c

func _effect(x: Dictionary) -> void:
	match x.kind:
		"raid": raid_at.emit((x.pos + Vector2(0.5, 0.5)) * T)
		"bolt":
			_bolts.append({"a": (x.pos + Vector2(0.5, -0.4)) * T, "b": (x.to + Vector2(0.5, 0.3)) * T, "age": 0.0})
			sound.emit("tap")
		_: _floats.append({"pos": (x.pos + Vector2(0.5, -0.4)) * T, "text": x.text, "color": Color("fff1c4") if x.kind == "hit" else Look.CINNABAR.lightened(0.2), "age": 0.0})

func float_text(pos: Vector2, text: String, color: Color) -> void:
	_floats.append({"pos": (pos + Vector2(0.5, -0.5)) * T, "text": text, "color": color, "age": 0.0})

func _draw_glow() -> void:
	if g.is_empty(): return
	var k := night()
	if k > 0.05:
		for r: Dictionary in g.rooms:
			if not r.done or r.type in ["field", "garden"]: continue
			var s := Vector2(World.room_rect(r).size) * T * 1.7
			glow.draw_texture_rect(_glow_tex, Rect2((Vector2(r.x, r.y) + Vector2(World.room_rect(r).size) / 2) * T - s / 2, s), false, Color(1, 1, 1, k))
		for o: Dictionary in g.decor:
			if o.kind not in ["brazier", "pagoda"]: continue
			glow.draw_texture_rect(_glow_tex, Rect2(Vector2(o.x - 1.5, o.y - 2) * T, Vector2(4, 4) * T), false, Color(1, 1, 1, k))
	for d: Dictionary in g.disciples:
		if d.task.get("kind", "") == "meditate" and d.task.path.is_empty() and figs.has("d%d" % d.id):
			var p: Vector2 = figs["d%d" % d.id].position - Vector2(0, 12)
			var s := 52.0 + sin(Time.get_ticks_msec() / 350.0 + d.id) * 7
			glow.draw_texture_rect(_glow_tex, Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), false, Painter.robe(d).lightened(0.35))

func _label(at: Vector2, text: String, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font if not is_inside_tree() else (preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	over.draw_string_outline(font, at - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(Look.INK, 0.85))
	over.draw_string(font, at - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _bar(at: Vector2, k: float, col: Color) -> void:
	over.draw_rect(Rect2(at.x - 13, at.y, 26, 4), Look.INK)
	over.draw_rect(Rect2(at.x - 12, at.y + 1, 24 * clampf(k, 0, 1), 2), col)

func _draw_over() -> void:
	if g.is_empty(): return
	for r: Dictionary in g.rooms:
		var c := (Vector2(r.x, r.y) + Vector2(World.room_rect(r).size) / 2) * T
		if not r.done: _bar(c, r.progress, Look.GOLD)
		if r.id == selected: over.draw_rect(Rect2(Vector2(r.x, r.y) * T, Vector2(World.room_rect(r).size) * T).grow(2), Look.GOLD, false, 2)
		if sight > 0.5 and r.id != ghost.get("id", -1):
			var s: int = FengShui.score(g, r).score
			_label(c + Vector2(0, 5), "%+d" % s, 20, Look.signed_color(s))
	for d: Dictionary in g.disciples:
		if not figs.has("d%d" % d.id): continue
		var p: Vector2 = figs["d%d" % d.id].position
		if d.id == selected:
			var pts := PackedVector2Array()
			for i in 25: pts.append(p + Vector2.from_angle(i * TAU / 24) * Vector2(14, 6))
			over.draw_polyline(pts, Look.GOLD, 2, true)
		_label(p + Vector2(0, 14), d.name.get_slice(" ", 1), 12, Look.TEXT)
		if d.hp < Person.max_hp(d) * 0.95: _bar(p - Vector2(0, 52), d.hp / Person.max_hp(d), Look.CINNABAR)
	for e: Dictionary in g.enemies:
		if figs.has("e%d" % e.id): _bar(figs["e%d" % e.id].position - Vector2(0, 34), e.hp / e.max_hp, Look.CINNABAR)
	for b in _bolts:
		var pts := PackedVector2Array([b.a])
		for i in range(1, 5): pts.append((b.a as Vector2).lerp(b.b, i / 5.0) + Vector2(randf_range(-6, 6), randf_range(-6, 6)))
		pts.append(b.b)
		over.draw_polyline(pts, Color("bff8f2", 1 - b.age * 4), 2.5, true)
	for f in _floats: _label(f.pos - Vector2(0, f.age * 26), f.text, 16, Color(f.color, 1.2 - f.age))
	for p in paint_plan:
		over.draw_rect(Rect2(Vector2(p) * T, Vector2(T, T)).grow(-1), Color(Look.GOLD if paint_ok else Look.CINNABAR, 0.45))
	if ghost:
		var rect := Rect2(Vector2(ghost.x, ghost.y) * T, Vector2(World.room_rect(ghost).size) * T)
		over.draw_set_transform(rect.position)
		Art.room(over, ghost, true)
		over.draw_set_transform(Vector2.ZERO)
		var col := Color("8fd6a8") if ghost_ok else Look.CINNABAR
		over.draw_rect(rect, Color(col, 0.22))
		over.draw_rect(rect.grow(2), col, false, 3)
