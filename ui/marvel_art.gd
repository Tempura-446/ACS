class_name MarvelArt
## The great works 奇观: five iconic sect landmarks raised in three stages.
## A picture under art/pictures/buildings/ with the usual name takes their place:
## bell, lamps, swordwall (and -g2, -g3) for what stands up, and mirror-inside, seasons-inside (and -g2, -g3) for what lies flat.
## Units are the game's own pixels, 32 to a tile, with the top corner of the plot at 0, 0. See House.

const STONE := Color("9b9484")
const PALE := Color("cfc8b4")
const RED := Color("8e2f22")
const TILE := Color("3f7f74")
const GOLD := Color("e6bf64")
const WOOD := Color("6e4428")

const SLATE := Color("6c7977")
const PLASTER := Color("e5dec9")
const BRONZE := Color("7d6234")
const BRONZE_HI := Color("cca156")
const VERDIGRIS := Color("4f7e72")

# --- shared architectural helpers ---

## Carved Sumi stone pedestal (须弥座) with optional white-jade balustrade and front stairs with cheek-walls.
static func _plinth(ci: CanvasItem, w: float, d: float, n: int, rail := false) -> float:
	var tiers := maxi(1, n)
	for i in tiers:
		var m := 6.0 + i * 6.0
		var z0 := i * 5.5
		var col := STONE.lightened(0.05 * i)
		# Lower base and slightly brighter overhanging cornice lip.
		House.box(ci, m, m, z0, w - m * 2.0, d - m * 2.0, 4.0, col.darkened(0.08))
		House.box(ci, m - 0.8, m - 0.8, z0 + 4.0, w - (m - 0.8) * 2.0, d - (m - 0.8) * 2.0, 1.5, col.lightened(0.12))
		# Subtle carved ashlar seam marks on the south face.
		var span := w - m * 2.0
		var segs := maxi(3, int(span / 16.0))
		for s in range(1, segs):
			var sx := m + span * (float(s) / float(segs))
			ci.draw_line(House.p3(sx, d - m, z0 + 0.5), House.p3(sx, d - m, z0 + 3.8), col.darkened(0.32), 0.7)
	var top_z := tiers * 5.5
	var sw := 20.0
	var sx0 := w * 0.5 - sw * 0.5
	var steps := tiers * 2 + 1
	var run := 3.2
	var stair_y0 := d - 6.0 - (tiers - 1) * 5.5
	var cheek_front := stair_y0 + steps * run
	# Draw strictly back-to-front: balustrade -> west cheek-wall -> stairs (top to bottom) -> east cheek-wall.
	if rail:
		var rm := 6.0 + (tiers - 1) * 6.0 + 1.8
		_balustrade_x(ci, rm, sx0 - 3.5, d - rm, top_z, 5.5)
		_balustrade_x(ci, sx0 + sw + 3.5, w - rm, d - rm, top_z, 5.5)
		_balustrade_y(ci, w - rm, rm, d - rm, top_z, 5.5)
	# West cheek-wall (drawn behind stairs).
	House.box(ci, sx0 - 2.6, stair_y0, 0.0, 2.6, cheek_front - stair_y0, top_z * 0.58 + 2.0, PALE.darkened(0.08))
	var drum_w := House.p3(sx0 - 1.3, cheek_front - 0.5, 3.2)
	ci.draw_circle(drum_w, 2.4, House.O)
	ci.draw_circle(drum_w, 1.6, PALE.lightened(0.08))
	# Ceremonial front stair steps back-to-front (highest rear step first, lowest front step last).
	for k in range(steps - 1, -1, -1):
		var frac := float(k + 1) / float(steps)
		var step_y := stair_y0 + (steps - 1 - k) * run
		var step_h := top_z * frac
		House.box(ci, sx0, step_y, 0.0, sw, run + 0.4, step_h, PALE.darkened(0.05 * (steps - 1 - k)))
	# East cheek-wall (drawn in front of stairs).
	House.box(ci, sx0 + sw, stair_y0, 0.0, 2.6, cheek_front - stair_y0, top_z * 0.58 + 2.0, PALE.darkened(0.08))
	var drum_e := House.p3(sx0 + sw + 1.3, cheek_front - 0.5, 3.2)
	ci.draw_circle(drum_e, 2.4, House.O)
	ci.draw_circle(drum_e, 1.6, PALE.lightened(0.08))
	return top_z

static func _balustrade_x(ci: CanvasItem, x0: float, x1: float, y: float, z: float, h: float) -> void:
	if x1 - x0 < 5.0: return
	House.quad(ci, House.p3(x0, y, z + 1.0), House.p3(x1, y, z + 1.0), House.p3(x1, y, z + h - 1.4), House.p3(x0, y, z + h - 1.4), PALE.darkened(0.06))
	House.rod(ci, Vector3(x0, y, z + h), Vector3(x1, y, z + h), PALE.lightened(0.1), 1.6)
	var posts := maxi(2, int((x1 - x0) / 11.0) + 1)
	for i in posts:
		var px := lerpf(x0, x1, float(i) / float(posts - 1))
		House.rod(ci, Vector3(px, y, z), Vector3(px, y, z + h + 1.8), PALE.lightened(0.05), 1.7)
		ci.draw_circle(House.p3(px, y, z + h + 2.2), 1.2, PALE.lightened(0.18))

static func _balustrade_y(ci: CanvasItem, x: float, y0: float, y1: float, z: float, h: float) -> void:
	if y1 - y0 < 5.0: return
	House.quad(ci, House.p3(x, y1, z + 1.0), House.p3(x, y0, z + 1.0), House.p3(x, y0, z + h - 1.4), House.p3(x, y1, z + h - 1.4), PALE.darkened(0.24))
	House.rod(ci, Vector3(x, y0, z + h), Vector3(x, y1, z + h), PALE.darkened(0.14), 1.6)
	var posts := maxi(2, int((y1 - y0) / 11.0) + 1)
	for i in posts:
		var py := lerpf(y0, y1, float(i) / float(posts - 1))
		House.rod(ci, Vector3(x, py, z), Vector3(x, py, z + h + 1.8), PALE.darkened(0.16), 1.7)
		ci.draw_circle(House.p3(x, py, z + h + 2.2), 1.1, PALE)

## Painted crimson & gilt timber corbel frieze (斗拱额枋) tucked beneath an eave.
static func _dougong(ci: CanvasItem, x: float, y: float, w: float, d: float, z: float, h := 3.8) -> void:
	House.quad(ci, House.p3(x, y + d, z), House.p3(x + w, y + d, z), House.p3(x + w, y + d, z + h), House.p3(x, y + d, z + h), RED.darkened(0.18))
	House.quad(ci, House.p3(x + w, y + d, z), House.p3(x + w, y, z), House.p3(x + w, y, z + h), House.p3(x + w, y + d, z + h), RED.darkened(0.42))
	var ns := maxi(3, int(w / 9.0))
	for i in ns:
		var bx := x + w * (float(i) + 0.5) / float(ns)
		ci.draw_line(House.p3(bx, y + d, z + 0.6), House.p3(bx, y + d, z + h - 0.5), GOLD, 1.5)
	var ne := maxi(3, int(d / 9.0))
	for i in ne:
		var by := y + d * (float(i) + 0.5) / float(ne)
		ci.draw_line(House.p3(x + w, by, z + 0.6), House.p3(x + w, by, z + h - 0.5), GOLD.darkened(0.22), 1.4)

## Ornate gilded spire finial (鎏金宝顶 / 相轮宝刹).
static func _spire(ci: CanvasItem, at: Vector2, k := 1.0, rings := 3) -> void:
	Art.poly(ci, [at + Vector2(-4.5, 0.5) * k, at + Vector2(-3.2, -3.0) * k, at + Vector2(3.2, -3.0) * k, at + Vector2(4.5, 0.5) * k], GOLD.darkened(0.22), House.O, 1.0)
	var mast_h := (8.5 + float(rings) * 1.75) * k
	ci.draw_line(at + Vector2(0, -2.0) * k, at + Vector2(0, -mast_h), House.O, 3.4 * k)
	ci.draw_line(at + Vector2(0, -2.0) * k, at + Vector2(0, -mast_h + 0.8), GOLD, 1.8 * k)
	for i in rings:
		var ry := (-4.0 - float(i) * 1.65) * k
		var rw := maxf(1.2 * k, (3.5 - float(i) * 0.34) * k)
		ci.draw_line(at + Vector2(-rw, ry), at + Vector2(rw, ry), House.O, 2.2 * k)
		ci.draw_line(at + Vector2(-rw + 0.4, ry), at + Vector2(rw - 0.4, ry), GOLD.lightened(0.14), 1.1 * k)
	var orb := at + Vector2(0, -mast_h + 1.0 * k)
	ci.draw_circle(orb, 3.0 * k, House.O)
	ci.draw_circle(orb, 2.1 * k, GOLD)
	ci.draw_circle(orb + Vector2(-0.6, -0.7) * k, 0.85 * k, Color("fff3c4"))

## Miniature hanging palace lantern tucked under tower or pavilion eaves.
static func _eave_lantern(ci: CanvasItem, at: Vector2, k := 1.0) -> void:
	ci.draw_line(at + Vector2(0, -3.5 * k), at, House.O, 1.1)
	Art.oval(ci, at + Vector2(0, 2.5 * k), Vector2(3.3, 3.8) * k, House.O)
	Art.oval(ci, at + Vector2(0, 2.5 * k), Vector2(2.5, 3.0) * k, Color("c73c26"))
	Art.oval(ci, at + Vector2(0, 2.5 * k), Vector2(1.4, 2.1) * k, Color("ffbe5c"))
	ci.draw_circle(at + Vector2(0, 2.4 * k), 0.9 * k, Color("fff4c2"))
	ci.draw_line(at + Vector2(0, 5.6 * k), at + Vector2(0, 8.2 * k), GOLD, 1.0)

## Bronze ceremonial incense censer (青铜鼎炉) standing at stair flanks or cliff terraces.
static func _censer(ci: CanvasItem, x: float, y: float, z := 0.0, k := 1.0, shadow := false) -> void:
	var p := House.p3(x, y, z)
	if shadow: Art.oval(ci, p + Vector2(0, 1.0) * k, Vector2(4.8, 2.2) * k, Color(0, 0, 0, 0.28))
	for lx: float in [-2.4, 0.0, 2.4]:
		ci.draw_line(p + Vector2(lx, 0.5) * k, p + Vector2(lx * 0.7, -3.5) * k, House.O, 2.1 * k)
		ci.draw_line(p + Vector2(lx, 0.4) * k, p + Vector2(lx * 0.7, -3.3) * k, BRONZE, 1.1 * k)
	Art.oval(ci, p + Vector2(0, -4.8) * k, Vector2(4.5, 3.1) * k, House.O)
	Art.oval(ci, p + Vector2(0, -4.8) * k, Vector2(3.6, 2.3) * k, BRONZE)
	Art.oval(ci, p + Vector2(-1.1, -5.2) * k, Vector2(1.5, 1.2) * k, BRONZE_HI)
	for sx: float in [-3.8, 3.8]:
		ci.draw_line(p + Vector2(sx, -5.5) * k, p + Vector2(sx * 1.15, -8.2) * k, House.O, 2.0 * k)
		ci.draw_line(p + Vector2(sx, -5.5) * k, p + Vector2(sx * 1.15, -8.0) * k, BRONZE_HI, 1.0 * k)
	Art.oval(ci, p + Vector2(0, -6.9) * k, Vector2(3.3, 1.2) * k, Color("c8c0ad"))
	ci.draw_circle(p + Vector2(0, -7.0) * k, 1.1 * k, Color("ff9d4a"))

## Carved palace stone courtyard lantern (石灯笼). Set `glow = false` when standing over transparent sky/ground.
static func _lamp(ci: CanvasItem, p: Vector2, z := 0.0, lit := true, glow := true) -> void:
	if lit and glow:
		var gp := House.p3(p.x, p.y, z)
		Art.oval(ci, gp, Vector2(10.5, 5.2), Color(1.0, 0.76, 0.36, 0.18))
		Art.oval(ci, gp, Vector2(6.5, 3.2), Color(1.0, 0.84, 0.48, 0.16))
	House.box(ci, p.x - 4.0, p.y - 4.0, z, 8.0, 8.0, 2.4, STONE.darkened(0.1))
	House.box(ci, p.x - 2.3, p.y - 2.3, z + 2.4, 4.6, 4.6, 7.2, STONE.lightened(0.04))
	House.box(ci, p.x - 4.2, p.y - 4.2, z + 9.6, 8.4, 8.4, 1.8, PALE.darkened(0.06))
	var win := Color("ffd678") if lit else Color("6b6559")
	House.box(ci, p.x - 3.6, p.y - 3.6, z + 11.4, 7.2, 7.2, 5.8, win)
	for c: Vector2 in [Vector2(-3.6, 3.6), Vector2(3.6, 3.6), Vector2(3.6, -3.6)]:
		House.rod(ci, Vector3(p.x + c.x, p.y + c.y, z + 11.4), Vector3(p.x + c.x, p.y + c.y, z + 17.2), STONE.darkened(0.12), 1.4)
	if lit:
		ci.draw_circle(House.p3(p.x, p.y + 3.6, z + 14.2), 1.9, Color("fff3c4"))
		ci.draw_circle(House.p3(p.x + 3.6, p.y, z + 14.2), 1.6, Color("ffe39e"))
	House.roof(ci, p.x - 4.2, p.y - 4.2, 8.4, 8.4, z + 17.2, 5.2, STONE.darkened(0.14), 2.4)

static func _posts(ci: CanvasItem, x: float, y: float, w: float, d: float, z: float, h: float, front: bool) -> void:
	var pts: Array = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)] if front else [Vector2(0, 0)]
	for item in pts:
		var p: Vector2 = item
		var px := x + p.x * w
		var py := y + p.y * d
		# Stone column plinth (柱础).
		House.disc(ci, px, py, z + 0.4, 2.6, PALE.darkened(0.12))
		House.rod(ci, Vector3(px, py, z + 0.6), Vector3(px, py, z + h), RED, 3.4)
		# Sunlit left lacquer highlight on column.
		ci.draw_line(House.p3(px, py, z + 1.5) + Vector2(-0.9, 0), House.p3(px, py, z + h - 1.5) + Vector2(-0.9, 0), RED.lightened(0.24), 0.9)
		# Gilded collar near top of pillar.
		ci.draw_line(House.p3(px, py, z + h - 3.2) + Vector2(-1.7, 0), House.p3(px, py, z + h - 3.2) + Vector2(1.7, 0), GOLD, 1.3)

# --- 1. Dawn Bell Tower 晨钟楼 ---

static func _bell(ci: CanvasItem, at: Vector2, k: float, grand := false) -> void:
	# Suspension Pulao dragon loop (蒲牢) hanging from upper beam.
	ci.draw_line(at + Vector2(0, -9.2) * k, at + Vector2(0, -16.0) * k, House.O, 3.0 * k)
	ci.draw_line(at + Vector2(0, -9.2) * k, at + Vector2(0, -15.4) * k, GOLD if grand else BRONZE_HI, 1.6 * k)
	Art.oval(ci, at + Vector2(0, -10.5) * k, Vector2(3.6, 2.2) * k, House.O)
	Art.oval(ci, at + Vector2(0, -10.5) * k, Vector2(2.6, 1.4) * k, GOLD if grand else BRONZE_HI)
	# Flared archaic bronze bell silhouette with scalloped lotus lip.
	var body: Array[Vector2] = [
		Vector2(-9.6, 9.6), Vector2(-8.4, 3.2), Vector2(-7.2, -3.5), Vector2(-4.8, -9.2),
		Vector2(4.8, -9.2), Vector2(7.2, -3.5), Vector2(8.4, 3.2), Vector2(9.6, 9.6),
		Vector2(5.2, 11.2), Vector2(0.0, 10.2), Vector2(-5.2, 11.2)
	]
	var base_col := BRONZE.lerp(VERDIGRIS, 0.22)
	Art.poly(ci, body.map(func(p: Vector2) -> Vector2: return at + p * k), base_col, House.O, 1.2)
	# Shaded dark bronze right cheek & sunlit warm brass highlight stripe on left.
	Art.poly(ci, [Vector2(1.8, -8.5), Vector2(4.5, -8.5), Vector2(6.6, -3.0), Vector2(8.6, 9.0), Vector2(4.2, 10.2), Vector2(2.4, -2.5)].map(func(p: Vector2) -> Vector2: return at + p * k), base_col.darkened(0.32))
	Art.poly(ci, [Vector2(-5.8, 9.2), Vector2(-4.9, -2.8), Vector2(-2.7, -8.4), Vector2(-0.4, -8.4), Vector2(-1.4, 9.4)].map(func(p: Vector2) -> Vector2: return at + p * k), GOLD if grand else BRONZE_HI)
	# Verdigris patina glow band & relief inscription rings (篆带).
	for y: float in [-4.2, 0.8, 5.4]:
		var hw := (5.8 + (y + 4.2) * 0.28)
		ci.draw_line(at + Vector2(-hw, y) * k, at + Vector2(hw, y) * k, Color("423118"), 1.3 * k)
		ci.draw_line(at + Vector2(-hw + 0.8, y - 0.7) * k, at + Vector2(hw - 0.8, y - 0.7) * k, GOLD if grand else VERDIGRIS.lightened(0.18), 0.8 * k)
	# Bronze boss studs (钟枚) across upper register.
	for row_y: float in [-6.5, -2.2]:
		for bx: float in [-4.2, -1.6, 1.2, 3.8]:
			ci.draw_circle(at + Vector2(bx, row_y) * k, 0.9 * k, GOLD if grand else BRONZE_HI)
	# Suspended wooden striking ram (撞木) hanging beside the bell mouth.
	var r0 := at + Vector2(8.2, 4.6) * k
	var r1 := at + Vector2(18.5, 1.4) * k
	ci.draw_line(r0 + Vector2(2.0, -0.6) * k, r0 + Vector2(2.0, -14.0) * k, House.O, 1.0)
	ci.draw_line(r1 + Vector2(-2.0, 0.6) * k, r1 + Vector2(-2.0, -12.0) * k, House.O, 1.0)
	ci.draw_line(r0, r1, House.O, 4.2 * k)
	ci.draw_line(r0, r1, WOOD.lightened(0.12), 2.5 * k)
	ci.draw_circle(r0, 2.0 * k, RED.lightened(0.12))

static func _tower(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var z := _plinth(ci, w, d, mini(2, n), n >= 2)
	var s := 40.0
	var x := (w - s) * 0.5
	# Flanking ceremonial bronze censers on Stage 3.
	if n >= 3:
		_censer(ci, w * 0.5 - 18.0, d - 3.5, 0.0, 0.9)
		_censer(ci, w * 0.5 + 18.0, d - 3.5, 0.0, 0.9)
	if n >= 2:
		# Monumental vermilion-plaster & stone arched gate storey (城台拱门).
		var gx := x - 7.0
		var gs := s + 14.0
		var gh := 25.0
		House.box(ci, gx, gx, z, gs, gs, gh, Color("9c4832"))
		# Corner dressed-stone quoins for masonry weight.
		for q in 4:
			var qz := z + 1.5 + float(q) * 5.8
			House.box(ci, gx - 0.5, gx + gs - 3.5, qz, 4.0, 4.0, 3.6, STONE.lightened(0.06))
			House.box(ci, gx + gs - 3.5, gx + gs - 3.5, qz, 4.0, 4.0, 3.6, STONE.darkened(0.06))
			House.box(ci, gx + gs - 3.5, gx - 0.5, qz, 4.0, 4.0, 3.6, STONE.darkened(0.18))
		# Recessed arched tunnel on south face with pale stone voussoir arch ring.
		var at_s := func(a: float, h: float) -> Vector2: return House.p3(gx + a, gx + gs, z + h)
		var c := gs * 0.5
		var arch_out: Array[Vector2] = [at_s.call(c - 11.0, 0.0), at_s.call(c - 11.0, 12.0), at_s.call(c - 6.6, 18.2), at_s.call(c, 19.8), at_s.call(c + 6.6, 18.2), at_s.call(c + 11.0, 12.0), at_s.call(c + 11.0, 0.0)]
		var arch_in: Array[Vector2] = [at_s.call(c - 8.6, 0.0), at_s.call(c - 8.6, 11.4), at_s.call(c - 4.8, 16.4), at_s.call(c, 17.6), at_s.call(c + 4.8, 16.4), at_s.call(c + 8.6, 11.4), at_s.call(c + 8.6, 0.0)]
		Art.poly(ci, arch_out, PALE.darkened(0.06), House.O, 1.0)
		Art.poly(ci, arch_in, Color("251511"), House.O, 1.1)
		# Inner depth floor hint inside the shadowed arch.
		Art.poly(ci, [at_s.call(c - 8.2, 0.2), at_s.call(c + 8.2, 0.2), at_s.call(c + 4.8, 3.8), at_s.call(c - 4.8, 3.8)], Color("3d2921"))
		# Decorative gilt-framed plaque above the archway (no text).
		var pq: Array[Vector2] = [at_s.call(c - 7.5, 20.2), at_s.call(c + 7.5, 20.2), at_s.call(c + 7.5, 23.8), at_s.call(c - 7.5, 23.8)]
		Art.poly(ci, pq, Color("261b18"), GOLD, 1.2)
		ci.draw_line(at_s.call(c - 4.0, 22.0), at_s.call(c + 4.0, 22.0), GOLD, 1.2)
		# Shaded east-face blind arch recess.
		var at_e := func(a: float, h: float) -> Vector2: return House.p3(gx + gs, gx + gs - a, z + h)
		Art.poly(ci, [at_e.call(c - 7.0, 1.0), at_e.call(c - 7.0, 11.0), at_e.call(c, 15.5), at_e.call(c + 7.0, 11.0), at_e.call(c + 7.0, 1.0)], Color("361d17"), House.O, 0.9)
		_dougong(ci, gx, gx, gs, gs, z + gh - 3.4, 3.4)
		z += gh
		House.roof(ci, gx, gx, gs, gs, z, 7.5, TILE, 6.5)
		z += 7.0
	# Open belfry storey — tall & airy so the archaic bronze Dawn Bell gleams proudly below the eaves!
	var belfry_h := 44.0 if n < 3 else 42.0
	House.quad(ci, House.p3(x, x, z), House.p3(x + s, x, z), House.p3(x + s, x + s, z), House.p3(x, x + s, z), PALE)
	# Back wooden railing behind bell.
	House.rod(ci, Vector3(x, x, z + 5.5), Vector3(x + s, x, z + 5.5), RED.darkened(0.2), 1.5)
	House.rod(ci, Vector3(x, x, z + 5.5), Vector3(x, x + s, z + 5.5), RED.darkened(0.2), 1.5)
	_posts(ci, x, x, s, s, z, belfry_h, false)
	# Heavy ridge beam carrying the Dawn Bell.
	House.rod(ci, Vector3(x, x + s * 0.5, z + belfry_h - 4.0), Vector3(x + s, x + s * 0.5, z + belfry_h - 4.0), WOOD, 2.6)
	# Draw the bronze bell centered cleanly in the open viewing bay!
	var bell_k := 1.12 if n == 1 else (1.22 if n == 2 else 1.32)
	_bell(ci, House.p3(x + s * 0.5, x + s * 0.5, z + 15.5), bell_k, n >= 3)
	_posts(ci, x, x, s, s, z, belfry_h, true)
	# Front balustrades kept low so they frame rather than block the bell.
	if n >= 2:
		_balustrade_x(ci, x + 2.0, x + s - 2.0, x + s, z, 4.8)
		_balustrade_y(ci, x + s, x + 2.0, x + s - 2.0, z, 4.8)
	else:
		House.rod(ci, Vector3(x + 2.0, x + s, z + 4.8), Vector3(x + s - 2.0, x + s, z + 4.8), RED, 1.8)
		House.rod(ci, Vector3(x + s, x + 2.0, z + 4.8), Vector3(x + s, x + s - 2.0, z + 4.8), RED.darkened(0.18), 1.8)
	_dougong(ci, x, x, s, s, z + belfry_h - 3.6, 3.6)
	z += belfry_h
	House.roof(ci, x, x, s, s, z, 18.0 if n < 3 else 10.5, TILE, 6.8)
	# Hanging belfry lanterns drawn AFTER roof so they dangle cleanly below the south eave on Stage 2-3.
	if n >= 2:
		_eave_lantern(ci, House.p3(x + s * 0.24, x + s + 5.8, z - 0.5), 0.84)
		_eave_lantern(ci, House.p3(x + s * 0.78, x + s + 5.8, z - 0.5), 0.84)
	if n < 3:
		_spire(ci, House.p3(w * 0.5, d * 0.5, z + 19.0), 0.88, 2)
	else:
		# Stage 3: gilded wind-chimes on lower flying eaves + clerestory drum + upper turquoise roof + imperial spire.
		for ep: Vector2 in [Vector2(x - 6.2, x + s + 6.2), Vector2(x + s + 6.2, x + s + 6.2), Vector2(x + s + 6.2, x - 6.2)]:
			var cp := House.p3(ep.x, ep.y, z + 4.8)
			ci.draw_line(cp, cp + Vector2(0, 5.2), House.O, 1.2)
			ci.draw_circle(cp + Vector2(0, 5.2), 1.4, GOLD)
		var ux := x + 6.5
		var us := s - 13.0
		z += 10.0
		House.box(ci, ux, ux, z, us, us, 6.8, RED.darkened(0.08))
		for i in 3:
			var lx := ux + us * (0.2 + 0.3 * i)
			ci.draw_line(House.p3(lx, ux + us, z + 1.0), House.p3(lx, ux + us, z + 5.8), GOLD, 1.3)
			var ly := ux + us * (0.2 + 0.3 * i)
			ci.draw_line(House.p3(ux + us, ly, z + 1.0), House.p3(ux + us, ly, z + 5.8), GOLD.darkened(0.22), 1.2)
		z += 6.8
		House.roof(ci, ux, ux, us, us, z, 15.5, TILE.lightened(0.07), 6.5)
		_spire(ci, House.p3(w * 0.5, d * 0.5, z + 16.5), 1.05, 4)

# --- 2. Pagoda of Ten Thousand Lamps 万灯塔 ---

static func _lamps(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var z := _plinth(ci, w, d, 2, n >= 2)
	# Flanking stone lanterns clear of the tier-0 plinth (glow=false over transparent outside() ground).
	if n >= 2:
		_lamp(ci, Vector2(w * 0.5 - 20.0, d - 1.2), 0.0, true, false)
		_lamp(ci, Vector2(w * 0.5 + 20.0, d - 1.2), 0.0, true, false)
	var tier_counts: Array[int] = [0, 3, 5, 7]
	var tiers: int = tier_counts[clampi(n, 0, 3)]
	if tiers <= 0: return
	var roof_a := Color("a8432d")
	var roof_b := Color("8b3523")
	for i in tiers:
		var s := 48.0 - float(i) * 4.4
		var x := (w - s) * 0.5
		var h := 12.8 - float(i) * 0.72
		var wall_col := Color("d6bc8a").darkened(0.03 * (i % 2))
		if i > 0 and n >= 2:
			House.box(ci, x - 2.2, x - 2.2, z - 1.0, s + 4.4, s + 4.4, 2.0, RED.darkened(0.16))
		House.box(ci, x, x, z, s, s, h, wall_col)
		for corner: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]:
			House.rod(ci, Vector3(x + corner.x * s, x + corner.y * s, z), Vector3(x + corner.x * s, x + corner.y * s, z + h), RED, 2.0)
		House.rod(ci, Vector3(x, x + s, z + h - 1.0), Vector3(x + s, x + s, z + h - 1.0), RED.darkened(0.1), 1.6)
		House.rod(ci, Vector3(x + s, x, z + h - 1.0), Vector3(x + s, x + s, z + h - 1.0), RED.darkened(0.32), 1.6)
		var lamps_n := 4 if s >= 44.0 else (3 if s >= 28.0 else 2)
		for f in 2:
			for k in lamps_n:
				var frac := (float(k) + 0.5) / float(lamps_n)
				var a := s * lerpf(0.16, 0.84, frac)
				var niche_z := z + h * 0.46
				var p := House.p3(x + a, x + s, niche_z) if f == 0 else House.p3(x + s, x + s - a, niche_z)
				var r_out := 2.7 if h > 10.0 else 2.1
				ci.draw_circle(p, r_out + 1.6, Color(1.0, 0.72, 0.28, 0.24 if f == 0 else 0.16))
				Art.oval(ci, p + Vector2(0, -0.4), Vector2(r_out, r_out * 1.2), Color("582216"))
				Art.oval(ci, p, Vector2(r_out * 0.74, r_out * 0.92), Color("ffba49") if f == 0 else Color("e09638"))
				ci.draw_circle(p + Vector2(0, -0.2), r_out * 0.42, Color("fff3c4") if f == 0 else Color("ffe094"))
		var is_top := i == tiers - 1
		var r_rise := 11.4 if is_top else 5.2
		var r_over := 6.4 - float(i) * 0.24
		House.roof(ci, x, x, s, s, z + h, r_rise, roof_a if i % 2 == 0 else roof_b, r_over)
		if n >= 2 and (is_top or i % 2 == 0 or n >= 3):
			var ez := z + h + 3.0
			var tips: Array[Vector2] = [
				House.p3(x - r_over + 0.5, x + s + r_over - 0.5, ez),
				House.p3(x + s + r_over - 0.5, x + s + r_over - 0.5, ez),
				House.p3(x + s + r_over - 0.5, x - r_over + 0.5, ez),
			]
			for tip: Vector2 in tips:
				ci.draw_line(tip, tip + Vector2(0, 2.8), House.O, 1.0)
				ci.draw_circle(tip + Vector2(0, 3.6), 1.8, House.O)
				ci.draw_circle(tip + Vector2(0, 3.6), 1.25, Color("ffcb5c"))
				ci.draw_circle(tip + Vector2(0, 3.4), 0.55, Color("fff7d4"))
		z += h + (11.0 if is_top else 4.2)
	_spire(ci, House.p3(w * 0.5, d * 0.5, z + 0.8), 0.86 + 0.06 * n, 2 + n)

# --- 3. Sword Wall 问剑壁 ---

static func _cliff(ci: CanvasItem, w: float, d: float, n: int) -> void:
	var heights: Array[float] = [0.0, 50.0, 74.0, 96.0]
	var high: float = heights[clampi(n, 0, 3)]
	if high <= 0.0: return
	var foot := House.p3(8.0, d - 26.0)
	var end := House.p3(w - 8.0, d - 26.0)
	# Dressed stone viewing terrace apron before the cliff.
	House.box(ci, 10.0, d - 28.0, 0.0, w - 20.0, 24.0, 2.6, STONE.darkened(0.06))
	for s in range(1, 7):
		var sx := 10.0 + (w - 20.0) * (float(s) / 7.0)
		ci.draw_line(House.p3(sx, d - 28.0, 2.7), House.p3(sx, d - 4.0, 2.7), STONE.darkened(0.28), 0.8)
	# Build jagged Shan-Shui ridge crest with a dramatic sword-split cleft on Stage 3.
	var tops: Array[Vector2] = []
	var ridge_n := 12
	for k in ridge_n + 1:
		var u := float(k) / float(ridge_n)
		var env := 0.58 + 0.42 * sin(u * PI)
		var jag := 6.0 * sin(float(k) * 2.15 + 0.4) + 3.0 * cos(float(k) * 3.7)
		var h_here := high * env + jag
		if n >= 3 and k == 7:
			h_here -= 20.0  # Grandmaster sword cleft split into the summit!
		elif n >= 3 and (k == 6 or k == 8):
			h_here += 5.0
		tops.append(foot.lerp(end, u) + Vector2(0, -maxf(16.0, h_here)))
	# Deep 3D eastern & rear cliff massif volume.
	var back := Vector2(18.0, -10.5)
	var back_poly: Array[Vector2] = [foot]
	for tp: Vector2 in tops: back_poly.append(tp + back)
	back_poly.append(end + back)
	back_poly.append(end)
	Art.poly(ci, back_poly, SLATE.darkened(0.32), House.O, 1.3)
	# Upper sunlit ridge bevel connecting front crest to back ridge (convex quads).
	for k in ridge_n:
		var bevel: Array[Vector2] = [tops[k], tops[k + 1], tops[k + 1] + back * 0.55, tops[k] + back * 0.55]
		var lit := SLATE.lightened(0.22 if k < ridge_n * 0.6 else 0.08)
		Art.poly(ci, bevel, lit, House.O, 0.8)
	# Main chiseled front cliff face.
	var front_poly: Array[Vector2] = [foot]
	front_poly.append_array(tops)
	front_poly.append(end)
	Art.poly(ci, front_poly, SLATE.lightened(0.10), House.O, 1.4)
	# Axe-cut Shan-Shui rock planes (斧劈皴) built from strictly convex triangles (zero triangulation failures).
	for k in ridge_n:
		var u0 := float(k) / float(ridge_n)
		var u1 := float(k + 1) / float(ridge_n)
		var b0 := foot.lerp(end, u0)
		var b1 := foot.lerp(end, u1)
		var col_a := SLATE.darkened(0.13) if k % 2 == 1 else SLATE.lightened(0.18)
		var col_b := SLATE.darkened(0.06) if k % 2 == 1 else SLATE.lightened(0.08)
		Art.poly(ci, [tops[k], tops[k + 1], b1], col_a)
		Art.poly(ci, [tops[k], b1, b0], col_b)
		if k > 0:
			var mid_pt := tops[k].lerp(b0, 0.52) + Vector2(-2.0 if k % 2 == 0 else 2.0, 0.0)
			ci.draw_polyline(PackedVector2Array([tops[k], mid_pt, b0 + Vector2(0, -3.0)]), SLATE.darkened(0.36), 1.0)
	# Mossy boulders & gnarled cliff-edge pine accents anchoring the stone base.
	for k in 5:
		var bu := 0.08 + float(k) * 0.21
		var bp := foot.lerp(end, bu) + Vector2(0, 2.0)
		Art.oval(ci, bp, Vector2(9.0 + (k % 2) * 4.0, 4.5), SLATE.darkened(0.22))
		Art.oval(ci, bp + Vector2(-1.5, -1.5), Vector2(6.5, 2.8), Color("5b7852"))
	if n >= 2:
		var root := tops[1] + Vector2(4.0, 12.0)
		ci.draw_polyline(PackedVector2Array([root, root + Vector2(-9.0, -5.0), root + Vector2(-16.0, -3.0)]), House.O, 3.6)
		ci.draw_polyline(PackedVector2Array([root, root + Vector2(-9.0, -5.0), root + Vector2(-16.0, -3.0)]), WOOD, 2.0)
		for f: Array in [[Vector2(-11.0, -8.5), Vector2(8.5, 4.2)], [Vector2(-18.0, -5.5), Vector2(7.0, 3.6)], [Vector2(-6.0, -11.0), Vector2(6.0, 3.2)]]:
			Art.oval(ci, root + (f[0] as Vector2), f[1] as Vector2, Color("2e5942"))
			Art.oval(ci, root + (f[0] as Vector2) + Vector2(-1.2, -1.2), (f[1] as Vector2) * 0.65, Color("487e5a"))
	# Calligraphic Master Sword-Intent Scars (宗师剑痕): sleek razor-sharp dark gouge + luminous Qi edge!
	var c := RandomNumberGenerator.new()
	c.seed = 77
	var cuts := 5 + n * 5
	for k in cuts:
		var u := c.randf_range(0.11, 0.89)
		var env := 0.58 + 0.42 * sin(u * PI)
		var p := foot.lerp(end, u) + Vector2(0, -high * env * c.randf_range(0.18, 0.78))
		var ang := c.randf_range(-1.15, 0.45)
		var half_len := c.randf_range(8.5, 17.5 + n * 2.0)
		var dir := Vector2.from_angle(ang)
		var perp := Vector2(-dir.y, dir.x)
		var w_cut := c.randf_range(0.65, 1.25)
		var q_col := Color("f2e6a2") if (n >= 3 and k % 5 == 0) else (Color("dff8f2") if k % 3 != 0 else Color("8ce3da"))
		_sword_scar(ci, p, dir, perp, half_len, w_cut, q_col)
	if n >= 3:
		# Monumental Grandmaster Cleaving Slash plunging down from the split peak cleft!
		var cleft_pt := tops[7] + Vector2(-4.0, 26.0)
		var gdir := Vector2(-0.42, 0.91).normalized()
		var gperp := Vector2(-gdir.y, gdir.x)
		_sword_scar(ci, cleft_pt, gdir, gperp, 29.0, 2.0, Color("fff0a8"))
		_sword_scar(ci, cleft_pt, gdir, gperp, 23.0, 0.9, Color("e6fffb"))
	# Meditation mats, ceremonial censer & Stage 3 terrace lanterns on the opaque viewing apron.
	if n >= 2:
		_censer(ci, w * 0.5, d - 13.0, 2.6, 0.95, true)
		for mx: float in [w * 0.5 - 24.0, w * 0.5 + 24.0]:
			var mp := House.p3(mx, d - 11.5, 2.7)
			Art.oval(ci, mp, Vector2(6.5, 3.3), Color("8f7344"))
			Art.oval(ci, mp + Vector2(0, -0.5), Vector2(4.8, 2.3), Color("c5a86b"))
	if n >= 3:
		_lamp(ci, Vector2(15.5, d - 9.5), 2.6, true, false)
		_lamp(ci, Vector2(w - 15.5, d - 9.5), 2.6, true, false)
	# Votive swords (壁前供剑) planted along the terrace at natural angles with varied hilts & silk tassels.
	var swords := 3 + n * 2
	for k in swords:
		var sx := lerpf(24.0, w - 24.0, float(k) / float(maxi(1, swords - 1)))
		if n >= 2 and absf(sx - w * 0.5) < 11.0: sx += 13.0 if sx >= w * 0.5 else -13.0
		var sy := d - 18.0 + float(k % 3) * 4.5
		var sp := House.p3(sx, sy, 2.6)
		var tilt := -0.18 + 0.14 * float(k % 4)
		var blade_h := 13.0 + float(k % 3) * 2.5
		var hilt := sp + Vector2(sin(tilt) * blade_h, -cos(tilt) * blade_h)
		var blade_col := Color("b4dfd4") if k % 4 == 0 else (Color("d7e3e8") if k % 2 == 0 else Color("c9b489"))
		var guard_col := GOLD if k % 3 != 1 else Color("8a6a38")
		Art.oval(ci, sp + Vector2(0, 0.5), Vector2(3.6, 1.8), Color(0, 0, 0, 0.3))
		ci.draw_line(sp, hilt, House.O, 3.2)
		ci.draw_line(sp, hilt, blade_col, 1.7)
		ci.draw_line(sp + Vector2(-0.5, 0), hilt + Vector2(-0.5, 0), Color(1, 1, 1, 0.55), 0.7)
		var side := Vector2(cos(tilt), sin(tilt)) * 4.0
		ci.draw_line(hilt - side, hilt + side, House.O, 2.6)
		ci.draw_line(hilt - side, hilt + side, guard_col, 1.4)
		var pommel := hilt + Vector2(sin(tilt) * 4.0, -cos(tilt) * 4.0)
		ci.draw_line(hilt, pommel, House.O, 2.4)
		ci.draw_line(hilt, pommel, Color("5a2e22"), 1.2)
		ci.draw_circle(pommel, 1.2, guard_col)
		if k % 2 == 0:
			var t_col := Color("c63829") if k % 4 == 0 else Color("5fbca8")
			ci.draw_polyline(PackedVector2Array([pommel, pommel + Vector2(3.0, 2.2), pommel + Vector2(4.4, 5.8)]), t_col, 1.1)

static func _sword_scar(ci: CanvasItem, p: Vector2, dir: Vector2, perp: Vector2, half_len: float, width: float, glow: Color) -> void:
	var a := p - dir * half_len
	var b := p + dir * half_len
	var m1 := p + perp * width
	var m2 := p - perp * width
	# Deep chiseled shadow trench.
	var off := Vector2(1.0, 1.3)
	Art.poly(ci, [a + off, m1 + off, b + off, m2 + off], Color("232d2c"))
	# Sleek luminous Qi edge glint inside the chiseled cut.
	Art.poly(ci, [a, m1, b, m2], glow.darkened(0.16))
	ci.draw_line(p - dir * (half_len * 0.72), p + dir * (half_len * 0.72), glow.lightened(0.24), maxf(0.8, width * 0.75))

static func outside(ci: CanvasItem, type: String, n: int, w: float, d: float) -> void:
	match type:
		"bell": _tower(ci, w, d, n)
		"lamps": _lamps(ci, w, d, n)
		"swordwall": _cliff(ci, w, d, n)

# --- what lies flat ---

static func ground(ci: CanvasItem, type: String, n: int, w: float, d: float, season: String) -> void:
	var base := Color("9d9786") if type == "mirror" else Color("a59d8a")
	House.quad(ci, House.p3(1.0, 1.0), House.p3(w - 1.0, 1.0), House.p3(w - 1.0, d - 1.0), House.p3(1.0, d - 1.0), base)
	House.quad(ci, House.p3(4.0, 4.0), House.p3(w - 4.0, 4.0), House.p3(w - 4.0, d - 4.0), House.p3(4.0, d - 4.0), base.lightened(0.05), false)
	var joint := base.darkened(0.17)
	var nx := int(w / 16.0)
	var ny := int(d / 16.0)
	for k in range(1, nx): ci.draw_line(House.p3(float(k) * 16.0, 3.0), House.p3(float(k) * 16.0, d - 3.0), joint, 0.8)
	for k in range(1, ny): ci.draw_line(House.p3(3.0, float(k) * 16.0), House.p3(w - 3.0, float(k) * 16.0), joint, 0.8)
	if n < 1:
		var chalk := Color("ddd5be", 0.65)
		ci.draw_polyline(PackedVector2Array([House.p3(12.0, 12.0), House.p3(w - 12.0, 12.0), House.p3(w - 12.0, d - 12.0), House.p3(12.0, d - 12.0), House.p3(12.0, 12.0)]), chalk, 1.2)
		return
	match type:
		"mirror": _pool(ci, w, d, n)
		"seasons": _garden(ci, w, d, n, season)

# --- 4. Moon-Catching Pool 揽月池 ---

static func _ellipse_arc(ci: CanvasItem, center: Vector2, rx: float, ry: float, a0: float, a1: float, col: Color, width := 1.0, segs := 12) -> void:
	var pts := PackedVector2Array()
	for i in segs + 1:
		var a := lerpf(a0, a1, float(i) / float(segs))
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_polyline(pts, col, width, true)

static func _pool(ci: CanvasItem, w: float, d: float, n: int) -> void:
	# Shift pool slightly south when Stage 3 Moon Gate wall stands on the northern walkway.
	var c := Vector2(w * 0.5, d * 0.5 + (6.5 if n >= 3 else 3.0))
	var rx := w * 0.395
	var ry := d * (0.345 if n >= 3 else 0.385)
	var ring_pts := func(arx: float, ary: float, z: float, segs := 44) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in segs:
			var a := float(i) * TAU / float(segs)
			pts.append(House.p3(c.x + cos(a) * arx, c.y + sin(a) * ary, z))
		return pts
	# Draw far northern corner lamps & Stage 3 Moon Gate wall BEFORE the pool so painter's order is strictly back-to-front!
	if n >= 2:
		_lamp(ci, Vector2(15.0, 15.0), 0.0, true, true)
	if n >= 3:
		_moon_gate_wall(ci, c.x, 6.5, 68.0, 44.0)
	if n >= 2:
		_lamp(ci, Vector2(w - 15.0, 15.0), 0.0, true, true)
	# Outer stone coping wall skirt & raised white-jade rim (汉白玉池沿).
	var outer_bot: PackedVector2Array = ring_pts.call(rx + 2.5, ry + 2.5, 0.0)
	var outer_top: PackedVector2Array = ring_pts.call(rx + 1.5, ry + 1.5, 4.5)
	ci.draw_colored_polygon(outer_bot, Color("726c60"))
	ci.draw_colored_polygon(outer_top, PALE.lightened(0.06))
	var outline := PackedVector2Array(outer_top)
	outline.append(outer_top[0])
	ci.draw_polyline(outline, House.O, 1.1)
	for i in 20:
		var a := float(i) * TAU / 20.0
		var p_in := House.p3(c.x + cos(a) * (rx - 6.0), c.y + sin(a) * (ry - 5.2), 4.5)
		var p_out := House.p3(c.x + cos(a) * (rx + 1.3), c.y + sin(a) * (ry + 1.3), 4.5)
		ci.draw_line(p_in, p_out, STONE.darkened(0.2), 0.8)
	ci.draw_colored_polygon(ring_pts.call(rx - 6.2, ry - 5.4, 4.2), Color("4f595a"))
	ci.draw_colored_polygon(ring_pts.call(rx - 6.6, ry - 5.8, 2.2), Color("163a4c"))
	ci.draw_colored_polygon(ring_pts.call(rx - 12.0, ry - 10.0, 2.2), Color("1d4d61"))
	ci.draw_colored_polygon(ring_pts.call(rx - 20.0, ry - 15.8, 2.2), Color("255e73"))
	# Stepped water-viewing stone stairs (亲水石阶) on the south rim, drawn back-to-front.
	for k in range(1, -1, -1):
		var sy := c.y + ry - 5.0 + float(k) * 3.8
		House.box(ci, c.x - 10.0, sy, 0.0, 20.0, 4.0, 4.2 - float(k) * 1.8, PALE.darkened(0.05 * k))
	# Reflected night-sky stars scattered softly on the still water.
	var rng := RandomNumberGenerator.new()
	rng.seed = 409
	for i in 18:
		var ang := rng.randf_range(0.0, TAU)
		var rad := sqrt(rng.randf_range(0.18, 0.82))
		var sp := House.p3(c.x + cos(ang) * (rx - 11.0) * rad, c.y + sin(ang) * (ry - 9.5) * rad, 2.2)
		ci.draw_circle(sp, 1.0 if i % 3 == 0 else 0.7, Color("e6f4f0", 0.55 if i % 3 == 0 else 0.35))
	# Second moon arch reflection shimmer on Stage 3.
	if n >= 3:
		var ref_c := House.p3(c.x, c.y - ry * 0.45, 2.2)
		Art.oval(ci, ref_c, Vector2(18.0, 7.2), Color("9ed9da", 0.16))
		_ellipse_arc(ci, ref_c, 13.0, 6.2, 0.2, PI - 0.2, Color("d4f2ed", 0.30), 1.3, 14)
	# The Captured Full Moon (池中明月) at center of the basin.
	var m := House.p3(c.x, c.y + 1.5, 2.2)
	Art.oval(ci, m, Vector2(30.0, 14.8), Color("88c9ce", 0.22))
	Art.oval(ci, m, Vector2(22.0, 10.8), Color("cdece8", 0.30))
	Art.oval(ci, m, Vector2(16.0, 7.9), Color("f5f2d8"))
	Art.oval(ci, m + Vector2(-3.6, -0.8), Vector2(5.0, 2.4), Color("d6d1b0", 0.85))
	Art.oval(ci, m + Vector2(3.5, 1.4), Vector2(3.8, 1.7), Color("dcd7b6", 0.72))
	Art.oval(ci, m + Vector2(-1.2, 2.2), Vector2(3.0, 1.3), Color("ded9bc", 0.65))
	Art.oval(ci, m + Vector2(-6.0, -2.8), Vector2(4.2, 1.8), Color("fffef0", 0.7))
	# True 2:1 isometric elliptical water ripples encircling the moon.
	for r_i in 3:
		var rrx := 21.0 + float(r_i) * 7.8
		var rry := rrx * 0.48
		_ellipse_arc(ci, m, rrx, rry, 0.30, 1.20, Color("cdeef0", 0.34 - 0.08 * r_i), 0.9, 10)
		_ellipse_arc(ci, m, rrx, rry, 3.40, 4.35, Color("cdeef0", 0.28 - 0.07 * r_i), 0.9, 10)
	for k in 4:
		var sy_off := 5.2 + float(k) * 3.0
		var half_w := 13.5 - float(k) * 2.2
		ci.draw_line(m + Vector2(-half_w, sy_off), m + Vector2(half_w, sy_off), Color("e2f5f2", 0.48 - 0.09 * k), 1.0)
	if n >= 2:
		var lotus_spots: Array[Array] = [
			[Vector2(-0.62, 0.28), true, false], [Vector2(-0.48, 0.52), false, true], [Vector2(-0.72, -0.05), true, false],
			[Vector2(0.58, 0.34), true, false], [Vector2(0.45, 0.54), false, false], [Vector2(0.68, -0.10), true, true],
			[Vector2(-0.52, -0.45), false, false], [Vector2(0.50, -0.42), true, false]
		]
		for ls: Array in lotus_spots:
			var uv: Vector2 = ls[0]
			var lp := House.p3(c.x + uv.x * (rx - 10.0), c.y + uv.y * (ry - 8.5), 2.3)
			_lotus(ci, lp, ls[1] as bool, ls[2] as bool)
		# Front two corner stone lanterns drawn after the pool.
		_lamp(ci, Vector2(15.0, d - 15.0), 0.0, true, true)
		_lamp(ci, Vector2(w - 15.0, d - 15.0), 0.0, true, true)

static func _lotus(ci: CanvasItem, p: Vector2, bloom: bool, ivory: bool) -> void:
	Art.oval(ci, p + Vector2(0.8, 1.2), Vector2(7.0, 3.5), Color("0d2c36", 0.55))
	Art.oval(ci, p, Vector2(6.8, 3.4), Color("3c7648"))
	Art.oval(ci, p + Vector2(-0.8, -0.4), Vector2(4.6, 2.1), Color("5b9c5c"))
	ci.draw_line(p, p + Vector2(6.0, 1.4), Color("1f4f61"), 1.6)
	if not bloom: return
	var col_out := Color("ede8d8") if ivory else Color("e98aa8")
	var col_in := Color("fffdf6") if ivory else Color("f8c6d6")
	for a: float in [-0.9, -0.45, 0.0, 0.45, 0.9]:
		var off := Vector2(a * 4.2, -3.5 - (1.0 - absf(a)) * 1.8)
		Art.oval(ci, p + off, Vector2(1.9, 3.4), col_out)
	for a: float in [-0.4, 0.0, 0.4]:
		Art.oval(ci, p + Vector2(a * 2.8, -4.8), Vector2(1.4, 2.6), col_in)
	ci.draw_circle(p + Vector2(0, -4.2), 1.3, Color("f6d262"))

## Dedicated isometric glazed coping roof for thin garden walls (zero degenerate triangles).
static func _wall_roof(ci: CanvasItem, x0: float, y0: float, span: float, depth: float, z: float, rise: float, col: Color) -> void:
	var x1 := x0 + span
	var y1 := y0 + depth
	var ym := (y0 + y1) * 0.5
	var ridge_a := House.p3(x0 + 1.5, ym, z + rise)
	var ridge_b := House.p3(x1 - 1.5, ym, z + rise)
	var s0 := House.p3(x0 - 2.0, y1 + 2.2, z)
	var s1 := House.p3(x1 + 2.0, y1 + 2.2, z)
	var n1 := House.p3(x1 + 2.0, y0 - 2.2, z)
	# Dark eave shadow strip beneath south overhang.
	House.quad(ci, s0 + Vector2(0, 2.5), s1 + Vector2(0, 2.5), s1, s0, House.O, false)
	# Shaded east gable triangle.
	Art.poly(ci, [s1, n1, ridge_b], col.darkened(0.32), House.O, 1.0)
	# Sunlit south glazed tile slope with ribbed tile courses.
	House.quad(ci, s0, s1, ridge_b, ridge_a, col, true)
	var courses := maxi(6, int(span / 7.0))
	for i in range(1, courses):
		var u := float(i) / float(courses)
		var bot := s0.lerp(s1, u)
		var top := ridge_a.lerp(ridge_b, u)
		ci.draw_line(bot, top, col.darkened(0.42), 1.1)
		ci.draw_line(bot + Vector2(-1.0, -0.3), top + Vector2(-1.0, -0.3), col.lightened(0.24), 0.9)
		ci.draw_circle(bot + Vector2(0, 0.8), 1.2, col.lightened(0.3))
	# Raised main ridge beam with gilded upturned ridge ornaments (鸱吻) & center pearl.
	ci.draw_line(ridge_a, ridge_b, House.O, 5.2)
	ci.draw_line(ridge_a, ridge_b, col.darkened(0.35), 3.4)
	ci.draw_line(ridge_a + Vector2(0, -1.2), ridge_b + Vector2(0, -1.2), col.lightened(0.32), 1.2)
	var rmid := ridge_a.lerp(ridge_b, 0.5) + Vector2(0, -3.2)
	ci.draw_circle(rmid, 2.6, House.O)
	ci.draw_circle(rmid, 1.7, GOLD)
	for end_pt: Array in [[ridge_a, -1.0], [ridge_b, 1.0]]:
		var ep: Vector2 = end_pt[0]
		var sgn: float = end_pt[1]
		ci.draw_polyline(PackedVector2Array([ep, ep + Vector2(sgn * 2.5, -4.0), ep + Vector2(sgn * 1.0, -7.5)]), House.O, 4.0)
		ci.draw_polyline(PackedVector2Array([ep, ep + Vector2(sgn * 2.5, -4.0), ep + Vector2(sgn * 1.0, -7.0)]), GOLD, 2.0)

## Isometric 3D whitewashed Moon Gate garden wall (月洞门照壁) running along the x-axis.
static func _moon_gate_wall(ci: CanvasItem, cx: float, y: float, span: float, h: float) -> void:
	var x0 := cx - span * 0.5
	var x1 := cx + span * 0.5
	var thick := 5.5
	# Soft ground shadow kept strictly on the northern stone walkway (clear of pool rim).
	House.quad(ci, House.p3(x0 - 1.5, y + thick), House.p3(x1 + 1.5, y + thick), House.p3(x1 + 1.5, y + thick + 6.0), House.p3(x0 - 1.5, y + thick + 6.0), Color(0, 0, 0, 0.18), false)
	House.box(ci, x0 - 1.5, y - 0.8, 0.0, span + 3.0, thick + 1.6, 4.5, STONE.darkened(0.05))
	House.box(ci, x0, y, 4.5, span, thick, h - 4.5, PLASTER)
	House.quad(ci, House.p3(x0, y + thick, h - 3.5), House.p3(x1, y + thick, h - 3.5), House.p3(x1, y + thick, h), House.p3(x0, y + thick, h), STONE.darkened(0.15))
	var rx_g := 18.0
	var rz_g := 17.0
	var cz := 4.5 + rz_g + 1.5
	var outer_ring := PackedVector2Array()
	var inner_ring := PackedVector2Array()
	var depth_ring := PackedVector2Array()
	for i in 32:
		var a := float(i) * TAU / 32.0
		outer_ring.append(House.p3(cx + cos(a) * (rx_g + 2.6), y + thick, cz + sin(a) * (rz_g + 2.4)))
		inner_ring.append(House.p3(cx + cos(a) * rx_g, y + thick, cz + sin(a) * rz_g))
		depth_ring.append(House.p3(cx + cos(a) * rx_g, y, cz + sin(a) * rz_g))
	ci.draw_colored_polygon(outer_ring, RED.darkened(0.06))
	var out_closed := PackedVector2Array(outer_ring)
	out_closed.append(outer_ring[0])
	ci.draw_polyline(out_closed, House.O, 1.1)
	# Shaded inner wall thickness reveal + exact clipped portal sky opening (zero self-intersection!).
	ci.draw_colored_polygon(inner_ring, Color("665c52"))
	var clipped := Geometry2D.intersect_polygons(inner_ring, depth_ring)
	if not clipped.is_empty():
		ci.draw_colored_polygon(clipped[0], Color("6ea3a8"))
	Art.oval(ci, House.p3(cx + 1.5, y + thick * 0.5, cz + 1.5), Vector2(9.2, 8.0), Color("9ac8ca", 0.62))
	var in_closed := PackedVector2Array(inner_ring)
	in_closed.append(inner_ring[0])
	ci.draw_polyline(in_closed, House.O, 1.0)
	_wall_roof(ci, x0 - 1.0, y - 0.5, span + 2.0, thick + 1.0, h, 7.5, TILE)

# --- 5. Garden of Four Seasons 四时园 ---

static func _garden_bed(ci: CanvasItem, kind: String, r: Rect2, col_off: Color, col_on: Color, n: int, season: String) -> void:
	var now: bool = kind == season or (kind == "Summer" and season == "Late summer")
	var soil := col_on if now else col_off
	# Carved stone bed curb (青石花坛沿) with brighter jade-gold sheen when in season.
	House.box(ci, r.position.x, r.position.y, 0.0, r.size.x, r.size.y, 3.4, PALE.darkened(0.08) if now else Color("8b8473"))
	House.quad(ci, House.p3(r.position.x + 2.8, r.position.y + 2.8, 3.4), House.p3(r.end.x - 2.8, r.position.y + 2.8, 3.4), House.p3(r.end.x - 2.8, r.end.y - 2.8, 3.4), House.p3(r.position.x + 2.8, r.end.y - 2.8, 3.4), soil, false)
	if now:
		var glow_col: Color = {"Winter": Color("f8e6ec", 0.28), "Spring": Color("ffd8e8", 0.30), "Autumn": Color("ffe284", 0.30), "Summer": Color("c8f5be", 0.26)}[kind]
		Art.oval(ci, House.p3(r.get_center().x, r.get_center().y, 3.5), Vector2(r.size.x * 0.54, r.size.y * 0.32), glow_col)
	var c := RandomNumberGenerator.new()
	c.seed = hash(kind)
	if now:
		var petal_col: Color = {"Winter": Color("dc3e56", 0.82), "Spring": Color("f9b2cd", 0.84), "Autumn": Color("d84e26", 0.82), "Summer": Color("f27aa2", 0.82)}[kind]
		for _pk in 18 + n * 5:
			var px := c.randf_range(r.position.x + 4.5, r.end.x - 4.5)
			var py := c.randf_range(r.position.y + 4.5, r.end.y - 4.5)
			Art.oval(ci, House.p3(px, py, 3.5), Vector2(2.0, 1.1), petal_col)
	var spots: Array[Vector2] = []
	for _k in 9 + n * 5:
		spots.append(Vector2(c.randf_range(r.position.x + 7.5, r.end.x - 7.5), c.randf_range(r.position.y + 7.5, r.end.y - 7.5)))
	spots.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x + p.y < q.x + q.y)
	for k in spots.size():
		var p := House.p3(spots[k].x, spots[k].y, 3.4)
		if k % 6 == 2:
			var wood := "pine_snow0" if (kind == "Winter" and now) else ({"Winter": "pine0", "Spring": "cherry1", "Autumn": "maple1", "Summer": "willow0"}[kind] as String)
			_tree(ci, "w:" + wood, p, 0.40 + 0.045 * n)
		elif kind == "Summer" and n >= 2 and k % 9 == 4:
			_tree(ci, "w:bamboo0", p, 0.34 + 0.035 * n)
		else:
			_flower(ci, p, kind, now, k)

static func _garden_pavilion(ci: CanvasItem, cx: float) -> void:
	# Scholar's Four-Seasons Viewing Pavilion (四时亭) tucked cleanly in the northern corridor!
	var ps := 25.0
	var px := cx - ps * 0.5
	var py := 8.0
	House.box(ci, px - 1.5, py - 1.5, 0.0, ps + 3.0, ps + 3.0, 3.8, PALE.darkened(0.06))
	House.box(ci, cx - 5.5, py + ps + 1.2, 0.0, 11.0, 3.2, 2.0, PALE)
	var pz := 3.8
	var ph := 25.0
	House.rod(ci, Vector3(px, py, pz), Vector3(px, py, pz + ph), RED.darkened(0.12), 2.6)
	House.rod(ci, Vector3(px, py, pz + 5.5), Vector3(px + ps, py, pz + 5.5), RED.darkened(0.22), 1.5)
	House.rod(ci, Vector3(px, py, pz + 5.5), Vector3(px, py + ps, pz + 5.5), RED.darkened(0.22), 1.5)
	for c_off: Vector2 in [Vector2(0, ps), Vector2(ps, ps), Vector2(ps, 0)]:
		House.rod(ci, Vector3(px + c_off.x, py + c_off.y, pz), Vector3(px + c_off.x, py + c_off.y, pz + ph), RED, 2.6)
	House.rod(ci, Vector3(px + ps, py + 3.0, pz + 5.2), Vector3(px + ps, py + ps - 3.0, pz + 5.2), WOOD.lightened(0.15), 1.9)
	_dougong(ci, px, py, ps, ps, pz + ph - 3.0, 3.0)
	House.roof(ci, px, py, ps, ps, pz + ph, 15.0, TILE, 6.5)
	# Hanging pavilion eave lanterns drawn AFTER roof so they shine cleanly beneath the front eaves!
	_eave_lantern(ci, House.p3(px + ps * 0.28, py + ps + 5.0, pz + ph - 0.5), 0.78)
	_eave_lantern(ci, House.p3(px + ps * 0.76, py + ps + 5.0, pz + ph - 0.5), 0.78)
	_spire(ci, House.p3(cx, py + ps * 0.5, pz + ph + 16.0), 0.80, 2)

static func _garden(ci: CanvasItem, w: float, d: float, n: int, season: String) -> void:
	var cx := w * 0.5
	var cy := d * 0.5
	# Decorative Suzhou pebble-mosaic crossroads (花街铺地) between the four seasonal beds.
	for i in range(1, int(w / 14.0)):
		var px := float(i) * 14.0
		if absf(px - cx) < 17.0: continue
		var dp := House.p3(px, cy, 0.2)
		Art.poly(ci, [dp + Vector2(0, -3.2), dp + Vector2(5.5, 0), dp + Vector2(0, 3.2), dp + Vector2(-5.5, 0)], PALE.lightened(0.05), STONE.darkened(0.28), 0.7)
	for i in range(1, int(d / 14.0)):
		var py := float(i) * 14.0
		if absf(py - cy) < 17.0: continue
		var dp := House.p3(cx, py, 0.2)
		Art.poly(ci, [dp + Vector2(0, -3.2), dp + Vector2(5.5, 0), dp + Vector2(0, 3.2), dp + Vector2(-5.5, 0)], PALE.lightened(0.05), STONE.darkened(0.28), 0.7)
	# Beds cleanly separated from corner lanterns (at 11.5), central Taihu pool (r=16), and north pavilion (x=83..109).
	var r_win := Rect2(17.0, 17.0, cx - 32.0, cy - 30.0)
	var r_spr := Rect2(cx + 15.0, 17.0, cx - 32.0, cy - 30.0)
	var r_aut := Rect2(17.0, cy + 13.0, cx - 32.0, cy - 30.0)
	var r_sum := Rect2(cx + 15.0, cy + 13.0, cx - 32.0, cy - 30.0)
	# Strict back-to-front painter's order!
	if n >= 2: _lamp(ci, Vector2(11.5, 11.5), 0.0, true, true)
	if n >= 3: _garden_pavilion(ci, cx)
	_garden_bed(ci, "Winter", r_win, Color("d7e3e4"), Color("eef6f7"), n, season)
	if n >= 2:
		_lamp(ci, Vector2(w - 11.5, 11.5), 0.0, true, true)
		_lamp(ci, Vector2(11.5, d - 11.5), 0.0, true, true)
	_garden_bed(ci, "Spring", r_spr, Color("6b9952"), Color("88b666"), n, season)
	_garden_bed(ci, "Autumn", r_aut, Color("a88342"), Color("c69b4e"), n, season)
	if n >= 2: _taihu_pool(ci, cx, cy)
	_garden_bed(ci, "Summer", r_sum, Color("4a814d"), Color("5e9b5c"), n, season)
	if n >= 2: _lamp(ci, Vector2(w - 11.5, d - 11.5), 0.0, true, true)

static func _taihu_pool(ci: CanvasItem, cx: float, cy: float) -> void:
	# Circular white-jade rim & emerald koi pond nestled cleanly inside the crossroads intersection.
	House.disc(ci, cx, cy, 0.0, 16.5, STONE.darkened(0.15))
	House.disc(ci, cx, cy, 2.2, 16.0, PALE.lightened(0.06))
	House.ring(ci, cx, cy, 2.2, 16.0, House.O, 1.0)
	House.disc(ci, cx, cy, 1.9, 12.6, Color("1f5666"))
	House.disc(ci, cx, cy, 2.0, 9.5, Color("2b6d7c"))
	var kp1 := House.p3(cx - 6.8, cy + 3.6, 2.1)
	var kp2 := House.p3(cx + 6.2, cy - 2.8, 2.1)
	Art.oval(ci, kp1, Vector2(2.4, 0.9), Color("e65a38"))
	Art.oval(ci, kp2, Vector2(2.1, 0.8), Color("f2bf49"))
	var base := House.p3(cx, cy, 2.1)
	Art.oval(ci, base + Vector2(0, 1.0), Vector2(10.5, 4.6), Color("103640", 0.6))
	var rock: Array[Vector2] = [
		base + Vector2(-9.5, 0.5), base + Vector2(-8.6, -7.0), base + Vector2(-5.6, -14.8),
		base + Vector2(-2.0, -10.5), base + Vector2(2.2, -21.0), base + Vector2(6.2, -15.2),
		base + Vector2(8.4, -7.4), base + Vector2(9.0, 0.5), base + Vector2(1.8, 2.2), base + Vector2(-4.5, 2.0)
	]
	Art.poly(ci, rock, Color("8a9188"), House.O, 1.1)
	Art.poly(ci, [base + Vector2(-8.6, -7.0), base + Vector2(-5.6, -14.8), base + Vector2(-2.2, -10.0), base + Vector2(-3.6, -2.8)], Color("b6bdb2"))
	Art.poly(ci, [base + Vector2(2.2, -21.0), base + Vector2(0.0, -12.0), base + Vector2(2.0, -3.6), base + Vector2(4.6, -14.2)], Color("adb5aa"))
	Art.oval(ci, base + Vector2(2.0, -10.5), Vector2(2.1, 2.7), Color("265866"))
	Art.oval(ci, base + Vector2(-3.8, -5.2), Vector2(1.7, 1.9), Color("2b5e6b"))
	Art.oval(ci, base + Vector2(-5.0, -14.0), Vector2(2.5, 1.2), Color("58854f"))
	Art.oval(ci, base + Vector2(5.6, -14.2), Vector2(2.2, 1.1), Color("4f7b48"))

static func _tree(ci: CanvasItem, name: String, at: Vector2, k: float) -> void:
	ci.draw_set_transform(at, 0.0, Vector2(k, k))
	Woods.draw(ci, name)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _flower(ci: CanvasItem, p: Vector2, kind: String, now: bool, idx: int) -> void:
	if not now:
		ci.draw_line(p, p + Vector2(0, -4.5), Color("3c6438"), 1.3)
		var leaf_col := Color("577c72") if kind == "Winter" else (Color("7f7744") if kind == "Autumn" else Color("548249"))
		Art.oval(ci, p + Vector2(-1.8, -3.4), Vector2(2.8, 1.8), leaf_col)
		Art.oval(ci, p + Vector2(1.8, -3.8), Vector2(2.6, 1.7), leaf_col.lightened(0.08))
		return
	match kind:
		"Winter":
			var top := p + Vector2(-2.2 if idx % 2 == 0 else 2.2, -8.2)
			ci.draw_polyline(PackedVector2Array([p, p + Vector2(0.8, -4.2), top]), Color("3c2620"), 1.6)
			for b_off: Vector2 in [Vector2.ZERO, Vector2(3.8 if idx % 2 == 0 else -3.8, 2.4)]:
				var bp := top + b_off
				for a in 5: ci.draw_circle(bp + Vector2.from_angle(float(a) * TAU / 5.0) * 2.1, 1.8, Color("dd364e"))
				ci.draw_circle(bp, 1.1, Color("ffe898"))
		"Spring":
			Art.oval(ci, p + Vector2(-3.0, -2.2), Vector2(3.4, 2.0), Color("44793f"))
			Art.oval(ci, p + Vector2(3.0, -2.2), Vector2(3.4, 2.0), Color("528a49"))
			var bp := p + Vector2(0, -6.5)
			var col := Color("f482aa") if idx % 2 == 0 else Color("f8b4cc")
			for a in 6: ci.draw_circle(bp + Vector2.from_angle(float(a) * TAU / 6.0) * 2.8, 2.4, col.darkened(0.08))
			for a in 5: ci.draw_circle(bp + Vector2.from_angle(float(a) * TAU / 5.0 + 0.3) * 1.5, 1.8, col.lightened(0.2))
			ci.draw_circle(bp, 1.4, Color("ffeaa2"))
		"Summer":
			Art.oval(ci, p + Vector2(0, -2.0), Vector2(4.6, 2.3), Color("367042"))
			ci.draw_line(p, p + Vector2(0, -6.8), Color("2f6639"), 1.4)
			var bp := p + Vector2(0, -7.5)
			for a in 5: ci.draw_circle(bp + Vector2.from_angle(float(a) * TAU / 5.0 - 0.3) * 2.5, 2.2, Color("ea5484"))
			ci.draw_circle(bp + Vector2(0, -0.4), 1.8, Color("f9b6cc"))
			ci.draw_circle(bp, 1.1, Color("fff0a8"))
		_:
			Art.oval(ci, p + Vector2(0, -2.2), Vector2(3.8, 1.9), Color("6b7738"))
			var bp := p + Vector2(0, -6.8)
			var c_col := Color("f6c238") if idx % 2 == 0 else Color("ec8e28")
			for a in 8:
				var d_vec := Vector2.from_angle(float(a) * TAU / 8.0)
				ci.draw_line(bp, bp + d_vec * 4.6, c_col, 1.8)
			ci.draw_circle(bp, 2.0, Color("fff2a8"))
