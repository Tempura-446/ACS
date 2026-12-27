class_name CellView
## The holding cell (天牢) from above: damp flagstones, inlaid golden suppression circle,
## iron-bound timber bunk with straw bedding, hooped water bucket, and wrought-iron cell bars
## sealed with a Daoist paper ward talisman.

const STONE_A := Color("494f54")
const STONE_B := Color("3d4348")
const IRON := Color("3b4146")
const IRON_HI := Color("626b73")
const WOOD_DARK := Color("593822")
const WOOD_MID := Color("764d2f")
const GOLD_SEAL := Color("e2b454")

static func inside(ci: CanvasItem, w: float, d: float) -> void:
	if w < 32.0 or d < 32.0:
		return
	var cx := w * 0.5
	_floor_and_seal(ci, cx, w, d)
	_bunk(ci, w)
	_bucket_and_bowl(ci, w)
	_bars(ci, cx, w, d)

static func _floor_and_seal(ci: CanvasItem, cx: float, w: float, d: float) -> void:
	# Damp cut-flagstone dungeon paving inset cleanly inside the walls.
	var x0 := 5.0
	var x1 := w - 5.0
	var y0 := 5.0
	var y1 := d - 5.0
	House.quad(ci, House.p3(x0, y0), House.p3(x1, y0), House.p3(x1, y1), House.p3(x0, y1), STONE_A, true)
	var cols := 3
	var rows := 3
	var dx := (x1 - x0) / float(cols)
	var dy := (y1 - y0) / float(rows)
	for ry in rows:
		for rx in cols:
			if (rx + ry) % 2 == 1:
				var sx := x0 + rx * dx
				var sy := y0 + ry * dy
				House.quad(ci, House.p3(sx, sy), House.p3(sx + dx, sy), House.p3(sx + dx, sy + dy), House.p3(sx, sy + dy), STONE_B, false)
	for i in range(1, cols):
		var sx := x0 + i * dx
		ci.draw_line(House.p3(sx, y0), House.p3(sx, y1), Color("282c30"), 0.8)
	for j in range(1, rows):
		var sy := y0 + j * dy
		ci.draw_line(House.p3(x0, sy), House.p3(x1, sy), Color("282c30"), 0.8)
	# Subtle golden suppression formation (禁灵阵) inlaid into the center stones.
	var sy_mid := d * 0.56
	House.ring(ci, cx, sy_mid, 0.1, 14.5, Color(GOLD_SEAL, 0.36), 1.3)
	House.ring(ci, cx, sy_mid, 0.1, 10.5, Color(GOLD_SEAL, 0.24), 0.9)
	for ang_i in 4:
		var ang := float(ang_i) * PI * 0.5 + PI * 0.25
		var p0 := House.p3(cx + cos(ang) * 10.5, sy_mid + sin(ang) * 10.5, 0.1)
		var p1 := House.p3(cx + cos(ang) * 14.5, sy_mid + sin(ang) * 14.5, 0.1)
		ci.draw_line(p0, p1, Color(GOLD_SEAL, 0.42), 1.0)
	# Scattered dry straw wisps near the bunk and corners.
	var straw_cols: Array[Color] = [Color("cda95a"), Color("a9843c")]
	for i in 18:
		var sx := 9.0 + float((i * 29) % maxi(1, int(w - 22.0)))
		var sy := 15.0 + float((i * 19) % maxi(1, int(d - 32.0)))
		var ox := 4.5 - float(i % 3) * 2.5
		var oy := 2.5 - float(i % 4) * 1.1
		ci.draw_line(House.p3(sx, sy), House.p3(sx + ox, sy + oy), straw_cols[i % 2], 1.2)

static func _bunk(ci: CanvasItem, w: float) -> void:
	# Heavy iron-bound timber bunk bench (x=10..w-23, y=12..21, z=0..9.8 with blanket -> strictly clear of wn/ww).
	var bw := maxf(18.0, w - 33.0)
	House.box(ci, 10.0, 12.0, 0.0, bw, 9.0, 7.6, WOOD_DARK)
	# Straw pallet & rough grey-ochre blanket atop the bunk.
	House.quad(ci, House.p3(11.5, 13.0, 7.8), House.p3(10.0 + bw - 1.5, 13.0, 7.8), House.p3(10.0 + bw - 1.5, 20.0, 7.8), House.p3(11.5, 20.0, 7.8), Color("c4a052"), false)
	House.box(ci, 11.8, 13.4, 7.8, 7.5, 6.2, 2.0, Color("8a7c6c"))
	# Iron reinforcement straps along the front rail and an iron shackle ring bolted to the floor.
	for rx: float in [13.0, 10.0 + bw - 3.5]:
		ci.draw_line(House.p3(rx, 21.0, 1.0), House.p3(rx, 21.0, 7.4), IRON_HI, 1.4)
	House.ring(ci, 15.0, 26.5, 0.2, 2.3, IRON_HI, 1.2)

static func _bucket_and_bowl(ci: CanvasItem, w: float) -> void:
	# Iron-hooped wooden water pail (x=w-18..w-9, y=14..23, z=0..8.6 -> strictly clear of north wall).
	var bx := w - 18.0
	var by := 14.0
	House.box(ci, bx, by, 0.0, 9.0, 9.0, 8.6, WOOD_MID)
	ci.draw_line(House.p3(bx, by + 9.0, 2.6), House.p3(bx + 9.0, by + 9.0, 2.6), IRON_HI, 1.2)
	ci.draw_line(House.p3(bx, by + 9.0, 6.4), House.p3(bx + 9.0, by + 9.0, 6.4), IRON_HI, 1.2)
	House.disc(ci, bx + 4.5, by + 4.5, 8.8, 3.6, Color("76a4b5"))
	ci.draw_circle(House.p3(bx + 3.8, by + 3.8, 9.0), 1.1, Color("c4e8f2"))
	# Small cracked earthenware bowl resting on the flagstones beside the bunk.
	var bowl_at := House.p3(w - 20.0, 28.5, 0.4)
	Art.oval(ci, bowl_at + Vector2(0, 0.8), Vector2(3.4, 2.0), House.O)
	Art.oval(ci, bowl_at, Vector2(3.0, 1.7), Color("946848"))
	Art.oval(ci, bowl_at + Vector2(0, -0.5), Vector2(2.0, 1.0), Color("d4c4a2"))

static func _bars(ci: CanvasItem, cx: float, w: float, d: float) -> void:
	# Stone sill curb + heavy wrought-iron cell grating along the south doorway (x=18..w-6, top_z=16 -> strictly clear of ww).
	var bar_y := d - 9.0
	var x0 := 18.0
	var x1 := w - 6.0
	House.box(ci, x0 - 1.5, bar_y - 1.5, 0.0, (x1 - x0) + 3.0, 3.2, 2.2, STONE_B.lightened(0.08))
	var top_z := 16.0
	var mid_z := 8.5
	var count := maxi(4, int((x1 - x0) / 6.5))
	var step := (x1 - x0) / float(count)
	for k in count + 1:
		var bx := x0 + float(k) * step
		House.rod(ci, Vector3(bx, bar_y, 2.0), Vector3(bx, bar_y, top_z), IRON, 1.7)
		ci.draw_line(House.p3(bx - 0.4, bar_y, 3.0), House.p3(bx - 0.4, bar_y, top_z - 1.0), IRON_HI, 0.6)
	# Heavy top & middle horizontal iron cross-rails.
	House.rod(ci, Vector3(x0 - 0.5, bar_y, top_z), Vector3(x1 + 0.5, bar_y, top_z), IRON_HI, 2.2)
	House.rod(ci, Vector3(x0 - 0.5, bar_y, mid_z), Vector3(x1 + 0.5, bar_y, mid_z), IRON_HI, 1.6)
	# Central heavy iron lock plate + hanging golden paper sealing talisman (镇灵符).
	var lock_x := (x0 + x1) * 0.5
	var lock_pt := House.p3(lock_x, bar_y, mid_z + 1.0)
	ci.draw_rect(Rect2(lock_pt - Vector2(3.8, 3.6), Vector2(7.6, 7.2)), House.O)
	ci.draw_rect(Rect2(lock_pt - Vector2(2.8, 2.6), Vector2(5.6, 5.2)), IRON_HI)
	ci.draw_circle(lock_pt, 1.1, House.O)
	# Yellow paper ward strip draped over the lock bar with vermilion brush stroke.
	var tal := PackedVector2Array([
		lock_pt + Vector2(-2.2, -5.2), lock_pt + Vector2(2.5, -4.2),
		lock_pt + Vector2(2.1, 5.5), lock_pt + Vector2(-2.5, 4.5),
	])
	ci.draw_colored_polygon(tal, Color("ebd078"))
	ci.draw_polyline(tal + PackedVector2Array([tal[0]]), House.O, 0.8)
	ci.draw_line(lock_pt + Vector2(0.0, -3.2), lock_pt + Vector2(-0.3, 3.4), Color("c43826"), 1.1)
