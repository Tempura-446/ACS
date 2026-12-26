class_name HallView
extends Control
## The altar of the ancestral hall: tablets on their steps, newest in front, each lit by how much peace it has. Touch one
## to choose it. A picture in art/pictures/hall/altar.png takes the place of the painted room behind them.

signal picked(id: int)

const W := 388.0
const H := 236.0
const ROWS := [[5, 96.0, 0.86], [6, 158.0, 0.94], [5, 224.0, 1.06]]  ## how many, where they stand, how large. Back to front
var tablets: Array = []
var chosen := -1
var lit := true  ## whether there is a hall at all

static func make(them: Array, id: int, open: bool) -> HallView:
	var v := HallView.new()
	v.tablets = them.slice(-16)
	v.chosen = id
	v.lit = open
	v.clip_contents = true
	v.custom_minimum_size = Vector2(W, H)
	v.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	return v

## Where each tablet stands: [tablet, foot, scale], in the order they are painted.
func spots() -> Array:
	var out := []
	var rest := tablets.duplicate()
	rest.reverse()
	for i: int in [2, 1, 0]:
		var row: Array = rest.slice(0, ROWS[i][0])
		rest = rest.slice(ROWS[i][0])
		for k in row.size():
			var side := (k + 1) / 2 * (1 if k % 2 else -1)
			var shift: float = 0.0 if row.size() % 2 else -27.0 * ROWS[i][2]
			out.push_front([row[k], Vector2(W / 2 + side * 54.0 * ROWS[i][2] + shift, ROWS[i][1]), ROWS[i][2]])
	return out

func _process(_dt: float) -> void: queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var best := []
	for s: Array in spots():
		var r := Rect2(s[1] + Vector2(-22, -66) * s[2], Vector2(44, 70) * s[2])
		if r.has_point(e.position): best = s
	if best: picked.emit(best[0].id)

func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var made := Pictures.find("hall/altar", Vector2i(388, 236))
	if made: draw_texture_rect(made, Rect2(0, 0, W, H), false)
	else: _room(t)
	for s: Array in spots(): _tablet(s[0], s[1], s[2], t)
	if not lit: draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.03, 0.06, 0.5))

func _room(t: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color("1c1210"))
	for i in 7: draw_rect(Rect2(0, 12 + i * 16, W, 16), Color("38201a").lerp(Color("1c1210"), i / 7.0))
	# A curtain at each side, and the beam between them.
	for side: float in [0.0, 1.0]:
		for k in 5:
			var x := k * 8.0 if side == 0.0 else W - 8 - k * 8.0
			draw_rect(Rect2(x, 0, 8, 150 - k * 16), Color("8f2c22").darkened(0.12 * (k % 2) + k * 0.05))
	draw_rect(Rect2(0, 0, W, 14), Color("5a3420"))
	draw_rect(Rect2(0, 13, W, 2), Color(Look.GOLD, 0.6))
	# Three steps.
	for r: Array in ROWS:
		var y: float = r[1]
		var half: float = 172.0 * r[2] if r[2] < 1.0 else W / 2
		draw_rect(Rect2(W / 2 - half, y - 3, half * 2, 6), Color("8a5a34").lightened(0.1 * r[2]))
		draw_rect(Rect2(W / 2 - half, y + 3, half * 2, 30), Color("4a2a1c").lightened(0.06 * r[2]))
		draw_line(Vector2(W / 2 - half, y - 3), Vector2(W / 2 + half, y - 3), Color(Look.GOLD, 0.35), 1)
	if not lit: return
	for x: float in [20.0, W - 20.0]:
		var f := 0.9 + 0.1 * sin(t * 7 + x)
		for k in 6: draw_circle(Vector2(x, 176), 46 - k * 7, Color(1.0, 0.7, 0.3, 0.028 * f), true, -1, true)
		draw_rect(Rect2(x - 3, 184, 6, 34), Color("d9cdb0"))
		draw_circle(Vector2(x, 178), 4.2, Color("ffb347"), true, -1, true)
		draw_circle(Vector2(x, 175 - f * 2), 2.6, Color("fff0b0"), true, -1, true)

func _tablet(s: Dictionary, foot: Vector2, k: float, t: float) -> void:
	var peace: float = s.peace / 100.0
	var gone: bool = not s.state in ["rest", "master"]
	var w := 32.0 * k
	var h := 56.0 * k
	var r := Rect2(foot + Vector2(-w / 2, -h - 6 * k), Vector2(w, h))
	if peace > 0.3 and not gone: for i in 5: draw_circle(r.get_center(), (22 + i * 7) * k, Color(1.0, 0.82, 0.45, 0.035 * peace), true, -1, true)
	var wood := Color("5b2f1f").lerp(Color("7c3a22"), peace)
	draw_rect(Rect2(foot + Vector2(-w * 0.68, -6 * k), Vector2(w * 1.36, 7 * k)), wood.darkened(0.25))
	draw_rect(r, wood.darkened(0.1))
	draw_circle(r.position + Vector2(w / 2, 1), w / 2, wood.darkened(0.1), true, -1, true)
	draw_rect(r.grow_individual(-5 * k, -1 * k, -5 * k, -5 * k), Color("e6cf9a").darkened(0.45 - peace * 0.4) if not gone else Color("6d5a44"))
	draw_rect(r.grow(-2 * k), Color(Look.GOLD, 0.25 + peace * 0.5), false, 1)
	if s.id == chosen: draw_rect(r.grow(4), Look.GOLD, false, 2)
	var font := get_theme_default_font()
	var han: String = Zh.of(s.name) if Zh.on else "灵位"
	han = han.replace(" ", "").left(4)
	var px := int((13 if han.length() < 4 else 11) * k)
	var top := r.position.y + (h - han.length() * (px + 1)) / 2 + px * 0.88 - 1
	for i in han.length():
		var x := font.get_string_size(han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(font, Vector2(foot.x - x / 2, top + i * (px + 1)), han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("3a1a10") if not gone else Color("2a201a"))
	# A stick of incense for whoever has been fed today.
	if lit and s.fed > 0 and h_now - s.fed < Data.DAY and not gone:
		var at := foot + Vector2(w * 0.5, -5)
		draw_line(at, at + Vector2(0, -16 * k), Color("b5653a"), 1.6, true)
		draw_circle(at + Vector2(0, -16 * k), 1.8, Color("ff8a4a"), true, -1, true)
		for i in 5:
			var u := fposmod(t * 0.35 + i * 0.2 + s.id * 0.13, 1.0)
			draw_circle(at + Vector2(sin(u * 6 + s.id) * 4 * u, -16 * k - u * 34), 1.6 + u * 3.4, Color(0.9, 0.88, 0.84, 0.16 * (1 - u)), true, -1, true)

var h_now := 0  ## the game's own time

# --- what stands in the hall itself, seen from the yard ---

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	var wood := Color("6b3b26")
	for i in 3: House.box(ci, 12, 5 + i * 9, 0, w - 24, 9, 22 - i * 7, wood.lightened(0.05 * i))
	for i in 3:
		var n := 5 - i % 2
		for k in n: House.box(ci, w / 2 + (k - (n - 1) / 2.0) * 13 - 3.5, 8 + i * 9, 22 - i * 7, 7, 2.5, 13, Color("a5532f") if (k + i) % 3 else Color("8a3e26"))
	House.box(ci, w / 2 - 15, d / 2 + 2, 0, 30, 12, 12, wood.lightened(0.1))
	House.disc(ci, w / 2, d / 2 + 8, 16, 5.5, Color("c79a46"))
	for k in 3: House.rod(ci, Vector3(w / 2 - 3 + k * 3, d / 2 + 8, 16), Vector3(w / 2 - 3 + k * 3, d / 2 + 8, 28), Color("b5653a"), 1.2)
	for x: float in [14.0, w - 14.0]:
		House.box(ci, x - 2.5, d / 2 + 4, 0, 5, 5, 17, Color("d9cdb0"))
		ci.draw_circle(House.p3(x, d / 2 + 6.5, 21), 3, Color("ffcf6a"))
	for x: float in [w / 2 - 17, w / 2 + 5]: House.box(ci, x, d - 22, 0, 13, 11, 3, Color("a2452f"))
