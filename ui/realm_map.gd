class_name RealmMap
extends Control
## The chambers of a secret realm, from the gate at the bottom to the heart at the top. Tap one that glows to go there.
## Backgrounds and signs are drawn here until there is a picture for them in art/pictures/realms and art/pictures/chambers.

const SIZE := Vector2(372, 372)
signal chosen(room: int)
var g: Dictionary
var scale_to := 1.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func fit(k: float) -> void:
	scale_to = k
	custom_minimum_size = SIZE * k
	queue_redraw()

func at(i: int) -> Vector2:
	if i < 0: return Vector2(186, 350)
	var c: Dictionary = g.realm.rooms[i]
	var rows: int = g.realm.rooms[-1].row
	return Vector2(12 + c.x * 348 + sin(i * 2.4) * 9, 298 - c.row * 260.0 / rows + cos(i * 1.7) * 5)

func _may() -> Array:
	return Realm.ways(g) if g.realm.mode == "path" and g.realm.air > 0 and not g.realm.get("won", false) else []

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or not Realm.inside(g): return
	for i: int in _may():
		if at(i).distance_to(e.position / scale_to) > 30: continue
		accept_event()
		chosen.emit(i)
		return

func _process(_dt: float) -> void: queue_redraw()

func _draw() -> void:
	if g.is_empty() or not Realm.inside(g): return
	var r: Dictionary = g.realm
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * scale_to)
	draw_texture_rect(back(r.el, r.get("theme", "")), Rect2(Vector2.ZERO, SIZE), false)
	# The deeper, the darker, until there is somebody to paint it.
	var deep: int = r.get("floor", 1) - 1
	if deep: draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.02, 0.02, 0.07, 0.24 * deep))
	var tint: Color = Look.EL[r.el]
	var may := _may()
	for i in range(-1, r.rooms.size()):
		var to: Array = r.rooms[i].to if i >= 0 else range(r.rooms.size()).filter(func(j: int) -> bool: return r.rooms[j].row == 0)
		for j: int in to:
			var lit: bool = i == r.at and may.has(j)
			var a := at(i)
			var b := at(j)
			var way := (b - a).normalized()
			draw_dashed_line(a + way * 20, b - way * 20, Color(Look.INK, 0.9), 5, 8)
			draw_dashed_line(a + way * 20, b - way * 20, Look.GOLD if lit else Color(tint.lightened(0.3), 0.45), 2.6 if lit else 1.6, 8)
	draw_texture(seal_of("gate"), at(-1) - Vector2(22, 22))
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 280.0)
	for i: int in r.rooms.size():
		var c: Dictionary = r.rooms[i]
		var p := at(i)
		if may.has(i): draw_circle(p, 21 + beat * 4, Color(Look.GOLD, 0.28 + beat * 0.2))
		draw_circle(p, 19, Look.INK)
		draw_circle(p, 17, Color(Look.LACQUER).lerp(tint, 0.12 if c.done else 0.3))
		draw_texture(seal_of(c.sign if c.sign else "dark"), p - Vector2(22, 22), Color(1, 1, 1, 0.4 if c.done and i != r.at else 1.0))
		draw_arc(p, 18, 0, TAU, 32, Look.GOLD if may.has(i) else Color(Look.LINE, 0.8), 1.6)
	var v: Dictionary = r.rival
	if v.state == "in" and v.at >= 0: _flag(at(v.at) + Vector2(15, -12), Look.EL[Sects.ALL[v.sect].el])
	_flag(at(r.at) + Vector2(-15, -12), Look.GOLD)
	if r.allies: _flag(at(r.at) + Vector2(-24, -6), Look.EL[Sects.ALL[r.allies].el])

func _flag(p: Vector2, col: Color) -> void:
	draw_line(p + Vector2(0, 14), p + Vector2(0, -14), Look.INK, 4)
	draw_line(p + Vector2(0, 13), p + Vector2(0, -13), Look.TEXT, 1.6)
	var wave := sin(Time.get_ticks_msec() / 240.0) * 1.5
	var cloth := PackedVector2Array([p + Vector2(0, -13), p + Vector2(17, -10 + wave), p + Vector2(11, -5 + wave * 0.5), p + Vector2(17, wave), p + Vector2(0, 1)])
	draw_colored_polygon(cloth, col)
	draw_polyline(cloth, Look.INK, 1.4)

static func back(el: String, theme := "") -> Texture2D:
	# Who built it is painted before the land it lies in.
	var own := Pictures.find("realms/" + theme, Vector2i(SIZE)) if theme else null
	if own: return own
	var made := Pictures.find("realms/" + el, Vector2i(SIZE))
	return made if made else Studio.me.paint("realm/" + el, Vector2i(SIZE), Vector2.ZERO, 1.0, func(ci: CanvasItem) -> void: _land(ci, el), false)

static func seal_of(kind: String) -> Texture2D:
	var made := Pictures.find("chambers/" + kind, Vector2i(44, 44))
	return made if made else Studio.me.paint("chamber/" + kind, Vector2i(44, 44), Vector2(22, 22), 1.0, func(ci: CanvasItem) -> void: _mark(ci, kind))

static func _land(ci: CanvasItem, el: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(el)
	var deep: Color = {"wood": Color("12261d"), "fire": Color("2c100c"), "earth": Color("2a2015"), "metal": Color("1c2029"), "water": Color("0b1428")}[el]
	var tint: Color = Look.EL[el]
	for i in 31: ci.draw_rect(Rect2(0, i * 12, SIZE.x, 12), deep.lerp(tint, 0.24 * (1.0 - i / 31.0)))
	# light falls from the heart
	for i in 5: Art.oval(ci, Vector2(186, 38), Vector2(170 - i * 30, 110 - i * 19), Color(tint.lightened(0.3), 0.05))
	for i in 46:
		var p := Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y)
		var far := 0.35 + p.y / SIZE.y * 0.65
		var c := deep.lerp(tint, 0.3 * far + 0.1)
		match el:
			"wood":
				ci.draw_line(Vector2(p.x, 0), Vector2(p.x + rng.randf_range(-14, 14), SIZE.y), Color(c, 0.5), 2 + 4 * far)
				for k in 3: ci.draw_line(p + Vector2(0, k * 7), p + Vector2(rng.randf_range(-16, 16), k * 7 + 8), Color(tint, 0.35), 2)
			"fire":
				if i < 9: Art.poly(ci, [Vector2(i * 46 - 20, 372), Vector2(i * 46 - 20, 120 + rng.randf() * 190), Vector2(i * 46 - 6, 110 + rng.randf() * 180), Vector2(i * 46 + 8, 372)], Color(deep.lightened(0.06), 0.8))
				Art.oval(ci, p, Vector2(2.2, 3.4) * far, Color(tint.lightened(0.35), 0.8))
			"earth":
				if i < 13: Art.poly(ci, [Vector2(0, 372 - i * 27), Vector2(120, 362 - i * 27 + rng.randf() * 8), Vector2(260, 372 - i * 27), Vector2(372, 360 - i * 27), Vector2(372, 367 - i * 27), Vector2(260, 379 - i * 27), Vector2(0, 379 - i * 27)], Color(c, 0.45))
			"metal":
				var tall := 34.0 * far
				Art.poly(ci, [p, p + Vector2(3, -tall), p + Vector2(5, -tall), p + Vector2(5, 0)], Color(c.lightened(0.15), 0.8), Color(Look.INK, 0.6), 1)
				ci.draw_line(p + Vector2(-3, -tall * 0.92), p + Vector2(11, -tall * 0.92), Color(c.lightened(0.05), 0.9), 2.4)
			"water":
				ci.draw_circle(p, rng.randf_range(0.8, 2.2), Color(0.85, 0.93, 1.0, 0.75))
				if i % 4 == 0: ci.draw_arc(p, 8 + rng.randf() * 22, 0, TAU, 24, Color(tint, 0.22), 1.2)

static func _mark(ci: CanvasItem, kind: String) -> void:
	var o := Look.INK
	var bone := Color("eadfc2")
	match kind:
		"gate":
			for x: int in [-13, 9]: Art.poly(ci, [Vector2(x, 14), Vector2(x, -9), Vector2(x + 4, -9), Vector2(x + 4, 14)], Color("8d3a2a"), o, 1)
			Art.poly(ci, [Vector2(-19, -8), Vector2(-14, -15), Vector2(14, -15), Vector2(19, -8)], Color("5b7f8a"), o, 1.2)
			Art.oval(ci, Vector2(0, 4), Vector2(8, 11), Color("bfe8ff", 0.8))
		"dark":
			for i in 3: Art.oval(ci, Vector2(-6 + i * 6, 3 - i % 2 * 5), Vector2(7, 5), Color("8e86a0", 0.55))
		"guard":
			Art.oval(ci, Vector2(0, 1), Vector2(12, 11), Color("4a2030"))
			for x: int in [-1, 1]:
				Art.poly(ci, [Vector2(x * 5, -7), Vector2(x * 12, -14), Vector2(x * 11, -3)], Color("4a2030"), o, 1)
				Art.oval(ci, Vector2(x * 5, -1), Vector2(3, 2), Color("ffd35a"))
				Art.poly(ci, [Vector2(x * 3, 5), Vector2(x * 6, 5), Vector2(x * 4.5, 10)], bone)
		"seal":
			ci.draw_arc(Vector2.ZERO, 12, 0, TAU, 24, Color("f2c355"), 2)
			var pts := PackedVector2Array()
			for i in 6: pts.append(Vector2.from_angle(-PI / 2 + i * TAU * 2 / 5) * 11)
			ci.draw_polyline(pts, Color("f7dc8c"), 1.8)
		"spring":
			Art.oval(ci, Vector2(0, 7), Vector2(13, 5), Color("2f7ea6"), )
			Art.oval(ci, Vector2(0, 6), Vector2(9, 3), Color("9fe4f5"))
			for x: int in [-5, 0, 5]: ci.draw_arc(Vector2(x, -4), 4, -PI / 2, PI / 2, 8, Color("d9f6ff", 0.85), 1.8)
		"text":
			Art.poly(ci, [Vector2(-9, 13), Vector2(-9, -10), Vector2(-5, -14), Vector2(6, -14), Vector2(9, -10), Vector2(9, 13)], Color("8f9a96"), o, 1.2)
			for x: int in [-5, 0, 5]: for y: int in [-7, -2, 3, 8]: ci.draw_line(Vector2(x - 1.5, y), Vector2(x + 1.5, y + 1), Color("33403f"), 1.8)
		"heap":
			Art.poly(ci, [Vector2(-12, 11), Vector2(-12, -2), Vector2(12, -2), Vector2(12, 11)], Color("8a5a2c"), o, 1.2)
			Art.poly(ci, [Vector2(-13, -2), Vector2(-9, -11), Vector2(9, -11), Vector2(13, -2)], Color("a8733a"), o, 1.2)
			ci.draw_rect(Rect2(-3, -4, 6, 7), Color("f2c355"))
		"garden":
			for x: int in [-7, 0, 7]:
				ci.draw_line(Vector2(x, 11), Vector2(x, -3), Color("4d8a4a"), 2.2)
				Art.oval(ci, Vector2(x + 3, 3), Vector2(3.6, 1.8), Color("77b563"))
				Art.oval(ci, Vector2(x, -6), Vector2(4, 4), [Color("6fa8ff"), Color("f08bb0"), Color("f4d673")][x / 7 + 1])
		"mirror":
			ci.draw_line(Vector2(0, 8), Vector2(0, 15), Color("a87b3c"), 4)
			Art.oval(ci, Vector2(0, -2), Vector2(11, 12), Color("a87b3c"))
			Art.oval(ci, Vector2(0, -2), Vector2(8, 9), Color("c9dde0"))
			ci.draw_line(Vector2(-4, 1), Vector2(3, -8), Color.WHITE, 1.8)
		"ghost":
			Art.poly(ci, [Vector2(-8, 13), Vector2(-9, -4), Vector2(-5, -12), Vector2(5, -12), Vector2(9, -4), Vector2(8, 13), Vector2(4, 9), Vector2(0, 13), Vector2(-4, 9)], Color("cfe6f2", 0.85), Color("6b8ea6"), 1)
			for x: int in [-3, 3]: Art.oval(ci, Vector2(x, -4), Vector2(1.6, 2.2), Color("2a3c4c"))
		"heart":
			for i in 8: ci.draw_line(Vector2.from_angle(i * TAU / 8) * 9, Vector2.from_angle(i * TAU / 8) * 16, Color("ffe9a0"), 2.2)
			Art.oval(ci, Vector2.ZERO, Vector2(8, 8), Color("ff7f6e"))
			Art.oval(ci, Vector2(-2, -2), Vector2(3, 3), Color("fff0d0"))
		"shrine":
			Art.poly(ci, [Vector2(-15, -5), Vector2(0, -14), Vector2(15, -5)], Color("8d3a2a"), o, 1.2)
			ci.draw_rect(Rect2(-12, 8, 24, 4), Color("a87b3c"))
			for i in 3:
				var x := -8 + i * 8
				ci.draw_line(Vector2(x, 8), Vector2(x, 3), bone, 3)
				Art.oval(ci, Vector2(x, -0.5), Vector2(2.6, 4), [Color("ff8f5a"), Color("8fd6ff"), Color("ffe07a")][i])
		"riddle":
			Art.oval(ci, Vector2(0, 0), Vector2(12, 13), Color("8f9a96"))
			for x: int in [-1, 1]:
				ci.draw_line(Vector2(x * 8, -6), Vector2(x * 3, -4), Color("33403f"), 2)
				Art.oval(ci, Vector2(x * 5, -1), Vector2(2.4, 1.8), Color("ffd98a"))
			Art.oval(ci, Vector2(0, 7), Vector2(4.5, 3), Color("222b2a"))
		"chasm":
			for x: int in [-1, 1]:
				Art.poly(ci, [Vector2(x * 16, -2), Vector2(x * 7, -2), Vector2(x * 9, 13), Vector2(x * 16, 13)], Color("6f5d4c"), o, 1.2)
				ci.draw_line(Vector2(x * 15, -4), Vector2(x * 5, -1), Color("c79a5a"), 3)
				ci.draw_line(Vector2(x * 5, -1), Vector2(x * 3, 6), Color("c79a5a"), 2)
		"odd":
			for i in 5: ci.draw_arc(Vector2.ZERO, 3 + i * 2.6, i * 1.3, i * 1.3 + 3.9, 14, [Color("b9a2ff"), Color("8fd6ff"), Color("ffd6f0")][i % 3], 2)
		"champion":
			for x: int in [-1, 1]:
				ci.draw_line(Vector2(x * 12, 12), Vector2(-x * 9, -13), Color("dfe8ec"), 3)
				ci.draw_line(Vector2(x * 12, 6), Vector2(x * 6, 11), Color("c99a3c"), 3)
			Art.oval(ci, Vector2(0, -1), Vector2(5, 6), Color("a32c22"))
		"captive":
			Art.poly(ci, [Vector2(-10, 13), Vector2(-12, -6), Vector2(-3, -15), Vector2(9, -11), Vector2(12, 13)], Color("a9dcf2", 0.7), Color("5a8fae"), 1.2)
			Art.oval(ci, Vector2(0, -4), Vector2(3.2, 3.6), bone)
			Art.poly(ci, [Vector2(-5, 11), Vector2(-3, 0), Vector2(3, 0), Vector2(5, 11)], Color("4a6b8c"))
		"throne":
			Art.poly(ci, [Vector2(-9, 12), Vector2(-9, -9), Vector2(0, -14), Vector2(9, -9), Vector2(9, 12)], Color("2f7e78"), o, 1.2)
			ci.draw_rect(Rect2(-9, 3, 18, 5), Color("d9a93f"))
			Art.poly(ci, [Vector2(-5, -2), Vector2(-6, -8), Vector2(-2, -5), Vector2(0, -9), Vector2(2, -5), Vector2(6, -8), Vector2(5, -2)], Color("ffd35a"), o, 1)
		"blade":
			Art.oval(ci, Vector2(0, 11), Vector2(12, 4), Color("5c4a3a"))
			Art.poly(ci, [Vector2(-2.4, 10), Vector2(-2.4, -6), Vector2(2.4, -6), Vector2(2.4, 10)], Color("dfe8ec"), o, 1)
			ci.draw_line(Vector2(-7, -6), Vector2(7, -6), Color("c99a3c"), 3.4)
			ci.draw_line(Vector2(0, -7), Vector2(0, -14), Color("7a2b22"), 3.4)
		"ember":
			ci.draw_line(Vector2(0, 13), Vector2(0, -2), Color("4a2a1c"), 4)
			for i in 3: Art.oval(ci, Vector2(-7 + i * 7, -5 - i % 2 * 5), Vector2(6.5, 7), [Color("ff7a3c"), Color("ffb04a"), Color("f2553a")][i])
			Art.oval(ci, Vector2(1, -8), Vector2(2.6, 3), Color("fff2b8"))
		"study":
			ci.draw_rect(Rect2(-13, 2, 26, 4), Color("8a5a2c"))
			for x: int in [-11, 8]: ci.draw_rect(Rect2(x, 6, 3, 8), Color("6e4520"))
			Art.poly(ci, [Vector2(-10, 1), Vector2(-6, -7), Vector2(6, -7), Vector2(3, 1)], bone, o, 1)
			ci.draw_line(Vector2(7, 1), Vector2(11, -11), Color("a87b3c"), 2.4)
		"yard":
			ci.draw_line(Vector2(0, 14), Vector2(0, -8), Color("8a5a2c"), 6)
			Art.oval(ci, Vector2(0, -10), Vector2(4.6, 4.6), Color("a8733a"))
			for y: int in [-4, 2]: ci.draw_line(Vector2(-11, y + 2), Vector2(11, y), Color("c79a5a"), 3)
		"stall":
			for x: int in [-11, 9]: ci.draw_rect(Rect2(x, -6, 2, 19), Color("6e4520"))
			ci.draw_rect(Rect2(-13, 4, 26, 4), Color("8a5a2c"))
			for i in 4: Art.poly(ci, [Vector2(-14 + i * 7, -13), Vector2(-7 + i * 7, -13), Vector2(-7 + i * 7, -6), Vector2(-14 + i * 7, -6)], Color("a5463a") if i % 2 else Color("e6d3a4"))
			Art.oval(ci, Vector2(0, -1), Vector2(3, 3.6), Color("9ff0c8"))
		"bare":
			for i in 3: Art.oval(ci, Vector2(-7 + i * 7, 5 - i % 2 * 8), Vector2(2.4, 4), Color("6f5d4c"))
