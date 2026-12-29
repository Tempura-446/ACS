extends SceneTree
## Paints the launcher icons with the game's own brushes: xvfb-run godot --rendering-driver opengl3 -s tools/icon.gd
## A floating peak with golden roots (Cloudroot), the great hall and a great cherry on it, the moon behind, and one of ours
## on a flying sword. Android shows the middle 144 of 216 points and may cut a circle out of that.
const PX := 216
var _tree: Texture2D  ## kept, or it is gone before it is painted

func _peaks(ci: CanvasItem, pts: Array, col: Color, foot: Color) -> void:
	var all: Array = pts + [Vector2(PX, PX), Vector2(0, PX)]
	Art.poly(ci, all, col)
	# Lit on the left, as if ink had been washed down the rock, and lost in mist at the foot.
	for i in range(1, pts.size() - 1):
		var p: Vector2 = pts[i]
		if p.y > pts[i - 1].y or p.y > pts[i + 1].y: continue
		for k in 5:
			var x := p.x - 1 - k * 2.4
			ci.draw_line(Vector2(p.x - k * 0.6, p.y + 1 + k * 2), Vector2(x, p.y + 15 + k * 5), col.lightened(0.16), 1.5)
		for k in 4: ci.draw_line(p + Vector2(1 + k, 3 + k * 3), p + Vector2(3 + k * 2.6, 18 + k * 5), col.darkened(0.16), 1.5)
	for k in 26: ci.draw_rect(Rect2(0, 146 + k * 2, PX, 2), Color(foot, k / 26.0))

func _back(ci: CanvasItem) -> void:
	for y in 108:
		var u := y / 107.0
		var col := Color("1a2f55").lerp(Color("4f8396"), smoothstep(0.08, 0.45, u)).lerp(Color("f6bd7e"), smoothstep(0.36, 0.7, u))
		ci.draw_rect(Rect2(0, y * 2, PX, 2), col)
	for k in 12: ci.draw_circle(Vector2(112, 88), 78 - k * 2.4, Color(1.0, 0.9, 0.62, 0.05))
	ci.draw_circle(Vector2(112, 88), 48, Color("f3d58c"))
	ci.draw_circle(Vector2(111, 87), 46, Color("fbe9b4"))
	ci.draw_circle(Vector2(107, 82), 37, Color("fff5d2"))
	for c: Array in [[92, 70, 7], [128, 62, 5], [134, 100, 8], [86, 104, 5]]: ci.draw_circle(Vector2(c[0], c[1]), c[2], Color(0.86, 0.68, 0.4, 0.2))
	for i in 4:  # long thin clouds over the moon
		var at: Vector2 = [Vector2(58, 62), Vector2(164, 74), Vector2(50, 106), Vector2(170, 116)][i]
		for k in 3: Art.oval(ci, at + Vector2(k * 13 - 13, (k % 2) * 3), Vector2(19 - k * 3, 3.4), Color(1, 0.95, 0.85, 0.5))
	_peaks(ci, [Vector2(0, 132), Vector2(14, 112), Vector2(24, 122), Vector2(38, 96), Vector2(46, 104), Vector2(58, 138), Vector2(90, 156), Vector2(136, 152), Vector2(158, 130), Vector2(170, 100), Vector2(180, 108), Vector2(192, 90), Vector2(204, 118), Vector2(216, 122)], Color("7d9a98"), Color("e9d3ab"))
	_peaks(ci, [Vector2(0, 150), Vector2(20, 134), Vector2(34, 152), Vector2(48, 142), Vector2(66, 170), Vector2(150, 172), Vector2(166, 146), Vector2(180, 158), Vector2(200, 136), Vector2(216, 150)], Color("4c6f70"), Color("dccfb4"))
	for k in 30: ci.draw_rect(Rect2(0, 156 + k * 2, PX, 2), Color(0.93, 0.89, 0.78, minf(1.0, k / 14.0)))

func _mist(ci: CanvasItem, at: Vector2, k: float) -> void:
	for x: Array in [[-22, 5, 14, 6], [-8, 0, 16, 9], [9, 2, 14, 7], [24, 6, 13, 5]]:
		Art.oval(ci, at + Vector2(x[0], x[1] + 2) * k, Vector2(x[2], x[3]) * k, Color("b9b7a8"))
	for x: Array in [[-22, 4, 13, 5], [-8, -1, 15, 8], [9, 1, 13, 6], [24, 5, 12, 4]]:
		Art.oval(ci, at + Vector2(x[0], x[1]) * k, Vector2(x[2], x[3]) * k, Color("f4eedd"))

const ROCK := [Vector2(-66, 0), Vector2(-58, 13), Vector2(-49, 17), Vector2(-45, 29), Vector2(-34, 34), Vector2(-29, 46), Vector2(-18, 50), Vector2(-12, 62), Vector2(-2, 72), Vector2(6, 63), Vector2(14, 58), Vector2(18, 46), Vector2(30, 40), Vector2(36, 28), Vector2(47, 23), Vector2(52, 13), Vector2(62, 9), Vector2(66, 0)]

func _island(ci: CanvasItem) -> void:
	var at := func(a: Array) -> Array: return a.map(func(p: Vector2) -> Vector2: return p + Vector2(108, 122))
	for r: Array in [[Vector2(-38, 26), Vector2(-42, 38), Vector2(-37, 47), Vector2(-41, 56)], [Vector2(-20, 44), Vector2(-23, 56), Vector2(-17, 64), Vector2(-21, 74)], [Vector2(-2, 60), Vector2(1, 72), Vector2(-3, 82)], [Vector2(15, 46), Vector2(20, 58), Vector2(15, 66), Vector2(19, 74)], [Vector2(38, 22), Vector2(43, 34), Vector2(38, 43), Vector2(42, 52)]]:
		var line := PackedVector2Array(at.call(r))
		ci.draw_polyline(line, Color("3a1c10"), 5.4)
		ci.draw_polyline(line, Color("d99a35"), 3.2)
		ci.draw_polyline(line, Color("ffe08a"), 1.2)
	Art.poly(ci, at.call(ROCK), Color("8a7a63"), Color("2b1614"), 2.4)
	# Slabs of stone: light from the upper left, dark on the right.
	for f: Array in [["b7a585", [Vector2(-60, 6), Vector2(-44, 9), Vector2(-40, 27), Vector2(-48, 17), Vector2(-57, 12)]], ["a89675", [Vector2(-42, 8), Vector2(-24, 14), Vector2(-28, 42), Vector2(-34, 32), Vector2(-42, 27)]], ["bba987", [Vector2(-22, 15), Vector2(-6, 18), Vector2(-10, 56), Vector2(-18, 48), Vector2(-25, 42)]], ["6b5d4e", [Vector2(12, 18), Vector2(28, 14), Vector2(28, 38), Vector2(18, 43), Vector2(12, 57)]], ["584b43", [Vector2(30, 14), Vector2(46, 9), Vector2(45, 22), Vector2(35, 26), Vector2(30, 36)]], ["4b4040", [Vector2(48, 8), Vector2(62, 5), Vector2(60, 8), Vector2(50, 12)]]]:
		Art.poly(ci, at.call(f[1]), Color(f[0]), Color("4a382e"), 1.0)
	for l: Array in [[Vector2(-34, 14), Vector2(-33, 28)], [Vector2(-15, 20), Vector2(-16, 40)], [Vector2(20, 20), Vector2(20, 36)], [Vector2(38, 14), Vector2(38, 22)]]: ci.draw_line(at.call(l)[0], at.call(l)[1], Color("4a382e", 0.7), 1.2)
	# The roots run through the rock, and there is light in them.
	for r: Array in [[Vector2(-2, 70), Vector2(-1, 52), Vector2(3, 40), Vector2(-1, 28), Vector2(2, 16)], [Vector2(3, 40), Vector2(12, 32), Vector2(16, 20), Vector2(24, 16)], [Vector2(-1, 50), Vector2(-12, 40), Vector2(-15, 28), Vector2(-26, 20), Vector2(-32, 12)]]:
		var line := PackedVector2Array(at.call(r))
		ci.draw_polyline(line, Color(1, 0.72, 0.25, 0.4), 6.0)
		ci.draw_polyline(line, Color("e8a63c"), 3.2)
		ci.draw_polyline(line, Color("fff0b0"), 1.5)
	# Grass on top, hanging over the edge.
	Art.oval(ci, Vector2(108, 122), Vector2(68, 21), Color("2b1614"))
	for k in 26:
		var a := k / 25.0 * PI
		var p := Vector2(108, 122) + Vector2(cos(a) * 65, sin(a) * 18)
		Art.poly(ci, [p + Vector2(-4, -2), p + Vector2(4, -2), p + Vector2(0, 5 + (k * 7) % 5)], Color("3f6a2e"))
	Art.oval(ci, Vector2(108, 121), Vector2(66.5, 19.5), Color("5d8a3a"))
	Art.oval(ci, Vector2(106, 119.5), Vector2(61, 16.5), Color("7fa648"))
	for k in 40:
		var p := Vector2(108, 120) + Vector2(cos(k * 2.4), sin(k * 2.4) * 0.27) * (18 + (k * 17) % 45)
		ci.draw_line(p, p + Vector2(1, -2.4), Color("a9c763") if k % 3 else Color("4f7a35"), 1.0)

func _hall(ci: CanvasItem) -> void:
	ci.draw_set_transform(Vector2(104, 80), 0, Vector2(0.45, 0.45))
	House.box(ci, -8, -8, -6, 112, 112, 6, Color("b8af9a"))
	House.outside(ci, "hall", "timber", "fire", 96, 96)
	House.box(ci, 24, 24, 62, 48, 48, 22, Color("6b2418"))
	for f in 2: for k in 3:
		var a := 28.0 + k * 14
		var at := func(x: float, z: float) -> Vector2: return House.p3(x, 72, z) if f == 0 else House.p3(72, 96 - x, z)
		House.quad(ci, at.call(a, 66), at.call(a + 12, 66), at.call(a + 12, 80), at.call(a, 80), Color("ffe09a") if f == 0 else Color("d99b4c"))
	House.roof(ci, 24, 24, 48, 48, 84, 34, House.ROOF.fire, 12)
	var tip := House.p3(48, 48, 120)
	ci.draw_circle(tip + Vector2(0, -2), 5, Color("2b1614"))
	ci.draw_circle(tip + Vector2(0, -2), 3.6, Color("ffd76a"))
	ci.draw_line(tip + Vector2(0, -5), tip + Vector2(0, -15), Color("2b1614"), 4.4)
	ci.draw_line(tip + Vector2(0, -5), tip + Vector2(0, -14), Color("ffd76a"), 2.2)

func _front(ci: CanvasItem) -> void:
	_island(ci)
	ci.draw_set_transform(Vector2(62, 124), 0, Vector2(0.5, 0.5))
	Woods.draw(ci, "w:pine3")
	_hall(ci)
	var size := _tree.get_size() * (92.0 / _tree.get_size().x)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_texture_rect(_tree, Rect2(Vector2(148, 138) - Vector2(size.x * 0.5, size.y * 0.93), size), false)

## In front of the rock, without the dark line everything solid has.
func _near(ci: CanvasItem) -> void:
	_mist(ci, Vector2(52, 172), 0.95)
	_mist(ci, Vector2(166, 174), 1.0)
	_mist(ci, Vector2(24, 184), 1.3)
	_mist(ci, Vector2(196, 186), 1.3)

## One of ours, painted as on the map, standing on a sword.
func _rider(ci: CanvasItem) -> void:
	var at := Vector2(84, 154)
	for k: Array in [["8fd8dc", 4.6, 0.0], ["d9fbf6", 2.0, -0.6]]:
		var trail := PackedVector2Array()
		for i in 15: trail.append(at + Vector2(-20 - i * 3.4, 1.5 + i * 0.5 + pow(i / 14.0, 2) * 9.0 + float(k[2])))
		for i in 14: ci.draw_line(trail[i], trail[i + 1], Color(k[0]), float(k[1]) * (1.0 - i / 15.0))
	ci.draw_set_transform(at, -0.13, Vector2(1, 0.62))
	TravelArt.blade(ci, Vector2.ZERO, 1.0, 0.0, 25.0)
	ci.draw_set_transform(at + Vector2(0, -1), 0.04, Vector2(0.84, 0.84))
	Painter.body(ci, {"look": 14, "stage": 7, "way": "sword", "law": "", "mood": 80.0, "scars": [], "id": 1, "name": "Li"}, "fight")
	ci.draw_set_transform(Vector2.ZERO)

## Grey silk in the light of that moon is nearly white, with blue in its folds.
func _moonlit(img: Image) -> void:
	for y in PX: for x in PX:
		var c := img.get_pixel(x, y)
		if c.a < 0.6 or c.s > 0.22 or c.v < 0.36 or y > 151: continue
		var v := clampf((c.v - 0.36) / 0.45, 0, 1)
		img.set_pixel(x, y, Color("5d83ae").lerp(Color("fbfaf0"), smoothstep(0.0, 0.8, v)))

func _initialize() -> void:
	_tree = load("res://art/pictures/trees/cherry.png")
	var size := Vector2i(PX, PX)
	var v: Array[SubViewport] = [Pixel.rig(size, Vector2(17, 17), 0.81, _front, true, 0.6, 22.0), Pixel.rig(size, Vector2.ZERO, 1.0, _back, false, 0.9, 20.0),
		Pixel.rig(size, Vector2.ZERO, 1.0, _near, false, 0.6, 22.0), Pixel.rig(size, Vector2.ZERO, 1.0, _rider, true, 0.4, 24.0)]
	for x in v: root.add_child(x)
	for i in 5: await process_frame
	var front := v[0].get_texture().get_image()
	var back := v[1].get_texture().get_image()
	for i: Image in [front, back]: i.convert(Image.FORMAT_RGBA8)
	for x: SubViewport in v.slice(2):
		var over := x.get_texture().get_image()
		over.convert(Image.FORMAT_RGBA8)
		if x == v[3]: _moonlit(over)
		for y in PX: for q in PX: if over.get_pixel(q, y).a < 0.6: over.set_pixel(q, y, Color(0, 0, 0, 0))
		front.blend_rect(over, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
	var both := back.duplicate() as Image
	both.blend_rect(front, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
	both = both.get_region(Rect2i(36, 36, 144, 144))
	for i: Image in [front, back]: i.resize(432, 432, Image.INTERPOLATE_NEAREST)
	both.resize(576, 576, Image.INTERPOLATE_NEAREST)
	if OS.has_environment("LARGE"): both.save_png(OS.get_environment("LARGE"))
	both.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	front.save_png("res://art/icon_front.png")
	back.save_png("res://art/icon_back.png")
	both.save_png("res://art/icon.png")
	quit()
