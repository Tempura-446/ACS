class_name AegisView
## The mountain guarding formation 护山大阵 (0.21.2 + 0.21.3):
## Carved spirit-jade pillars and 13 distinct formation domes matching `Charts.KINDS`.

const RIBS := 30
const RINGS := 7
const SIGNS := [7, 3, 5, 1, 6, 2, 4, 0]  ## the eight trigrams (八卦), one bit per unbroken line

## Palette overrides per formation kind (primary light, bright highlight, shadow tint).
const LOOK := {
	"plain": {"main": Color("f6c34d"), "hi": Color("fff4c4"), "deep": Color("5a3b0c")},
	"mist": {"main": Color("7ed8dc"), "hi": Color("e8ffff"), "deep": Color("1e4e5c")},
	"ridge": {"main": Color("d9a24b"), "hi": Color("ffe7b0"), "deep": Color("543818")},
	"spring": {"main": Color("58cc7a"), "hi": Color("d4ffdc"), "deep": Color("164a28")},
	"swords": {"main": Color("b8d4ea"), "hi": Color("f4fbff"), "deep": Color("2a425c")},
	"mirror": {"main": Color("5eb8f2"), "hi": Color("e8f8ff"), "deep": Color("163d66")},
	"flame": {"main": Color("ff6c36"), "hi": Color("ffe29c"), "deep": Color("6b180c")},
	"wheel": {"main": Color("6ed490"), "hi": Color("fff4cc"), "deep": Color("264a38")},
	"stars": {"main": Color("5a8ef0"), "hi": Color("e2f0ff"), "deep": Color("121e4f")},
	"dragon": {"main": Color("e8b242"), "hi": Color("fff2b8"), "deep": Color("5c3d0e")},
	"thunder": {"main": Color("b272ff"), "hi": Color("fff4c8"), "deep": Color("32165c")},
	"primal": {"main": Color("f2d57c"), "hi": Color("ffffff"), "deep": Color("2a3c4a")},
	"void": {"main": Color("9ab0f2"), "hi": Color("f5f0ff"), "deep": Color("1c183d")},
}

const WHEEL_ELS := ["wood", "fire", "earth", "metal", "water"]
const C_LOW_INK := Color("ff6c3a")
const C_LOW_HI := Color("ffe8b8")
const C_WHEEL_WARM := Color("ffe9a6")
const C_PRIMAL_A := Color("f6d67a")
const C_PRIMAL_B := Color("68c4d8")
const C_VOID_A := Color("3a2b78")
const C_VOID_B := Color("b6ccff")
const C_STARS_A := Color("1f357a")
const C_STARS_B := Color("78b8ff")
const C_FLAME_A := Color("ff4d24")
const C_FLAME_B := Color("ffd066")
const C_FLAME_OUT := Color("ff5c24")
const C_FLAME_IN := Color("ffe28a")
const C_EMBER := Color("ffd46e")
const C_BLOSSOM := Color("ffb8cc")
const C_SPRING_MOTE := Color("a8ffbe")
const C_SWORD_BLADE := Color("eef9ff")
const C_SWORD_GLOW := Color("7ec8ff")
const C_SWORD_GUARD := Color("ffe6a0")
const C_SWORD_HILT := Color("d8b262")
const C_VOID_GLOW_A := Color("a28cff")
const C_VOID_BLADE_B := Color("d8ecff")
const C_VOID_GLOW_B := Color("7098ff")
const C_STAR_LINE := Color("a8d2ff")
const C_STAR_GLOW := Color("8cc8ff")
const C_STAR_CROSS := Color("e6f4ff")
const C_THUNDER_GLOW := Color("b46eff")
const C_THUNDER_CORE := Color("fff8cc")
const C_CRACK := Color("ff9e66")

## One formation pillar at 0, 0 (carved lotus-jade stele + floating spirit orb; shattered when `down`).
static func pillar(ci: CanvasItem, down: bool, lit: bool) -> void:
	var stone := Color("8c93a3")
	var jade := Color("599e90")
	var bronze := Color("b88b43")
	var glow := Color("ffea9e") if lit else Color("9db2a6")

	# Soft ground shadow + etched base circle
	Art.oval(ci, Vector2(1.5, 2.0), Vector2(18.0, 9.0), Color(0.06, 0.05, 0.04, 0.34))
	if not down:
		House.ring(ci, 0, 0, 0.4, 14.5, Color(glow, 0.65 if lit else 0.25), 1.6 if lit else 1.0)

	# Stepped carved granite plinth + bronze collar
	House.box(ci, -10, -10, 0, 20, 20, 4, stone.darkened(0.22))
	House.box(ci, -8, -8, 4, 16, 16, 3.5, stone.darkened(0.08))
	House.box(ci, -7, -7, 7.5, 14, 14, 1.5, bronze.darkened(0.18))

	if down:
		# Shattered stele stump with jagged crack + fallen drum & rubble
		House.box(ci, -5.5, -5.5, 9, 11, 11, 9, stone.darkened(0.28))
		ci.draw_polyline(PackedVector2Array([House.p3(-4, 5.5, 18), House.p3(-1, 5.5, 13), House.p3(2, 5.5, 16), House.p3(4.5, 5.5, 11)]), Look.INK, 1.6)
		House.box(ci, 8, -3, 0, 10, 8, 6, stone.darkened(0.24))
		House.box(ci, -13, 6, 0, 6, 5, 3, stone.darkened(0.32))
		# Dim cracked jade shard
		ci.draw_circle(House.p3(12, 1, 6.5), 2.4, jade.darkened(0.45))
		return

	# Main carved granite & jade-inlaid obelisk shaft
	House.box(ci, -5.5, -5.5, 9, 11, 11, 35, stone)
	# Bronze reinforcement rings at lower & upper third
	House.box(ci, -6.2, -6.2, 20, 12.4, 12.4, 2.2, bronze)
	House.box(ci, -6.2, -6.2, 34, 12.4, 12.4, 2.2, bronze)
	# Carved lotus-scroll capital
	House.box(ci, -7.5, -7.5, 44, 15, 15, 3.5, stone.lightened(0.12))
	House.box(ci, -8.5, -8.5, 47.5, 17, 17, 2.5, bronze.lightened(0.1))
	# Four upturned lotus petals cradling the spirit orb
	for corner: Vector2 in [Vector2(-7, 7), Vector2(7, 7), Vector2(7, -7), Vector2(-7, -7)]:
		var p0 := House.p3(corner.x * 0.72, corner.y * 0.72, 49.5)
		var p1 := House.p3(corner.x * 1.12, corner.y * 1.12, 54.5)
		ci.draw_line(p0, p1, Look.INK, 3.2, true)
		ci.draw_line(p0, p1, jade.lightened(0.25 if lit else 0.05), 1.6, true)

	# Glowing Daoist talisman runes engraved on both south (+y) and east (+x) faces
	var rune_s := glow if lit else Color("bfa362", 0.75)
	var rune_e := glow.darkened(0.22) if lit else Color("8f7a4a", 0.65)
	for z: float in [14.0, 26.5, 39.0]:
		ci.draw_line(House.p3(-2.6, 5.6, z), House.p3(2.6, 5.6, z), rune_s, 1.6)
		ci.draw_line(House.p3(0, 5.6, z - 2.6), House.p3(0, 5.6, z + 3.2), rune_s, 1.6)
		ci.draw_line(House.p3(5.6, -2.6, z), House.p3(5.6, 2.6, z), rune_e, 1.4)
		ci.draw_line(House.p3(5.6, 0, z - 2.4), House.p3(5.6, 0, z + 2.8), rune_e, 1.4)

	# Floating luminous spirit pearl above the capital
	var orb := House.p3(0, 0, 58.5)
	if lit:
		ci.draw_circle(orb, 11.5, Color(glow, 0.20))
		ci.draw_circle(orb, 8.2, Color(glow, 0.36))
	ci.draw_circle(orb, 5.6, Look.INK)
	ci.draw_circle(orb, 4.4, glow if lit else jade.lightened(0.18))
	ci.draw_circle(orb + Vector2(-1.3, -1.4), 1.6, Color(1, 1, 0.96, 0.92 if lit else 0.55))

static func _sign(over: CanvasItem, at: Vector2, i: int, ink: Color, thick: float) -> void:
	for r in 3:
		var y := at.y - 8 + r * 8
		if SIGNS[i] >> r & 1:
			over.draw_line(Vector2(at.x - 11, y), Vector2(at.x + 11, y), ink, 2.8 * thick, true)
		else:
			over.draw_line(Vector2(at.x - 11, y), Vector2(at.x - 3, y), ink, 2.8 * thick, true)
			over.draw_line(Vector2(at.x + 3, y), Vector2(at.x + 11, y), ink, 2.8 * thick, true)

## Points along the outline, evenly spread.
static func _rim(pts: PackedVector2Array) -> PackedVector2Array:
	var long := 0.0
	for i in pts.size(): long += pts[i].distance_to(pts[(i + 1) % pts.size()])
	if long <= 0.001: return pts
	var out := PackedVector2Array()
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var n := maxi(1, roundi(a.distance_to(b) / long * RIBS))
		for k in n: out.append(a.lerp(b, k / float(n)))
	return out

static func _dome_pt(mid: Vector2, rim_pt: Vector2, tall: float, up: float) -> Vector2:
	var wide := sqrt(maxf(0.0, 1.0 - up * up))
	return Art.iso(mid + (rim_pt - mid) * wide + Vector2(0.5, 0.5)) - Vector2(0, tall * up)

static func _rim_sample(rim: PackedVector2Array, frac: float) -> Vector2:
	var n := rim.size()
	if n == 0: return Vector2.ZERO
	var k := fposmod(frac, 1.0) * float(n)
	var i0 := int(k) % n
	return rim[i0].lerp(rim[(i0 + 1) % n], fposmod(k, 1.0))

static func dome(over: CanvasItem, g: Dictionary, planting: bool) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var chart: Dictionary = Charts.now(g) if g.has("charts") else {}
	var kind: String = str(chart.get("kind", "plain")) if not chart.is_empty() else "plain"
	var tier := Charts.tier(chart)
	var pal: Dictionary = LOOK.get(kind, LOOK.plain)
	var gold: Color = pal.main
	var hi: Color = pal.hi
	var deep: Color = pal.deep
	var thick := maxf(1.0, 0.7 / maxf(0.2, over.get_canvas_transform().get_scale().x))

	if planting:
		var c := Aegis.heart(g)
		var far := Aegis.far(g)
		var ring := PackedVector2Array()
		for i in 49:
			ring.append(Art.iso(c + Vector2.from_angle(i * TAU / 48.0) * far + Vector2(0.5, 0.5)))
		over.draw_polyline(ring, Color(Look.INK, 0.45), 4.2 * thick, true)
		over.draw_polyline(ring, Color(gold.lightened(0.25), 0.82), 2.0 * thick, true)
		for k in 8:
			var a := k * TAU / 8.0
			var p0 := Art.iso(c + Vector2.from_angle(a) * (far - 0.6) + Vector2(0.5, 0.5))
			var p1 := Art.iso(c + Vector2.from_angle(a) * (far + 0.5) + Vector2(0.5, 0.5))
			over.draw_line(p0, p1, Color(hi, 0.85), 2.2 * thick, true)

	var pts := Aegis.shape(g)
	if pts.size() < 3: return
	var area := Aegis.area(pts)
	if area <= 0.001: return
	var tall := 17.0 * sqrt(area)
	var rim := _rim(pts)
	var n := rim.size()
	if n < 3: return
	var mid := Vector2.ZERO
	for p in rim: mid += p
	mid /= float(n)
	var mid_iso := Art.iso(mid + Vector2(0.5, 0.5))
	var foot := PackedVector2Array()
	foot.resize(n + 1)
	for i in n:
		foot[i] = Art.iso(rim[i] + Vector2(0.5, 0.5))
	foot[n] = foot[0]

	if not g.aegis.up:
		over.draw_polyline(foot, Color(Look.INK, 0.45), 5.0 * thick, true)
		over.draw_polyline(foot, Color(gold, 0.92), 2.6 * thick, true)
		return

	var full: float = clampf(float(g.aegis.power), 0.0, 1.0)
	var firm := 0.48 + 0.52 * full
	if full < 0.3: firm *= 0.8 + 0.2 * sin(now * 13.0)
	var ink := C_LOW_INK.lerp(gold, clampf(full * 2.1, 0.0, 1.0))
	var bright := C_LOW_HI.lerp(hi, clampf(full * 2.0, 0.0, 1.0))

	# 1. Ground shading veil (tinted by formation deep tone so light pops on both grass and snow)
	over.draw_colored_polygon(foot.slice(0, n), Color(deep, (0.14 if (kind == "stars" or kind == "void") else 0.11) * firm))

	# Ground-level leyline conduits for dragon-vein / Heaven-tier formations
	if kind == "dragon" or tier >= 4:
		var heart_iso := Art.iso(Aegis.heart(g) + Vector2(0.5, 0.5))
		for p in pts:
			var tip := Art.iso(p + Vector2(0.5, 0.5))
			var ctrl := heart_iso.lerp(tip, 0.5) + Vector2(0, sin(now * 2.0 + p.x) * 6.0)
			var ley := PackedVector2Array([heart_iso, ctrl, tip])
			over.draw_polyline(ley, Color(ink, 0.32 * firm), 5.0 * thick, true)
			over.draw_polyline(ley, Color(bright, 0.72 * firm), 1.8 * thick, true)

	# 2. Shimmering translucent dome shell mesh (pre-sized buffers & hoisted ring/column invariants)
	var vert_count := (RINGS + 1) * n
	var spots := PackedVector2Array()
	var inks := PackedColorArray()
	spots.resize(vert_count)
	inks.resize(vert_count)

	var wave_speed := 2.4 if (kind == "flame" or kind == "thunder") else 1.4
	var extra_a := 0.04 if (kind == "mist" or kind == "stars" or kind == "void") else 0.0
	var is_wheel := kind == "wheel"
	var is_primal := kind == "primal"
	var is_void := kind == "void"
	var is_stars := kind == "stars"
	var is_flame := kind == "flame"

	# Precompute column-invariant colors for wheel & primal once per frame (n instead of 8*n)
	var col_cols := PackedColorArray()
	if is_wheel or is_primal:
		col_cols.resize(n)
		for i in n:
			if is_wheel:
				var seg := fposmod(float(i) / float(n) * 5.0 + now * 0.25, 5.0)
				var e0: Color = Look.EL[WHEEL_ELS[int(seg) % 5]]
				var e1: Color = Look.EL[WHEEL_ELS[(int(seg) + 1) % 5]]
				col_cols[i] = e0.lerp(e1, fposmod(seg, 1.0)).lerp(C_WHEEL_WARM, 0.18)
			else:
				var split := 0.5 + 0.5 * sin(float(i) * TAU / float(n) + now * 0.45)
				col_cols[i] = C_PRIMAL_A.lerp(C_PRIMAL_B, split)

	for r in RINGS + 1:
		var up := r / float(RINGS)
		var wide := sqrt(maxf(0.0, 1.0 - up * up))
		var ring_falloff := 0.38 * pow(1.0 - up, 1.45) + 0.11 + extra_a
		var ring_col := ink
		if is_void: ring_col = C_VOID_A.lerp(C_VOID_B, up * 0.65 + 0.2)
		elif is_stars: ring_col = C_STARS_A.lerp(C_STARS_B, up * 0.55)
		elif is_flame: ring_col = C_FLAME_A.lerp(C_FLAME_B, up * 0.72)
		var y_lift := Vector2(0, tall * up)
		var row_base := r * n
		var phase_r := now * wave_speed - up * 5.0
		for i in n:
			var idx_v := row_base + i
			spots[idx_v] = Art.iso(mid + (rim[i] - mid) * wide + Vector2(0.5, 0.5)) - y_lift
			var base_col := col_cols[i] if (is_wheel or is_primal) else ring_col
			var wave := 0.5 + 0.5 * sin(phase_r + float(i) * TAU * 3.0 / float(n))
			inks[idx_v] = Color(base_col, (ring_falloff + 0.10 * wave) * firm)

	var idx := PackedInt32Array()
	idx.resize(RINGS * n * 6)
	var ptr := 0
	for r in RINGS:
		var row := r * n
		for i in n:
			var a := row + i
			var b := row + (i + 1) % n
			idx[ptr] = a
			idx[ptr + 1] = b
			idx[ptr + 2] = a + n
			idx[ptr + 3] = b
			idx[ptr + 4] = b + n
			idx[ptr + 5] = a + n
			ptr += 6
	RenderingServer.canvas_item_add_triangle_array(over.get_canvas_item(), idx, spots, inks)

	# 3. Luminous ground perimeter conduit + sky silhouette rim
	over.draw_polyline(foot, Color(ink, 0.42 * firm), 9.5 * thick, true)
	over.draw_polyline(foot, Color(bright, 0.94 * firm), 2.8 * thick, true)
	var bowl := Geometry2D.convex_hull(spots)
	if bowl.size() >= 2:
		over.draw_polyline(bowl, Color(ink, 0.36 * firm), 7.5 * thick, true)
		over.draw_polyline(bowl, Color(bright, 0.85 * firm), 2.2 * thick, true)

	# 4. Pillar-to-apex meridian ribs
	for i in pts.size():
		var rib := PackedVector2Array()
		rib.resize(13)
		for r in 13:
			rib[r] = _dome_pt(mid, pts[i], tall, r / 12.0)
		over.draw_polyline(rib, Color(ink, 0.35 * firm), 4.2 * thick, true)
		over.draw_polyline(rib, Color(bright, 0.68 * firm), 1.8 * thick, true)

	# 5. Signature visual motif unique to each of the 13 formation charts
	_draw_motif(over, kind, rim, mid, mid_iso, tall, ink, bright, firm, thick, now, g)

	# 6. Rotating Eight Trigrams (八卦) ring around the dome
	var sign_count := 8
	var speed := 0.018 if tier >= 3 else 0.012
	for i in sign_count:
		var p := _rim_sample(rim, i / float(sign_count) + now * speed)
		var at := _dome_pt(mid, p, tall, 0.36)
		_sign(over, at, i, Color(bright, 0.84 * firm), thick)

	# 7. Apex crown seal (scales up in intricacy with formation tier)
	var apex := mid_iso - Vector2(0, tall)
	_draw_apex(over, kind, tier, apex, ink, bright, firm, thick, now)

	# 8. Low-power instability cracks (< 35% power)
	if full < 0.35:
		var stress := clampf((0.35 - full) / 0.35, 0.0, 1.0)
		for k in 3:
			var p := _rim_sample(rim, 0.17 + k * 0.33 + floorf(now * 2.0) * 0.07)
			var c0 := _dome_pt(mid, p, tall, 0.48)
			var crack := PackedVector2Array([
				c0 + Vector2(-14, -10), c0 + Vector2(-3, -2),
				c0 + Vector2(-6, 6), c0 + Vector2(8, 14),
			])
			over.draw_polyline(crack, Color(C_CRACK, 0.72 * stress), 2.0 * thick, true)

	# 9. Impact shockwave rings & spirit sparks where raiders strike the dome
	for x: Array in g.aegis.hits:
		if x.size() < 2 or not (x[0] is Vector2 or x[0] is Vector2i): continue
		var age: float = (float(g.time) - float(x[1])) / 12.0
		if age < 0.0 or age > 1.0: continue
		var at := Art.iso(Vector2(x[0]) + Vector2(0.5, 0.5)) - Vector2(0, 22)
		var fade := 1.0 - age
		over.draw_circle(at, 11.0 * fade, Color(bright, 0.52 * fade))
		over.draw_arc(at, 8.0 + age * 36.0, 0, TAU, 28, Color(bright, 0.88 * fade), 2.6 * thick, true)
		over.draw_arc(at, 4.0 + age * 22.0, 0, TAU, 24, Color(ink, 0.65 * fade), 1.6 * thick, true)
		for sp in 5:
			var ang := float(sp) * TAU / 5.0 + float(x[1]) * 1.7
			var s0 := at + Vector2.from_angle(ang) * (6.0 + age * 14.0)
			var s1 := at + Vector2.from_angle(ang) * (12.0 + age * 28.0)
			over.draw_line(s0, s1, Color(1.0, 0.96, 0.82, 0.82 * fade), 1.5 * thick, true)

# ==============================================================================
# 13 Unique Formation Motifs (`Charts.KINDS`)
# ==============================================================================

static func _draw_motif(over: CanvasItem, kind: String, rim: PackedVector2Array, mid: Vector2, mid_iso: Vector2, tall: float, ink: Color, bright: Color, firm: float, thick: float, now: float, g: Dictionary) -> void:
	match kind:
		"plain":
			# Serene horizontal meridian halo band
			_draw_latitude(over, rim, mid, tall, 0.58, Color(bright, 0.45 * firm), 1.6 * thick)
		"mist":
			# Billowing cloud-sea puffs curling around the lower dome skirt (lightweight layered circles)
			var mist_a := Color(0.86, 0.98, 0.99, 0.22 * firm)
			var mist_b := Color(1.0, 1.0, 1.0, 0.20 * firm)
			for i in 14:
				var u := float(i) / 14.0 + now * 0.015
				var p := _rim_sample(rim, u)
				var at := _dome_pt(mid, p, tall, 0.16 + 0.08 * sin(now * 0.9 + i))
				var rad := (15.0 + float(i % 3) * 4.5) * thick
				over.draw_circle(at + Vector2(-rad * 0.45, 0), rad * 0.72, mist_a)
				over.draw_circle(at + Vector2(rad * 0.45, 0), rad * 0.72, mist_a)
				over.draw_circle(at + Vector2(0, -rad * 0.22), rad * 0.68, mist_b)
		"ridge":
			# Reinforced mountain-bastion bands & single continuous stone-shield chevron polyline
			_draw_latitude(over, rim, mid, tall, 0.30, Color(bright, 0.62 * firm), 2.2 * thick)
			_draw_latitude(over, rim, mid, tall, 0.62, Color(bright, 0.55 * firm), 2.0 * thick)
			var zig := PackedVector2Array()
			zig.resize(25)
			for i in 25:
				var p := _rim_sample(rim, float(i) / 24.0)
				zig[i] = _dome_pt(mid, p, tall, 0.30 if i % 2 == 0 else 0.54)
			over.draw_polyline(zig, Color(bright, 0.54 * firm), 1.7 * thick, true)
		"spring":
			# Rising jade Qi motes and drifting spring blossom petals spiralling upward
			for i in 24:
				var up := fposmod(now * 0.14 + float(i) * 0.0417, 0.92)
				var ang := float(i) * 0.37 + now * 0.04 + up * 0.18
				var p := _rim_sample(rim, ang)
				var at := _dome_pt(mid, p, tall, up)
				var col := C_BLOSSOM if i % 4 == 0 else C_SPRING_MOTE
				var r := (2.6 if i % 4 == 0 else 2.2) * thick
				over.draw_circle(at, r * 1.6, Color(col, 0.26 * firm * (1.0 - up * 0.5)))
				over.draw_circle(at, r, Color(col, 0.85 * firm * (1.0 - up * 0.4)))
		"swords":
			# Orbiting Ten Thousand Swords array (12 hovering spirit blades pointing outward)
			_draw_latitude(over, rim, mid, tall, 0.62, Color(bright, 0.52 * firm), 1.6 * thick)
			var blade_c := Color(C_SWORD_BLADE, 0.92 * firm)
			var glow_c := Color(C_SWORD_GLOW, 0.45 * firm)
			for i in 12:
				var frac := float(i) / 12.0 + now * 0.045
				var p := _rim_sample(rim, frac)
				var at := _dome_pt(mid, p, tall, 0.58 + 0.04 * sin(now * 3.0 + i))
				var out_dir := (Art.iso(p + Vector2(0.5, 0.5)) - mid_iso).normalized()
				var dir := (out_dir + Vector2(0, 0.45)).normalized()
				_draw_spirit_sword(over, at, dir, 17.0 * thick, blade_c, glow_c, thick)
		"mirror":
			# Crystalline reflective facets & sweeping specular prism highlights
			_draw_latitude(over, rim, mid, tall, 0.45, Color(bright, 0.68 * firm), 2.0 * thick)
			for i in 10:
				var f0 := float(i) / 10.0 + now * 0.01
				var f1 := (float(i) + 0.5) / 10.0 + now * 0.01
				var a := _dome_pt(mid, _rim_sample(rim, f0), tall, 0.20)
				var b := _dome_pt(mid, _rim_sample(rim, f1), tall, 0.50)
				var c := _dome_pt(mid, _rim_sample(rim, f0 + 0.1), tall, 0.74)
				var shine := 0.5 + 0.5 * sin(now * 2.2 + i * 1.1)
				over.draw_polyline(PackedVector2Array([a, b, c]), Color(bright, (0.38 + 0.45 * shine) * firm), 1.8 * thick, true)
				over.draw_circle(b, 3.2 * thick * shine, Color(1, 1, 1, 0.68 * firm * shine))
		"flame":
			# Rising stylized Daoist fire tongues around the perimeter + floating embers
			var flame_out := Color(C_FLAME_OUT, 0.42 * firm)
			var flame_in := Color(C_FLAME_IN, 0.65 * firm)
			for i in 18:
				var p := _rim_sample(rim, float(i) / 18.0)
				var base := Art.iso(p + Vector2(0.5, 0.5))
				var h := (14.0 + 7.0 * sin(now * 6.5 + i * 1.7)) * thick
				var sway := sin(now * 5.0 + i * 2.1) * 4.0 * thick
				over.draw_colored_polygon(PackedVector2Array([
					base + Vector2(-5.5 * thick, 0), base + Vector2(sway, -h), base + Vector2(5.5 * thick, 0),
				]), flame_out)
				over.draw_colored_polygon(PackedVector2Array([
					base + Vector2(-2.6 * thick, 0), base + Vector2(sway * 0.7, -h * 0.62), base + Vector2(2.6 * thick, 0),
				]), flame_in)
			for i in 16:
				var up := fposmod(now * 0.22 + float(i) * 0.0625, 0.90)
				var at := _dome_pt(mid, _rim_sample(rim, float(i) * 0.29 + sin(up * 4.0) * 0.02), tall, up)
				over.draw_circle(at, 2.2 * thick, Color(C_EMBER, 0.85 * firm * (1.0 - up)))
		"wheel":
			# Five-Element (五行) rotating orbital halo with 5 radiant elemental spirit pearls
			_draw_latitude(over, rim, mid, tall, 0.50, Color(bright, 0.50 * firm), 1.8 * thick)
			for i in 5:
				var frac := float(i) / 5.0 + now * 0.055
				var p := _rim_sample(rim, frac)
				var at := _dome_pt(mid, p, tall, 0.50)
				var ecol: Color = Look.EL[WHEEL_ELS[i]]
				over.draw_circle(at, 11.0 * thick, Color(ecol, 0.34 * firm))
				over.draw_circle(at, 6.2 * thick, Color(ecol.lightened(0.35), 0.92 * firm))
				over.draw_circle(at, 2.8 * thick, Color(1, 1, 0.95, 0.92 * firm))
		"stars":
			# Celestial star-chart dome: twinkling stars linked by golden constellation lines (brighter at night)
			var hr: float = Brain.hour(g) if g.has("time") else 12.0
			var night_boost := 1.25 if (hr < 6.0 or hr >= 19.0) else 1.0
			var star_pts := PackedVector2Array()
			star_pts.resize(16)
			for i in 16:
				var up := 0.24 + fposmod(float(i) * 0.19, 0.64)
				var p := _rim_sample(rim, float(i) / 16.0 + now * 0.008)
				star_pts[i] = _dome_pt(mid, p, tall, up)
			var line_a := Color(C_STAR_LINE, 0.42 * firm * minf(1.2, night_boost))
			var line_b := Color(C_STAR_LINE, 0.28 * firm * minf(1.2, night_boost))
			for i in range(0, 15, 2):
				over.draw_line(star_pts[i], star_pts[i + 1], line_a, 1.2 * thick, true)
				if i + 2 < 16:
					over.draw_line(star_pts[i + 1], star_pts[i + 2], line_b, 1.0 * thick, true)
			var s_glow := Color(C_STAR_GLOW, 0.28 * firm)
			var s_core := Color(1, 1, 1, 0.94 * firm)
			var s_cross := Color(C_STAR_CROSS, 0.65 * firm)
			for i in 16:
				var at := star_pts[i]
				var tw := (0.65 + 0.35 * sin(now * 3.8 + i * 1.9)) * night_boost
				var r := (3.2 if i % 3 == 0 else 2.0) * thick * tw
				over.draw_circle(at, r * 2.1, s_glow)
				over.draw_circle(at, r, s_core)
				over.draw_line(at + Vector2(-r * 2.2, 0), at + Vector2(r * 2.2, 0), s_cross, 1.0 * thick, true)
				over.draw_line(at + Vector2(0, -r * 2.2), at + Vector2(0, r * 2.2), s_cross, 1.0 * thick, true)
		"dragon":
			# Twin undulating golden earth-vein dragon ribbons coiling from base to crown
			var coil := PackedVector2Array()
			coil.resize(22)
			for d_idx in 2:
				for k in 22:
					var u := float(k) / 21.0
					var frac := float(d_idx) * 0.5 + u * 0.85 + now * 0.03
					coil[k] = _dome_pt(mid, _rim_sample(rim, frac), tall, 0.08 + u * 0.82)
				over.draw_polyline(coil, Color(ink, 0.42 * firm), 6.5 * thick, true)
				over.draw_polyline(coil, Color("fff3bc", 0.88 * firm), 2.4 * thick, true)
				var head := coil[21]
				over.draw_circle(head, 6.2 * thick, Color("ffd866", 0.45 * firm))
				over.draw_circle(head, 3.2 * thick, Color("fffbe0", 0.95 * firm))
		"thunder":
			# Nine Heavens crackling violet-gold lightning arcs jumping across the upper dome
			_draw_latitude(over, rim, mid, tall, 0.66, Color("d8a6ff", 0.58 * firm), 2.0 * thick)
			var t_glow := Color(C_THUNDER_GLOW, 0.48 * firm)
			var t_core := Color(C_THUNDER_CORE, 0.94 * firm)
			for b in 4:
				var tick := floorf(now * 4.5 + b * 1.3)
				var f0 := fposmod(float(b) * 0.25 + tick * 0.13, 1.0)
				var f1 := fposmod(f0 + 0.14, 1.0)
				var a := _dome_pt(mid, _rim_sample(rim, f0), tall, 0.72)
				var c := _dome_pt(mid, _rim_sample(rim, f1), tall, 0.26)
				var m1 := a.lerp(c, 0.35) + Vector2(sin(tick * 7.0 + b) * 14.0 * thick, -5.0 * thick)
				var m2 := a.lerp(c, 0.68) + Vector2(cos(tick * 9.0 + b) * 14.0 * thick, 5.0 * thick)
				var bolt := PackedVector2Array([a, m1, m2, c])
				over.draw_polyline(bolt, t_glow, 5.0 * thick, true)
				over.draw_polyline(bolt, t_core, 1.8 * thick, true)
		"primal":
			# Counter-rotating Yin-Yang dual latitude rings + luminous pearl motes
			_draw_latitude(over, rim, mid, tall, 0.44, Color("ffe8a6", 0.55 * firm), 1.8 * thick)
			_draw_latitude(over, rim, mid, tall, 0.68, Color("a6f0ff", 0.55 * firm), 1.8 * thick)
			var p_gold := Color("fff4c2", 0.85 * firm)
			var p_jade := Color("c4f6ff", 0.85 * firm)
			for i in 10:
				var p1 := _rim_sample(rim, float(i) / 10.0 + now * 0.03)
				var p2 := _rim_sample(rim, float(i) / 10.0 - now * 0.03)
				over.draw_circle(_dome_pt(mid, p1, tall, 0.44), 3.0 * thick, p_gold)
				over.draw_circle(_dome_pt(mid, p2, tall, 0.68), 2.8 * thick, p_jade)
		"void":
			# Great Void Sword Domain: dual counter-orbiting rings of radiant astral swords
			_draw_latitude(over, rim, mid, tall, 0.48, Color("c8b8ff", 0.55 * firm), 1.8 * thick)
			_draw_latitude(over, rim, mid, tall, 0.74, Color("e8f4ff", 0.65 * firm), 2.0 * thick)
			var b1 := Color(1, 1, 1, 0.94 * firm)
			var g1 := Color(C_VOID_GLOW_A, 0.50 * firm)
			var b2 := Color(C_VOID_BLADE_B, 0.88 * firm)
			var g2 := Color(C_VOID_GLOW_B, 0.45 * firm)
			for i in 14:
				var frac := float(i) / 14.0 + now * 0.055
				var p := _rim_sample(rim, frac)
				var at := _dome_pt(mid, p, tall, 0.48)
				var out_dir := (Art.iso(p + Vector2(0.5, 0.5)) - mid_iso).normalized()
				_draw_spirit_sword(over, at, (out_dir + Vector2(0, 0.35)).normalized(), 19.0 * thick, b1, g1, thick)
			for i in 8:
				var frac := float(i) / 8.0 - now * 0.04
				var p := _rim_sample(rim, frac)
				var at := _dome_pt(mid, p, tall, 0.74)
				_draw_spirit_sword(over, at, Vector2(0, 1), 15.0 * thick, b2, g2, thick)

static func _draw_apex(over: CanvasItem, kind: String, tier: int, apex: Vector2, ink: Color, bright: Color, firm: float, thick: float, now: float) -> void:
	var r := (12.0 + float(tier) * 3.5) * thick
	over.draw_circle(apex, r * 1.4, Color(ink, 0.24 * firm))
	over.draw_arc(apex, r, 0, TAU, 32, Color(bright, 0.82 * firm), 2.0 * thick, true)
	if kind == "primal":
		# Rotating Taiji (太极) harmony seal at crown
		var a := now * 0.9
		var d := Vector2.from_angle(a) * (r * 0.46)
		over.draw_circle(apex + d, r * 0.42, Color("fff6d2", 0.88 * firm))
		over.draw_circle(apex - d, r * 0.42, Color("3c8da6", 0.82 * firm))
		over.draw_circle(apex + d, r * 0.14, Color("2a5a6e", 0.92 * firm))
		over.draw_circle(apex - d, r * 0.14, Color("fff9e0", 0.92 * firm))
	elif tier >= 3:
		# Star / lotus crown geometry for Heaven & Earth tier formations
		var spokes := 8 if kind == "void" else 6
		var pts := PackedVector2Array()
		pts.resize(spokes * 2 + 1)
		for k in spokes * 2:
			var ang := now * 0.55 + float(k) * TAU / float(spokes * 2)
			var rad := r * (1.22 if k % 2 == 0 else 0.55)
			pts[k] = apex + Vector2.from_angle(ang) * rad
		pts[spokes * 2] = pts[0]
		over.draw_polyline(pts, Color(bright, 0.86 * firm), 1.6 * thick, true)
		over.draw_circle(apex, 3.6 * thick, Color(1, 1, 0.96, 0.92 * firm))
	else:
		over.draw_circle(apex, 3.2 * thick, Color(bright, 0.88 * firm))

static func _draw_latitude(over: CanvasItem, rim: PackedVector2Array, mid: Vector2, tall: float, up: float, col: Color, width: float) -> void:
	var n := rim.size()
	if n < 2: return
	var line := PackedVector2Array()
	line.resize(n + 1)
	for i in n:
		line[i] = _dome_pt(mid, rim[i], tall, up)
	line[n] = line[0]
	over.draw_polyline(line, col, width, true)

static func _draw_spirit_sword(over: CanvasItem, center: Vector2, dir: Vector2, length: float, blade_col: Color, glow_col: Color, thick: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var tip := center + dir * (length * 0.62)
	var guard := center - dir * (length * 0.18)
	var pommel := center - dir * (length * 0.38)
	over.draw_line(pommel, tip, glow_col, 4.6 * thick, true)
	over.draw_line(guard, tip, blade_col, 2.0 * thick, true)
	over.draw_line(guard - perp * (4.2 * thick), guard + perp * (4.2 * thick), Color(C_SWORD_GUARD, blade_col.a), 1.9 * thick, true)
	over.draw_line(pommel, guard, Color(C_SWORD_HILT, blade_col.a), 1.5 * thick, true)
