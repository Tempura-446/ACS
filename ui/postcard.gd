class_name Postcard
extends RefCounted
## A picture of the whole mountain, to keep 仙山图. The camera goes over the sect piece by piece while the game holds its breath, the pieces are
## laid together, and a border, a name and a seal are put round them. It is kept beside the saves, and in the pictures of the phone when that is allowed.

const LONG := 1800  ## pixels of the longer side of the land in it, at most
const RIM := 28
const FOOT := 150
const KEEP := 12
const DIR := "user://pictures"

var h: Hud
var g: Dictionary:
	get: return h.g
var busy := false

## What belongs in it, on the slanted canvas: every building and wall, and some country round them.
static func frame(land: Dictionary) -> Rect2:
	var box := Rect2(Art.iso(Vector2(World.center(land))), Vector2.ZERO)
	for r: Dictionary in land.rooms:
		var s := World.room_rect(r)
		for p: Vector2i in [s.position, s.end, Vector2i(s.end.x, s.position.y), Vector2i(s.position.x, s.end.y)]: box = box.expand(Art.iso(Vector2(p)))
	for p: Vector2i in land.walls: box = box.expand(Art.iso(Vector2(p)))
	if land.get("ways", {}).get("gate", {}): box = box.expand(Art.iso(Vector2(land.ways.gate.x, land.ways.gate.y)))
	var more := clampf(maxf(box.size.x, box.size.y) * 0.16, 220, 520)
	box = box.grow_individual(more, more * 1.25, more, more * 0.7)
	# Neither a ribbon nor a tower: something one can hang on a wall.
	if box.size.x < box.size.y * 0.8: box = box.grow_individual((box.size.y * 0.8 - box.size.x) / 2, 0, (box.size.y * 0.8 - box.size.x) / 2, 0)
	if box.size.y < box.size.x * 0.66: box = box.grow_individual(0, (box.size.x * 0.66 - box.size.y) * 0.6, 0, (box.size.x * 0.66 - box.size.y) * 0.4)
	return box

func take() -> void:
	if busy or not Stature.home(g): return
	busy = true
	var m: Node = h.main
	var was := [m.cam.position, m.cam.zoom, m.speed, m.valley.want_sight]
	m.set_speed(0)
	h.close_modal()
	h.close_sheet()
	# Nothing may open over it while it is painted. What wants to be said is said afterwards.
	h.hide()
	h.set_process(false)
	m.posing = true
	m.valley.posing = true
	var box := frame(g)
	var view := h.get_viewport().get_visible_rect().size
	var tex := h.get_viewport().get_texture()
	var dot := tex.get_size().x / view.x  # screen pixels for one of ours
	var z := clampf(LONG / maxf(box.size.x, box.size.y) / dot, 0.25 / dot, 1.4)
	m.cam.zoom = Vector2(z, z)
	var step := view / z
	var out := Image.create(ceili(box.size.x * z * dot), ceili(box.size.y * z * dot), false, Image.FORMAT_RGB8)
	for i in 30: await m.get_tree().process_frame  # every roof closes first
	var y := 0.0
	while y < box.size.y:
		var x := 0.0
		while x < box.size.x:
			m.cam.position = box.position + Vector2(x, y) + step / 2
			# Trees and houses are painted when they first come into view; give them time to arrive.
			for i in 14: await m.get_tree().process_frame
			await RenderingServer.frame_post_draw
			var bit := tex.get_image()
			bit.convert(Image.FORMAT_RGB8)
			out.blit_rect(bit, Rect2i(Vector2i.ZERO, bit.get_size()), Vector2i((Vector2(x, y) * z * dot).round()))
			x += step.x
		y += step.y
	m.cam.position = was[0]
	m.cam.zoom = was[1]
	m.posing = false
	m.valley.posing = false
	h.show()
	h.set_process(true)
	m.set_speed(was[2])
	var done: Image = await _mount(out)
	busy = false
	_show(done, _store(done))

## Silk round it, the name of the sect below, and a seal.
func _mount(land: Image) -> Image:
	var size := Vector2i(land.get_width() + RIM * 2, land.get_height() + RIM * 2 + FOOT)
	var v := SubViewport.new()
	v.size = size
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	v.disable_3d = true
	var c := Control.new()
	c.size = size
	c.theme = Look.theme()
	var tex := ImageTexture.create_from_image(land)
	var x: Dictionary = Stature.FORMS[Stature.form(g) - 1]
	var line: String = "%s  ·  %s" % [Zh.of(x.name), Zh.of("Day %d, %d people" % [int(g.time / Data.DAY) + 1, Person.folk(g).size()])]
	c.draw.connect(func() -> void:
		var fw := float(size.x)
		var fh := float(size.y)
		# Brocade silk mounting paper (绫绢装裱) with subtle horizontal woven-silk sheen.
		c.draw_rect(Rect2(Vector2.ZERO, size), Color("ece0c2"))
		for sy in range(0, size.y, 12):
			c.draw_rect(Rect2(0.0, float(sy), fw, 2.0), Color("e2d3ae", 0.42))
		# Outer antique-bronze & pale-gold mounting bands.
		c.draw_rect(Rect2(Vector2(6, 6), Vector2(fw - 12, fh - 12)), Color("7c5d2c"), false, 2.4)
		c.draw_rect(Rect2(Vector2(12, 12), Vector2(fw - 24, fh - 24)), Color("b08c4a"), false, 1.2)
		# Traditional Chinese fretwork corner brackets (回纹角饰) at all four corners.
		var corner_c := Color("7c5d2c")
		for corner: Array in [
			[Vector2(12, 12), Vector2(1, 1)],
			[Vector2(fw - 12, 12), Vector2(-1, 1)],
			[Vector2(12, fh - 12), Vector2(1, -1)],
			[Vector2(fw - 12, fh - 12), Vector2(-1, -1)],
		]:
			var p: Vector2 = corner[0]
			var s: Vector2 = corner[1]
			c.draw_polyline(PackedVector2Array([p + Vector2(s.x * 16, 0), p, p + Vector2(0, s.y * 16)]), corner_c, 2.4)
			c.draw_polyline(PackedVector2Array([p + Vector2(s.x * 10, s.y * 5), p + Vector2(s.x * 5, s.y * 5), p + Vector2(s.x * 5, s.y * 10)]), corner_c, 1.6)
		# Double-matted inner silk cradle around the mountain painting.
		var at := Rect2(Vector2.ONE * RIM, land.get_size())
		c.draw_rect(at.grow(4.0), Color("c4a86e"), false, 2.0)
		c.draw_texture_rect(tex, at, false)
		c.draw_rect(at, Color("2a1d14"), false, 3.0)
		# Colophon footer strip with gilded hairline rule.
		var bold: Font = Hud.TITLE
		var low := float(RIM * 2 + land.get_height())
		c.draw_line(Vector2(RIM, low - 12.0), Vector2(fw - RIM, low - 12.0), Color("b49252", 0.72), 1.4)
		c.draw_string(bold, Vector2(RIM + 12, low + 52), Zh.of(g.sect), HORIZONTAL_ALIGNMENT_LEFT, size.x - 220, 52, Color("2a1d14"))
		c.draw_string(c.get_theme_default_font(), Vector2(RIM + 14, low + 94), line, HORIZONTAL_ALIGNMENT_LEFT, size.x - 220, 26, Color("5b4630"))
		# Hand-carved vermilion cinnabar seal (朱泥篆印) with subtle organic stone-ink texture.
		var seal := Rect2(size.x - RIM - 108, low + 2, 96, 96)
		c.draw_rect(seal, Color("b3261e"))
		c.draw_rect(seal.grow(-1.5), Color("961d17"), false, 2.0)
		c.draw_rect(seal.grow(-6.5), Color("f4e8ca"), false, 2.8)
		c.draw_line(seal.position + Vector2(48.0, 9.0), seal.position + Vector2(48.0, 87.0), Color("f4e8ca", 0.42), 1.2)
		for i in 4: c.draw_string(bold, seal.position + Vector2(50 - 38 * (i >> 1), 43 + 38 * (i % 2)), x.han[i], HORIZONTAL_ALIGNMENT_CENTER, 34, 33, Color("f4e8ca"))
		# Delicate stone-seal ink-paste flecks along the stamp border so it feels hand-pressed.
		for k in 14:
			var fx := seal.position.x + 3.0 + fposmod(float(k) * 37.3, 90.0)
			var fy := seal.position.y + 3.0 + fposmod(float(k) * 53.7, 90.0)
			if fx > seal.position.x + 10.0 and fx < seal.end.x - 10.0 and fy > seal.position.y + 10.0 and fy < seal.end.y - 10.0: continue
			c.draw_rect(Rect2(fx, fy, 2.0, 2.0), Color("ece0c2", 0.55)))
	v.add_child(c)
	h.main.add_child(v)
	await RenderingServer.frame_post_draw
	await h.main.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	v.queue_free()
	img.convert(Image.FORMAT_RGB8)
	return img

static func all() -> PackedStringArray:
	var out := PackedStringArray()
	for f: String in DirAccess.get_files_at(DIR) if DirAccess.dir_exists_absolute(DIR) else PackedStringArray(): if f.ends_with(".jpg"): out.append(f)
	out.sort()
	return out

## Where it can be found afterwards. The phone's own album may refuse; ours does not.
func _store(img: Image) -> String:
	DirAccess.make_dir_recursive_absolute(DIR)
	var name := "Cloudroot-%s-day%d.jpg" % [Time.get_datetime_string_from_system().replace(":", "").replace("T", "-"), int(g.time / Data.DAY) + 1]
	img.save_jpg(DIR + "/" + name, 0.92)
	var old := all()
	for i in old.size() - KEEP: DirAccess.remove_absolute(DIR + "/" + old[i])
	var album := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	return "Kept in the album of this device: %s" % name if album and img.save_jpg(album.path_join(name), 0.92) == OK else "Kept with the saves of the game: %s" % name

func _show(img: Image, where: String) -> void:
	var v := h._modal("A picture of the mountain 仙山图", "", true)
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(0, 360.0 * img.get_height() / img.get_width())
	v.add_child(t)
	v.add_child(h.lab(where, 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal, true))
