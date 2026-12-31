class_name DraftArt
## The drawing on the ground 蓝图: silk-scroll architectural blueprint ink, corner drafting ticks, and washed analytical layers.
## Layers: where people walk, how far it is to the stores, noise, and Qi.

const LINE := Color("e6f4ff")
const INK_DARK := Color(0.08, 0.17, 0.27, 0.72)
const WASH := Color(0.20, 0.48, 0.78, 0.28)
const HOUSE := Color(0.68, 0.88, 1.0, 0.74)
const SEAL := Color(0.86, 0.30, 0.22, 0.88)
const LAYERS := {"walk": "Where people walk", "reach": "How far to the stores", "noise": "Where it is loud", "qi": "Where Qi gathers"}

static func _shape_at(s: Rect2i, h: int) -> PackedVector2Array:
	var a := Vector2(s.position)
	var b := Vector2(s.end)
	return PackedVector2Array([
		Art.on_level(a, h),
		Art.on_level(Vector2(b.x, a.y), h),
		Art.on_level(b, h),
		Art.on_level(Vector2(a.x, b.y), h),
		Art.on_level(a, h),
	])

static func shape(s: Rect2i) -> PackedVector2Array:
	return _shape_at(s, Art.stands(s.position))

static func _draft_ticks(ci: CanvasItem, s: Rect2i, h: int, col: Color, chosen: bool, indices: Array) -> void:
	var a := Vector2(s.position)
	var b := Vector2(s.end)
	var ext := 0.22 if chosen else 0.16
	var w := 2.2 if chosen else 1.5
	var corners: Array = [
		[a, Vector2(-1, 0), Vector2(0, -1)],
		[Vector2(b.x, a.y), Vector2(1, 0), Vector2(0, -1)],
		[b, Vector2(1, 0), Vector2(0, 1)],
		[Vector2(a.x, b.y), Vector2(-1, 0), Vector2(0, 1)],
	]
	for idx: int in indices:
		var q: Array = corners[idx]
		var c: Vector2 = q[0]
		var d1: Vector2 = q[1]
		var d2: Vector2 = q[2]
		var pc := Art.on_level(c, h)
		var p1 := Art.on_level(c + d1 * ext, h)
		var p2 := Art.on_level(c + d2 * ext, h)
		ci.draw_line(pc, p1, INK_DARK, w + 1.4, true)
		ci.draw_line(pc, p2, INK_DARK, w + 1.4, true)
		ci.draw_line(pc, p1, col, w, true)
		ci.draw_line(pc, p2, col, w, true)
		ci.draw_circle(pc, 2.4 if chosen else 1.8, INK_DARK)
		ci.draw_circle(pc, 1.5 if chosen else 1.1, col)

static func building(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	var s := Draft.rect(it)
	var h := Art.stands(s.position)
	var poly := _shape_at(s, h)
	var border: Color = Look.GOLD if chosen else LINE
	# Blueprint indigo-silk footprint wash (warmer gold tint when selected).
	ci.draw_colored_polygon(poly.slice(0, 4), Color(0.85, 0.68, 0.28, 0.26) if chosen else WASH)
	# Fine internal 1-tile architectural grid hairlines so building dimensions read immediately.
	var grid_pts := PackedVector2Array()
	for x in range(s.position.x + 1, s.end.x):
		grid_pts.append(Art.on_level(Vector2(x, s.position.y), h))
		grid_pts.append(Art.on_level(Vector2(x, s.end.y), h))
	for y in range(s.position.y + 1, s.end.y):
		grid_pts.append(Art.on_level(Vector2(s.position.x, y), h))
		grid_pts.append(Art.on_level(Vector2(s.end.x, y), h))
	if grid_pts.size() > 0:
		ci.draw_multiline(grid_pts, Color(border, 0.26), 0.9)
	# Back two footprint edges & north corner crosshair drawn UNDER the building so tall roofs rise cleanly in 3D.
	var back_edges := PackedVector2Array([poly[3], poly[0], poly[1]])
	ci.draw_polyline(back_edges, INK_DARK, 4.2 if chosen else 3.0, true)
	ci.draw_polyline(back_edges, Color(border, 0.85), 2.4 if chosen else 1.6, true)
	_draft_ticks(ci, s, h, border, chosen, [0])
	# Translucent blueprint ghost of the planned building.
	var r := {"type": it.type, "mat": it.mat, "x": it.x, "y": it.y, "done": true, "growth": 0.6}
	var tint := Color(1.0, 0.94, 0.72, 0.84) if chosen else HOUSE
	ci.draw_texture(Studio.me.inside(r) if it.type in Data.OPEN_AIR else Studio.me.outside(r), Art.iso(Vector2(it.x, it.y)) - Studio.room_origin(r), tint)
	# Front two footprint edges, doorway chevron (门向), and front/side corner crosshairs drawn OVER the base.
	var front_edges := PackedVector2Array([poly[1], poly[2], poly[3]])
	ci.draw_polyline(front_edges, INK_DARK, 4.6 if chosen else 3.2, true)
	ci.draw_polyline(front_edges, border, 2.8 if chosen else 1.8, true)
	var door_mid := Vector2((s.position.x + s.end.x) * 0.5, float(s.end.y))
	var d0 := Art.on_level(door_mid + Vector2(-0.22, 0.02), h)
	var d1 := Art.on_level(door_mid + Vector2(0.22, 0.02), h)
	var dtip := Art.on_level(door_mid + Vector2(0.0, 0.26), h)
	ci.draw_colored_polygon(PackedVector2Array([d0, d1, dtip]), Look.GOLD if chosen else SEAL)
	_draft_ticks(ci, s, h, border, chosen, [1, 2, 3])

static func court(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	var s := Draft.rect(it)
	var h := Art.stands(s.position)
	var tint: Color = PrecinctArt.TILE.get(it.kind, Color("4a7ca8"))
	var border: Color = Look.GOLD if chosen else LINE
	var outer := _shape_at(s, h)
	# Soft court-purpose silk wash across the courtyard interior.
	ci.draw_colored_polygon(outer.slice(0, 4), Color(tint.lerp(Color("4a82b5"), 0.38).lightened(0.22), 0.26 if chosen else 0.20))
	if s.size.x > 2 and s.size.y > 2:
		var inner := _shape_at(s.grow(-1), h)
		# Perimeter wall-band architectural tick marks between outer wall and inner court.
		var ticks := PackedVector2Array()
		for x in range(s.position.x + 1, s.end.x):
			ticks.append(Art.on_level(Vector2(x, s.position.y), h))
			ticks.append(Art.on_level(Vector2(x, s.position.y + 1), h))
			ticks.append(Art.on_level(Vector2(x, s.end.y - 1), h))
			ticks.append(Art.on_level(Vector2(x, s.end.y), h))
		for y in range(s.position.y + 1, s.end.y):
			ticks.append(Art.on_level(Vector2(s.position.x, y), h))
			ticks.append(Art.on_level(Vector2(s.position.x + 1, y), h))
			ticks.append(Art.on_level(Vector2(s.end.x - 1, y), h))
			ticks.append(Art.on_level(Vector2(s.end.x, y), h))
		if ticks.size() > 0:
			ci.draw_multiline(ticks, Color(border, 0.34), 1.0)
		ci.draw_polyline(inner, Color(INK_DARK, 0.50), 2.4, true)
		ci.draw_polyline(inner, Color(border, 0.68), 1.3, true)
	# Double-stroked outer wall frame + drafting corner crosshairs.
	ci.draw_polyline(outer, INK_DARK, 5.0 if chosen else 4.2, true)
	ci.draw_polyline(outer, border, 3.0 if chosen else 2.4, true)
	_draft_ticks(ci, s, h, border, chosen, [0, 1, 2, 3])

const _WAY_DIRS := [[Vector2i.UP, 0, 1], [Vector2i.RIGHT, 1, 2], [Vector2i.DOWN, 2, 3], [Vector2i.LEFT, 3, 0]]

static func way(ci: CanvasItem, it: Dictionary, chosen: bool) -> void:
	var tiles: Array = it.tiles
	if tiles.is_empty(): return
	var has_t := {}
	for p: Vector2i in tiles: has_t[p] = true
	var is_wall: bool = it.what == "wall"
	var col: Color = Look.GOLD if chosen else LINE
	var fill := Color(col, 0.56 if is_wall else 0.30)
	var edge_pts := PackedVector2Array()
	var detail_pts := PackedVector2Array()
	for p: Vector2i in tiles:
		var h := Art.stands(p)
		var q := _shape_at(Rect2i(p, Vector2i.ONE), h)
		ci.draw_colored_polygon(q.slice(0, 4), fill)
		if is_wall:
			detail_pts.append(Art.on_level(Vector2(p) + Vector2(0.18, 0.82), h))
			detail_pts.append(Art.on_level(Vector2(p) + Vector2(0.82, 0.18), h))
			detail_pts.append(Art.on_level(Vector2(p) + Vector2(0.18, 0.18), h))
			detail_pts.append(Art.on_level(Vector2(p) + Vector2(0.82, 0.82), h))
		else:
			var c := Art.on_level(Vector2(p) + Vector2(0.5, 0.5), h)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2.0), c + Vector2(3.6, 0), c + Vector2(0, 2.0), c + Vector2(-3.6, 0)]), Color(col, 0.55))
		# Draw outer blueprint border on unjoined edges AND across terrace elevation steps.
		for d: Array in _WAY_DIRS:
			var nb := p + (d[0] as Vector2i)
			if not has_t.has(nb) or Art.stands(nb) != h:
				edge_pts.append(q[d[1] as int])
				edge_pts.append(q[d[2] as int])
	if detail_pts.size() > 0:
		ci.draw_multiline(detail_pts, Color(INK_DARK, 0.55), 1.1)
	if edge_pts.size() > 0:
		ci.draw_multiline(edge_pts, INK_DARK, 2.8)
		ci.draw_multiline(edge_pts, Color(col, 0.90), 1.5)

## Curved silk-blueprint relocation arc from where a building stands to where it will stand.
static func arrow(ci: CanvasItem, from: Vector2, to: Vector2) -> void:
	var a := Art.iso(from)
	var b := Art.iso(to)
	var dist := a.distance_to(b)
	if dist < 20.0: return
	var mid := (a + b) * 0.5 - Vector2(0, clampf(dist * 0.15, 4.0, 56.0))
	var pts := PackedVector2Array()
	for i in 15:
		var u := i / 14.0
		pts.append(a.lerp(mid, u).lerp(mid.lerp(b, u), u))
	# Origin anchor ring at the current building site.
	ci.draw_circle(a, 5.2, INK_DARK)
	ci.draw_arc(a, 4.4, 0.0, TAU, 16, LINE, 1.6, true)
	ci.draw_circle(a, 1.8, Look.GOLD)
	# Dual-stroked flight arc (dark ink shadow beneath bright chalk-silk curve).
	ci.draw_polyline(pts, INK_DARK, 4.4, true)
	ci.draw_polyline(pts, Color(LINE, 0.92), 2.2, true)
	# Sculpted barbed arrowhead at destination.
	var seg := pts[14] - pts[13]
	var v := seg.normalized() if seg.length_squared() >= 0.001 else (b - a).normalized()
	var n := v.orthogonal()
	var head := PackedVector2Array([b + v * 2.0, b - v * 13.5 + n * 6.5, b - v * 9.5, b - v * 13.5 - n * 6.5])
	var head_ol := PackedVector2Array([head[0], head[1], head[2], head[3], head[0]])
	ci.draw_colored_polygon(head, LINE)
	ci.draw_polyline(head_ol, INK_DARK, 1.4, true)

## What a layer shows: {tile: colour}. `v` is the sect as it will be.
static func layer(g: Dictionary, v: Dictionary, kind: String) -> Dictionary:
	var out := {}
	var gw := int(g.get("w", 0))
	match kind:
		"walk":
			var feet: Dictionary = g.ways.feet
			var most := 1.0
			for p: Vector2i in feet: most = maxf(most, float(feet[p]))
			for p: Vector2i in g.ways.trail: out[p] = Color(0.95, 0.74, 0.34, 0.28)
			for p: Vector2i in feet:
				var f: float = feet[p]
				if f > most * 0.04:
					var w := sqrt(f / most)
					out[p] = Color(Color("f2be5c").lerp(Color("d63b22"), w), 0.24 + 0.48 * w)
		"reach":
			if gw <= 0: return out
			var far := Goods.reach(v)
			for i in far.size():
				var n := float(far[i]) / 20.0
				if n >= Goods.MOST: continue
				var col: Color = Color("45c476").lerp(Color("ecc34b"), n / 14.0) if n < 14.0 else Color("ecc34b").lerp(Color("d64732"), clampf((n - 14.0) / 16.0, 0.0, 1.0))
				out[Vector2i(i % gw, floori(i / float(gw)))] = Color(col, 0.40)
		"noise":
			for r: Dictionary in v.rooms:
				if not Precinct.LOUD.has(r.type) or not r.done: continue
				var c := Precinct.of(v, r)
				var s := World.room_rect(r).grow(Precinct.NEAR)
				if c and Precinct.closed(v, c): s = s.intersection(Precinct.inner(c))
				for y in range(s.position.y, s.end.y):
					for x in range(s.position.x, s.end.x):
						var pt := Vector2i(x, y)
						var o := Precinct.at(v, pt)
						if o and (c.is_empty() or o.id != c.id) and Precinct.closed(v, o): continue
						var prev: Color = out.get(pt, Color(0, 0, 0, 0.12))
						out[pt] = Color(0.88, 0.24, 0.18, minf(0.58, prev.a + 0.16))
		"qi":
			if gw <= 0: return out
			for i: int in g.vein.size():
				var val: float = g.vein[i]
				if val > 0.15:
					var t := clampf((val - 0.15) / 0.85, 0.0, 1.0)
					out[Vector2i(i % gw, floori(i / float(gw)))] = Color(Color("3cdcc4").lerp(Color("a6fcf0"), t), clampf(val * 0.54, 0.12, 0.58))
	return out

