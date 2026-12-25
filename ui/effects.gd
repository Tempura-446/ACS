class_name Effects
extends Node2D
## Light: what a breakthrough, a failure, a tribulation and an ascent look like on the map. Drawn on top, added to what is below.

const LIFE := {"rise": 1.3, "great": 3.0, "broke": 1.4, "strike": 0.9, "ascend": 5.0, "dawn": 3.6}
var live: Array[Dictionary] = []
var storm := {}  ## {pos, wave, dark} while someone stands under the clouds
var _t := 0.0
static var _soft: GradientTexture2D

func _init() -> void:
	material = CanvasItemMaterial.new()
	(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	if _soft: return
	var fade := Gradient.new()
	fade.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	_soft = GradientTexture2D.new()
	_soft.gradient = fade
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	_soft.width = 64
	_soft.height = 64

func add(kind: String, at: Vector2, color := Color("ffe9a8")) -> void:
	live.append({"kind": kind, "pos": at, "age": 0.0, "color": color, "seed": randi() % 1000})
	if live.size() > 14: live.pop_front()

func tick(dt: float) -> void:
	_t += dt
	for e in live: e.age += dt
	live = live.filter(func(e: Dictionary) -> bool: return e.age < LIFE[e.kind])
	visible = not live.is_empty() or not storm.is_empty()
	if visible: queue_redraw()

## How much the whole screen brightens, for the sky to use.
func flash() -> float:
	var v := 0.0
	for e in live:
		if e.kind == "strike": v = maxf(v, 0.8 * (1.0 - e.age / 0.25))
		elif e.kind == "great": v = maxf(v, 0.35 * (1.0 - absf(e.age - 0.35) / 0.35))
		elif e.kind == "dawn": v = maxf(v, 0.28 * sin(clampf(e.age / 1.6, 0, 1) * PI))
		elif e.kind == "ascend": v = maxf(v, 0.45 * sin(clampf(e.age / 5.0, 0, 1) * PI))
	return clampf(v, 0, 1)

func _draw() -> void:
	if storm: _storm()
	for e in live:
		var u: float = e.age / LIFE[e.kind]
		match e.kind:
			"rise":
				_rings(e, u, 1, 46)
				_column(e.pos, 16 * _bell(u, 0.2), 150, Color(e.color, 0.45 * (1 - u)))
				_motes(e, u, 18, 100)
			"great":
				_column(e.pos, 34 * _bell(u, 0.18), 620, Color(e.color, 0.55 * (1 - u)))
				_column(e.pos, 12 * _bell(u, 0.18), 700, Color(1, 1, 1, 0.6 * (1 - u)))
				_rings(e, u, 3, 150)
				_motes(e, u, 46, 210)
			"broke":
				_rings(e, 1 - u, 1, 60)
				for i in 16:
					var a: float = i * TAU / 16 + e.seed
					var far := 60 * sqrt(u) + hash(i + e.seed) % 20
					var p: Vector2 = e.pos + Vector2(cos(a), sin(a) * 0.5) * far - Vector2(0, 24 + 30 * u - 70 * u * u)
					draw_line(p, p + Vector2(cos(a), sin(a) * 0.5) * 9, Color(0.9, 0.25, 0.2, 1 - u), 2.5)
			"strike": _bolt(e, u)
			"dawn": _lotus(e, u)
			"ascend":
				_column(e.pos, 60 * _bell(u, 0.3), 1300, Color(e.color, 0.5 * (1 - u * u)))
				_column(e.pos, 20 * _bell(u, 0.3), 1300, Color(1, 1, 1, 0.75 * (1 - u * u)))
				_rings(e, fmod(u * 3, 1.0), 2, 190)
				_motes(e, fmod(u * 2, 1.0), 40, 330)
				var y := pow(u, 1.8) * 720
				_blob(e.pos - Vector2(0, 40 + y), 30 * (1 - u * 0.6), Color(1, 1, 0.9, 1 - u))

## A lotus of light opens under someone, and the stars above them lean closer.
func _lotus(e: Dictionary, u: float) -> void:
	var open := 1 - pow(1 - clampf(u * 1.7, 0, 1), 3)
	var a := (1 - smoothstep(0.6, 1.0, u))
	for ring in 3:
		var n := 8 + ring * 4
		var far := (26.0 + ring * 21) * open
		for i in n:
			var way := Vector2.from_angle(i * TAU / n + ring * 0.2 + u * 0.35) * Vector2(1, 0.5)
			var tip: Vector2 = e.pos + way * far * 1.45 - Vector2(0, (10 - ring * 3) * open)
			var side := way.orthogonal() * (8 + ring * 2.5) * open
			var c := Color(e.color.lerp(Color.WHITE, 0.25 - ring * 0.08), a * (0.4 - ring * 0.09))
			var root: Vector2 = e.pos + way * far * 0.35
			var mid: Vector2 = e.pos + way * far * 0.95
			if open > 0.05: draw_primitive(PackedVector2Array([root, mid + side, tip, mid - side]), PackedColorArray([Color(c, 0), c, Color(c, c.a * 0.4), c]), PackedVector2Array())
	_column(e.pos, 13 * _bell(u, 0.25), 330, Color(e.color, 0.4 * a))
	_blob(e.pos - Vector2(0, 34), 46 * _bell(u, 0.3), Color(1, 0.96, 0.8, 0.3 * a))
	for i in 9:
		var w := i * TAU / 9 + u * 1.6
		var p: Vector2 = e.pos + Vector2(cos(w) * 62, sin(w) * 24 - 96) * (0.4 + 0.6 * open)
		_blob(p, 9, Color(1, 1, 0.9, a))
		draw_line(p, e.pos + Vector2(cos(w + TAU / 9 * 2) * 62, sin(w + TAU / 9 * 2) * 24 - 96) * (0.4 + 0.6 * open), Color(e.color, a * 0.45), 1.4, true)

## Up quickly, down slowly.
func _bell(u: float, top: float) -> float:
	return smoothstep(0, top, u) * (1 - smoothstep(top, 1.0, u) * 0.8)

func _blob(at: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(_soft, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, c)

func _column(at: Vector2, half: float, high: float, c: Color) -> void:
	if half < 0.5: return
	var none := Color(c, 0)
	for side in [-1.0, 1.0]:
		draw_polygon(PackedVector2Array([at, at + Vector2(half * side, -2), at + Vector2(half * 0.7 * side, -high), at + Vector2(0, -high)]), PackedColorArray([c, none, none, Color(c, 0)]))
	_blob(at, half * 2.2, c)

func _rings(e: Dictionary, u: float, n: int, wide: float) -> void:
	for k in n:
		var v := u * (1.0 + 0.4 * (n - 1)) - k * 0.2
		if v <= 0 or v >= 1: continue
		var pts := PackedVector2Array()
		for i in 41: pts.append(e.pos + Vector2.from_angle(i * TAU / 40) * Vector2(1, 0.5) * wide * sqrt(v))
		draw_polyline(pts, Color(e.color, (1 - v) * 0.9), 6 * (1 - v) + 1, true)

## Sparks that wind upwards around a person.
func _motes(e: Dictionary, u: float, n: int, high: float) -> void:
	for i in n:
		var h := absi(hash(i * 131 + int(e.seed)))
		var v := fmod(u * 1.2 + (h % 100) / 260.0, 1.0)
		var a := h % 628 / 100.0 + v * 7.0
		var r := (12 + h % 34) * (1 - v * 0.5) * (1.0 + high / 300.0)
		var p: Vector2 = e.pos + Vector2(cos(a) * r, sin(a) * r * 0.5 - v * high)
		_blob(p, 3.0 + h % 3, Color(e.color, (1 - v) * (1 - u) * 1.3))

func _bolt(e: Dictionary, u: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = e.seed + int(e.age * 14)
	var a := clampf(1.3 - u * 1.6, 0, 1)
	var top: Vector2 = e.pos + Vector2(rng.randf_range(-60, 60), -430)
	var pts := PackedVector2Array([top])
	for i in range(1, 11):
		var p := top.lerp(e.pos, i / 11.0) + Vector2(rng.randf_range(-20, 20), rng.randf_range(-8, 8))
		pts.append(p)
		if rng.randf() < 0.45:
			var q := p
			for k in 3:
				var to := q + Vector2(rng.randf_range(-34, 34), rng.randf_range(12, 34))
				draw_line(q, to, Color(0.65, 0.75, 1, a * 0.6), 2.0 - k * 0.5)
				q = to
	pts.append(e.pos)
	draw_polyline(pts, Color(0.5, 0.62, 1, a * 0.45), 15)
	draw_polyline(pts, Color(1, 1, 1, a), 4)
	_blob(e.pos, 90 * (1 - u * 0.5), Color(0.7, 0.8, 1, a))
	_rings(e, u, 2, 150)
	for i in 14:
		var g: float = i * TAU / 14 + e.seed
		var p: Vector2 = e.pos + Vector2(cos(g) * 95 * sqrt(u), sin(g) * 45 * sqrt(u) - 70 * u + 130 * u * u)
		_blob(p, 4, Color(1, 0.85, 0.5, 1 - u))

## Clouds turning above the altar. Each strike tightens them.
func _storm() -> void:
	var c: Vector2 = storm.pos - Vector2(0, 250)
	var wave: int = storm.wave
	for i in 60:
		var h := absi(hash(i * 77))
		var a := i * 2.4 + _t * (0.5 + wave * 0.09) * (1.0 + (h % 10) * 0.04)
		var r := 14.0 + i * 3.4
		var p := c + Vector2(cos(a), sin(a) * 0.34) * r
		var lit := 0.12 + 0.1 * sin(_t * 3 + i) + (0.22 if h % 7 == int(_t * 5) % 7 else 0.0)
		_blob(p, 32 + h % 22, Color(0.42, 0.4, 0.85, lit))
	_blob(c, 46 + sin(_t * 6) * 6, Color(0.75, 0.8, 1, 0.5 + wave * 0.05))
	_column(storm.pos, 16 + sin(_t * 4) * 4, 250, Color(0.5, 0.55, 1, 0.16))
