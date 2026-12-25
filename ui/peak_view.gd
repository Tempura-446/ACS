class_name PeakView
extends Control
## The daughter house as it looks from the path: its land, its roofs, and whoever is out in the yard.

const SIZE := Vector2(380, 196)
const LAND := {"vale": [Color("7fae62"), Color("5d8b4c")], "vein": [Color("7f9a86"), Color("5a7568")], "village": [Color("a3a85a"), Color("7d8443")], "shrine": [Color("8fae5e"), Color("688a46")]}
const TRADE := {"field": "garden", "vein": "forge", "books": "library", "watch": "tower"}
var g: Dictionary

static func make(game: Dictionary) -> PeakView:
	var v := PeakView.new()
	v.g = game
	v.custom_minimum_size = SIZE
	v.clip_contents = true
	v.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

var _tick := 0.0
func _process(dt: float) -> void:
	_tick -= dt
	if _tick > 0 or not is_visible_in_tree(): return
	_tick = 0.1
	queue_redraw()

func _draw() -> void:
	if g.peak.is_empty(): return
	var s := Region.site(g, g.peak.site)
	var k := size.x / SIZE.x
	draw_set_transform(Vector2.ZERO, 0, Vector2(k, 1))
	var season: String = Cultivation.season(g)[0]
	draw_texture(Studio.me.paint("peak%d/%s" % [s.id, season], Vector2i(SIZE), Vector2.ZERO, 1.0, func(ci: CanvasItem) -> void: _land(ci, s, season), false), Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	var mid := size.x / 2
	# The more people, the more roofs. What they live by stands on the right.
	var n: int = g.peak.people.size()
	if n >= 5: _house("dorm", Vector2(mid - 118, 140), 0.46)
	_house("hall", Vector2(mid - 28, 146), 0.6)
	_house(TRADE[g.peak.lean], Vector2(mid + 92, 158), 0.56)
	if n >= 7: _house("dorm", Vector2(mid - 100, 176), 0.5)
	var t := Time.get_ticks_msec() / 1000.0
	for i in 5:
		var u := fmod(t * 0.13 + i * 0.2, 1.0)
		draw_circle(Vector2(mid - 6 + sin(u * 5 + i) * 5 + u * 16, 78 - u * 54), 3 + u * 6, Color(0.93, 0.93, 0.9, 0.3 * (1 - u)))
	for i in mini(6, n):
		var d: Dictionary = g.peak.people[i]
		var tex := Studio.me.picture(d, "stand")
		var x: float = mid + [-6, 38, -62, 74, -96, 118][i] + sin(t * 0.25 + i * 2.1) * 10
		var y: float = [186, 180, 188, 190, 184, 186][i]
		draw_texture(tex, Vector2(x - 48, y - 72))
	var h := Brain.hour(g)
	var dark := clampf(1.0 - smoothstep(4.5, 7.0, h) + smoothstep(18.5, 21.5, h), 0, 1)
	if dark > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.07, 0.22, dark * 0.5))
	draw_rect(Rect2(Vector2.ZERO, size), Look.GOLD.darkened(0.3), false, 2)

func _house(type: String, foot: Vector2, k: float) -> void:
	var r := {"type": type, "mat": "timber", "done": true, "growth": 0.8, "x": 0, "y": 0}
	var tex := Studio.me.inside(r) if type in Data.OPEN_AIR else Studio.me.outside(r)
	var px := tex.get_size() * k
	draw_texture_rect(tex, Rect2(foot - Vector2(px.x / 2, px.y - 8), px), false)

func _land(ci: CanvasItem, s: Dictionary, season: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = s.id * 77 + 5
	var c: Array = LAND.get(s.kind, LAND.vale)
	var tint: Color = {"Autumn": Color("c8903a"), "Winter": Color("dfe8ea"), "Late summer": Color("c0a84a")}.get(season, Color("7fae62"))
	var much := {"Autumn": 0.35, "Winter": 0.6, "Late summer": 0.2}.get(season, 0.0) as float
	for i in 14: ci.draw_rect(Rect2(0, i * 8, SIZE.x, 8), Color("6fa3c0").lerp(Color("f0dfb8"), i / 13.0))
	for layer in 3:
		var pts := PackedVector2Array([Vector2(-4, 130)])
		var x := -4.0
		while x < SIZE.x + 30:
			pts.append(Vector2(x, 74 + layer * 16 - rng.randf_range(6, 50 - layer * 13)))
			x += rng.randf_range(16, 38)
			pts.append(Vector2(x, 84 + layer * 14 + rng.randf_range(-8, 4)))
			x += rng.randf_range(10, 24)
		pts.append(Vector2(SIZE.x + 40, 130))
		ci.draw_colored_polygon(pts, Color("8ba5ae").lerp(c[1], layer * 0.42).lerp(tint, much * 0.5))
	ci.draw_rect(Rect2(0, 108, SIZE.x, 90), c[0].lerp(tint, much))
	for i in 46: Art.oval(ci, Vector2(rng.randf() * SIZE.x, 112 + rng.randf() * 84), Vector2(rng.randf_range(8, 30), rng.randf_range(2, 6)), Color(c[1].lerp(tint, much * 0.6), 0.4))
	Art.poly(ci, [Vector2(168, 196), Vector2(180, 150), Vector2(196, 150), Vector2(232, 196)], Color("c9b184"))
	if s.kind == "vein": for p: Array in [[24, 150, 26], [36, 156, 18], [356, 136, 24]]: Art.poly(ci, [Vector2(p[0] - 6, p[1]), Vector2(p[0] - 3, p[1] - p[2]), Vector2(p[0] + 5, p[1] - p[2] * 0.6), Vector2(p[0] + 7, p[1])], Color("62cfc6"), Color("1c1210"), 1.4)
	for i in 15:
		var p := Vector2(rng.randf() * SIZE.x, rng.randf_range(108, 124))
		var k := rng.randf_range(0.8, 1.5)
		Art.poly(ci, [p + Vector2(-8, 0) * k, p + Vector2(0, -24) * k, p + Vector2(8, 0) * k], c[1].darkened(rng.randf_range(0.15, 0.35)).lerp(tint, much * 0.7), Color("16210f"), 1.2)
