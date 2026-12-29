class_name QiArt
## Painterly Feng Shui spirit-sight visuals (1.8.0 风水大局): smooth C1 calligraphic Qi ribbons,
## gliding spirit-mote comets, isometric mountain spirit springs, doorway pooling & road-rush markers,
## obstructed door seals, and court elemental resonance arcs. `draw` runs every frame while Qi sight is active.

const LOW := Color("2f8f9c")
const HIGH := Color("35e0c0")
const DRY := Color("8d8f98")
const GOLD_QI := Color("ffe69a")
const SHA := Color("e86442")
const FLAT := Vector2(1.0, 0.5)

static var _lines := {}  ## cached geometry for the current QiFlow field & terrain heights

static func _mid(p: Vector2i) -> Vector2:
	return Art.iso(Vector2(p) + Vector2(0.5, 0.5))

static func _band_idx(much: float) -> int:
	return 2 if much >= 0.6 else (1 if much >= 0.3 else 0)

static func _append_seg(bands: Array, idx: int, a: Vector2, b: Vector2) -> void:
	if a.distance_squared_to(b) < 0.01: return
	var arr: PackedVector2Array = bands[idx]
	arr.append(a)
	arr.append(b)
	bands[idx] = arr

static func _iso_ring(at: Vector2, r: float, segs: int, a0 := 0.0, a1 := TAU) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs + 1:
		var a := lerpf(a0, a1, i / float(segs))
		pts.append(at + Vector2.from_angle(a) * FLAT * r)
	return pts

static func _sample_path(pts: PackedVector2Array, lens: PackedFloat32Array, dist: float) -> Vector2:
	var n := pts.size()
	if n == 0: return Vector2.ZERO
	if n == 1 or dist <= 0.0: return pts[0]
	var total := lens[n - 1]
	if dist >= total: return pts[n - 1]
	# Binary search for the segment containing `dist`
	var lo := 0
	var hi := n - 2
	while lo < hi:
		var mid := (lo + hi + 1) >> 1
		if lens[mid] <= dist: lo = mid
		else: hi = mid - 1
	var seg_len := lens[lo + 1] - lens[lo]
	if seg_len < 0.001: return pts[lo]
	return pts[lo].lerp(pts[lo + 1], (dist - lens[lo]) / seg_len)

static func _done_sig(g: Dictionary) -> int:
	var sig := 0
	for r: Dictionary in g.rooms:
		if r.done and not (r.type in Data.OPEN_AIR):
			sig = sig * 31 + int(r.get("id", 0)) + 1
	return sig

static func _work(g: Dictionary) -> Dictionary:
	var f := QiFlow.field(g)
	var dsig := _done_sig(g)
	if _lines and is_same(_lines.of, f) and is_same(_lines.high, Art.high) and is_same(_lines.ramps, Art.ramps) and _lines.dsig == dsig:
		return _lines

	var bands: Array = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
	var seen_seg := {}
	var ways: Array = []
	var dry: Array = []
	var doors: Array = []
	var rushes: Array = []
	var springs := {}

	for r: Dictionary in g.rooms:
		if r.type in Data.OPEN_AIR or not r.done: continue
		var door := Roads.door(r)
		var dp := _mid(door)
		# Check straight road rushing at non-Great-Hall doorway (路冲煞)
		if r.type != "great" and QiFlow.rush(g, door) >= QiFlow.LONG:
			rushes.append([dp, _mid(door + Vector2i.DOWN * 6)])

		var way := QiFlow.course(g, door)
		var door_qi := QiFlow.at(g, door)
		var is_rich := door_qi * QiFlow.FULL >= QiFlow.RICH
		if way.is_empty() or door_qi * QiFlow.FULL < QiFlow.DRY:
			var blocked: bool = f.house.has(door) or g.walls.has(door)
			dry.append([dp, blocked])
			continue

		springs[way[0]] = true
		var shelt: bool = door_qi * QiFlow.FULL >= QiFlow.SOME and QiFlow.sheltered(g, door) == 4
		doors.append([dp, is_rich, shelt])

		var raw := PackedVector2Array()
		for p: Vector2i in way: raw.append(_mid(p))
		var smooth := PackedVector2Array()
		var n := way.size()
		if n == 1:
			smooth.append(raw[0])
		else:
			# Start half-segment: spring center -> first edge midpoint
			var m0 := raw[0].lerp(raw[1], 0.5)
			smooth.append(raw[0])
			smooth.append(m0)
			var k_start := [0, way[0], way[1]]
			if not seen_seg.has(k_start):
				seen_seg[k_start] = true
				_append_seg(bands, _band_idx(QiFlow.at(g, way[0])), raw[0], m0)

			# Interior tiles: C1-smooth quadratic Bezier fillets (both grid bends & terrace elevation steps)
			for i in range(1, n - 1):
				var p_in := raw[i - 1].lerp(raw[i], 0.5)
				var ctrl := raw[i]
				var p_out := raw[i].lerp(raw[i + 1], 0.5)
				var bend := (way[i] - way[i - 1]) != (way[i + 1] - way[i]) or absf((ctrl - p_in).cross(p_out - ctrl)) > 0.5
				var steps := 3 if bend else 1
				var k_tri := [way[i - 1], way[i], way[i + 1]]
				var draw_it := not seen_seg.has(k_tri)
				if draw_it: seen_seg[k_tri] = true
				var b_idx := _band_idx(QiFlow.at(g, way[i]))
				var prev := p_in
				for s_i in range(1, steps + 1):
					var u := s_i / float(steps)
					var inv := 1.0 - u
					var q := p_in * (inv * inv) + ctrl * (2.0 * inv * u) + p_out * (u * u)
					smooth.append(q)
					if draw_it: _append_seg(bands, b_idx, prev, q)
					prev = q

			# End half-segment: last edge midpoint -> doorway center
			var m_end := raw[n - 2].lerp(raw[n - 1], 0.5)
			smooth.append(raw[n - 1])
			var k_end := [2, way[n - 2], way[n - 1]]
			if not seen_seg.has(k_end):
				seen_seg[k_end] = true
				_append_seg(bands, _band_idx(QiFlow.at(g, way[n - 1])), m_end, raw[n - 1])

		# Precompute cumulative arc lengths along the smooth polyline for uniform comet gliding
		var lens := PackedFloat32Array()
		lens.resize(smooth.size())
		var acc := 0.0
		lens[0] = 0.0
		for i in range(1, smooth.size()):
			acc += smooth[i - 1].distance_to(smooth[i])
			lens[i] = acc
		if acc > 8.0:
			ways.append({"pts": smooth, "lens": lens, "total": acc, "rich": is_rich})

	# Cache court elemental resonance links (院落相生 / 相克)
	var ties: Array = []
	for tie: Array in QiFlow.ties(g):
		var ca: Dictionary = tie[0]
		var cb: Dictionary = tie[1]
		var sgn: int = tie[2]
		var ra := Precinct.rect(ca)
		var rb := Precinct.rect(cb)
		var pa := Art.iso(Vector2(ra.position) + Vector2(ra.size) * 0.5)
		var pb := Art.iso(Vector2(rb.position) + Vector2(rb.size) * 0.5)
		var el := QiFlow.court_el(g, ca)
		var col: Color = Look.EL.get(el, HIGH) if sgn > 0 else SHA
		ties.append([pa, pb, sgn, col])

	var spring_pts := PackedVector2Array()
	for s_tile: Vector2i in springs:
		spring_pts.append(_mid(s_tile))

	_lines = {
		"of": f,
		"high": Art.high,
		"ramps": Art.ramps,
		"dsig": dsig,
		"bands": bands,
		"ways": ways,
		"dry": dry,
		"doors": doors,
		"rushes": rushes,
		"springs": spring_pts,
		"ties": ties,
	}
	return _lines

static func draw(ci: CanvasItem, g: Dictionary, t: float, sight: float) -> void:
	if not QiFlow.home(g) or sight <= 0.001: return
	var w := _work(g)
	var lean := WarLight.simple
	var s := clampf(sight, 0.0, 1.0)
	var pulse := 0.88 + 0.12 * sin(t * 2.6)

	# 1. Smooth C1 calligraphic Qi current ribbons in 3 strength tiers (batched draw_multiline)
	var band_cols: Array[Color] = [
		LOW,
		LOW.lerp(HIGH, 0.58),
		HIGH.lerp(GOLD_QI, 0.28),
	]
	for i in 3:
		var segs: PackedVector2Array = w.bands[i]
		if segs.is_empty(): continue
		var c := band_cols[i]
		if not lean:
			ci.draw_multiline(segs, Color(c, (0.16 + i * 0.04) * s), 16.5 + i * 3.5, true)
		ci.draw_multiline(segs, Color(c, (0.42 + i * 0.11) * s), 6.8 + i * 2.0, true)
		ci.draw_multiline(segs, Color(c.lightened(0.50), (0.74 + i * 0.12) * s), 2.0 + i * 0.72, true)

	# 2. Gliding luminous spirit comets (灵光游丝) flowing uniformly from springs to doorways
	var spacing := 135.0 if lean else 108.0
	var speed := 68.0
	for wi in w.ways.size():
		var way: Dictionary = w.ways[wi]
		var pts: PackedVector2Array = way.pts
		var lens: PackedFloat32Array = way.lens
		var total: float = way.total
		var head_col := Color("fff8dc") if way.rich else Color("e8fff8")
		var glow_col := HIGH.lerp(GOLD_QI, 0.45) if way.rich else HIGH
		var dist := fposmod(t * speed + wi * 31.0, spacing)
		while dist < total:
			var head := _sample_path(pts, lens, dist)
			var edge_fade := sin(clampf(dist / total, 0.0, 1.0) * PI)
			var a := clampf(edge_fade * 2.6, 0.0, 1.0) * s
			if a > 0.02:
				if not lean and dist > 6.0:
					# Tapered silk comet tail trailing behind along the curve
					var t1 := _sample_path(pts, lens, maxf(0.0, dist - 9.0))
					var t2 := _sample_path(pts, lens, maxf(0.0, dist - 19.0))
					var t3 := _sample_path(pts, lens, maxf(0.0, dist - 29.0))
					ci.draw_line(head, t1, Color(glow_col, 0.68 * a), 3.4, true)
					ci.draw_line(t1, t2, Color(glow_col, 0.36 * a), 2.2, true)
					ci.draw_line(t2, t3, Color(glow_col, 0.14 * a), 1.2, true)
				ci.draw_circle(head, 5.2, Color(glow_col, 0.32 * a))
				ci.draw_circle(head, 2.5, Color(head_col, 0.96 * a))
			dist += spacing

	# 3. Isometric Mountain Spirit Springs (灵泉出山) with Daoist lotus petals & ripples
	for p: Vector2 in w.springs:
		Art.oval(ci, p, Vector2(24.0, 12.0), Color(HIGH, 0.22 * s * pulse))
		Art.oval(ci, p, Vector2(12.0, 6.0), Color(GOLD_QI, 0.30 * s * pulse))
		# Expanding isometric spring ripple rings flat on the ground
		for k in 2:
			var u := fposmod(t * 0.55 + k * 0.5, 1.0)
			var rr := 6.0 + u * 24.0
			ci.draw_polyline(_iso_ring(p, rr, 24), Color(HIGH.lightened(0.25), (1.0 - u) * 0.78 * s), 1.8, true)
		# Rotating 6-petal isometric Daoist lotus seal around the spring eye
		if not lean:
			var spin := t * 0.65
			for i in 6:
				var ang := i * TAU / 6.0 + spin
				var tip := p + Vector2.from_angle(ang) * FLAT * 14.5
				var l_p := p + Vector2.from_angle(ang - 0.28) * FLAT * 7.5
				var r_p := p + Vector2.from_angle(ang + 0.28) * FLAT * 7.5
				ci.draw_polyline(PackedVector2Array([l_p, tip, r_p]), Color(GOLD_QI, 0.68 * s), 1.3, true)
		# Luminous spring pearl core & subtle rising vapor shimmer
		ci.draw_circle(p, 4.4, Color(HIGH, 0.55 * s))
		ci.draw_circle(p, 2.4, Color("f6fff9", 0.96 * s))
		if not lean:
			var wu := fposmod(t * 0.45 + p.x * 0.02, 1.0)
			ci.draw_circle(p + Vector2(sin(t * 2.0 + p.y) * 2.2, -5.0 - wu * 18.0), 2.0 + wu * 2.4, Color(HIGH.lightened(0.4), sin(wu * PI) * 0.34 * s))

	# 4. Nourished & Sheltered Doorway Pools (得气 / 藏风聚气)
	for d: Array in w.doors:
		var p: Vector2 = d[0]
		var rich: bool = d[1]
		var shelt: bool = d[2]
		var dc := HIGH.lerp(GOLD_QI, 0.42) if rich else HIGH
		Art.oval(ci, p, Vector2(14.0 if rich else 10.5, 7.0 if rich else 5.2), Color(dc, 0.26 * s * pulse))
		ci.draw_polyline(_iso_ring(p, 11.5 if rich else 8.5, 20), Color(dc.lightened(0.25), 0.72 * s), 1.5, true)
		if shelt:
			# Embracing golden-jade double ring signifying sheltered Qi pocket (藏风聚气)
			ci.draw_polyline(_iso_ring(p, 16.5, 24), Color(GOLD_QI, 0.78 * s * pulse), 1.7, true)
			for ci_i in 4:
				var ca := ci_i * PI * 0.5 + t * 0.4
				var cp := p + Vector2.from_angle(ca) * FLAT * 16.5
				ci.draw_circle(cp, 1.8, Color(GOLD_QI, 0.92 * s))

	# 5. Road-Rush Sha Warnings (路冲煞): bold dark-haloed crimson-amber chevrons streaming down straight streets
	for rs: Array in w.rushes:
		var to_p: Vector2 = rs[0]
		var from_p: Vector2 = rs[1]
		var dir := to_p - from_p
		var dist := dir.length()
		if dist < 4.0: continue
		var fwd := dir / dist
		var side := fwd.orthogonal() * 7.8
		ci.draw_line(from_p, to_p, Color(SHA, 0.22 * s), 9.0, true)
		for k in 4:
			var u := fposmod(t * 0.95 + k * 0.25, 1.0)
			var cp := from_p.lerp(to_p, u)
			var a := clampf(sin(u * PI) * 1.4, 0.0, 1.0) * s
			if a <= 0.02: continue
			var chev := PackedVector2Array([cp - fwd * 4.5 - side, cp + fwd * 6.0, cp - fwd * 4.5 + side])
			ci.draw_polyline(chev, Color(0.14, 0.05, 0.04, 0.75 * a), 4.6, true)
			ci.draw_polyline(chev, Color(SHA.lightened(0.12), 0.96 * a), 2.4, true)

	# 6. Court Elemental Resonance Arcs (院落相生 / 相克)
	for tie: Array in w.ties:
		var pa: Vector2 = tie[0]
		var pb: Vector2 = tie[1]
		var sgn: int = tie[2]
		var col: Color = tie[3]
		var lift := clampf(pa.distance_to(pb) * 0.14, 16.0, 48.0)
		var mid := pa.lerp(pb, 0.5) - Vector2(0, lift)
		var arc := PackedVector2Array()
		var segs := 12 if lean else 18
		for i in segs + 1:
			var u := i / float(segs)
			var inv := 1.0 - u
			arc.append(pa * (inv * inv) + mid * (2.0 * inv * u) + pb * (u * u))
		if sgn > 0:
			ci.draw_polyline(arc, Color(col, 0.22 * s), 5.0, true)
			ci.draw_polyline(arc, Color(col.lightened(0.3), 0.58 * s), 1.6, true)
			var pu := fposmod(t * 0.35 + pa.x * 0.005, 1.0)
			var pi_v := 1.0 - pu
			var orb := pa * (pi_v * pi_v) + mid * (2.0 * pi_v * pu) + pb * (pu * pu)
			ci.draw_circle(orb, 3.8, Color(col, 0.42 * s))
			ci.draw_circle(orb, 1.9, Color("fffbe8", 0.92 * s))
		else:
			ci.draw_polyline(arc, Color(col, 0.45 * s), 1.8, true)
			# Crossing tension spark centered on the true Bezier apex (u = 0.5)
			var apex := arc[segs >> 1]
			ci.draw_line(apex + Vector2(-4.5, -4.5), apex + Vector2(4.5, 4.5), Color(col.lightened(0.25), 0.82 * s), 1.8, true)
			ci.draw_line(apex + Vector2(4.5, -4.5), apex + Vector2(-4.5, 4.5), Color(col.lightened(0.25), 0.82 * s), 1.8, true)

	# 7. Dry / Obstructed Door Seals (断气 / 开门见墙)
	for dr: Array in w.dry:
		var p: Vector2 = dr[0]
		var blocked: bool = dr[1]
		var rim_col := DRY.lerp(SHA, 0.45) if blocked else DRY
		if blocked:
			# Wider warning ring so obstructed-by-wall doors still peek cleanly around wall bases
			Art.oval(ci, p, Vector2(18.5, 9.8), Color(SHA, 0.22 * s * pulse))
			ci.draw_polyline(_iso_ring(p, 17.5, 24), Color(rim_col, 0.72 * s), 1.6, true)
		Art.oval(ci, p, Vector2(12.5, 6.8), Color(0.08, 0.08, 0.11, 0.72 * s))
		ci.draw_polyline(_iso_ring(p, 12.2, 20), Color(rim_col, 0.82 * s), 1.5, true)
		ci.draw_line(p + Vector2(-5.2, -3.2), p + Vector2(5.2, 3.2), Color(rim_col.lightened(0.18), 0.96 * s), 2.3, true)
		ci.draw_line(p + Vector2(5.2, -3.2), p + Vector2(-5.2, 3.2), Color(rim_col.lightened(0.18), 0.96 * s), 2.3, true)
