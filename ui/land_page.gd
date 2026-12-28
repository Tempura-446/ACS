class_name LandPage
extends RefCounted
## The land we live on 山门舆图: one picture of all of it, slanted as the valley is, with our houses, our peaks and our people.
## A touch on it goes there.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._open_sheet("land", "The lay of the land 山门舆图", func() -> String: return str([g.rooms.size(), g.edit_n, g.w]), _body)

func go(p: Vector2) -> void:
	h.close_sheet()
	h.main.focus_on(p, true)

func _body() -> void:
	h.hint("land", "Touch a place to go there. The land beyond the old valley is ours too: a hall on another peak has strong veins under it, and a long way home.")
	var c := Chart.new()
	c.g = g
	c.at = h.main.valley_center()
	c.went = go
	c.custom_minimum_size = Vector2(0, 250)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.body.add_child(c)
	h.body.add_child(h._card(h.col([h.lab("Home", 19, Look.GOLD, true), h.lab("%d buildings, %d people" % [g.rooms.size() - Wide.peaks(g).reduce(func(v: int, k: Dictionary) -> int: return v + houses(g, k), 0), g.disciples.size()], 16, Look.MUTED)], 2), func() -> void: go(Vector2(World.center(g)))))
	if Slope.lay(g):
		var l: Array = Slope.LAYS[Slope.lay(g)]
		h.body.add_child(h._card(h.col([h.lab(l[0], 19, Look.GOLD, true), h.lab(l[2], 16, Look.MUTED)], 2), func() -> void: go(Vector2(World.center(g)))))
	for k: Dictionary in Wide.peaks(g):
		var n := houses(g, k)
		h.body.add_child(h._card(h.col([h.row([h.lab(k.name, 19, Look.TEXT, true), h.lab(Wide.LANDS[k.land][0], 16, Look.GOLD, true, false)]), h.lab(Wide.LANDS[k.land][1], 16, Look.MUTED),
			h.lab("%d buildings of ours stand there" % n if n else "Nobody has built there yet", 16, Look.MUTED)], 2), func() -> void: go(Vector2(k.x, k.y))))

static func houses(g: Dictionary, k: Dictionary) -> int:
	return g.rooms.filter(func(r: Dictionary) -> bool: return Vector2(r.x + 1, r.y + 1).distance_to(Vector2(k.x, k.y)) < 16).size()

class Chart extends Control:
	const KIND := [Color("7d9c55"), Color("3f7899"), Color("5d564d")]
	var g: Dictionary
	var at := Vector2.ZERO  ## the middle of the view, in tiles
	var went: Callable
	static var _tex: ImageTexture
	static var _of := PackedByteArray()
	static var _tall := PackedByteArray()

	func _ready() -> void: tooltip_text = ""

	func _way() -> Transform2D:
		var k := minf(size.x / (2.0 * g.w), size.y / g.w)
		return Transform2D(Vector2(k, k / 2), Vector2(-k, k / 2), Vector2(size.x / 2, (size.y - g.w * k) / 2))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			var p: Vector2 = _way().affine_inverse() * e.position
			if Rect2(0, 0, g.w, g.h).has_point(p): went.call(p)

	func _paint() -> void:
		var tall: PackedByteArray = g.get("high", PackedByteArray())
		if _tex and is_same(_of, g.terrain) and is_same(_tall, tall): return
		_of = g.terrain
		_tall = tall
		var bytes := PackedByteArray()
		bytes.resize(g.w * g.h * 3)
		var wood := {}
		for n: Dictionary in g.nodes: if n.kind == "tree": wood[n.y * g.w + n.x] = true
		for i: int in g.w * g.h:
			var c: Color = KIND[g.terrain[i]]
			if wood.has(i): c = Color("4c6e3c")
			elif g.terrain[i] == World.GRASS: c = c.lerp(Color("d9cf8a"), g.vein[i] * 0.45)
			if tall and tall[i]: c = c.lightened(tall[i] * 0.13) if i + g.w >= tall.size() or tall[i + g.w] >= tall[i] else c.darkened(0.3)
			bytes[i * 3] = c.r8
			bytes[i * 3 + 1] = c.g8
			bytes[i * 3 + 2] = c.b8
		_tex = ImageTexture.create_from_image(Image.create_from_data(g.w, g.h, false, Image.FORMAT_RGB8, bytes))

	func _draw() -> void:
		_paint()
		var way := _way()
		draw_set_transform_matrix(way)
		draw_texture_rect(_tex, Rect2(0, 0, g.w, g.h), false)
		for r: Dictionary in g.rooms: draw_rect(Rect2(World.room_rect(r)).grow(0.4), Color("e9c97a") if r.done else Color("9a8a6a"))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		for d: Dictionary in g.disciples: draw_circle(way * d.pos, 1.6, Color("fff4d6"))
		for e: Dictionary in g.enemies: draw_circle(way * e.pos, 2.4, Look.CINNABAR)
		var f := get_theme_default_font()
		for k: Dictionary in Wide.peaks(g):
			var p: Vector2 = way * Vector2(k.x, k.y)
			draw_circle(p, 4, Color("2a1812"))
			draw_circle(p, 3, Look.GOLD)
			var t := Zh.of(k.name)
			var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var q := Vector2(clampf(p.x - w / 2, 2, size.x - w - 2), p.y - 8)
			draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color("2a1812"))
			draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.TEXT)
		var o: Vector2 = way * at
		draw_arc(o, 9, 0, TAU, 24, Look.TEXT, 1.6, true)
