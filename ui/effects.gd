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
				_bagua(e.pos, 32.0 + 18.0 * sqrt(u), u * 1.4, e.color, 0.55 * (1.0 - u))
				_rings(e, u, 1, 48)
				_column(e.pos, 18 * _bell(u, 0.2), 160, Color(e.color, 0.48 * (1 - u)))
				_motes(e, u, 20, 110)
			"great":
				_bagua(e.pos, 48.0 + 54.0 * sqrt(u), u * 1.8, e.color, 0.72 * (1.0 - u))
				_bagua(e.pos, 28.0 + 30.0 * sqrt(u), -u * 2.4, Color(1, 0.96, 0.84), 0.52 * (1.0 - u))
				_column(e.pos, 36 * _bell(u, 0.18), 640, Color(e.color, 0.56 * (1 - u)))
				_column(e.pos, 13 * _bell(u, 0.18), 720, Color(1, 1, 1, 0.65 * (1 - u)))
				_rings(e, u, 3, 155)
				_motes(e, u, 48, 220)
			"broke":
				_rings(e, 1 - u, 1, 64)
				_bagua(e.pos, 56.0 * (1.0 - u * 0.4), -u * 2.2, Color(0.95, 0.22, 0.18), 0.55 * (1.0 - u))
				_blob(e.pos - Vector2(0, 18), 44.0 * (1.0 - u), Color(0.92, 0.20, 0.22, 0.65 * (1.0 - u)))
				for i in 18:
					var a: float = i * TAU / 18 + e.seed
					var far := 64 * sqrt(u) + hash(i + e.seed) % 22
					var p: Vector2 = e.pos + Vector2(cos(a), sin(a) * 0.5) * far - Vector2(0, 24 + 30 * u - 70 * u * u)
					var col := Color(0.95, 0.24, 0.18, 1 - u) if i % 3 else Color(0.72, 0.24, 0.85, (1 - u) * 0.85)
					draw_line(p, p + Vector2(cos(a), sin(a) * 0.5) * 10, col, 2.6, true)
			"strike": _bolt(e, u)
			"dawn": _lotus(e, u)
			"ascend":
				_bagua(e.pos, 72.0 + 46.0 * sin(u * PI), u * 2.6, e.color, 0.72 * (1.0 - u * u))
				_bagua(e.pos, 42.0 + 26.0 * sin(u * PI), -u * 3.2, Color(1, 0.98, 0.88), 0.58 * (1.0 - u * u))
				_column(e.pos, 64 * _bell(u, 0.3), 1300, Color(e.color, 0.52 * (1 - u * u)))
				_column(e.pos, 22 * _bell(u, 0.3), 1300, Color(1, 1, 1, 0.78 * (1 - u * u)))
				_rings(e, fmod(u * 3, 1.0), 2, 195)
				_motes(e, fmod(u * 2, 1.0), 44, 340)
				# Celestial gate halo opening high above the ascending cultivator
				var gate: Vector2 = e.pos - Vector2(0, 260.0)
				var ga := sin(clampf(u, 0.0, 1.0) * PI)
				_bagua(gate, 96.0 * (0.65 + 0.35 * ga), -u * 1.8, Color(1.0, 0.94, 0.74), 0.55 * ga)
				for k in 12:
					var ang := k * TAU / 12.0 + u * 0.9
					var ray := Vector2(cos(ang), sin(ang) * 0.45)
					draw_line(gate + ray * (26.0 * ga), gate + ray * (108.0 * ga), Color(e.color, 0.32 * ga), 2.2, true)
				var y := pow(u, 1.8) * 720
				var orb: Vector2 = e.pos - Vector2(0, 40 + y)
				_blob(orb, 34 * (1 - u * 0.55), Color(1, 1, 0.9, 1 - u))
				_star(orb, 16.0 * (1.0 - u * 0.4), Color(1, 1, 0.95, 0.9 * (1.0 - u)))

## Revolving isometric Daoist eight-trigram seal ring (八卦灵阵).
func _bagua(at: Vector2, rad: float, rot: float, c: Color, alpha: float) -> void:
	if alpha <= 0.01 or rad <= 2.0: return
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 33:
		var ang := rot + i * TAU / 32.0
		var d := Vector2(cos(ang), sin(ang) * 0.5)
		outer.append(at + d * rad)
		inner.append(at + d * (rad * 0.76))
	draw_polyline(outer, Color(c, alpha * 0.92), 2.0, true)
	draw_polyline(inner, Color(c, alpha * 0.65), 1.3, true)
	for k in 8:
		var ang := rot + k * TAU / 8.0
		var d := Vector2(cos(ang), sin(ang) * 0.5)
		draw_line(at + d * (rad * 0.76), at + d * rad, Color(c, alpha * 0.72), 1.5, true)
		var tang := Vector2(-sin(ang), cos(ang) * 0.5) * (rad * 0.14)
		var mid := at + d * (rad * 0.88)
		draw_line(mid - tang, mid + tang, Color(c.lightened(0.35), alpha * 0.78), 1.4, true)

## Luminous 4-point spiritual star glint.
func _star(at: Vector2, r: float, c: Color) -> void:
	draw_line(at - Vector2(r, 0), at + Vector2(r, 0), c, 1.6, true)
	draw_line(at - Vector2(0, r * 1.25), at + Vector2(0, r * 1.25), c, 1.6, true)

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
		_star(p, 5.5, Color(1, 1, 0.95, a * 0.85))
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
		var ma := (1 - v) * (1 - u) * 1.3
		_blob(p, 3.0 + h % 3, Color(e.color, ma))
		if i % 4 == 0:
			_star(p, 3.8 + float(h % 3), Color(1, 0.98, 0.9, ma * 0.75))

func _bolt(e: Dictionary, u: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = e.seed + int(e.age * 14)
	var a := clampf(1.3 - u * 1.6, 0, 1)
	var top: Vector2 = e.pos + Vector2(rng.randf_range(-60, 60), -430)
	var pts := PackedVector2Array([top])
	for i in range(1, 11):
		var p := top.lerp(e.pos, i / 11.0) + Vector2(rng.randf_range(-20, 20), rng.randf_range(-8, 8))
		pts.append(p)
		if rng.randf() < 0.52:
			var q := p
			for k in 3:
				var to := q + Vector2(rng.randf_range(-36, 36), rng.randf_range(12, 34))
				draw_line(q, to, Color(0.62, 0.52, 1.0, a * 0.42), 4.2 - k * 1.0, true)
				draw_line(q, to, Color(0.84, 0.92, 1.0, a * 0.78), 1.8 - k * 0.4, true)
				q = to
	pts.append(e.pos)
	draw_polyline(pts, Color(0.54, 0.36, 1.0, a * 0.32), 24.0, true)
	draw_polyline(pts, Color(0.55, 0.72, 1.0, a * 0.58), 12.0, true)
	draw_polyline(pts, Color(1, 1, 1, a), 3.8, true)
	_blob(e.pos, 96 * (1 - u * 0.5), Color(0.72, 0.80, 1.0, a))
	_bagua(e.pos, 42.0 + 48.0 * sqrt(u), -u * 3.0, Color(0.75, 0.66, 1.0), a * 0.70)
	_rings(e, u, 2, 155)
	for i in 16:
		var g: float = i * TAU / 16 + e.seed
		var p: Vector2 = e.pos + Vector2(cos(g) * 98 * sqrt(u), sin(g) * 46 * sqrt(u) - 70 * u + 130 * u * u)
		_blob(p, 4.2, Color(1, 0.88, 0.55, 1 - u))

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
	# Revolving thunder-seal vortex ring & crackling sheet lightning inside the storm eye
	_bagua(c, 58.0 + sin(_t * 4.0) * 4.0, _t * (0.8 + wave * 0.15), Color(0.68, 0.56, 1.0), minf(0.38 + 0.04 * wave, 0.85))
	for k in 3:
		var phase := fposmod(_t * 2.4 + k * 0.37, 1.0)
		if phase < 0.22:
			var ang := float(int(_t * 6.0) * 19 + k * 71) * 0.73
			var p0 := c + Vector2(cos(ang) * 24.0, sin(ang) * 9.0)
			var p1 := c + Vector2(cos(ang + 0.8) * 96.0, sin(ang + 0.8) * 32.0)
			var mid := p0.lerp(p1, 0.5) + Vector2(sin(ang * 3.0) * 14.0, cos(ang * 2.0) * 8.0)
			draw_polyline(PackedVector2Array([p0, mid, p1]), Color(0.84, 0.88, 1.0, 0.72 * (1.0 - phase / 0.22)), 2.0, true)
	_blob(c, 48 + sin(_t * 6) * 6, Color(0.75, 0.8, 1, minf(0.52 + wave * 0.05, 0.85)))
	_column(storm.pos, 18 + sin(_t * 4) * 4, 250, Color(0.5, 0.55, 1, 0.18))
