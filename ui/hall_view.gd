class_name HallView
extends Control
## The altar of the ancestral hall (祖师堂): spirit tablets on carved lacquer steps, newest in front,
## each lit by its peace, framed by pleated silk drapes, gilded lintel beam, tallow candlesticks,
## and a central bronze tripod incense burner. Touch a tablet to select it.
## A picture in art/pictures/hall/altar.png takes the place of the painted room behind them.

signal picked(id: int)

const W := 388.0
const H := 236.0
const ROWS := [[5, 96.0, 0.86], [6, 158.0, 0.94], [5, 224.0, 1.06]]  ## how many, where they stand, how large. Back to front
var tablets: Array = []
var chosen := -1
var lit := true  ## whether there is a hall at all
var h_now := 0  ## the game's own time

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
			out.push_front([row[k], Vector2(W / 2.0 + side * 54.0 * ROWS[i][2] + shift, ROWS[i][1]), ROWS[i][2]])
	return out

func _process(_dt: float) -> void:
	if is_visible_in_tree():
		queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var best := []
	for s: Array in spots():
		var r := Rect2(s[1] + Vector2(-22, -66) * s[2], Vector2(44, 70) * s[2])
		if r.has_point(e.position):
			best = s
	if best:
		picked.emit(best[0].id)

func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var made := Pictures.find("hall/altar", Vector2i(388, 236))
	if made:
		draw_texture_rect(made, Rect2(0, 0, W, H), false)
	else:
		_room(t)
	for s: Array in spots():
		_tablet(s[0], s[1], s[2], t)
	if not lit:
		draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.03, 0.06, 0.52))
	draw_rect(Rect2(0, 0, W, H), Color(Look.LINE, 0.75), false, 2.0)

func _room(t: float) -> void:
	# Deep warm lacquer shrine sanctuary backdrop with subtle candlelit center radiance.
	draw_rect(Rect2(0, 0, W, H), Color("19100e"))
	for i in 12:
		var u := float(i) / 11.0
		draw_rect(Rect2(0, 14.0 + u * 165.0, W, 16.0), Color("361d17").lerp(Color("160e0d"), u))
	if lit:
		for k in 5:
			draw_circle(Vector2(W * 0.5, 118.0), 130.0 - float(k) * 20.0, Color(1.0, 0.74, 0.36, 0.022), true, -1, true)
	# Subtle painted golden cloud-scroll tapestry panel behind the altar center.
	draw_rect(Rect2(54.0, 18.0, W - 108.0, 86.0), Color("261412"))
	draw_rect(Rect2(58.0, 22.0, W - 116.0, 78.0), Color(Look.GOLD, 0.16), false, 1.0)
	# Pleated vermilion silk brocade drapes flanking both sides with antique gold tassel tie-backs.
	for side: float in [0.0, 1.0]:
		for k in 6:
			var x := float(k) * 7.5 if side == 0.0 else W - 7.5 - float(k) * 7.5
			var h_drop := 172.0 - float(k) * 18.0
			var drape_col := Color("8c271f").darkened(0.14 * float(k % 2) + float(k) * 0.04)
			draw_rect(Rect2(x, 14.0, 7.5, h_drop), drape_col)
			draw_line(Vector2(x + (7.0 if side == 0.0 else 0.5), 14.0), Vector2(x + (7.0 if side == 0.0 else 0.5), 14.0 + h_drop), Color("521410", 0.55), 1.0)
		var tie_x := 30.0 if side == 0.0 else W - 30.0
		draw_line(Vector2(tie_x - 16.0, 96.0), Vector2(tie_x + 16.0, 102.0), Look.GOLD, 2.0, true)
		draw_circle(Vector2(tie_x, 99.0), 3.0, Look.GOLD, true, -1, true)
		draw_line(Vector2(tie_x, 102.0), Vector2(tie_x, 114.0), Color("d9a648"), 1.6, true)
	# Carved dark-rosewood upper lintel beam with gold key-fret trim.
	draw_rect(Rect2(0, 0, W, 16.0), Color("4f2918"))
	draw_rect(Rect2(0, 12.0, W, 3.0), Color("703c22"))
	draw_line(Vector2(0, 15.5), Vector2(W, 15.5), Color(Look.GOLD, 0.72), 1.4)
	for gx: float in [24.0, W * 0.5, W - 24.0]:
		draw_circle(Vector2(gx, 8.0), 3.0, Color(Look.GOLD, 0.65), true, -1, true)
	# Three carved lacquer altar tiers with beveled sandalwood tops & gold fillet lines.
	for r: Array in ROWS:
		var y: float = r[1]
		var sc: float = r[2]
		var half: float = 172.0 * sc if sc < 1.0 else W * 0.5
		draw_rect(Rect2(W * 0.5 - half, y - 4.0, half * 2.0, 7.0), Color("8c5c36").lightened(0.08 * sc))
		draw_rect(Rect2(W * 0.5 - half, y + 3.0, half * 2.0, 32.0), Color("452417").lightened(0.06 * sc))
		draw_line(Vector2(W * 0.5 - half, y - 4.0), Vector2(W * 0.5 + half, y - 4.0), Color(Look.GOLD, 0.45), 1.2)
		draw_line(Vector2(W * 0.5 - half, y + 3.0), Vector2(W * 0.5 + half, y + 3.0), Look.INK, 1.1)
	if not lit:
		return
	# Flanking bronze candlesticks with flickering tallow candles and soft warm halos.
	for x: float in [20.0, W - 20.0]:
		var f := 0.9 + 0.1 * sin(t * 6.8 + x)
		for k in 6:
			draw_circle(Vector2(x, 174.0), 46.0 - float(k) * 7.0, Color(1.0, 0.72, 0.30, 0.032 * f), true, -1, true)
		# Bronze stand base & drip dish at candle foot
		draw_rect(Rect2(x - 7.0, 214.0, 14.0, 6.0), Color("695436"))
		draw_rect(Rect2(x - 5.5, 211.4, 11.0, 2.6), Color("876c45"))
		# Ivory tallow candle with wax drip
		draw_rect(Rect2(x - 3.2, 184.0, 6.4, 27.6), Color("dfd2b4"))
		draw_line(Vector2(x - 1.5, 185.0), Vector2(x - 1.5, 198.0), Color("f5ebd4"), 1.3)
		# Layered flickering flame
		draw_circle(Vector2(x, 178.0), 4.4, Color("ff9e38"), true, -1, true)
		draw_circle(Vector2(x, 175.0 - f * 2.0), 2.5, Color("fff2b8"), true, -1, true)

func _tablet(s: Dictionary, foot: Vector2, k: float, t: float) -> void:
	var peace: float = float(s.peace) / 100.0
	var gone: bool = not (s.state in ["rest", "master"])
	var w := 32.0 * k
	var h := 56.0 * k
	var r := Rect2(foot + Vector2(-w * 0.5, -h - 6.0 * k), Vector2(w, h))
	if peace > 0.3 and not gone:
		for i in 5:
			draw_circle(r.get_center(), (20.0 + float(i) * 7.0) * k, Color(1.0, 0.84, 0.45, 0.038 * peace), true, -1, true)
	var wood := Color("592d1d").lerp(Color("7d3a22"), peace)
	# Sculpted two-step lotus pedestal base
	draw_rect(Rect2(foot + Vector2(-w * 0.72, -3.5 * k), Vector2(w * 1.44, 5.5 * k)), wood.darkened(0.32))
	draw_rect(Rect2(foot + Vector2(-w * 0.58, -7.0 * k), Vector2(w * 1.16, 4.0 * k)), wood.darkened(0.16))
	# Rosewood tablet body & rounded cloud-crown top
	draw_rect(r, wood.darkened(0.08))
	draw_circle(r.position + Vector2(w * 0.5, 1.0), w * 0.5, wood.darkened(0.08), true, -1, true)
	draw_arc(r.position + Vector2(w * 0.5, 1.0), w * 0.5, PI, TAU, 16, Color(Look.GOLD, 0.30 + peace * 0.45), 1.1, true)
	# Inner gilded ivory calligraphy face
	var face := r.grow_individual(-5.0 * k, -1.0 * k, -5.0 * k, -5.0 * k)
	draw_rect(face, Color("e8d29e").darkened(0.45 - peace * 0.4) if not gone else Color("6b5944"))
	draw_rect(r.grow(-2.0 * k), Color(Look.GOLD, 0.28 + peace * 0.52), false, 1.0)
	if s.id == chosen:
		draw_rect(r.grow(4.0), Look.GOLD, false, 2.2)
		draw_circle(r.position + Vector2(w * 0.5, -w * 0.5 - 3.0), 2.4, Look.GOLD, true, -1, true)
	var font := get_theme_default_font()
	var han: String = Zh.of(s.name) if Zh.on else "灵位"
	han = han.replace(" ", "").left(4)
	var px := int((13 if han.length() < 4 else 11) * k)
	var top := r.position.y + (h - float(han.length()) * float(px + 1)) * 0.5 + float(px) * 0.88 - 1.0
	for i in han.length():
		var x := font.get_string_size(han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(font, Vector2(foot.x - x * 0.5, top + float(i) * float(px + 1)), han[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("38180e") if not gone else Color("2a201a"))
	# Incense stick & curling smoke for ancestors honoured today.
	if lit and s.fed > 0 and h_now - s.fed < Data.DAY and not gone:
		var at := foot + Vector2(w * 0.5, -5.0)
		draw_line(at, at + Vector2(0, -16.0 * k), Color("b5653a"), 1.6, true)
		draw_circle(at + Vector2(0, -16.0 * k), 1.8, Color("ff8a4a"), true, -1, true)
		for i in 5:
			var u := fposmod(t * 0.35 + float(i) * 0.2 + float(s.id) * 0.13, 1.0)
			draw_circle(at + Vector2(sin(u * 6.0 + float(s.id)) * 4.0 * u, -16.0 * k - u * 34.0), 1.6 + u * 3.4, Color(0.92, 0.90, 0.84, 0.16 * (1.0 - u)), true, -1, true)

# --- what stands in the hall itself, seen from the yard ---

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	if w < 48.0 or d < 48.0:
		return
	var cx := w * 0.5
	var wood_dark := Color("4f2918")
	var wood_mid := Color("6e3d26")
	var gold := Color("e0b254")
	var crimson := Color("942c22")
	var bronze := Color("6c5838")

	# 1. Ceremonial deep-crimson sanctuary carpet with antique gold double trim (y = 14..d-8)
	House.quad(ci, House.p3(8.0, 14.0), House.p3(w - 8.0, 14.0), House.p3(w - 8.0, d - 8.0), House.p3(8.0, d - 8.0), Color("362220"), true)
	House.quad(ci, House.p3(cx - 18.0, 44.0), House.p3(cx + 18.0, 44.0), House.p3(cx + 18.0, d - 9.0), House.p3(cx - 18.0, d - 9.0), crimson.darkened(0.14), false)
	ci.draw_polyline(PackedVector2Array([
		House.p3(cx - 16.5, 45.0), House.p3(cx + 16.5, 45.0),
		House.p3(cx + 16.5, d - 10.0), House.p3(cx - 16.5, d - 10.0), House.p3(cx - 16.5, 45.0),
	]), gold.darkened(0.15), 1.0)

	# 2. Three-tier carved ancestral tablet altar (y = 20..42, top tablet z = 18.5 < 20.5 -> strictly clear of north cutaway wall!)
	var tiers := [
		[20.0, 7.5, 10.0, 5, 17.0],
		[27.5, 7.5, 7.0, 4, 15.0],
		[35.0, 7.5, 4.0, 5, 13.0],
	]
	for ti in 3:
		var tinfo: Array = tiers[ti]
		var ty: float = tinfo[0]
		var td: float = tinfo[1]
		var th: float = tinfo[2]
		var count: int = tinfo[3]
		var pad_x: float = tinfo[4]
		House.box(ci, pad_x, ty, 0.0, w - pad_x * 2.0, td, th, wood_mid.lightened(0.06 * float(ti)))
		ci.draw_line(House.p3(pad_x + 1.5, ty + td, th - 0.5), House.p3(w - pad_x - 1.5, ty + td, th - 0.5), gold.darkened(0.12), 0.9)
		for k in count:
			var tx := cx + (float(k) - float(count - 1) * 0.5) * 11.5
			var tab_col := Color("a8522d") if (k + ti) % 2 == 0 else Color("8c3e24")
			House.box(ci, tx - 3.0, ty + 2.2, th, 6.0, 2.2, 8.2, tab_col)
			ci.draw_line(House.p3(tx, ty + 4.5, th + 1.5), House.p3(tx, ty + 4.5, th + 6.8), Color("f0dca8"), 1.0)

	# 3. Carved sandalwood offering table with bronze tripod censer, 3 incense sticks & offering plates (y = 48..59)
	House.box(ci, cx - 18.0, 48.0, 0.0, 36.0, 11.0, 9.5, wood_dark)
	ci.draw_line(House.p3(cx - 16.0, 59.0, 6.0), House.p3(cx + 16.0, 59.0, 6.0), gold, 1.0)
	# Bronze tripod incense burner at table center
	House.box(ci, cx - 4.5, 50.5, 9.5, 9.0, 6.0, 4.2, bronze)
	House.disc(ci, cx, 53.5, 13.8, 3.8, Color("d4a448"))
	for k in 3:
		var ix := cx - 2.2 + float(k) * 2.2
		House.rod(ci, Vector3(ix, 53.5, 14.0), Vector3(ix, 53.5, 22.0), Color("b8663a"), 1.1)
		ci.draw_circle(House.p3(ix, 53.5, 22.4), 1.1, Color("ff9e42"))
	# Twin offering bowls flanking the censer
	for ox: float in [cx - 12.0, cx + 12.0]:
		var op := House.p3(ox, 53.5, 10.4)
		Art.oval(ci, op + Vector2(0, 0.6), Vector2(3.8, 2.2), House.O)
		Art.oval(ci, op, Vector2(3.2, 1.8), Color("d9c598"))
		ci.draw_circle(op + Vector2(0, -0.8), 1.4, Color("d45032"))

	# 4. Flanking tall standing temple candlesticks (x = 21 & w - 21, z_glow_top = 19.4 < 21 -> strictly clear of ww)
	for lx: float in [21.0, w - 21.0]:
		var ly := 53.0
		Art.oval(ci, House.p3(lx, ly, 0.1), Vector2(10.0, 5.4), Color(1.0, 0.80, 0.36, 0.16))
		House.box(ci, lx - 3.0, ly - 3.0, 0.0, 6.0, 6.0, 4.0, bronze)
		House.box(ci, lx - 1.8, ly - 1.8, 4.0, 3.6, 3.6, 9.5, Color("dfd2b4"))
		var fl := House.p3(lx, ly, 15.2)
		ci.draw_circle(fl, 4.2, Color("ff9e38", 0.32))
		ci.draw_circle(fl, 2.0, Color("ffe894"))

	# 5. Twin embroidered crimson-and-gold kneeling cushions (拜垫) before the offering table (y = 70..81)
	for kx: float in [cx - 16.0, cx + 16.0]:
		House.box(ci, kx - 7.0, 70.0, 0.0, 14.0, 11.0, 2.6, crimson)
		House.quad(ci, House.p3(kx - 5.2, 71.5, 2.7), House.p3(kx + 5.2, 71.5, 2.7), House.p3(kx + 5.2, 79.5, 2.7), House.p3(kx - 5.2, 79.5, 2.7), gold.darkened(0.08), false)
