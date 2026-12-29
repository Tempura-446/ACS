class_name BastionArt
## What a defence looks like (1.7.0 山门防务): shut leaves, rubble, flames, water. Plain on purpose: this file waits for its painter.
## Everything is drawn round (0, 0), the middle of one step of ground.

const INK := Color("1d1310")
const LEAF := Color("6e3b22")
const IRON := Color("3a3634")
const EARTH := [Color("a98f6a"), Color("a8705a"), Color("8b9490")]  ## by the grade of the walls

static func _at(along_x: bool, a: float, y: float, z := 0.0) -> Vector2: return Art.iso(Vector2(a, z) if along_x else Vector2(z, a)) - Vector2(0, y)

## One step of a shut gate. `left` is how much of its strength is left.
static func leaf(ci: CanvasItem, along_x: bool, left: float) -> void:
	var wood := LEAF if along_x else LEAF.darkened(0.16)
	Art.poly(ci, [_at(along_x, -0.5, 0), _at(along_x, 0.5, 0), _at(along_x, 0.5, 27), _at(along_x, -0.5, 27)], wood, INK, 1.2)
	for i in range(1, 4): ci.draw_line(_at(along_x, i * 0.25 - 0.5, 1), _at(along_x, i * 0.25 - 0.5, 26), wood.darkened(0.35), 1.0, true)
	for y: float in [6.0, 20.0]:
		ci.draw_line(_at(along_x, -0.5, y), _at(along_x, 0.5, y), IRON, 2.4, true)
		for i in 4: ci.draw_circle(_at(along_x, i * 0.25 - 0.375, y), 1.2, Color("c8a85a"))
	if left > 0.7: return
	# It splinters from the middle.
	for i in (3 if left > 0.35 else 6):
		var a := fmod(i * 0.37 + 0.12, 0.9) - 0.45
		var y := 5.0 + fmod(i * 11.3, 17.0)
		ci.draw_polyline(PackedVector2Array([_at(along_x, a, y + 5), _at(along_x, a + 0.07, y + 1), _at(along_x, a - 0.03, y - 1), _at(along_x, a + 0.05, y - 5)]), Color("1a100b"), 1.7, true)

## A piece of wall or gate that has fallen, and the poles of whoever is mending it.
static func rubble(ci: CanvasItem, what: String, grade: int, luck: int, mending: bool) -> void:
	var c: Color = LEAF if what == "gate" else EARTH[clampi(grade, 0, 2)]
	Art.oval(ci, Vector2(0, 1), Vector2(26, 12), Color(0.08, 0.06, 0.05, 0.3))
	for i in 7:
		var p := Vector2(fmod(luck * 7.0 + i * 13.7, 38.0) - 19.0, fmod(luck * 3.0 + i * 5.9, 15.0) - 7.0)
		var s := 3.0 + fmod(luck + i * 2.3, 3.6)
		if what == "gate": Art.poly(ci, [p + Vector2(-s * 2.2, 0), p + Vector2(s * 1.8, -s * 1.5), p + Vector2(s * 2.2, -s * 0.8), p + Vector2(-s * 1.8, s * 0.8)], c.lightened(0.05 * (i % 3)), INK, 0.9)
		else: Art.poly(ci, [p + Vector2(-s, 1), p + Vector2(-s * 0.4, -s), p + Vector2(s, -s * 0.5), p + Vector2(s * 0.6, s * 0.6)], c.darkened(0.08 * (i % 3)), INK, 0.9)
	if not mending: return
	var pole := Color("c9a86a")
	for x: float in [-17.0, 17.0]: ci.draw_line(Vector2(x, 5), Vector2(x, -34), pole, 2.4, true)
	for y: float in [-12.0, -26.0]: ci.draw_line(Vector2(-20, y), Vector2(20, y), pole.darkened(0.12), 2.0, true)
	ci.draw_line(Vector2(-17, 3), Vector2(17, -26), pole.darkened(0.2), 1.6, true)

## Fire on a house. `size` is half its width in dots.
static func fire(ci: CanvasItem, at: Vector2, size: float, heat: float, t: float) -> void:
	var n := 3 + int(heat * 5)
	for i in n:
		var u := fposmod(t * 0.7 + i * 0.41, 1.0)
		ci.draw_circle(at + Vector2(sin(i * 2.4) * size * 0.5 + u * 16, -34 - u * 66), 7 + u * 15, Color(0.16, 0.14, 0.14, 0.34 * heat * (1 - u)))
	for i in n:
		var x := (i + 0.5) / n * 2 - 1
		var h := (24 + heat * 38) * (0.72 + 0.28 * sin(t * 9 + i * 1.9))
		var p := at + Vector2(x * size * 0.72, -14 - (1 - absf(x)) * 16)
		var lean := sin(t * 5 + i) * 3
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 0), p + Vector2(-5, -h * 0.45), p + Vector2(lean, -h), p + Vector2(6, -h * 0.4), p + Vector2(8, 0)]), Color("e8671c", 0.9))
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(lean * 0.5, -h * 0.58), p + Vector2(4, 0)]), Color("ffd76a", 0.95))

## A bucket of water on its way.
static func splash(ci: CanvasItem, from: Vector2, to: Vector2, t: float) -> void:
	var u := fposmod(t, 1.0)
	for i in 6:
		var v := clampf(u * 1.3 - i * 0.05, 0, 1)
		if v <= 0 or v >= 1: continue
		ci.draw_circle(from.lerp(to, v) - Vector2(0, sin(v * PI) * 22), 3.2 - i * 0.35, Color("9ad4ee", 0.85))
