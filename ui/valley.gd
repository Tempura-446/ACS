class_name Valley
extends Node2D
## Draws the sect. Reads the game, never changes it (except draining its effect queue).

const T := Art.T
var g: Dictionary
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
	var img := Image.create(g.w, g.h, false, Image.FORMAT_RGB8)
	for i: int in g.w * g.h:
		var k: int = g.terrain[i]
		img.set_pixel(i % g.w, i / g.w, Color(float(k == World.ROCK), float(k == World.WATER), g.vein[i]))
	img.resize(g.w * 4, g.h * 4, Image.INTERPOLATE_CUBIC)
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/ground.gdshader")
	m.set_shader_parameter("map", ImageTexture.create_from_image(img))
	m.set_shader_parameter("grain", _grain)
	m.set_shader_parameter("tiles", Vector2(g.w, g.h))
	for i: int in g.w * g.h:
		var x: int = i % g.w
		var y: int = i / g.w
		if g.terrain[i] != World.ROCK or hash(Vector2i(x, y)) % 100 > 44: continue
		var f := _fig("p%d" % i, actors, func(ci: Figure) -> void: Art.peak(ci, i))
		f.position = Vector2(x + 0.5, y + 0.8) * T
	ground.material = m
	ground.size = Vector2(g.w, g.h) * T

func _fig(id: String, layer: Node2D, fn: Callable) -> Figure:
	if not figs.has(id):
		var f := Figure.make(fn)
		layer.add_child(f)
		figs[id] = f
	return figs[id]

func refresh(dt: float, moving: bool) -> void:
	if g.is_empty(): return
	var seen := {}
	for n: Dictionary in g.nodes:
		var id := "n%d" % n.id
		seen[id] = true
		var grown: bool = n.regrow <= g.time
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.node(ci, n.kind, n.id, ci.key))
		f.position = Vector2(n.x + 0.5, n.y + 0.85) * T
		f.show_as(grown)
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
			Art.person(ci, d))
		f.show_as([d.law, d.stage, d.mood > 50])
		var lying: bool = d.downed or (d.task.get("kind", "") == "sleep" and d.task.path.is_empty())
		_place(f, d.pos, dt, fresh, moving and not lying and not d.task.is_empty() and not d.task.path.is_empty(), lying)
	for e: Dictionary in g.enemies:
		var id := "e%d" % e.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Art.oval(ci, Vector2(0, 1), Vector2(12, 4), Color(0, 0.08, 0.1, 0.35))
			Art.enemy(ci, e.kind))
		_place(f, e.pos, dt, fresh, moving and not e.path.is_empty(), false)
	for id: String in figs.keys():
		if not seen.has(id) and id[0] != "p":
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
	for d: Dictionary in g.disciples:
		if d.task.get("kind", "") == "meditate" and d.task.path.is_empty() and figs.has("d%d" % d.id):
			var p: Vector2 = figs["d%d" % d.id].position - Vector2(0, 12)
			var s := 52.0 + sin(Time.get_ticks_msec() / 350.0 + d.id) * 7
			glow.draw_texture_rect(_glow_tex, Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), false, Art.robe(d).lightened(0.2))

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
		if d.hp < Person.max_hp(d) * 0.95: _bar(p - Vector2(0, 42), d.hp / Person.max_hp(d), Look.CINNABAR)
	for e: Dictionary in g.enemies:
		if figs.has("e%d" % e.id): _bar(figs["e%d" % e.id].position - Vector2(0, 34), e.hp / e.max_hp, Look.CINNABAR)
	for b in _bolts:
		var pts := PackedVector2Array([b.a])
		for i in range(1, 5): pts.append((b.a as Vector2).lerp(b.b, i / 5.0) + Vector2(randf_range(-6, 6), randf_range(-6, 6)))
		pts.append(b.b)
		over.draw_polyline(pts, Color("bff8f2", 1 - b.age * 4), 2.5, true)
	for f in _floats: _label(f.pos - Vector2(0, f.age * 26), f.text, 16, Color(f.color, 1.2 - f.age))
	if ghost:
		var rect := Rect2(Vector2(ghost.x, ghost.y) * T, Vector2(World.room_rect(ghost).size) * T)
		over.draw_set_transform(rect.position)
		Art.room(over, ghost, true)
		over.draw_set_transform(Vector2.ZERO)
		var col := Color("8fd6a8") if ghost_ok else Look.CINNABAR
		over.draw_rect(rect, Color(col, 0.22))
		over.draw_rect(rect.grow(2), col, false, 3)
