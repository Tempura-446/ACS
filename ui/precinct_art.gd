class_name PrecinctArt
## Courts, drawn plainly for Gemini to paint over: the ground inside, the tint of the wall, and the gate with its board.
## The gate stands with the middle of its threshold at 0, 0 and fills one tile. `along_x`: the wall runs from west to east there.

const INK := Color("1d1310")
const TINT := {"living": Color("fff1d6"), "study": Color("c9d8ff"), "craft": Color("a7a2a0"), "fields": Color("e3cf94"), "guard": Color("ffb09c"), "guests": Color("fff3ae")}
const TILE := {"living": Color("8a5a3c"), "study": Color("3f5f8f"), "craft": Color("3b3a40"), "fields": Color("8c7a3e"), "guard": Color("98362c"), "guests": Color("c0933a")}
const GROUND := {"living": Color("b98d63"), "study": Color("cfd2cc"), "craft": Color("6b6460"), "fields": Color("93783f"), "guard": Color("c9a06a"), "guests": Color("c4c3a8")}

static func _p(p: Vector2i, x: float, y: float) -> Vector2: return Art.iso(Vector2(p) + Vector2(x, y))

## One tile of open ground inside a court.
static func ground(ci: CanvasItem, kind: String, p: Vector2i) -> void:
	var c: Color = GROUND[kind]
	var n := hash(p)
	ci.draw_colored_polygon(PackedVector2Array([_p(p, 0, 0), _p(p, 1, 0), _p(p, 1, 1), _p(p, 0, 1)]), Color(c.lightened((n % 5) * 0.012), 0.8))
	var dark := Color(c.darkened(0.3), 0.55)
	match kind:
		"living":  # brick, laid in two directions
			for k: float in [0.25, 0.5, 0.75]:
				if (p.x + p.y) % 2: ci.draw_line(_p(p, 0, k), _p(p, 1, k), dark, 1.0)
				else: ci.draw_line(_p(p, k, 0), _p(p, k, 1), dark, 1.0)
		"study":  # raked sand
			for k in 5: ci.draw_line(_p(p, 0, 0.1 + k * 0.2), _p(p, 1, 0.1 + k * 0.2), Color(c.lightened(0.35), 0.6), 1.0)
		"craft":  # cinders
			for k in 4: Art.oval(ci, _p(p, (n >> k * 3) % 9 / 10.0 + 0.1, (n >> k * 4) % 8 / 10.0 + 0.1), Vector2(2.2, 1.3), dark if k else Color("a55a35", 0.6))
		"fields":  # furrows
			for k: float in [0.2, 0.5, 0.8]: ci.draw_line(_p(p, k, 0), _p(p, k, 1), dark, 2.0)
		"guard":  # stamped sand with feet in it
			if n % 3 == 0:
				ci.draw_line(_p(p, 0.3, 0.4), _p(p, 0.45, 0.4), dark, 2.0)
				ci.draw_line(_p(p, 0.55, 0.6), _p(p, 0.7, 0.6), dark, 2.0)
		"guests":  # wide flags of stone
			ci.draw_polyline(PackedVector2Array([_p(p, 0, 0), _p(p, 1, 0), _p(p, 1, 1), _p(p, 0, 1), _p(p, 0, 0)]), dark, 1.2)

## Three grades: a roof over a door, a moon gate, and a moon gate with two roofs and lanterns.
static func gate(ci: CanvasItem, kind: String, grade: int, along_x: bool) -> void:
	var at := func(a: float, y: float, z := 0.0) -> Vector2: return Art.iso(Vector2(a, z) if along_x else Vector2(z, a)) - Vector2(0, y)
	var tint: Color = TINT[kind]
	var tile: Color = TILE[kind]
	var wall := Color("dfd5be") * tint if along_x else (Color("dfd5be") * tint).darkened(0.18)
	var high := 40.0 + grade * 4
	var face := 0.13
	# Behind the opening it is dim, and one sees a little of the ground beyond.
	Art.poly(ci, [at.call(-0.5, 0, face), at.call(0.5, 0, face), at.call(0.5, high, face), at.call(-0.5, high, face)], wall, INK, 1.0)
	var hole := PackedVector2Array()
	if grade == 1: for q: Vector2 in [Vector2(-0.26, 0), Vector2(0.26, 0), Vector2(0.26, 30), Vector2(-0.26, 30)]: hole.append(at.call(q.x, q.y, face + 0.01))
	else: for i in 21: hole.append(at.call(cos(i * TAU / 20) * 0.36, 17 + sin(i * TAU / 20) * 16, face + 0.01))
	ci.draw_colored_polygon(hole, Color("2a2f2a"))
	ci.draw_polyline(hole, tile.lightened(0.15), 2.2, true)
	for s: float in [-0.5, 0.5]: ci.draw_line(at.call(s, 0, face), at.call(s, high, face), Color("6e281d"), 3.0, true)
	for f in (2 if grade == 3 else 1):
		var y := high + f * 11.0
		var w := 0.66 - f * 0.2
		Art.poly(ci, [at.call(-w, y, 0.34), at.call(w, y, 0.34), at.call(w - 0.12, y + 11, 0), at.call(-w + 0.12, y + 11, 0)], tile, INK, 1.0)
		for k in range(1, 7): ci.draw_line(at.call(lerpf(-w, w, k / 7.0), y, 0.34), at.call(lerpf(-w + 0.12, w - 0.12, k / 7.0), y + 11, 0), tile.darkened(0.3), 0.9, true)
		ci.draw_line(at.call(-w + 0.1, y + 11, 0), at.call(w - 0.1, y + 11, 0), Color("e0b95c") if grade == 3 else tile.darkened(0.4), 2.6, true)
	# The board over the door.
	Art.poly(ci, [at.call(-0.24, high - 9, face + 0.05), at.call(0.24, high - 9, face + 0.05), at.call(0.24, high - 1, face + 0.05), at.call(-0.24, high - 1, face + 0.05)], Color("26353f"), Look.GOLD, 1.4)
	if grade == 3:
		for s: float in [-0.42, 0.42]:
			var o: Vector2 = at.call(s, high - 8, 0.36)
			ci.draw_line(o, o + Vector2(0, 5), INK, 1.0)
			Art.oval(ci, o + Vector2(0, 9), Vector2(3.6, 4.6), Color("d8472f"))
			Art.oval(ci, o + Vector2(0, 9), Vector2(1.6, 2.6), Color("ffd27a"))
