class_name RegionSigns
## Who is on the roads of the world map, and the weather above it (0.20.0 山河).
## Everything here is Gemini's to repaint; `ui/region_map.gd` decides what is shown and where.
## Like `region_art.gd`, this file only paints what `RegionMap.facts` says and knows no rules.

const FLAG := {
	"cart": Color("d9a03d"),
	"envoy": Color("efe1b8"),
	"army": Color("8f3a2c"),
	"tide": Color("3f332c"),
	"raid": Color("dd4328"),
	"threat": Color("dd4328"),
}

const SKY_STYLE := {
	"rain": {"core": Color("3b5c78"), "mid": Color("5b7f9c"), "rim": Color("9ab8cc"), "alpha": 0.34},
	"storm": {"core": Color("242848"), "mid": Color("3e4268"), "rim": Color("7d82a8"), "alpha": 0.42},
	"snow": {"core": Color("c8dae8"), "mid": Color("e2edf5"), "rim": Color("f7fbff"), "alpha": 0.36},
	"fog": {"core": Color("cfcbb8"), "mid": Color("e3dfd0"), "rim": Color("f3f0e6"), "alpha": 0.38},
}

## Somebody on the road, standing at 0, 0.
## m: {"kind", "el" of their sect or "", "trouble", "picked", "left": are they walking left}
static func mover(ci: CanvasItem, m: Dictionary, now: float) -> void:
	var kind: String = str(m.get("kind", "cart"))
	var el: String = str(m.get("el", ""))
	var is_hostile := kind in ["raid", "threat"]
	var is_trouble := bool(m.get("trouble", false))
	var is_picked := bool(m.get("picked", false))
	var is_left := bool(m.get("left", false))
	var phase := float(int(m.get("id", 0))) * 1.37

	# --- Ground rings & threat halos (under sprite) ---
	if is_hostile:
		ci.draw_circle(Vector2(0, -3), 13.0, Color(0.88, 0.22, 0.14, 0.22))
		for k in 2:
			var u := fposmod(now * 0.72 + k * 0.5, 1.0)
			ci.draw_arc(Vector2(0, -4), 9.5 + u * 11.5, 0, TAU, 28, Color(Look.CINNABAR, (1.0 - u) * 0.92), 2.2, true)
	elif is_trouble:
		ci.draw_circle(Vector2(0, -3), 12.0, Color(0.95, 0.55, 0.16, 0.20))
		var u := fposmod(now * 0.85, 1.0)
		ci.draw_arc(Vector2(0, -4), 9.5 + u * 10.0, 0, TAU, 28, Color("f08a24", (1.0 - u) * 0.92), 2.1, true)

	if is_picked:
		ci.draw_arc(Vector2(0, -4), 16.0, 0, TAU, 32, Color(Look.INK, 0.78), 4.2, true)
		ci.draw_arc(Vector2(0, -4), 16.0, 0, TAU, 32, Look.GOLD, 2.2, true)
		for k in 4:
			var a := now * 0.95 + k * PI * 0.5
			ci.draw_circle(Vector2(0, -4) + Vector2.from_angle(a) * 16.0, 1.7, Color("fff3c4"))

	# --- Painted sprite (custom picture takes precedence) ---
	var vis := "tide" if (kind == "raid" and el == "") else ("army" if is_hostile else kind)
	if vis not in ["cart", "envoy", "army", "tide"]:
		vis = "army"
	var hop := absf(sin(now * 5.2 + phase)) * (1.2 if vis == "tide" else 0.85)
	var rect := Rect2(16, -26 - hop, -32, 32) if is_left else Rect2(-16, -26 - hop, 32, 32)
	var made := Pictures.find("region/" + vis, Vector2i(32, 32))
	if made:
		ci.draw_texture_rect(made, rect, false)
	elif is_instance_valid(Studio.me):
		var el_key := el if vis in ["envoy", "army"] else ""
		var h_key := "h" if (is_hostile and vis == "army") else "n"
		var key := "mover3x/%s/%s/%s" % [vis, el_key if el_key != "" else "none", h_key]
		var tex: Texture2D = Studio.me.paint_smooth(key, Vector2i(96, 96), Vector2(48, 78), 3.0, func(c: CanvasItem) -> void:
			_paint_mover(c, vis, el_key, is_hostile))
		ci.draw_texture_rect(tex, rect, false)

	# --- Glanceable overhead alert pips (always crisp even in stills) ---
	if is_hostile:
		var bob := sin(now * 5.0 + phase) * 1.4
		var tip := Vector2(0, -27.5 + bob)
		var dia := PackedVector2Array([
			tip + Vector2(0, -4.6), tip + Vector2(3.8, 0),
			tip + Vector2(0, 4.6), tip + Vector2(-3.8, 0),
		])
		ci.draw_colored_polygon(dia, Look.CINNABAR)
		ci.draw_polyline(dia + PackedVector2Array([dia[0]]), Color("ffe6a3"), 1.2, true)
		ci.draw_circle(tip, 1.15, Color("fff3c4"))
	elif is_trouble:
		var bob := sin(now * 6.0 + phase) * 1.3
		var tip := Vector2(0, -25.5 + bob)
		# Small amber-crimson distress flare (crossed spark, no letters)
		ci.draw_circle(tip, 4.2, Color(Look.INK, 0.72))
		ci.draw_circle(tip, 3.0, Color("e86b24"))
		ci.draw_line(tip + Vector2(-2.2, -2.2), tip + Vector2(2.2, 2.2), Color("fff0b8"), 1.3, true)
		ci.draw_line(tip + Vector2(2.2, -2.2), tip + Vector2(-2.2, 2.2), Color("fff0b8"), 1.3, true)

## The way they still have to go, for the one that is chosen.
static func way(ci: CanvasItem, from: Vector2, to: Vector2, at: float) -> void:
	var steps := 26
	for i in range(steps):
		var u := (i + 0.5) / float(steps)
		if u <= at: continue
		var p := Lands.trail(from, to, u)
		var r := 2.0 if i % 2 == 0 else 1.5
		ci.draw_circle(p, r + 1.1, Color(Look.INK, 0.62))
		ci.draw_circle(p, r, Look.GOLD if i % 2 == 0 else Color("ffe8a6"))
	# Destination marker ring
	ci.draw_arc(to, 6.2, 0, TAU, 24, Color(Look.INK, 0.68), 3.0, true)
	ci.draw_arc(to, 6.2, 0, TAU, 24, Look.GOLD, 1.6, true)

## One stretch of bad weather, drawn over the land in the units of the world.
## s: {"kind", "at", "size", "heavy"}
static func sky(ci: CanvasItem, s: Dictionary, now: float) -> void:
	var kind: String = str(s.get("kind", "rain"))
	var at: Vector2 = s.get("at", Vector2.ZERO)
	var rad: float = float(s.get("size", 0.0))
	var heavy: float = clampf(float(s.get("heavy", 0.0)), 0.0, 1.0)
	if heavy <= 0.01 or rad <= 1.0: return

	var made := Pictures.find("region/sky-" + kind, Vector2i(128, 128))
	if made:
		ci.draw_texture_rect(made, Rect2(at - Vector2.ONE * rad, Vector2.ONE * rad * 2.0), false, Color(1, 1, 1, heavy))
		return

	# Soft cached Shan-Shui cloud / mist canopy (4 textures total in Studio)
	if is_instance_valid(Studio.me):
		var st_key := kind if SKY_STYLE.has(kind) else "rain"
		var cloud: Texture2D = Studio.me.paint_smooth("sky3x/" + st_key, Vector2i(192, 192), Vector2(96, 96), 1.5, func(c: CanvasItem) -> void:
			_paint_sky_canopy(c, st_key))
		var drift := Vector2(sin(now * 0.35 + at.x * 0.05) * 3.5, cos(now * 0.28 + at.y * 0.05) * 1.8)
		var box := Rect2(at + drift - Vector2(rad * 1.18, rad * 0.94), Vector2(rad * 2.36, rad * 1.88))
		ci.draw_texture_rect(cloud, box, false, Color(1, 1, 1, heavy))
		# Second softly counter-drifting veil for depth
		var drift2 := Vector2(cos(now * 0.25 + at.y * 0.04) * 4.5, sin(now * 0.22 + at.x * 0.04) * 2.0)
		var box2 := Rect2(at + drift2 - Vector2(rad * 0.95, rad * 0.74), Vector2(rad * 1.90, rad * 1.48))
		ci.draw_texture_rect(cloud, box2, false, Color(1, 1, 1, heavy * 0.55))

	# Live atmospheric precipitation & wisps
	if kind == "fog":
		for i in 5:
			var y_off := (float(i) - 2.0) * rad * 0.24
			var sway := sin(now * 0.45 + i * 1.7 + at.x * 0.03) * rad * 0.14
			var half_w := rad * (0.72 - absf(float(i) - 2.0) * 0.14)
			var pts := PackedVector2Array()
			for j in 9:
				var u := float(j) / 8.0
				var x := lerpf(-half_w, half_w, u) + sway
				var y := y_off + sin(u * PI * 2.0 + now * 0.6 + i) * 3.5
				pts.append(at + Vector2(x, y))
			ci.draw_polyline(pts, Color(0.95, 0.94, 0.89, 0.24 * heavy), 5.5, true)
			ci.draw_polyline(pts, Color(0.99, 0.98, 0.95, 0.20 * heavy), 2.2, true)
		return

	var count := 38 if kind == "storm" else 32
	var kind_salt := 17 if kind == "snow" else (31 if kind == "storm" else 7)
	for i in count:
		var h := ((i + 1) * 1103515245 + kind_salt * 12345) & 0x7fffffff
		var ang := float(i) * 2.399963
		var dist := sqrt((float(i) + 0.5) / float(count)) * rad * 0.86
		var p := Vector2(cos(ang) * dist, sin(ang) * dist * 0.72)
		if kind == "snow":
			var fall := fposmod(now * 8.5 + float(h % 50), 16.0) - 8.0
			var flutter := sin(now * 2.4 + float(i) * 1.1) * 2.8
			var pt := at + p + Vector2(flutter, fall)
			var fl_r := 1.15 + float(h % 3) * 0.35
			ci.draw_circle(pt, fl_r + 0.6, Color(0.75, 0.87, 0.96, 0.32 * heavy))
			ci.draw_circle(pt, fl_r, Color(0.98, 0.99, 1.0, 0.92 * heavy))
		else:
			var speed := 34.0 if kind == "storm" else 24.0
			var fall := fposmod(now * speed + float(h % 44), 16.0) - 8.0
			var slant := Vector2(-2.4, 6.2) if kind == "storm" else Vector2(-1.5, 4.8)
			var pt := at + p + Vector2(-fall * 0.32, fall)
			var col := Color(0.84, 0.92, 1.0, (0.82 if kind == "storm" else 0.72) * heavy)
			ci.draw_line(pt, pt + slant, col, 1.25 if kind == "storm" else 1.05, true)

	# Forked lightning flash during storms
	if kind == "storm":
		var cycle := fposmod(now + at.x * 0.037, 3.2)
		if cycle < 0.22:
			var flash := 1.0 - (cycle / 0.22)
			var c := at + Vector2(-rad * 0.12, -rad * 0.28)
			var bolt := PackedVector2Array([
				c, c + Vector2(5.5, 9.0), c + Vector2(0.5, 10.5),
				c + Vector2(7.0, 21.0), c + Vector2(3.5, 29.0),
			])
			var fork := PackedVector2Array([
				c + Vector2(0.5, 10.5), c + Vector2(-5.5, 18.0), c + Vector2(-3.5, 23.0),
			])
			ci.draw_circle(c + Vector2(2, 10), rad * 0.36, Color(0.95, 0.96, 1.0, 0.16 * flash * heavy))
			ci.draw_polyline(bolt, Color(0.82, 0.90, 1.0, 0.55 * flash * heavy), 4.2, true)
			ci.draw_polyline(bolt, Color(1.0, 0.98, 0.82, 0.95 * flash * heavy), 1.8, true)
			ci.draw_polyline(fork, Color(1.0, 0.96, 0.80, 0.75 * flash * heavy), 1.2, true)

# ==============================================================================
# 3x Painted Movers (facing right, foot at 0, 0, canvas 96x96 / origin 48, 78)
# ==============================================================================

static func _paint_mover(c: CanvasItem, vis: String, el: String, hostile: bool) -> void:
	# Soft ink ground shadow
	c.draw_colored_polygon(_oval(Vector2(0, 1.5), Vector2(12.2, 3.6)), Color(Look.INK, 0.36))
	c.draw_colored_polygon(_oval(Vector2(0, 1.2), Vector2(8.8, 2.3)), Color(Look.INK, 0.22))
	match vis:
		"cart": _paint_cart(c)
		"envoy": _paint_envoy(c, el)
		"army": _paint_army(c, el, hostile)
		"tide": _paint_tide(c)

static func _paint_cart(c: CanvasItem) -> void:
	# Wooden shafts connecting wagon to ox
	c.draw_line(Vector2(2.5, -5.0), Vector2(9.2, -5.6), Look.INK, 2.2, true)
	c.draw_line(Vector2(2.5, -5.0), Vector2(9.2, -5.6), Color("8a613c"), 1.0, true)
	# Draft ox (front right)
	var ox := PackedVector2Array([
		Vector2(5.2, -3.5), Vector2(5.5, -8.8), Vector2(10.0, -9.8),
		Vector2(13.2, -9.2), Vector2(14.5, -6.2), Vector2(12.8, -4.6),
		Vector2(11.6, -3.4), Vector2(6.4, -3.2),
	])
	_poly(c, ox, Color("7e5a3b"))
	# Ox legs
	for lx: float in [6.4, 8.2, 10.6, 12.0]:
		c.draw_line(Vector2(lx, -3.5), Vector2(lx + 0.3, 0.8), Look.INK, 1.7, true)
		c.draw_line(Vector2(lx, -3.5), Vector2(lx + 0.3, 0.8), Color("624329"), 0.8, true)
	# Curved pale horns + harness yoke
	c.draw_polyline(PackedVector2Array([Vector2(12.6, -9.4), Vector2(14.2, -11.4), Vector2(15.2, -10.8)]), Color("e8dcc0"), 1.3, true)
	c.draw_line(Vector2(9.8, -9.6), Vector2(9.4, -4.2), Color("c48a34"), 1.3, true)

	# Wagon timber bed
	var bed := PackedVector2Array([Vector2(-12.2, -3.6), Vector2(4.2, -3.6), Vector2(4.6, -6.2), Vector2(-12.6, -6.2)])
	_poly(c, bed, Color("664428"))
	# Arched silk canopy (guofeng merchant carriage)
	var canopy := PackedVector2Array([
		Vector2(-12.0, -6.0), Vector2(-11.4, -12.6), Vector2(-8.2, -16.2),
		Vector2(-2.2, -16.8), Vector2(2.6, -15.2), Vector2(4.0, -11.4), Vector2(3.8, -6.0),
	])
	_poly(c, canopy, Color("d89d3e"))
	# Warm sun-lit crown highlight on canopy
	var canopy_hi := PackedVector2Array([
		Vector2(-10.4, -11.8), Vector2(-7.8, -15.2), Vector2(-2.2, -15.8), Vector2(1.8, -14.4), Vector2(2.5, -11.5),
	])
	c.draw_colored_polygon(canopy_hi, Color("f0c66c", 0.55))
	# Crimson-jade trim banner band & bamboo canopy ribs
	c.draw_line(Vector2(-11.4, -7.4), Vector2(3.5, -7.4), Color("9e3424"), 1.8, true)
	for rx: float in [-8.2, -4.2, -0.2]:
		c.draw_line(Vector2(rx, -16.2), Vector2(rx - 0.5, -6.2), Color(Look.INK, 0.42), 1.0, true)
	# Warm hanging front lantern
	c.draw_line(Vector2(3.6, -12.4), Vector2(5.4, -10.6), Look.INK, 1.0, true)
	c.draw_circle(Vector2(5.4, -9.6), 2.5, Color("ffcf64", 0.35))
	c.draw_circle(Vector2(5.4, -9.6), 1.5, Color("f05a30"))
	c.draw_circle(Vector2(5.4, -9.6), 0.75, Color("fff1b5"))

	# Spoked wooden wheels
	for wx: float in [-8.4, 0.6]:
		c.draw_circle(Vector2(wx, -2.0), 4.0, Look.INK)
		c.draw_circle(Vector2(wx, -2.0), 3.0, Color("7d522c"))
		c.draw_circle(Vector2(wx, -2.0), 2.1, Color("c99642"))
		for sp in 4:
			var a := sp * PI * 0.25
			c.draw_line(Vector2(wx, -2.0) - Vector2.from_angle(a) * 2.5, Vector2(wx, -2.0) + Vector2.from_angle(a) * 2.5, Look.INK, 0.75, true)
		c.draw_circle(Vector2(wx, -2.0), 0.9, Color("f0d58a"))

static func _paint_envoy(c: CanvasItem, el: String) -> void:
	var robe: Color = Look.EL.get(el, FLAG.envoy)
	var trim := robe.lightened(0.28)
	# White courier steed in graceful canter
	var tail := PackedVector2Array([Vector2(-9.5, -8.5), Vector2(-13.8, -6.8), Vector2(-12.6, -4.6), Vector2(-8.8, -6.6)])
	_poly(c, tail, Color("d8d0be"))
	var body := PackedVector2Array([
		Vector2(-9.2, -5.2), Vector2(-9.4, -10.2), Vector2(2.6, -10.6),
		Vector2(6.6, -15.6), Vector2(10.8, -14.8), Vector2(11.6, -12.6),
		Vector2(8.0, -11.4), Vector2(6.4, -5.2),
	])
	_poly(c, body, Color("efe8d6"))
	# Steed legs (prancing)
	c.draw_line(Vector2(-7.4, -5.6), Vector2(-9.8, 0.8), Look.INK, 2.1, true)
	c.draw_line(Vector2(-7.4, -5.6), Vector2(-9.8, 0.8), Color("dcd4c0"), 1.0, true)
	c.draw_line(Vector2(-4.4, -5.4), Vector2(-4.0, 1.0), Look.INK, 2.0, true)
	c.draw_line(Vector2(-4.4, -5.4), Vector2(-4.0, 1.0), Color("e6decb"), 1.0, true)
	c.draw_line(Vector2(3.8, -5.4), Vector2(5.6, 0.8), Look.INK, 2.0, true)
	c.draw_line(Vector2(3.8, -5.4), Vector2(5.6, 0.8), Color("e6decb"), 1.0, true)
	c.draw_line(Vector2(5.4, -6.0), Vector2(9.4, -1.6), Look.INK, 2.0, true)
	c.draw_line(Vector2(5.4, -6.0), Vector2(9.4, -1.6), Color("efe8d6"), 1.0, true)
	# Saddlecloth
	_poly(c, PackedVector2Array([Vector2(-5.4, -10.4), Vector2(2.0, -10.4), Vector2(1.4, -6.4), Vector2(-5.0, -6.4)]), robe.darkened(0.22))
	c.draw_line(Vector2(-4.8, -6.8), Vector2(1.2, -6.8), Look.GOLD, 1.0, true)

	# Messenger in flowing silk robes
	var cloak := PackedVector2Array([Vector2(-5.6, -9.8), Vector2(-4.2, -18.2), Vector2(1.6, -18.4), Vector2(2.6, -9.8)])
	_poly(c, cloak, robe)
	# Flowing silk scarf behind rider
	var scarf := PackedVector2Array([Vector2(-3.8, -16.8), Vector2(-11.2, -15.6), Vector2(-10.2, -13.0), Vector2(-3.6, -14.6)])
	_poly(c, scarf, trim)
	# Head + Daoist crown topknot
	c.draw_circle(Vector2(-1.2, -20.6), 3.1, Look.INK)
	c.draw_circle(Vector2(-1.2, -20.6), 2.1, Color("f5dcc0"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3.2, -22.2), Vector2(-1.2, -24.8), Vector2(0.8, -22.2)]), Look.INK)
	c.draw_circle(Vector2(-1.2, -24.2), 1.1, Look.GOLD)

	# Tall messenger banner pole + fluttering silk pennant
	c.draw_line(Vector2(2.6, -10.0), Vector2(4.4, -24.8), Look.INK, 2.0, true)
	c.draw_line(Vector2(2.6, -10.0), Vector2(4.4, -24.8), Color("c49a52"), 0.9, true)
	var pen := PackedVector2Array([Vector2(4.2, -24.6), Vector2(-5.0, -23.0), Vector2(-2.8, -20.6), Vector2(3.8, -19.2)])
	_poly(c, pen, robe)
	c.draw_line(Vector2(3.2, -22.0), Vector2(-2.6, -21.2), Look.GOLD, 1.0, true)

static func _paint_army(c: CanvasItem, el: String, hostile: bool) -> void:
	var banner_col: Color = Look.EL.get(el, FLAG.raid if hostile else FLAG.army)
	var armor_col := Color("5c2720") if hostile else Color("4a484c")
	var trim_col := Color("ff8052") if hostile else Color("d6b268")
	var positions := [Vector2(-7.8, -1.6), Vector2(7.6, -1.4), Vector2(0.0, 0.2)]
	for idx in positions.size():
		var o: Vector2 = positions[idx]
		var is_lead := idx == 2
		var sc := 1.12 if is_lead else 0.92
		# Halberd / spear shaft & gleaming blade (kept <= -24.2 inside 96x96 viewport)
		var sx := o.x + 3.0 * sc
		var shaft_top := o.y - 19.2 * sc
		c.draw_line(Vector2(sx, o.y - 2.0), Vector2(sx + 1.0, shaft_top), Look.INK, 2.0, true)
		c.draw_line(Vector2(sx, o.y - 2.0), Vector2(sx + 1.0, shaft_top), Color("8a6a42"), 0.9, true)
		var tip := PackedVector2Array([
			Vector2(sx + 1.0, shaft_top - 2.6 * sc),
			Vector2(sx + 2.6, shaft_top + 0.8 * sc),
			Vector2(sx - 0.5, shaft_top + 0.8 * sc),
		])
		_poly(c, tip, Color("dce4ea"))
		# Red spear tassel
		c.draw_circle(Vector2(sx + 0.9, shaft_top + 1.1 * sc), 1.3, Look.CINNABAR)

		# Armored cuirass body
		var body := PackedVector2Array([
			o + Vector2(-4.0 * sc, 0.0), o + Vector2(-3.2 * sc, -10.5 * sc),
			o + Vector2(3.2 * sc, -10.5 * sc), o + Vector2(4.0 * sc, 0.0),
		])
		_poly(c, body, armor_col.lightened(0.08 if is_lead else 0.0))
		# Shoulder mantle & waist sash
		c.draw_line(o + Vector2(-3.0 * sc, -8.5 * sc), o + Vector2(3.0 * sc, -8.5 * sc), banner_col, 2.2 * sc, true)
		c.draw_line(o + Vector2(-3.2 * sc, -4.0 * sc), o + Vector2(3.2 * sc, -4.0 * sc), trim_col, 1.3 * sc, true)
		# Helmeted head
		c.draw_circle(o + Vector2(0, -12.6 * sc), 3.0 * sc, Look.INK)
		c.draw_circle(o + Vector2(0, -12.6 * sc), 2.0 * sc, Color("8a888e") if not hostile else Color("7d3428"))
		c.draw_line(o + Vector2(-2.6 * sc, -13.2 * sc), o + Vector2(2.6 * sc, -13.2 * sc), trim_col, 1.1, true)
		# Small round buckler shield on front side
		if is_lead:
			c.draw_circle(o + Vector2(2.4, -5.2), 3.3, Look.INK)
			c.draw_circle(o + Vector2(2.4, -5.2), 2.4, banner_col.darkened(0.15))
			c.draw_circle(o + Vector2(2.4, -5.2), 1.0, trim_col)

	# Tall central war banner fluttering behind captain (finial at y=-23.5, safely inside y=-26)
	var bx := -1.8
	c.draw_line(Vector2(bx, -4.0), Vector2(bx - 1.2, -23.0), Look.INK, 2.2, true)
	c.draw_line(Vector2(bx, -4.0), Vector2(bx - 1.2, -23.0), Color("b88c42"), 1.0, true)
	var flag := PackedVector2Array([
		Vector2(bx - 1.2, -22.8), Vector2(bx - 12.2, -21.2),
		Vector2(bx - 9.8, -17.8), Vector2(bx - 12.0, -14.8), Vector2(bx - 0.8, -14.4),
	])
	_poly(c, flag, banner_col)
	c.draw_polyline(PackedVector2Array([Vector2(bx - 1.4, -22.0), Vector2(bx - 10.6, -20.6)]), trim_col, 1.1, true)
	c.draw_circle(Vector2(bx - 1.2, -23.4), 1.4, Look.GOLD)

static func _paint_tide(c: CanvasItem) -> void:
	# Swirling dark spirit miasma under surging pack
	c.draw_colored_polygon(_oval(Vector2(-1, -4.5), Vector2(13.5, 5.2)), Color(0.18, 0.12, 0.14, 0.36))
	var beasts := [
		{"o": Vector2(-8.8, -6.2), "s": 0.82, "col": Color("3d302c")},
		{"o": Vector2(-2.2, -8.8), "s": 0.92, "col": Color("4a362e")},
		{"o": Vector2(4.2, -7.2), "s": 0.88, "col": Color("382a27")},
		{"o": Vector2(-5.4, -2.0), "s": 0.96, "col": Color("543d32")},
		{"o": Vector2(4.0, -1.6), "s": 1.08, "col": Color("47322a")},
	]
	for b: Dictionary in beasts:
		var o: Vector2 = b.o
		var s: float = b.s
		var col: Color = b.col
		var body := PackedVector2Array([
			o + Vector2(-6.4 * s, 2.2 * s),
			o + Vector2(-4.4 * s, -3.6 * s),
			o + Vector2(-1.2 * s, -5.8 * s),
			o + Vector2(2.8 * s, -5.2 * s),
			o + Vector2(6.6 * s, -2.4 * s),
			o + Vector2(5.0 * s, 1.2 * s),
			o + Vector2(1.4 * s, 2.4 * s),
		])
		_poly(c, body, col)
		# Curved beast horns & jagged spine crest
		c.draw_polyline(PackedVector2Array([
			o + Vector2(1.6 * s, -5.0 * s), o + Vector2(0.0, -8.2 * s), o + Vector2(-2.2 * s, -7.0 * s),
		]), Color("d6c3a0"), 1.3 * s, true)
		c.draw_line(o + Vector2(-4.2 * s, -3.0 * s), o + Vector2(-1.4 * s, -5.2 * s), col.lightened(0.25), 1.3 * s, true)
		# Glowing fierce amber eye
		c.draw_circle(o + Vector2(4.0 * s, -2.6 * s), 1.6 * s, Color("ff9e2c", 0.45))
		c.draw_circle(o + Vector2(4.0 * s, -2.6 * s), 0.95 * s, Color("ffe27a"))

# ==============================================================================
# Cached Shan-Shui Sky Canopies (192x192, origin 96, 96, 1.5x scale -> +-64 units)
# ==============================================================================

static func _paint_sky_canopy(c: CanvasItem, kind: String) -> void:
	var st: Dictionary = SKY_STYLE.get(kind, SKY_STYLE.rain)
	var core: Color = st.core
	var mid: Color = st.mid
	var rim: Color = st.rim
	var base_a: float = float(st.alpha)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("sky_canopy_" + kind)

	# Outer feathered halo puffs (max reach 28 + 24*1.15 = 55.6 < 64.0, zero edge clipping)
	for i in 18:
		var ang := float(i) * TAU / 18.0 + rng.randf_range(-0.18, 0.18)
		var dist := rng.randf_range(14.0, 28.0)
		var center := Vector2(cos(ang) * dist, sin(ang) * dist * 0.72)
		var rx := rng.randf_range(15.0, 24.0)
		var ry := rx * rng.randf_range(0.58, 0.76)
		c.draw_colored_polygon(_oval(center, Vector2(rx * 1.15, ry * 1.15)), Color(rim, base_a * 0.18))
		c.draw_colored_polygon(_oval(center, Vector2(rx, ry)), Color(mid, base_a * 0.24))

	# Inner denser cloud mass
	for i in 12:
		var ang := float(i) * TAU / 12.0 + rng.randf_range(-0.25, 0.25)
		var dist := rng.randf_range(3.0, 18.0)
		var center := Vector2(cos(ang) * dist, sin(ang) * dist * 0.68)
		var rx := rng.randf_range(13.0, 21.0)
		var ry := rx * rng.randf_range(0.55, 0.72)
		c.draw_colored_polygon(_oval(center, Vector2(rx, ry)), Color(core, base_a * 0.26))
		# Soft illuminated top ridge on clouds (guofeng cloud puff)
		c.draw_colored_polygon(_oval(center + Vector2(0, -ry * 0.24), Vector2(rx * 0.72, ry * 0.44)), Color(rim, base_a * 0.22))

# ==============================================================================
# Helpers
# ==============================================================================

static func _oval(c: Vector2, r: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 24:
		out.append(c + Vector2.from_angle(float(i) * TAU / 24.0) * r)
	return out

static func _poly(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	ci.draw_polyline(pts + PackedVector2Array([pts[0], pts[1]]), Look.INK, 2.2, true)
	ci.draw_colored_polygon(pts, col)
