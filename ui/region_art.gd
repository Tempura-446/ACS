class_name RegionArt
## How the world map looks (0.20.0 山河). Everything here is Gemini's to repaint; `ui/region_map.gd`
## decides what is shown and where, and handles input. All facts come from `RegionMap.facts`.
##
## The map is SIZE units large however far it is zoomed. Every function draws in those units.
## Signs, roads and names are drawn afresh each time, so they stay cheap. Land, biome patches,
## sites and party icons are painted smoothly at 3x once and cached in Studio.

const SIZE := RegionMap.SIZE
const DETAIL := 2.0  ## pixels of painted land per world unit; the nine provinces are four times the old map
const GOOD := Color("a9ecb4")
const BAD := Color("ffab95")

## Seasonal 青绿山水 (Blue-Green Shan-Shui) scroll palettes: silk paper, mineral washes, peaks, foliage, river.
const SEASONS := {
	"Spring": {
		"top": Color("e2d6b3"), "bot": Color("cab88c"),
		"washes": [Color("88ae82"), Color("6c9678"), Color("c8b27c"), Color("d9a6a4")],
		"peak_lit": Color("7ea384"), "peak_shade": Color("2d5e66"), "peak_cap": Color("4f9188"), "snow": 0.0,
		"trees": [Color("346646"), Color("56844b"), Color("d98ea0")],
		"river_bank": Color("b8a87e"), "river_deep": Color("285c6b"), "river_mid": Color("488f9b"), "river_hi": Color("8fd0cc"),
	},
	"Summer": {
		"top": Color("dfd4aa"), "bot": Color("c2b07e"),
		"washes": [Color("6fa072"), Color("4f846b"), Color("b9a870"), Color("7da67d")],
		"peak_lit": Color("659272"), "peak_shade": Color("224f58"), "peak_cap": Color("3f827c"), "snow": 0.0,
		"trees": [Color("27593a"), Color("3f7844"), Color("5e8c45")],
		"river_bank": Color("b0a174"), "river_deep": Color("1f5264"), "river_mid": Color("3b8494"), "river_hi": Color("86ccc8"),
	},
	"Late summer": {
		"top": Color("e3d1a4"), "bot": Color("c9ae77"),
		"washes": [Color("9ca570"), Color("819268"), Color("cfa969"), Color("b69c64")],
		"peak_lit": Color("8e996a"), "peak_shade": Color("365b5c"), "peak_cap": Color("5f8572"), "snow": 0.0,
		"trees": [Color("496e3c"), Color("8a7c38"), Color("b88b3a")],
		"river_bank": Color("beaa78"), "river_deep": Color("2a5964"), "river_mid": Color("4a868d"), "river_hi": Color("92c4bc"),
	},
	"Autumn": {
		"top": Color("e1cca2"), "bot": Color("c29f74"),
		"washes": [Color("b8865c"), Color("947b62"), Color("c98b5b"), Color("a8634a")],
		"peak_lit": Color("9e8462"), "peak_shade": Color("455059"), "peak_cap": Color("7d6856"), "snow": 0.0,
		"trees": [Color("a6462e"), Color("c77c2e"), Color("5c6942")],
		"river_bank": Color("bca176"), "river_deep": Color("2c5061"), "river_mid": Color("4a7989"), "river_hi": Color("96bfc4"),
	},
	"Winter": {
		"top": Color("dbd9cf"), "bot": Color("bebdb3"),
		"washes": [Color("9aa8a6"), Color("7f9296"), Color("b5b4a8"), Color("cad2d0")],
		"peak_lit": Color("8c9ba0"), "peak_shade": Color("3b4f5c"), "peak_cap": Color("dce6e8"), "snow": 1.0,
		"trees": [Color("2d4c45"), Color("47615a"), Color("b5c4c4")],
		"river_bank": Color("b8bbb4"), "river_deep": Color("375666"), "river_mid": Color("678d9c"), "river_hi": Color("d5eaee"),
	},
}

## The land under everything. f holds all the facts.
static func land(ci: CanvasItem, f: Dictionary) -> void:
	var season: String = str(f.get("season", "Spring"))
	if not SEASONS.has(season): season = "Spring"
	var made := Pictures.find("region/land", Vector2i(SIZE))
	var tex: Texture2D = made
	if not tex and is_instance_valid(Studio.me):
		tex = Studio.me.paint_smooth("land3x_%d_%s" % [f.seed, season], Vector2i(SIZE * DETAIL), Vector2.ZERO, DETAIL, func(c: CanvasItem) -> void:
			var pts: Array = f.places.map(func(p: Dictionary) -> Vector2: return p.at + Vector2(0, 4))
			_paint_land(c, f.seed, season, pts))
	if tex:
		ci.draw_texture_rect(tex, Rect2(Vector2.ZERO, SIZE), false)
	for p: Dictionary in f.places:
		if not p.land: continue
		var patch := Pictures.find("lands/" + p.land, Vector2i(72, 56))
		if not patch and is_instance_valid(Studio.me):
			var land_kind: String = p.land
			var skey := _patch_season(land_kind, season)
			patch = Studio.me.paint_smooth("patch3x/%s/%s" % [land_kind, skey], Vector2i(216, 168), Vector2(108, 84), 3.0, func(c: CanvasItem) -> void:
				_paint_biome_patch(c, land_kind, skey))
		if patch:
			ci.draw_texture_rect(patch, Rect2(p.at - Vector2(36, 28), Vector2(72, 56)), false)
	_draw_territories_and_leagues(ci, f)

## 0.27.0 The Wide World (天下大势): painted spheres of influence around sect seats & claimed land,
## elemental spirit-vein ley threads, league pact silk cords, and optional capital/assembly marks.
static func _draw_territories_and_leagues(ci: CanvasItem, f: Dictionary) -> void:
	var places: Array = f.get("places", [])
	var home: Dictionary = f.get("home", {})
	var seat_pos := {}
	if not home.is_empty():
		seat_pos["us"] = home.get("at", Region.HOME)
	for p: Dictionary in places:
		if p.get("sect", "") != "":
			seat_pos[str(p.sect)] = p.at
	# Soft ink-and-pigment territorial rings around sect seats and claimed sites (live from owner/sect).
	var all_pts: Array = places + ([home] if not home.is_empty() else [])
	for p: Dictionary in all_pts:
		var owner: String = str(p.get("owner", ""))
		var sect: String = str(p.get("sect", ""))
		var kind: String = str(p.get("kind", ""))
		if kind != "home" and owner == "" and sect == "":
			continue
		var at: Vector2 = p.get("at", Region.HOME)
		var is_us := kind == "home" or owner == "us"
		var is_dem := bool(p.get("demonic", false))
		var col: Color = Look.GOLD if is_us else (Color("b52a48") if is_dem else Look.EL.get(str(p.get("el", "")) if sect != "" else str(p.get("owner_el", "")), Look.LINE))
		var rx := 34.0 if (kind == "home" or sect != "") else 24.0
		var ry := rx * 0.66
		Art.oval(ci, at + Vector2(0, 2.0), Vector2(rx, ry), Color(col, 0.08 if is_us else 0.06))
		# Hand-brushed dashed territorial boundary arc.
		var segs := 20
		for i in segs:
			if i % 2 == 1:
				continue
			var a0 := float(i) * TAU / float(segs)
			var a1 := (float(i) + 0.72) * TAU / float(segs)
			var q0 := at + Vector2(cos(a0) * rx, sin(a0) * ry + 2.0)
			var q1 := at + Vector2(cos(a1) * rx, sin(a1) * ry + 2.0)
			ci.draw_line(q0, q1, Color(col, 0.44 if is_us else 0.34), 1.4, true)
		# Spirit-vein ley thread linking any claimed vein back to its holder's seat.
		if kind == "vein" and owner != "" and seat_pos.has(owner):
			var holder_at: Vector2 = seat_pos[owner]
			var vein_el: String = str(p.get("vein_el", p.get("owner_el", "")))
			var vcol: Color = Look.EL.get(vein_el, Color("66dfd6"))
			var pts := PackedVector2Array()
			for k in 15:
				pts.append(Lands.trail(at, holder_at, float(k) / 14.0))
			ci.draw_polyline(pts, Color(vcol, 0.28), 3.2, true)
			ci.draw_polyline(pts, Color(vcol.lightened(0.35), 0.52), 1.1, true)
	# Optional 0.27.0 league alliance cords (when RegionMap.facts provides f.leagues: [{head, of, el}]).
	for lg: Dictionary in f.get("leagues", []):
		var head: String = str(lg.get("head", ""))
		if not seat_pos.has(head):
			continue
		var hpos: Vector2 = seat_pos[head]
		var lcol: Color = Look.GOLD if head == "us" else Look.EL.get(str(lg.get("el", "")), Color("d9b25a"))
		for mem in lg.get("of", []):
			var ms := str(mem)
			if ms == head or not seat_pos.has(ms):
				continue
			var mpos: Vector2 = seat_pos[ms]
			var pts := PackedVector2Array()
			for k in 13:
				pts.append(Lands.trail(hpos, mpos, float(k) / 12.0))
			ci.draw_polyline(pts, Color(Look.INK, 0.24), 2.8, true)
			ci.draw_polyline(pts, Color(lcol, 0.45), 1.3, true)
	# Optional 0.27.0 Mortal Capital (朝廷) & Assembly Ground (万宗大会) map medallions when provided in facts.
	for special: Array in [["capital", f.get("capital", {})], ["assembly", f.get("assembly", {})]]:
		var sp_key: String = special[0]
		var sp: Dictionary = special[1]
		if sp.is_empty() or not sp.has("at"):
			continue
		var sat: Vector2 = sp.at
		var stex := _sign({"kind": sp_key, "sect": "", "demonic": false, "sort": ""})
		if stex:
			ci.draw_texture_rect(stex, Rect2(sat + Vector2(-22, -30), Vector2(44, 44)), false)

static func _patch_season(land_kind: String, season: String) -> String:
	match land_kind:
		"wood": return season if season in ["Winter", "Autumn"] else "Green"
		"bamboo", "pass": return "Winter" if season == "Winter" else "Mild"
		_: return "Any"

## The way somebody has taken. r: {"from", "to", "walk": master's own journey, "at": 0..1}
static func road(ci: CanvasItem, r: Dictionary) -> void:
	var is_walk := bool(r.get("walk", false))
	var pts := PackedVector2Array()
	var steps := 18
	for i in range(steps + 1):
		pts.append(Lands.trail(r.from, r.to, float(i) / float(steps)))
	var main_col := Color("f2cb68") if is_walk else Look.CINNABAR
	var hi_col := Color("fff0b8", 0.85) if is_walk else Color("ff9f80", 0.65)
	for i in range(pts.size() - 1):
		if i % 2 == 0:
			ci.draw_line(pts[i], pts[i + 1], Color(Look.INK, 0.65), 4.0, true)
			ci.draw_line(pts[i], pts[i + 1], main_col, 2.2, true)
			ci.draw_line(pts[i], pts[i + 1], hi_col, 0.9, true)

## The people on that road, at 0, 0.
static func party(ci: CanvasItem, r: Dictionary) -> void:
	var is_walk := bool(r.get("walk", false))
	var made := Pictures.find("region/walk" if is_walk else "region/party", Vector2i(32, 32))
	var tex: Texture2D = made
	if not tex and is_instance_valid(Studio.me):
		tex = Studio.me.paint_smooth("party3x/" + ("walk" if is_walk else "party"), Vector2i(96, 96), Vector2(48, 78), 3.0, func(c: CanvasItem) -> void:
			_paint_party(c, is_walk))
	ci.draw_circle(Vector2(0, -4), 11.5, Color(1.0, 0.82, 0.36, 0.28) if is_walk else Color(0.95, 0.35, 0.22, 0.25))
	if tex:
		ci.draw_texture_rect(tex, Rect2(-16, -26, 32, 32), false)

## One place with all its signs, at 0, 0. p is one of the facts; now is a clock in seconds for what moves.
static func place(ci: CanvasItem, p: Dictionary, now: float) -> void:
	if p.treasure:
		var pulse := 0.5 + 0.5 * sin(now * 3.4)
		for i in 3:
			ci.draw_arc(Vector2(0, -3), 16.5 + i * 4.5 + pulse * 1.4, 0, TAU, 32, Color(Look.LEGEND, 0.88 - i * 0.26), 2.1, true)
		for k in 4:
			var ang := now * 0.7 + k * PI * 0.5
			var sp := Vector2(0, -3) + Vector2.from_angle(ang) * 21.0
			ci.draw_circle(sp, 1.5, Color("fff0a8", 0.9))
	if p.gate:
		var gcol: Color = (Look.EL.get(p.gate, Look.GOLD) as Color).lightened(0.32)
		for i in 4:
			var rad := 14.0 + fposmod(i * 6.0 + now * (12.0 if p.gate_open else 6.0), 24.0)
			var fade := clampf(1.0 - (rad - 14.0) / 24.0, 0.12, 1.0)
			ci.draw_arc(Vector2(0, -3), rad, 0, TAU, 28, Color(gcol, (0.85 if p.gate_open else 0.42) * fade), 2.2 if p.gate_open else 1.5, true)
	if p.picked:
		var spin := now * 0.9
		ci.draw_arc(Vector2(0, -2), 22.0, 0, TAU, 36, Color(Look.INK, 0.75), 4.8, true)
		ci.draw_arc(Vector2(0, -2), 22.0, 0, TAU, 36, Look.GOLD, 2.5, true)
		for k in 4:
			var a := spin + k * PI * 0.5
			var pt := Vector2(0, -2) + Vector2.from_angle(a) * 22.0
			ci.draw_circle(pt, 2.1, Color("fff3c4"))
	var sig := _sign(p)
	if sig:
		ci.draw_texture_rect(sig, Rect2(Vector2(-22, -30), Vector2(44, 44)), false)
	if p.owner:
		var flag := Vector2(12, -25)
		var sway := sin(now * 3.8 + p.at.x * 0.1) * 1.2
		var fcol: Color = Look.GOLD if p.owner == "us" else Look.EL.get(p.owner_el, Look.MUTED)
		ci.draw_line(flag, flag + Vector2(0, 21), Look.INK, 2.4, true)
		ci.draw_line(flag + Vector2(-0.5, 0), flag + Vector2(-0.5, 20), Color("c49c54"), 1.0, true)
		var pen := PackedVector2Array([flag, flag + Vector2(13, 1.5 + sway), flag + Vector2(10.5, 5.2 + sway * 0.7), flag + Vector2(13, 9.0 + sway * 0.5), flag + Vector2(0, 9.5)])
		ci.draw_polyline(pen + PackedVector2Array([pen[0]]), Look.INK, 2.4, true)
		ci.draw_colored_polygon(pen, fcol)
		if p.owner == "us":
			ci.draw_circle(flag + Vector2(4.5, 4.8), 1.6, Color("fff4c2"))
	if p.threat:
		var u := fposmod(now * 0.95, 1.0)
		ci.draw_arc(Vector2(0, -2), 23.0, 0, TAU, 32, Color(Look.INK, 0.7), 4.4, true)
		ci.draw_arc(Vector2(0, -2), 23.0, 0, TAU, 32, Look.CINNABAR, 2.6, true)
		ci.draw_arc(Vector2(0, -2), 23.0 + u * 9.0, 0, TAU, 32, Color(Look.CINNABAR, (1.0 - u) * 0.85), 2.0, true)
		# Crisp crimson warning diamond above threatened place.
		var wpt := Vector2(0, -33.0 - sin(now * 6.0) * 1.6)
		var dia := PackedVector2Array([wpt + Vector2(0, -5), wpt + Vector2(4.5, 0), wpt + Vector2(0, 5), wpt + Vector2(-4.5, 0)])
		ci.draw_polyline(dia + PackedVector2Array([dia[0]]), Look.INK, 2.6, true)
		ci.draw_colored_polygon(dia, Look.CINNABAR)
		ci.draw_circle(wpt, 1.4, Color("ffe89a"))
	if p.sect:
		var bpos := Vector2(9, -27)
		ci.draw_line(bpos, bpos + Vector2(0, 14), Look.INK, 2.0, true)
		var bcol: Color = Color("3a0d18") if p.demonic else (Look.EL.get(p.el, Look.GOLD) as Color)
		ci.draw_rect(Rect2(bpos, Vector2(12, 9)), Look.INK)
		ci.draw_rect(Rect2(bpos + Vector2(1, 1), Vector2(10, 7)), bcol)
		ci.draw_rect(Rect2(bpos + Vector2(1, 1), Vector2(10, 7)), Color(1, 0.92, 0.65, 0.55), false, 0.8)
		if p.demonic:
			ci.draw_circle(bpos + Vector2(6, 4.5), 2.2, Look.CINNABAR)
			var cloth := Pictures.find("banners/demonic", Vector2i(24, 18))
			if cloth: ci.draw_texture_rect(cloth, Rect2(bpos, Vector2(12, 9)), false)

## The name under a place, at 0, 0. room is how far the map goes to the left and right.
static func label(ci: CanvasItem, p: Dictionary, room: Vector2) -> void:
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var text := Zh.of(p.label)
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	var w := sz.x
	var at := Vector2(clampf(-w / 2.0, 5.0 - room.x, maxf(5.0 - room.x, room.y - w - 5.0)), 26.0 if p.sect else 24.0)
	# Subtle translucent ink backing pill keeps English & Chinese crisp under snow, storm, or fog.
	var pill := Rect2(at.x - 4.5, at.y - 13.5, w + 9.0, 18.5)
	ci.draw_rect(pill, Color(0.08, 0.06, 0.05, 0.58))
	var rim := Look.GOLD if p.tone == "gold" or p.picked else (Color(BAD, 0.7) if p.tone == "bad" else Color(0.68, 0.54, 0.34, 0.38))
	ci.draw_rect(pill, rim, false, 0.9)
	ci.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Look.INK)
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, {"good": GOOD, "bad": BAD, "gold": Look.GOLD}.get(p.tone, Look.TEXT))

const PAINTED_SEATS := ["seat-iron", "seat-reed", "seat-cinder", "seat-moss", "seat-kite", "seat-demonic"]
const PAINTED_SORTS := ["city", "ferry", "abbey", "spring", "pass", "hermit", "isle", "field", "gate", "lodge"]

## The drawn sign of a place. Each sect has a unique fortress; a finished picture always comes first.
static func _sign(p: Dictionary) -> Texture2D:
	var names: Array[String] = []
	if p.demonic: names.append("seat-demonic")
	if p.sect: names.append("seat-" + p.sect)
	if p.sort:
		var own := Pictures.find("sites/" + p.sort, Vector2i(44, 44))
		if own: return own
		if p.sort in PAINTED_SORTS and not p.sect:
			names.append(p.sort)
	names.append(p.kind)
	for name: String in names:
		var made := Pictures.find("sites/" + name, Vector2i(44, 44))
		if made: return made
	if not is_instance_valid(Studio.me):
		return null
	var key: String = names[0]
	if key.begins_with("seat-") and key not in PAINTED_SEATS:
		key = "seat"
	return Studio.me.paint_smooth("site3x/" + key, Vector2i(132, 132), Vector2(66, 90), 3.0, func(ci: CanvasItem) -> void: _paint_site(ci, key))

# --- seasonal shan-shui scroll ---

## True when a map point lies out in the Eastern Brine Sea (东南溟海) beyond the coast.
static func _is_sea(p: Vector2) -> bool:
	var coast := 622.0 + sin(p.y * 0.022) * 26.0 + cos(p.y * 0.055) * 10.0 + maxf(0.0, 680.0 - p.y) * 1.15
	return p.y > 575.0 and p.x > coast

static func _paint_land(ci: CanvasItem, seed_val: int, season: String, site_pts: Array) -> void:
	var pal: Dictionary = SEASONS[season]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	# 1. Aged silk-parchment scroll gradient (tinted by season).
	for i in 24:
		var u := i / 23.0
		var band: Color = (pal.top as Color).lerp(pal.bot as Color, u)
		ci.draw_rect(Rect2(0, i * (SIZE.y / 24.0), SIZE.x, SIZE.y / 24.0 + 1.0), band)
	# 2. Mineral Shan-Shui ink washes.
	var washes: Array = pal.washes
	for i in 320:
		var wash: Color = washes[i % washes.size()]
		Art.oval(ci, Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y), Vector2(rng.randf_range(26, 78), rng.randf_range(12, 36)), Color(wash, rng.randf_range(0.14, 0.27)))
	# Delicate silk-scroll weft lines.
	for y in range(6, int(SIZE.y), 12):
		ci.draw_line(Vector2(0, y), Vector2(SIZE.x, y), Color(0.32, 0.25, 0.16, 0.042), 0.7)

	# 2b. Eastern Brine Sea (溟州东海) in the southeast corner with turquoise shoals & classical cartographic wave-scales (海水江崖纹).
	var sea_poly := PackedVector2Array()
	var shoal_poly := PackedVector2Array()
	for iy in range(565, int(SIZE.y) + 12, 12):
		var fy := float(iy)
		var cx := clampf(622.0 + sin(fy * 0.022) * 26.0 + cos(fy * 0.055) * 10.0 + maxf(0.0, 680.0 - fy) * 1.15, 550.0, SIZE.x + 8.0)
		shoal_poly.append(Vector2(cx - 10.0, fy))
		sea_poly.append(Vector2(cx + 4.0, fy))
	shoal_poly.append(Vector2(SIZE.x + 8.0, SIZE.y + 8.0))
	shoal_poly.append(Vector2(SIZE.x + 8.0, 565.0))
	sea_poly.append(Vector2(SIZE.x + 8.0, SIZE.y + 8.0))
	sea_poly.append(Vector2(SIZE.x + 8.0, 565.0))
	ci.draw_colored_polygon(shoal_poly, Color(pal.river_bank, 0.62))
	ci.draw_colored_polygon(sea_poly, Color(pal.river_mid, 0.80))
	# Deeper ocean tone along far SE shelf
	var deep_poly := PackedVector2Array()
	for iy in range(615, int(SIZE.y) + 12, 14):
		var fy := float(iy)
		var cx := clampf(656.0 + sin(fy * 0.022) * 22.0 + maxf(0.0, 710.0 - fy) * 1.15, 610.0, SIZE.x + 8.0)
		deep_poly.append(Vector2(cx, fy))
	deep_poly.append(Vector2(SIZE.x + 8.0, SIZE.y + 8.0))
	deep_poly.append(Vector2(SIZE.x + 8.0, 615.0))
	ci.draw_colored_polygon(deep_poly, Color(pal.river_deep, 0.64))
	# Traditional Chinese cartographic wave-scale arcs across the Brine Sea
	for wy in range(618, int(SIZE.y) - 14, 18):
		var row_shift := 12.0 if ((wy / 18) % 2 == 1) else 0.0
		for wx in range(620, int(SIZE.x) - 12, 24):
			var wp := Vector2(float(wx) + row_shift, float(wy))
			if not _is_sea(wp): continue
			ci.draw_arc(wp, 10.5, PI + 0.35, TAU - 0.35, 10, Color(pal.river_hi, 0.38), 1.0, true)
			ci.draw_arc(wp + Vector2(0, 3.2), 6.5, PI + 0.4, TAU - 0.4, 8, Color("eef8f6", 0.30), 0.8, true)
	# Painted emerald rocky sea-islets cradling coastal island places in Brine Province
	for isl: Array in [[734.0, 644.0, 26.0, 12.0], [738.0, 804.0, 28.0, 13.0], [664.0, 794.0, 24.0, 11.0]]:
		Art.oval(ci, Vector2(isl[0], isl[1]), Vector2(isl[2], isl[3]), Color(pal.river_bank, 0.86))
		Art.oval(ci, Vector2(isl[0], isl[1] - 1.5), Vector2(isl[2] * 0.78, isl[3] * 0.72), (pal.peak_lit as Color).lerp(Color("c4b484"), 0.4))

	# 2c. Marsh Province (泽州) — shimmering reed-fringed lakes across the eastern wetlands.
	var marsh_lakes := [
		Vector2(610, 336), Vector2(704, 378), Vector2(648, 422), Vector2(726, 424),
		Vector2(616, 476), Vector2(702, 502), Vector2(562, 396), Vector2(666, 304)
	]
	for ml: Vector2 in marsh_lakes:
		var rx_l := rng.randf_range(18.0, 29.0)
		var ry_l := rx_l * rng.randf_range(0.42, 0.56)
		Art.oval(ci, ml, Vector2(rx_l + 4.5, ry_l + 3.0), Color(pal.river_bank, 0.62))
		Art.oval(ci, ml, Vector2(rx_l, ry_l), Color(pal.river_mid, 0.82))
		Art.oval(ci, ml + Vector2(-rx_l * 0.14, -ry_l * 0.12), Vector2(rx_l * 0.58, ry_l * 0.48), Color(pal.river_hi, 0.54))
		ci.draw_line(ml + Vector2(-rx_l * 0.35, 1.0), ml + Vector2(rx_l * 0.25, 1.0), Color(0.95, 0.99, 0.98, 0.42), 0.8)

	# 3. Winding Shan-Shui river from northern peaks to southern misty estuary lake.
	var river := PackedVector2Array()
	var rx := rng.randf_range(260, 520)
	for i in 52:
		river.append(Vector2(rx, i * 17.5 - 6.0))
		rx = clampf(rx + rng.randf_range(-20, 20), 36, SIZE.x - 36)
	var lake := Vector2(clampf(river[47].x, 72, SIZE.x - 72), SIZE.y - 54.0)
	Art.oval(ci, lake, Vector2(46, 19), Color(pal.river_bank, 0.72))
	Art.oval(ci, lake, Vector2(38, 14), Color(pal.river_mid, 0.88))
	Art.oval(ci, lake + Vector2(-4, -1), Vector2(25, 7.5), Color(pal.river_hi, 0.62))
	ci.draw_polyline(river, Color(pal.river_bank, 0.75), 16.5, true)
	ci.draw_polyline(river, pal.river_deep, 11.2, true)
	ci.draw_polyline(river, pal.river_mid, 7.6, true)
	ci.draw_polyline(river, Color(pal.river_hi, 0.78), 2.5, true)
	for i in range(2, river.size() - 2, 3):
		var rp := river[i]
		ci.draw_line(rp + Vector2(-3.2, 0), rp + Vector2(3.2, 0), Color(0.92, 0.97, 0.96, 0.45), 0.8)

	# 4. Subtle ancient cartographic post-road network linking neighboring valley clearings.
	var nodes: Array = [Region.HOME] + site_pts
	var drawn_edges := {}
	for i in nodes.size():
		var a: Vector2 = nodes[i]
		var near_list := []
		for j in nodes.size():
			if i == j: continue
			var b: Vector2 = nodes[j]
			var d := a.distance_to(b)
			if d < 128.0: near_list.append([d, j])
		near_list.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		for k in mini(2, near_list.size()):
			var j: int = near_list[k][1]
			var ek := "%d_%d" % [mini(i, j), maxi(i, j)]
			if drawn_edges.has(ek): continue
			drawn_edges[ek] = true
			var b: Vector2 = nodes[j]
			for s in range(0, 12, 2):
				var p0 := Lands.trail(a, b, float(s) / 12.0)
				var p1 := Lands.trail(a, b, float(s + 1) / 12.0)
				ci.draw_line(p0, p1, Color(0.36, 0.25, 0.14, 0.24), 1.35, true)

	# 5. Province-characterized Shan-Shui peaks, crags, mesas, seasonal groves & mist ribbons.
	var taken := func(p: Vector2, r: float) -> bool:
		if p.distance_to(Region.HOME) < r: return true
		return site_pts.any(func(sp: Vector2) -> bool: return sp.distance_to(p) < r)

	var marks := []
	for _i in 1750:
		var p := Vector2(rng.randf_range(14, SIZE.x - 14), rng.randf_range(20, SIZE.y - 14))
		if _is_sea(p): continue
		if taken.call(p, 26.5) or Array(river).any(func(q: Vector2) -> bool: return q.distance_to(p) < 16.5): continue
		var in_marsh_lake := false
		for ml: Vector2 in marsh_lakes:
			if p.distance_to(ml) < 22.0:
				in_marsh_lake = true
				break
		if in_marsh_lake: continue
		var prov := Nine.at(p)
		var edge_bias := maxf(absf(p.x - SIZE.x * 0.5) / (SIZE.x * 0.5), absf(p.y - SIZE.y * 0.5) / (SIZE.y * 0.5))
		var peak_chance := 0.19 + 0.45 * edge_bias
		if prov in ["night", "crag", "frost"]: peak_chance += 0.18
		elif prov in ["marsh", "rouge"]: peak_chance *= 0.55
		var is_peak := rng.randf() < peak_chance
		marks.append([p, is_peak, rng.randf_range(0.85, 1.35), prov])
	marks.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	var tree_cols: Array = pal.trees
	var snow_amt: float = float(pal.snow)
	for m: Array in marks:
		var p: Vector2 = m[0]
		var k: float = m[2]
		var prov: String = m[3]
		if m[1]:
			var ink := Color("27332f", 0.85)
			var lit_col: Color = (pal.peak_lit as Color).lerp(Color("a89c6d"), 0.28)
			var shade_col: Color = (pal.peak_shade as Color).lerp(pal.peak_lit as Color, rng.randf() * 0.25)
			var cap_col: Color = pal.peak_cap
			var icy := snow_amt > 0.5 or prov == "frost"
			match prov:
				"frost":
					lit_col = Color("a2b4ba")
					shade_col = Color("466272")
					cap_col = Color("edf4f6")
				"night":
					lit_col = Color("4e5274")
					shade_col = Color("242640")
					cap_col = Color("7b82a8")
					ink = Color("181928", 0.9)
				"crag":
					lit_col = Color("b5925e")
					shade_col = Color("6e5232")
					cap_col = Color("d8c296")
				"iron":
					lit_col = Color("7c828c")
					shade_col = Color("3c424d")
					cap_col = Color("a69884")
				"flame":
					lit_col = Color("b56042")
					shade_col = Color("5a2720")
					cap_col = Color("d97a48")
				"rouge":
					lit_col = lit_col.lerp(Color("b6828a"), 0.26)
					shade_col = shade_col.lerp(Color("5c3c4c"), 0.25)
			if prov == "crag":
				# Stratified flat-topped Danxia pillar mesas (岩州石柱)
				Art.poly(ci, [p + Vector2(-13, 0) * k, p + Vector2(-10, -18) * k, p + Vector2(-4, -21) * k, p + Vector2(6, -21) * k, p + Vector2(11, -17) * k, p + Vector2(14, 0) * k], lit_col, ink, 0.9)
				Art.poly(ci, [p + Vector2(3, -21) * k, p + Vector2(11, -17) * k, p + Vector2(14, 0) * k, p + Vector2(3, 0) * k], shade_col)
				ci.draw_line(p + Vector2(-10, -11) * k, p + Vector2(11, -11) * k, Color(shade_col, 0.55), 0.9)
				ci.draw_line(p + Vector2(-9, -6) * k, p + Vector2(12, -6) * k, Color(shade_col, 0.45), 0.8)
			elif prov == "night":
				# Steep needle-like ink crags (夜州峻岭)
				Art.poly(ci, [p + Vector2(-11, 0) * k, p + Vector2(-5, -20) * k, p + Vector2(0, -31) * k, p + Vector2(5, -18) * k, p + Vector2(12, 0) * k], lit_col, ink, 0.9)
				Art.poly(ci, [p + Vector2(0, -31) * k, p + Vector2(5, -18) * k, p + Vector2(12, 0) * k, p + Vector2(1, 0) * k], shade_col)
				ci.draw_line(p + Vector2(-5, -20) * k, p + Vector2(0, -31) * k, Color("c4cbe0", 0.55), 0.9, true)
			else:
				Art.poly(ci, [p + Vector2(-15, 0) * k, p + Vector2(-6, -15) * k, p + Vector2(0, -23) * k, p + Vector2(7, -13) * k, p + Vector2(16, 0) * k], lit_col, ink, 0.9)
				Art.poly(ci, [p + Vector2(0, -23) * k, p + Vector2(7, -13) * k, p + Vector2(16, 0) * k, p + Vector2(2, 0) * k], shade_col)
				Art.poly(ci, [p + Vector2(-4, -15) * k, p + Vector2(0, -23) * k, p + Vector2(4, -15) * k, p + Vector2(0, -12) * k], Color(cap_col, 0.86 if icy else 0.72))
				ci.draw_line(p + Vector2(-6, -15) * k, p + Vector2(0, -23) * k, Color("f6f8f5" if icy else "e6dec4", 0.74), 1.0, true)
			var mist_chance := 0.52 if prov in ["cloud", "marsh", "night"] else 0.30
			if rng.randf() < mist_chance:
				var mcol := Color(0.95, 0.84, 0.76, 0.42) if prov == "flame" else Color(0.95, 0.94, 0.90, 0.55)
				Art.oval(ci, p + Vector2(rng.randf_range(-4, 4), 1.0) * k, Vector2(16, 4.2) * k, mcol)
		else:
			Art.oval(ci, p + Vector2(0.8, 0.5), Vector2(5.2, 2.2) * k, Color(0.15, 0.18, 0.12, 0.22))
			var tcol: Color = tree_cols[absi(int(p.x * 3 + p.y)) % tree_cols.size()]
			if prov == "rouge" and snow_amt < 0.5:
				tcol = [Color("d9869b"), Color("c45e78"), Color("5c8c56")][absi(int(p.x + p.y * 2)) % 3]
			elif prov == "frost":
				tcol = Color("365654")
			elif prov == "flame":
				tcol = [Color("8c4428"), Color("a86634"), Color("4a4838")][absi(int(p.x * 2 + p.y)) % 3]
			elif prov == "night":
				tcol = Color("2b364a")
			if prov == "rouge" and snow_amt < 0.5:
				# Rounded mulberry & peach-blossom canopy in Rouge Province
				ci.draw_line(p, p + Vector2(0, -5.0) * k, Color("5a3828"), 1.2)
				Art.oval(ci, p + Vector2(0, -7.2) * k, Vector2(4.6, 3.8) * k, tcol)
				Art.oval(ci, p + Vector2(-1.4, -8.4) * k, Vector2(2.4, 2.0) * k, tcol.lightened(0.22))
			else:
				Art.poly(ci, [p + Vector2(-4.5, 0) * k, p + Vector2(0, -11.5) * k, p + Vector2(4.5, 0) * k], tcol, Color("1d2b1e", 0.72), 0.7)
				if snow_amt > 0.5 or prov == "frost":
					Art.poly(ci, [p + Vector2(-2.2, -6.5) * k, p + Vector2(0, -11.5) * k, p + Vector2(2.2, -6.5) * k], Color("eef4f5", 0.85))

	# 6. Drifting translucent scroll cloud-sea corners.
	for c_pt: Array in [[24, 24, 46, 16], [SIZE.x - 28, 30, 48, 16], [30, SIZE.y - 26, 44, 15], [SIZE.x - 32, SIZE.y - 24, 52, 18]]:
		Art.oval(ci, Vector2(c_pt[0], c_pt[1]), Vector2(c_pt[2], c_pt[3]), Color(0.95, 0.94, 0.89, 0.42))
		Art.oval(ci, Vector2(c_pt[0] + 8, c_pt[1] - 4), Vector2(c_pt[2] * 0.6, c_pt[3] * 0.65), Color(0.98, 0.97, 0.94, 0.35))

	# 7. Antique lacquer & gold brocade scroll frame with 回纹角饰 fret corners + Geomancer's Compass Rose (罗盘).
	ci.draw_rect(Rect2(Vector2(2, 2), SIZE - Vector2(4, 4)), Color("3a2219"), false, 4.0)
	ci.draw_rect(Rect2(Vector2(6, 6), SIZE - Vector2(12, 12)), Color("b88b43"), false, 1.4)
	ci.draw_rect(Rect2(Vector2(9, 9), SIZE - Vector2(18, 18)), Color("5c3926", 0.65), false, 0.8)
	for corner: Vector2 in [Vector2(10, 10), Vector2(SIZE.x - 10, 10), Vector2(10, SIZE.y - 10), Vector2(SIZE.x - 10, SIZE.y - 10)]:
		var sx := 1.0 if corner.x < 100.0 else -1.0
		var sy := 1.0 if corner.y < 100.0 else -1.0
		ci.draw_polyline(PackedVector2Array([corner + Vector2(sx * 16, 0), corner, corner + Vector2(0, sy * 16)]), Color("d8aa54"), 1.7)
		ci.draw_polyline(PackedVector2Array([corner + Vector2(sx * 9, sy * 4.5), corner + Vector2(sx * 4.5, sy * 4.5), corner + Vector2(sx * 4.5, sy * 9)]), Color("b88b43"), 1.1)
	var seal := Vector2(SIZE.x - 28, 28)
	ci.draw_circle(seal, 12.5, Color("2e1914", 0.85))
	ci.draw_circle(seal, 10.6, Color("9e2c20", 0.92))
	ci.draw_arc(seal, 12.5, 0, TAU, 28, Color("e6bd64"), 1.2, true)
	ci.draw_arc(seal, 8.2, 0, TAU, 24, Color("f0cf78", 0.6), 0.8, true)
	for ci_a in 8:
		var ang := ci_a * TAU / 8.0
		ci.draw_line(seal + Vector2.from_angle(ang) * 8.2, seal + Vector2.from_angle(ang) * 11.8, Color("f0cf78", 0.8), 0.9, true)
	Art.poly(ci, [seal + Vector2(0, -7.8), seal + Vector2(2.2, -1.2), seal + Vector2(0, 1.0), seal + Vector2(-2.2, -1.2)], Color("fff0b8"))
	Art.poly(ci, [seal + Vector2(0, 7.8), seal + Vector2(2.0, 1.2), seal + Vector2(0, -1.0), seal + Vector2(-2.0, 1.2)], Color("4a1812"))
	ci.draw_line(seal + Vector2(-6.6, 0), seal + Vector2(6.6, 0), Color("f2d28b"), 0.95, true)
	ci.draw_circle(seal, 1.4, Color("e8bf5c"))

# --- 8 seasonal biome ground patches (72 x 56 logical, centered at 0, 0) ---

static func _paint_biome_patch(ci: CanvasItem, land_kind: String, season: String) -> void:
	var winter := season == "Winter"
	var autumn := season == "Autumn"
	match land_kind:
		"wood":
			var base := Color("9aaea4") if winter else (Color("a67a4e") if autumn else Color("5c8c58"))
			Art.oval(ci, Vector2.ZERO, Vector2(32, 22), Color(base, 0.34))
			Art.oval(ci, Vector2(2, 2), Vector2(23, 15), Color(base.darkened(0.15), 0.32))
			for pt: Array in [[-20, -6, 0.9], [19, -5, 0.95], [-16, 10, 0.85], [17, 11, 0.8]]:
				var c := Color("436159") if winter else (Color("b55233") if autumn else Color("34663f"))
				Art.poly(ci, [Vector2(pt[0] - 4 * pt[2], pt[1]), Vector2(pt[0], pt[1] - 9 * pt[2]), Vector2(pt[0] + 4 * pt[2], pt[1])], c, Color("1f2a1f", 0.55), 0.6)
		"bamboo":
			var base := Color("8ca89f") if winter else Color("4a8a5e")
			Art.oval(ci, Vector2.ZERO, Vector2(31, 21), Color(base, 0.34))
			Art.oval(ci, Vector2(-2, 1), Vector2(22, 14), Color("72b074" if not winter else "b6ccc6", 0.3))
			for bx: float in [-21.0, -17.0, 18.0, 22.0]:
				var by := -4.0 if absf(bx) > 19.0 else 6.0
				ci.draw_line(Vector2(bx, by + 5), Vector2(bx + 1.2, by - 9), Color("2f6941", 0.8), 1.4, true)
				Art.oval(ci, Vector2(bx + 2.5, by - 8), Vector2(3.8, 1.6), Color("5da363", 0.78))
		"ruin":
			Art.oval(ci, Vector2.ZERO, Vector2(31, 21), Color("968e78", 0.38))
			for s: Array in [[-18, 6, 9, 4], [12, 7, 10, 4], [-14, -9, 8, 3.5], [14, -8, 8, 3.5]]:
				ci.draw_rect(Rect2(s[0], s[1], s[2], s[3]), Color("b4ac96", 0.55))
				ci.draw_rect(Rect2(s[0], s[1], s[2], s[3]), Color("4d473a", 0.45), false, 0.7)
			Art.oval(ci, Vector2(-15, 8), Vector2(5, 2.6), Color("537d4a", 0.55))
		"gorge":
			Art.oval(ci, Vector2.ZERO, Vector2(32, 22), Color("686c66", 0.36))
			ci.draw_polyline(PackedVector2Array([Vector2(-24, 9), Vector2(-9, 3), Vector2(7, 5), Vector2(24, -4)]), Color("3a7c8c", 0.62), 5.0, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-24, 9), Vector2(-9, 3), Vector2(7, 5), Vector2(24, -4)]), Color("90d2ce", 0.55), 1.6, true)
			for cr: Array in [[-21, -7], [19, 8]]:
				Art.poly(ci, [Vector2(cr[0] - 6, cr[1] + 3), Vector2(cr[0], cr[1] - 6), Vector2(cr[0] + 6, cr[1] + 3)], Color("5a5a54", 0.72), Color("232420", 0.55), 0.7)
		"pass":
			Art.oval(ci, Vector2.ZERO, Vector2(32, 21), Color("8e8674" if not winter else "b8c2c4", 0.38))
			for cr: Array in [[-21, 0, 1.0], [21, -2, 0.95]]:
				Art.poly(ci, [Vector2(cr[0] - 8, cr[1] + 6) * cr[2], Vector2(cr[0], cr[1] - 8) * cr[2], Vector2(cr[0] + 8, cr[1] + 6) * cr[2]], Color("6a685c", 0.65), Color("292620", 0.55), 0.7)
			for st in 4:
				ci.draw_line(Vector2(-5, 11 - st * 2.5), Vector2(5, 11 - st * 2.5), Color("d6cbb2", 0.65), 1.2, true)
		"mist":
			Art.oval(ci, Vector2.ZERO, Vector2(33, 23), Color(0.84, 0.90, 0.88, 0.44))
			Art.oval(ci, Vector2(-10, -4), Vector2(18, 10), Color(0.95, 0.97, 0.94, 0.48))
			Art.oval(ci, Vector2(12, 4), Vector2(17, 9), Color(0.92, 0.96, 0.94, 0.42))
		"town":
			Art.oval(ci, Vector2.ZERO, Vector2(32, 22), Color("bfa47a", 0.42))
			Art.oval(ci, Vector2.ZERO, Vector2(23, 15), Color("d4bc94", 0.40))
			ci.draw_arc(Vector2.ZERO, 22.0, 0, TAU, 28, Color("7d5c3a", 0.32), 1.0, true)
		"wayside":
			Art.oval(ci, Vector2.ZERO, Vector2(30, 20), Color("b8a57a", 0.34))
			ci.draw_line(Vector2(-24, 6), Vector2(24, -4), Color("7a5f3e", 0.40), 2.4, true)
			ci.draw_line(Vector2(-12, -12), Vector2(14, 12), Color("7a5f3e", 0.32), 2.0, true)

# --- 6 unique sect fortresses + 10 site icons (44 x 44 logical, foot at 0, 0) ---

static func _paint_site(ci: CanvasItem, kind: String) -> void:
	var o := Color("1f1411")
	Art.oval(ci, Vector2(0, 2.5), Vector2(18.0, 7.0), Color(0.10, 0.08, 0.05, 0.38))
	var pavilion := func(at: Vector2, k: float, roof: Color, wall := Color("eadcc0"), door := Color("8c2b20")) -> void:
		Art.poly(ci, [at + Vector2(-9, 1) * k, at + Vector2(-9, -8) * k, at + Vector2(9, -8) * k, at + Vector2(9, 1) * k], wall, o, 0.9)
		Art.poly(ci, [at + Vector2(-2.4, 1) * k, at + Vector2(-2.4, -6) * k, at + Vector2(2.4, -6) * k, at + Vector2(2.4, 1) * k], door)
		Art.poly(ci, [at + Vector2(-15, -9) * k, at + Vector2(-12, -7) * k, at + Vector2(-6, -15) * k, at + Vector2(6, -15) * k, at + Vector2(12, -7) * k, at + Vector2(15, -9) * k, at + Vector2(13, -6) * k, at + Vector2(-13, -6) * k], roof, o, 1.0)
	match kind:
		"home":
			# Stepped jade terrace + grand golden-eaved Cloudroot pavilion.
			Art.poly(ci, [Vector2(-16, 4), Vector2(-13, 0), Vector2(13, 0), Vector2(16, 4)], Color("cfc3a4"), o, 0.85)
			pavilion.call(Vector2(0, 0), 1.24, Color("d9a438"))
			pavilion.call(Vector2(0, -13), 0.72, Color("ebb94b"))
			ci.draw_circle(Vector2(0, -25.5), 2.3, Color("fff0a6"))
			ci.draw_circle(Vector2(-8, -3), 1.3, Color("ff7847"))
			ci.draw_circle(Vector2(8, -3), 1.3, Color("ff7847"))
		"seat-iron":
			# Metal sect: steel-slate double sword pagoda with crossed silver blade ridge.
			Art.poly(ci, [Vector2(-15, 4), Vector2(-12, 0), Vector2(12, 0), Vector2(15, 4)], Color("73787d"), o, 0.9)
			pavilion.call(Vector2(0, 0), 1.12, Color("48525c"), Color("d8dce0"), Color("2e353d"))
			pavilion.call(Vector2(0, -12), 0.68, Color("6c7885"), Color("e4e8ec"), Color("343c44"))
			ci.draw_line(Vector2(-5, -26), Vector2(5, -18), Color("eef4fa"), 1.6, true)
			ci.draw_line(Vector2(5, -26), Vector2(-5, -18), Color("eef4fa"), 1.6, true)
			ci.draw_circle(Vector2(0, -24), 1.8, Color("d8e8f5"))
		"seat-reed":
			# Water sect: azure-teal lake pavilion over arched stone water-bridge.
			Art.oval(ci, Vector2(0, 3.5), Vector2(18, 5.2), Color("3c8294", 0.85))
			Art.oval(ci, Vector2(0, 3.0), Vector2(12, 2.5), Color("8fd6d6", 0.65))
			pavilion.call(Vector2(0, -1), 1.06, Color("2e7588"), Color("eef3f0"), Color("2a5464"))
			pavilion.call(Vector2(0, -12), 0.66, Color("4da1b0"), Color("f4f8f5"), Color("2a5464"))
			ci.draw_circle(Vector2(0, -23.5), 1.8, Color("aef0f5"))
		"seat-cinder":
			# Fire sect: crimson-vermilion citadel with twin glowing braziers & golden finial.
			pavilion.call(Vector2(0, 1), 1.12, Color("a82e24"), Color("efe0c6"), Color("691b14"))
			pavilion.call(Vector2(0, -11.5), 0.68, Color("cf422b"), Color("f5e8d0"), Color("691b14"))
			for bx: float in [-13.0, 13.0]:
				ci.draw_circle(Vector2(bx, -1.5), 2.8, Color("382622"))
				ci.draw_circle(Vector2(bx, -3.5), 2.3, Color("ff8c38"))
				ci.draw_circle(Vector2(bx, -4.0), 1.1, Color("fff09a"))
			ci.draw_circle(Vector2(0, -23.5), 2.0, Color("ffd25a"))
		"seat-moss":
			# Earth sect (Mossback Grotto): ochre-gold cliff citadel atop layered moss-rimmed mountain rock.
			Art.poly(ci, [Vector2(-16, 4), Vector2(-13, -4), Vector2(13, -4), Vector2(16, 4)], Color("917a54"), o, 0.95)
			pavilion.call(Vector2(0, -3), 1.04, Color("c48b3b"), Color("efe2c4"), Color("6e4822"))
			pavilion.call(Vector2(0, -14), 0.64, Color("dfa84e"), Color("f5ead0"), Color("6e4822"))
			ci.draw_circle(Vector2(0, -25.0), 1.9, Color("ffe8a0"))
		"seat-kite":
			# Wood sect (Kite Pavilion): malachite-jade timber hall cradled by twin ancient pines.
			for tx: float in [-13.5, 13.5]:
				Art.poly(ci, [Vector2(tx - 4.5, 2), Vector2(tx, -12), Vector2(tx + 4.5, 2)], Color("2e6644"), o, 0.8)
			pavilion.call(Vector2(0, 1), 1.06, Color("357d5a"), Color("e8e2cc"), Color("4a5c32"))
			pavilion.call(Vector2(0, -11), 0.66, Color("4fa376"), Color("efeada"), Color("4a5c32"))
			ci.draw_circle(Vector2(0, -22.5), 1.9, Color("b8f0be"))
		"seat-demonic":
			# Demonic sect: jagged obsidian-crimson spire under a blood-moon halo.
			ci.draw_circle(Vector2(0, -14), 13.5, Color("7d1222", 0.35))
			ci.draw_circle(Vector2(0, -15), 9.5, Color("b81d2c", 0.55))
			Art.poly(ci, [Vector2(-14, 3), Vector2(-11, -10), Vector2(-5, -8), Vector2(0, -26), Vector2(5, -8), Vector2(11, -10), Vector2(14, 3)], Color("26141a"), o, 1.1)
			Art.poly(ci, [Vector2(-16, -9), Vector2(-8, -14), Vector2(8, -14), Vector2(16, -9), Vector2(11, -7), Vector2(-11, -7)], Color("701524"), o, 0.95)
			Art.poly(ci, [Vector2(-2.6, 3), Vector2(-2.0, -7), Vector2(2.0, -7), Vector2(2.6, 3)], Color("e83a38"))
		"village":
			pavilion.call(Vector2(-8.0, -4), 0.62, Color("9c6c3b"))
			pavilion.call(Vector2(8.2, -2), 0.62, Color("84542d"))
			pavilion.call(Vector2(-0.5, 5), 0.74, Color("b87e42"))
			for lx: float in [-11.5, 11.5, -4.5, 3.5]:
				ci.draw_circle(Vector2(lx, 1.0 if absf(lx) < 6.0 else -5.0), 1.4, Color("ff6e42"))
		"ruin":
			for p: Array in [[-11, -15], [-3, -20], [6, -10], [12, -16]]:
				Art.poly(ci, [Vector2(p[0] - 2.4, 3), Vector2(p[0] - 2.4, p[1]), Vector2(p[0] + 2.4, p[1] + 2.6), Vector2(p[0] + 2.4, 3)], Color("aba48e"), o, 0.9)
			Art.poly(ci, [Vector2(-13, -15), Vector2(-1, -21), Vector2(1, -18), Vector2(-12, -12)], Color("8c846f"), o, 0.9)
			Art.oval(ci, Vector2(-6, 1), Vector2(5.5, 2.6), Color("537d4a", 0.78))
		"lair":
			Art.poly(ci, [Vector2(-16, 4), Vector2(-11, -13), Vector2(0, -21), Vector2(12, -12), Vector2(16, 4)], Color("635e54"), o, 1.1)
			Art.poly(ci, [Vector2(-8.5, 4), Vector2(-6.5, -7), Vector2(0, -12), Vector2(6.5, -7), Vector2(8.5, 4)], Color("140c0c"))
			for x: float in [-2.8, 2.8]: ci.draw_circle(Vector2(x, -4), 1.7, Color("ffb53d"))
		"vale":
			Art.oval(ci, Vector2(0, 0), Vector2(14.5, 5.2), Color("4e8a62", 0.6))
			for i in 7:
				var p := Vector2(-12 + i * 4, (i * 5) % 9 - 4)
				ci.draw_line(p, p - Vector2(0, 8.8), Color("366b3a"), 1.5, true)
				ci.draw_circle(p - Vector2(0, 9.8), 3.1, o)
				ci.draw_circle(p - Vector2(0, 9.8), 2.3, Color("94e2f6") if i % 2 else Color("f2b8c4"))
		"vein":
			for p: Array in [[-9, 13], [8, 15], [-1, 24]]:
				Art.poly(ci, [Vector2(p[0] - 4.5, 3), Vector2(p[0] - 3.5, -p[1] * 0.7), Vector2(p[0], -p[1]), Vector2(p[0] + 4, -p[1] * 0.65), Vector2(p[0] + 4.5, 3)], Color("54c7c0"), o, 1.0)
				Art.poly(ci, [Vector2(p[0] - 3.5, -p[1] * 0.7), Vector2(p[0], -p[1]), Vector2(p[0] + 0.5, 2), Vector2(p[0] - 4.0, 2)], Color("aef5ec", 0.75))
		"shrine":
			for x: float in [-9, 9]: ci.draw_line(Vector2(x, 4), Vector2(x, -15), Color("b83424"), 3.4, true)
			Art.poly(ci, [Vector2(-16, -18), Vector2(-12, -15), Vector2(12, -15), Vector2(16, -18), Vector2(13, -13), Vector2(-13, -13)], Color("3c6e66"), o, 1.0)
			ci.draw_line(Vector2(-10, -10), Vector2(10, -10), Color("c93a28"), 2.4, true)
			ci.draw_circle(Vector2(0, -10), 2.0, Color("f0c45c"))
		"rift":
			Art.oval(ci, Vector2(0, -9), Vector2(12.5, 16.0), Color(0.55, 0.34, 0.85, 0.38))
			Art.oval(ci, Vector2(0, -9), Vector2(10.2, 14.2), o)
			Art.oval(ci, Vector2(0, -9), Vector2(8.5, 12.5), Color("6a3fa0"))
			Art.oval(ci, Vector2(0, -9), Vector2(5.4, 8.8), Color("c79af0"))
			Art.oval(ci, Vector2(0, -9), Vector2(2.2, 5.0), Color("fff6ff"))
		"mist":
			for p: Array in [[-9, 1, 10], [9, 1, 10], [0, -4, 13]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.58), Color(0.58, 0.65, 0.62, 0.78))
			for p: Array in [[-7, -1, 7], [7, -1, 7], [0, -6, 9.5]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.52), Color(0.86, 0.89, 0.84, 0.88))
			for p: Array in [[-4, -3, 4], [4, -3, 4.5]]:
				Art.oval(ci, Vector2(p[0], p[1]), Vector2(p[2], p[2] * 0.45), Color(0.96, 0.96, 0.92, 0.75))
		"capital":
			# Mortal Imperial Capital (朝廷皇城): crenelated stone city wall + double-eave crimson imperial palace
			Art.poly(ci, [Vector2(-19, 4), Vector2(-19, -5), Vector2(19, -5), Vector2(19, 4)], Color("9c9382"), o, 1.1)
			for cx_i in range(-15, 16, 6):
				ci.draw_rect(Rect2(float(cx_i) - 1.5, -7.5, 3.0, 2.8), Color("b0a794"))
			ci.draw_rect(Rect2(-4.0, -2.5, 8.0, 6.5), Color("361c16"))
			pavilion.call(Vector2(0, -5.0), 1.05, Color("b88b36"))
			pavilion.call(Vector2(0, -16.0), 0.70, Color("d4a43c"))
			ci.draw_circle(Vector2(0, -27.5), 2.1, Look.GOLD)
		"assembly":
			# Assembly of All Sects (万宗大会): terraced jade discussion ring + central pavilion & flanking five-element flags
			Art.oval(ci, Vector2(0, 1.0), Vector2(18.0, 7.0), Color("c4baa4"))
			Art.oval(ci, Vector2(0, 0.0), Vector2(14.5, 5.2), Color("e0d7c2"))
			var f_els: Array[Color] = [Look.EL.wood as Color, Look.EL.fire as Color, Look.EL.earth as Color, Look.EL.metal as Color, Look.EL.water as Color]
			# Rear center earth banner rising behind the pavilion ridge; four flanking elemental flags around the ring.
			ci.draw_line(Vector2(0.0, -14.0), Vector2(0.0, -26.5), o, 1.5)
			ci.draw_rect(Rect2(0.0, -26.5, 5.0, 3.2), f_els[2])
			pavilion.call(Vector2(0, -2.0), 0.92, Color("3c6e78"))
			var flag_xs: Array[float] = [-16.0, -10.5, 10.5, 16.0]
			var flag_cols: Array[Color] = [f_els[0], f_els[1], f_els[3], f_els[4]]
			for i in 4:
				var fx: float = flag_xs[i]
				ci.draw_line(Vector2(fx, 1.5), Vector2(fx, -10.5), o, 1.4)
				ci.draw_rect(Rect2(fx, -10.5, 4.2, 3.0), flag_cols[i])
		"city":
			# Walled provincial city (州城): crenelated stone city wall, arched gate & tiled watchtower
			Art.poly(ci, [Vector2(-16, 4), Vector2(-16, -4), Vector2(16, -4), Vector2(16, 4)], Color("9b9484"), o, 1.0)
			for cx_i in range(-12, 13, 6):
				ci.draw_rect(Rect2(float(cx_i) - 1.4, -6.4, 2.8, 2.4), Color("b4ad9c"))
			Art.poly(ci, [Vector2(-3.5, 4), Vector2(-3.5, -1.5), Vector2(0, -3.2), Vector2(3.5, -1.5), Vector2(3.5, 4)], Color("2e1812"))
			pavilion.call(Vector2(0, -4.5), 0.88, Color("3c6472"))
			ci.draw_circle(Vector2(-10, 0), 1.3, Color("ff7847"))
			ci.draw_circle(Vector2(10, 0), 1.3, Color("ff7847"))
		"ferry":
			# Water ferry (渡口): shimmering turquoise water, arched wooden pier & moored sampan boat
			Art.oval(ci, Vector2(0, 2.5), Vector2(17.0, 5.8), Color("3c8294", 0.82))
			Art.oval(ci, Vector2(0, 1.8), Vector2(11.5, 3.0), Color("8fd6d6", 0.58))
			Art.poly(ci, [Vector2(-14, 1), Vector2(-8, -5), Vector2(6, -5), Vector2(11, 1), Vector2(7, 2), Vector2(4, -2), Vector2(-6, -2), Vector2(-10, 2)], Color("8f5c34"), o, 0.9)
			Art.poly(ci, [Vector2(-3, 2.5), Vector2(9, 2.5), Vector2(13, -0.5), Vector2(-6, -0.5)], Color("a87444"), o, 0.9)
			Art.poly(ci, [Vector2(0, -0.5), Vector2(3, -10), Vector2(7, -0.5)], Color("f0e6cc"), o, 0.8)
		"gate":
			# Ancient Far Gate (远行古门): twin carved stone spirit pillars framing a luminous jade portal arch
			Art.oval(ci, Vector2(0, -8.5), Vector2(8.5, 11.0), Color("70dfd8", 0.35))
			Art.oval(ci, Vector2(0, -8.5), Vector2(5.2, 8.2), Color("cbfaf4", 0.55))
			for gx: float in [-9.0, 9.0]:
				Art.poly(ci, [Vector2(gx - 2.6, 4), Vector2(gx - 2.0, -18), Vector2(gx + 2.0, -18), Vector2(gx + 2.6, 4)], Color("9b9688"), o, 1.0)
				ci.draw_circle(Vector2(gx, -19.5), 2.2, Look.GOLD)
			Art.poly(ci, [Vector2(-14, -18), Vector2(-10, -22), Vector2(10, -22), Vector2(14, -18), Vector2(11, -15.5), Vector2(-11, -15.5)], Color("3c6e68"), o, 1.0)
			ci.draw_circle(Vector2(0, -18.5), 2.0, Color("9ef5ee"))
		"spring":
			# Spirit Spring (灵泉): stepped white-stone basin holding luminous turquoise water & rising mist
			Art.oval(ci, Vector2(0, 1.5), Vector2(16.0, 6.4), Color("b8b2a0"))
			Art.oval(ci, Vector2(0, 0.6), Vector2(13.0, 4.8), Color("449eb0"))
			Art.oval(ci, Vector2(-1.5, 0.0), Vector2(8.2, 2.8), Color("a8f2ee"))
			for i in 3:
				var sx := -5.0 + i * 5.0
				Art.oval(ci, Vector2(sx, -7.0 - (i % 2) * 3.5), Vector2(4.2, 2.4), Color(0.94, 0.98, 0.96, 0.72))
				Art.oval(ci, Vector2(sx + 1.5, -13.0 - (i % 2) * 2.5), Vector2(3.2, 1.8), Color(0.95, 0.99, 0.97, 0.55))
		"pass":
			# High Mountain Pass (雄关): twin steep rocky crags guarding a fortified timber-and-stone pass gate
			Art.poly(ci, [Vector2(-18, 4), Vector2(-12, -21), Vector2(-4, -12), Vector2(-3, 4)], Color("736e62"), o, 1.0)
			Art.poly(ci, [Vector2(18, 4), Vector2(12, -21), Vector2(4, -12), Vector2(3, 4)], Color("5a564c"), o, 1.0)
			Art.poly(ci, [Vector2(-9, -6), Vector2(-9, -12), Vector2(9, -12), Vector2(9, -6)], Color("9b9484"), o, 0.9)
			Art.poly(ci, [Vector2(-11, -13), Vector2(-7, -17), Vector2(7, -17), Vector2(11, -13)], Color("4a6470"), o, 0.9)
			Art.poly(ci, [Vector2(-3, 4), Vector2(-3, -5), Vector2(3, -5), Vector2(3, 4)], Color("2e1b14"))
		"abbey":
			# Old Abbey (古观): stone terrace crowned by a slender 3-tier ochre-and-jade mountain pagoda
			Art.poly(ci, [Vector2(-14, 4), Vector2(-11, 0), Vector2(11, 0), Vector2(14, 4)], Color("a8a290"), o, 0.9)
			pavilion.call(Vector2(0, 0), 0.95, Color("4c7a6e"), Color("e8dec2"), Color("6e2c20"))
			pavilion.call(Vector2(0, -10), 0.68, Color("3c685e"), Color("efe6cc"), Color("6e2c20"))
			pavilion.call(Vector2(0, -18), 0.45, Color("5a8c7e"), Color("f4ecd6"), Color("6e2c20"))
			ci.draw_circle(Vector2(0, -25.5), 1.6, Look.GOLD)
		"hermit":
			# Hermit's Hut (隐士茅庐): warm thatched timber cottage nestled beside a gnarled jade pine
			Art.poly(ci, [Vector2(-16, 3), Vector2(-11, -15), Vector2(-6, 3)], Color("2f6642"), o, 0.85)
			Art.poly(ci, [Vector2(-3, 3), Vector2(-3, -6), Vector2(12, -6), Vector2(12, 3)], Color("dfd2b2"), o, 0.9)
			Art.poly(ci, [Vector2(2, 3), Vector2(2, -3.5), Vector2(6.5, -3.5), Vector2(6.5, 3)], Color("6b3a22"))
			Art.poly(ci, [Vector2(-7, -6), Vector2(4.5, -14.5), Vector2(16, -6)], Color("c49c54"), o, 1.0)
			ci.draw_line(Vector2(0, -11), Vector2(9, -11), Color("8c682e"), 1.0)
		"isle":
			# Spirit Island (灵岛): emerald islet encircled by turquoise waves & blooming peach/spirit tree
			Art.oval(ci, Vector2(0, 2.5), Vector2(17.5, 6.0), Color("3c8294", 0.78))
			Art.oval(ci, Vector2(0, 1.0), Vector2(13.0, 4.4), Color("5c8e58"))
			ci.draw_line(Vector2(0, 0), Vector2(0, -11), Color("5a3822"), 2.2)
			Art.oval(ci, Vector2(0, -13), Vector2(9.5, 6.0), Color("3e7a4c"))
			for bp: Vector2 in [Vector2(-5, -13), Vector2(2, -16), Vector2(5, -11), Vector2(-1, -10)]:
				ci.draw_circle(bp, 2.1, Color("f4b0c2"))
		"field":
			# Old Battlefield (古战场): crossed weathered blades planted in earthen mound with tattered crimson pennant
			Art.oval(ci, Vector2(0, 2.0), Vector2(14.0, 4.5), Color("8a765a", 0.85))
			for bd: Array in [[-9, -13, -7], [-2, -18, -1], [6, -15, 8], [11, -10, 9]]:
				ci.draw_line(Vector2(bd[0], 2), Vector2(bd[2], bd[1]), Color("cfd8e0"), 1.8, true)
				ci.draw_line(Vector2(bd[2] - 2.2, bd[1] + 4.5), Vector2(bd[2] + 2.2, bd[1] + 4.5), Color("7a6c54"), 1.2)
			ci.draw_line(Vector2(1, 2), Vector2(1, -22), o, 1.6)
			Art.poly(ci, [Vector2(1, -21), Vector2(11, -18), Vector2(8, -14), Vector2(11, -11), Vector2(1, -12)], Color("9e2c22"), o, 0.8)
		"lodge":
			# Minor Sect Lodge (小宗门): neat single-eave mountain hall with fluttering blue-gold pennant
			pavilion.call(Vector2(-1, 2), 0.96, Color("5a6e7c"), Color("e8dec6"), Color("7a2c1e"))
			ci.draw_line(Vector2(11, 3), Vector2(11, -17), o, 1.5)
			Art.poly(ci, [Vector2(11, -17), Vector2(18, -14.5), Vector2(11, -11.5)], Color("d9aa48"), o, 0.8)
		"seat", _:
			pavilion.call(Vector2(0, 2), 1.08, Color("3c626e"))
			pavilion.call(Vector2(0, -10.5), 0.68, Color("4d7a84"))

static func _paint_party(ci: CanvasItem, is_walk: bool) -> void:
	var o := Color("1d1310")
	Art.oval(ci, Vector2(0, 1.5), Vector2(9.5, 3.2), Color(0.08, 0.06, 0.04, 0.42))
	if is_walk:
		# Master's own journey: gold-trimmed azure/ivory robe + sword across back + jade halo.
		ci.draw_line(Vector2(-7, -17), Vector2(7, -5), Color("d9e4ea"), 2.0, true)
		Art.poly(ci, [Vector2(-6, 1), Vector2(-4, -13), Vector2(4, -13), Vector2(6, 1)], Color("2e6e78"), o, 1.0)
		Art.poly(ci, [Vector2(-2.2, 1), Vector2(-1.6, -12), Vector2(1.6, -12), Vector2(2.2, 1)], Color("f0c966"))
		ci.draw_circle(Vector2(0, -16.5), 3.6, o)
		ci.draw_circle(Vector2(0, -16.5), 2.7, Color("f5dcc0"))
		Art.poly(ci, [Vector2(-3.5, -18), Vector2(0, -22), Vector2(3.5, -18)], Color("1f1918"))
		ci.draw_circle(Vector2(0, -22), 1.4, Look.GOLD)
	else:
		# Dispatched expedition: paired disciples under a fluttering vermilion sect pennant.
		ci.draw_line(Vector2(4.5, 1), Vector2(4.5, -21), o, 2.0, true)
		Art.poly(ci, [Vector2(4.5, -21), Vector2(13, -18), Vector2(4.5, -14)], Look.CINNABAR, o, 0.85)
		for x: float in [-4.5, 1.5]:
			Art.poly(ci, [Vector2(x - 3.5, 1), Vector2(x - 2.4, -10), Vector2(x + 2.4, -10), Vector2(x + 3.5, 1)], Color("b83828") if x > 0 else Color("3c6e68"), o, 0.9)
			ci.draw_circle(Vector2(x, -13), 2.8, o)
			ci.draw_circle(Vector2(x, -13), 2.0, Color("f3d8bc"))
