extends SceneTree
## Headless tests for Sword & Fairy map design: structured mountain generation,
## seasonal/biome flora, stone river bridges, shaders, RegionMap, and PeakView.
## Run: godot --headless --path . -s tests/maps_test.gd

var failed := 0
var count := 0

func ok(cond: bool, what: String) -> void:
	count += 1
	if not cond:
		failed += 1
		printerr("FAIL  ", what)

func eq(a: Variant, b: Variant, what: String) -> void:
	ok(a == b, "%s (%s, not %s)" % [what, a, b])

func _init() -> void:
	var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
	for t: String in tests:
		call(t)
	print("%d checks, %d failed" % [count, failed])
	quit(1 if failed else 0)

func test_structured_mountain_invariants() -> void:
	for s in 25:
		var g := Sim.new_game(s, "Test")
		var g2 := Sim.new_game(s, "Test")
		eq(g.terrain, g2.terrain, "seed %d deterministic terrain" % s)
		eq(g.floors.is_empty(), true, "seed %d floors empty at start" % s)
		var c := World.center(g)
		eq(World.place_problem(g, "altar", c.x - 2, c.y - 2), "", "seed %d altar fits at center" % s)
		eq(g.wonders.size(), Data.WONDERS.size(), "seed %d places all %d wonders" % [s, Data.WONDERS.size()])
		for w: Dictionary in g.wonders:
			ok(World.reachable(g, w.x, w.y), "seed %d wonder %s reachable" % [s, w.kind])
		var trees := 0
		var boulders := 0
		var crystals := 0
		for n: Dictionary in g.nodes:
			ok(World.reachable(g, n.x, n.y), "seed %d node %s at (%d,%d) reachable" % [s, n.kind, n.x, n.y])
			match n.kind:
				"tree": trees += 1
				"boulder": boulders += 1
				"crystal": crystals += 1
		ok(trees >= 90, "seed %d has >= 90 trees (%d)" % [s, trees])
		ok(boulders >= 45, "seed %d has >= 45 boulders (%d)" % [s, boulders])
		ok(crystals >= 18, "seed %d has >= 18 crystals (%d)" % [s, crystals])
		var reach := 0
		for y in g.h:
			for x in g.w:
				if World.reachable(g, x, y):
					reach += 1
		ok(reach >= 3000, "seed %d has >= 3000 reachable tiles (%d)" % [s, reach])

func test_feng_shui_mountain_and_river_layout() -> void:
	for s in 25:
		var g := Sim.new_game(s, "Test")
		var c := World.center(g)
		# 1. Northern backing rock exists north of central plateau
		var north_rock := false
		for y in range(c.y - 16, c.y - 8):
			for x in range(c.x - 6, c.x + 7):
				if World.at(g, x, y) == World.ROCK:
					north_rock = true
					break
			if north_rock:
				break
		ok(north_rock, "seed %d has northern backing mountain rock" % s)
		# 2. No water immediately north of center (no 'Water at its back' trap)
		var north_water := false
		for y in range(c.y - 6, c.y):
			for x in range(c.x - 4, c.x + 5):
				if World.at(g, x, y) == World.WATER:
					north_water = true
					break
			if north_water:
				break
		ok(not north_water, "seed %d has no water directly north of center" % s)
		# 3. Winding southern jade river south of center
		var south_water := 0
		for y in range(c.y + 8, c.y + 20):
			for x in range(c.x - 10, c.x + 11):
				if World.at(g, x, y) == World.WATER:
					south_water += 1
		ok(south_water >= 20, "seed %d has southern water (%d water tiles)" % [s, south_water])
		# 4. Northern alpine hinterlands reachable behind northern crags
		var north_alpine := 0
		for y in range(0, c.y - 19):
			for x in g.w:
				if World.reachable(g, x, y):
					north_alpine += 1
		ok(north_alpine >= 80, "seed %d northern alpine hinterlands reachable (%d)" % [s, north_alpine])
		# 6. Perimeter raid flanks (Combat._across radius 14..19) reachable on all 4 sides
		for dir: Vector2i in [Vector2i(16, 0), Vector2i(-16, 0), Vector2i(0, 16), Vector2i(0, -16)]:
			var want := c + dir
			var found := false
			for dy in range(-6, 7):
				for dx in range(-6, 7):
					if World.reachable(g, want.x + dx, want.y + dy):
						found = true
						break
				if found:
					break
			ok(found, "seed %d raid flank near (%d,%d) reachable" % [s, want.x, want.y])

func test_flora_sprites_and_seasonal_dispatch() -> void:
	for s: String in ["bamboo0", "bamboo1", "maple", "pine_snow", "oak_snow", "bridge_deck", "bridge_post"]:
		ok(s in Art.SPRITES, "Art.SPRITES includes %s" % s)
	eq(Art.tree_sprite(1, false, "bamboo", "Winter"), "stump", "unregrown tree is stump")
	for wood: String in Woods.MANY:
		for season: String in ["Spring", "Summer", "Late summer", "Autumn", "Winter", "Eclipse"]:
			for i in 12:
				var got := Art.tree_sprite(i + 1, true, wood, season)
				ok(Woods.has(got) and got.begins_with("w:" + wood), "%s in %s is drawn (%s)" % [wood, season, got])
				eq("_snow" in got, season == "Winter", "%s carries snow only in winter" % got)
				eq("_autumn" in got, season == "Autumn" and wood in ["oak", "pale", "willow"], "%s turns in autumn if it sheds" % got)
	eq(Woods.cells().size() * 1.0, 100.0, "the sheet of the woods is whole")
	var sheet: Texture2D = load("res://art/woods.png")
	eq(sheet.get_size(), Vector2(Woods.COLS * Woods.CELL.x, ceili(Woods.cells().size() / float(Woods.COLS)) * Woods.CELL.y), "and as large as its cells need")

## What grows where follows the ground, and stands together.
func test_woods_follow_the_land() -> void:
	for s in 6:
		var g := Sim.new_game(s, "Test")
		var same := 0
		var pairs := 0
		var kinds := {}
		var wood := {}
		for n: Dictionary in g.nodes: if n.kind == "tree": wood[Vector2i(n.x, n.y)] = Woods.kind(g, n.x, n.y)
		for p: Vector2i in wood:
			kinds[wood[p]] = kinds.get(wood[p], 0) + 1
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]: if wood.has(p + d):
				pairs += 1
				same += int(wood[p] == wood[p + d])
		ok(same > pairs * 0.72, "seed %d: neighbours are of one kind (%d of %d)" % [s, same, pairs])
		ok(kinds.size() >= 6, "seed %d: many kinds in the whole land (%s)" % [s, kinds])
		for k: String in kinds: ok(kinds[k] < wood.size() * 0.55, "seed %d: no kind covers everything (%s %d)" % [s, k, kinds[k]])

## The great trees: a few, on free ground, in every land there is.
func test_great_trees() -> void:
	var lakes := 0
	for s in 24:
		var g := Sim.new_game(s, "Test")
		var c := World.center(g)
		ok(g.giants.size() >= 9 and g.giants.size() <= 11, "seed %d has a handful of great trees (%d)" % [s, g.giants.size()])
		ok(g.giants[0].k in ["cherry", "maple"] and Vector2(g.giants[0].x - c.x, g.giants[0].y - c.y).length() < 20, "seed %d: a bright one near the first halls" % s)
		for t: Dictionary in g.giants:
			for y in range(t.y - 1, t.y + 2): for x in range(t.x - 1, t.x + 2): eq(World.at(g, x, y), World.GRASS, "seed %d %s has soil under it" % [s, t.k])
			ok(World.reachable(g, t.x + 1, t.y + 1), "seed %d %s can be walked to" % [s, t.k])
			ok(g.nodes.all(func(n: Dictionary) -> bool: return not Giants.roots(t).has_point(Vector2i(n.x, n.y))), "seed %d nothing else grows on its roots" % s)
			ok(World.place_problem(g, "dorm", t.x, t.y) != "" and "stands here" in Giants.in_way(g, Rect2i(t.x + 1, t.y, 2, 2)), "seed %d nothing is built on %s" % [s, t.k])
			ok(not Sim._paintable(g, "wall", Vector2i(t.x, t.y)), "nor painted over")
		eq(World.place_problem(g, "altar", c.x - 2, c.y - 2), "", "seed %d leaves the middle free" % s)
		if g.lake:
			lakes += 1
			ok(World.reachable(g, g.lake.x, g.lake.y), "seed %d: the bridge reaches the island" % s)
			ok(World.at(g, g.lake.x + 7, g.lake.y) == World.WATER and World.at(g, g.lake.x - 7, g.lake.y) == World.WATER, "seed %d: there is water round it" % s)
			ok(g.giants[1].x == g.lake.x or Vector2(g.giants[1].x - g.lake.x, g.giants[1].y - g.lake.y).length() < 3, "seed %d: a tree on the island" % s)
			for p: Vector2i in g.lake.deck: ok(World.at(g, p.x, p.y) != World.WATER and g.nodes.all(func(n: Dictionary) -> bool: return n.x != p.x or n.y != p.y), "seed %d: nothing grows on the bridge" % s)
	ok(lakes >= 5 and lakes <= 17, "some lands have a lake and some have not (%d of 24)" % lakes)

## A valley from before there were any gets them, away from everything that stands.
func test_great_trees_in_old_valleys() -> void:
	for f: String in ["res://tests/v0.4.save", "res://tests/v0.5.save"]:
		var g := SaveGame.load_game(f)
		if g.is_empty(): continue
		ok(g.giants.size() >= 4, "%s gets great trees (%d)" % [f, g.giants.size()])
		for t: Dictionary in g.giants:
			for r: Dictionary in g.rooms: ok(not World.room_rect(r).intersects(Giants.roots(t)), "%s: none in a house" % f)
			for p: Vector2i in g.floors.keys() + g.walls.keys(): ok(not Giants.roots(t).has_point(p), "%s: none on paving or walls" % f)
		var before: Array = g.giants.duplicate(true)
		Sim.upgrade(g)
		eq(g.giants, before, "%s: and only once" % f)

## Out and back: a mountain of others has a tree of its own, and ours are still there afterwards.
func test_great_trees_travel() -> void:
	var g := Sim.new_game(3, "Test")
	var ours: Array = g.giants.duplicate(true)
	var land := War.ground(g, "iron")
	ok(land.giants.size() <= 1, "one at most on somebody else's mountain")
	War.aside(g, g.disciples.slice(0, 1), land, "iron", {})
	eq(g.giants, land.giants, "their tree while we are there")
	War.restore(g)
	eq(g.giants, ours, "ours again at home")
	# A game saved in the middle of a battle, before there were great trees.
	War.aside(g, g.disciples.slice(0, 1), land, "iron", {})
	g.away.erase("giants")
	g.erase("giants")
	Sim.upgrade(g)
	eq(g.giants, [], "nothing is planted on the ground of others")
	War.restore(g)
	ok(g.giants.size() >= 9, "but at home as soon as we are back (%d)" % g.giants.size())

## Somebody sits down under one, and the house beside it is a better house.
func test_great_tree_shade() -> void:
	var g := Sim.new_game(3, "Test")
	var t: Dictionary = g.giants[0]
	var r := {"id": 9, "type": "dorm", "mat": "timber", "x": t.x + 3, "y": t.y, "done": true}
	ok(FengShui.score(g, r).why.any(func(w: Array) -> bool: return w[0] == "In the shade of a great tree" and w[1] == Giants.GOOD), "a house in its shade")
	r.x = t.x + 12
	ok(FengShui.score(g, r).why.all(func(w: Array) -> bool: return w[0] != "In the shade of a great tree"), "not one far away")
	var d: Dictionary = g.disciples[0]
	d.pos = Vector2(t.x + 1, t.y + 1)
	d.task = {"kind": "visit", "path": [], "left": 1, "room": -1, "wonder": "tree_" + t.k, "pos": Vector2i(d.pos)}
	Sim.step(g)
	ok(str(d.moodlets).contains("Sat under"), "sitting there is remembered (%s)" % str(d.moodlets).left(200))

func test_valley_season_weights() -> void:
	for s: String in ["Spring", "Summer", "Late summer", "Autumn", "Winter", "Unknown"]:
		var w := Valley.season_weights(s)
		var sum := w.x + w.y + w.z + w.w
		ok(absf(sum - 1.0) < 0.01, "season_weights(%s) normalized (%s)" % [s, w])
	eq(Valley.season_weights("Spring"), Vector4(1, 0, 0, 0), "Spring weight")
	eq(Valley.season_weights("Winter"), Vector4(0, 0, 0, 1), "Winter weight")
	ok(Valley.season_weights("Autumn").z > 0.9, "Autumn weight dominates z")

func test_valley_bridge_detection() -> void:
	var g := Sim.new_game(7, "Test")
	var bridges := Valley.find_bridges(g)
	ok(bridges.size() >= 6, "generated valley detects stone river bridges (%d tiles)" % bridges.size())
	eq(g.floors.is_empty(), true, "find_bridges never mutates g.floors")
	for p: Vector2i in bridges:
		eq(World.at(g, p.x, p.y), World.GRASS, "bridge tile %s is GRASS" % p)
		ok(not World.room_at(g, p), "bridge tile %s not inside room" % p)
		ok(bridges[p] in ["ns", "ew"], "bridge tile %s orientation valid (%s)" % [p, bridges[p]])
	# Legacy / flat all-grass valley must produce zero phantom bridges.
	var flat := g.duplicate(true)
	flat.terrain = PackedByteArray()
	flat.terrain.resize(g.w * g.h)
	flat.terrain.fill(World.GRASS)
	eq(Valley.find_bridges(flat).size(), 0, "flat grass valley has zero bridges")
	# Isolated grass spit jutting into a pond (dead end on south side) must not become a stray bridge.
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			flat.terrain[(20 + dy) * g.w + (20 + dx)] = World.WATER
	flat.terrain[19 * g.w + 20] = World.GRASS
	flat.terrain[20 * g.w + 20] = World.GRASS
	ok(not Valley.find_bridges(flat).has(Vector2i(20, 20)), "dead-end grass spit in pond does not spawn stray bridge")

func test_valley_shader_contracts() -> void:
	var gs := FileAccess.get_file_as_string("res://ui/ground.gdshader")
	ok(gs.contains("px = floor("), "ground.gdshader preserves 1-unit isometric texel grid")
	ok(not gs.contains("col * 15.0"), "ground.gdshader removes 15-level VGA Bayer posterization")
	ok(gs.contains("uniform vec4 season_w"), "ground.gdshader exposes season_w uniform")
	ok(gs.contains("uniform vec2 center_tile"), "ground.gdshader exposes center_tile uniform")
	var ms := FileAccess.get_file_as_string("res://ui/mist.gdshader")
	ok(ms.contains("alpha_out") or ms.contains("1.0 - smoothstep"), "mist.gdshader fades alpha to 0.0 outward so CanvasModulate never seams against clear color")

func test_region_map_smooth_scroll() -> void:
	var st := Studio.new()
	root.add_child(st)
	var tex := st.paint_smooth("test_scroll", Vector2i(784, 860), Vector2.ZERO, 2.0, func(_ci: CanvasItem) -> void: pass)
	ok(tex != null, "Studio.paint_smooth returns Texture2D")
	if tex != null:
		eq(tex.get_size(), Vector2(784, 860), "Studio.paint_smooth creates exact 784x860 texture")
	var rm := RegionMap.new()
	eq(rm.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "RegionMap uses LINEAR_WITH_MIPMAPS")
	var pts := RegionMap.trail_points(Vector2(100, 100), Vector2(300, 260), 14)
	eq(pts.size(), 15, "trail_points returns steps + 1 points")
	eq(pts[0], Vector2(100, 100), "trail_points starts at a")
	eq(pts[14], Vector2(300, 260), "trail_points ends at b")
	var mid_straight := Vector2(100, 100).lerp(Vector2(300, 260), 0.5)
	ok(pts[7].distance_to(mid_straight) > 4.0, "trail_points arches gracefully off the straight chord")
	# Zero-size and empty-game safety checks
	rm.g = {}
	rm.size = Vector2.ZERO
	rm._draw()
	ok(true, "RegionMap handles empty game and zero size safely")
	st.free()
	eq(Studio.me, null, "Studio._exit_tree clears Studio.me on free")
	# Populated game + non-zero size + null Studio.me safety
	rm.g = Sim.new_game(7, "Test")
	rm.size = RegionMap.SIZE
	rm._draw()
	ok(true, "RegionMap handles null Studio.me with populated game safely")
	rm.free()

func test_peak_view_smooth_vista() -> void:
	eq(PeakView.sky_band(6.0), "dawn", "hour 6.0 is dawn")
	eq(PeakView.sky_band(12.0), "day", "hour 12.0 is day")
	eq(PeakView.sky_band(18.5), "dusk", "hour 18.5 is dusk")
	eq(PeakView.sky_band(23.0), "night", "hour 23.0 is night")
	eq(PeakView.sky_band(2.0), "night", "hour 2.0 is night")
	var g := Sim.new_game(7, "Test")
	var pv := PeakView.make(g)
	eq(pv.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "PeakView uses LINEAR_WITH_MIPMAPS")
	eq(pv.custom_minimum_size, PeakView.SIZE, "PeakView preserves logical SIZE")
	# Empty peak & zero-size safety
	pv.size = Vector2.ZERO
	pv._draw()
	# Populated peak + non-zero size + null Studio.me safety
	g.peak = {"site": g.region.sites[0].id, "name": "Little Test", "lean": "field", "people": g.disciples.duplicate()}
	pv.size = PeakView.SIZE
	pv._draw()
	ok(true, "PeakView handles empty peak, zero size, and null Studio.me safely")
	pv.free()

func test_review_fixes_and_legacy_saves() -> void:
	# Important #1: Studio.PAD has enough horizontal room for upturned flying eaves (+/-22.5px).
	ok(Studio.PAD.x >= 24.0, "Studio.PAD.x >= 24.0 so flying eaves never clip (%s)" % Studio.PAD)
	# Important #3: Off-tree Studio.paint_smooth does not leak a SubViewport child or cache empty texture.
	var off := Studio.new()
	var off_tex := off.paint_smooth("off_tree_key", Vector2i(64, 64), Vector2.ZERO, 1.0, func(_ci: CanvasItem) -> void: pass)
	ok(off_tex != null, "off-tree paint_smooth returns safe Texture2D")
	eq(off.get_child_count(), 0, "off-tree paint_smooth leaks zero SubViewport children")
	eq(off._pictures.has("off_tree_key"), false, "off-tree paint_smooth does not poison _pictures cache")
	off.free()
	# Important #5: find_bridges excludes wonders, decor, nodes, and post; works cleanly on real v0.4 & v0.5 saves.
	var g := Sim.new_game(7, "Test")
	var b0 := Valley.find_bridges(g)
	ok(b0.size() > 0, "seed 7 has bridges before obstacle test")
	if b0.size() > 0:
		var bp: Vector2i = b0.keys()[0]
		var g_obs: Dictionary = g.duplicate(true)
		g_obs.wonders.append({"kind": "stele", "x": bp.x, "y": bp.y})
		ok(not Valley.find_bridges(g_obs).has(bp), "find_bridges excludes wonder tiles")
		var g_node: Dictionary = g.duplicate(true)
		g_node.nodes.append({"id": 99999, "kind": "tree", "x": bp.x, "y": bp.y, "regrow": 0})
		ok(not Valley.find_bridges(g_node).has(bp), "find_bridges excludes tree/boulder/crystal node tiles")
	for save_path: String in ["res://tests/v0.4.save", "res://tests/v0.5.save"]:
		var old := SaveGame.load_game(save_path)
		ok(not old.is_empty(), "%s loads cleanly" % save_path)
		var ob := Valley.find_bridges(old)
		for p: Vector2i in ob:
			eq(World.at(old, p.x, p.y), World.GRASS, "%s bridge %s is GRASS" % [save_path, p])
			ok(not World.room_at(old, p), "%s bridge %s not inside room" % [save_path, p])
	# Important #7: Combat._across finds reachable flanks across cardinal and diagonal raid approaches.
	for s in 10:
		var gs := Sim.new_game(s, "Test")
		var c := World.center(gs)
		for off_v: Vector2i in [Vector2i(16, 0), Vector2i(-16, 0), Vector2i(0, 16), Vector2i(0, -16), Vector2i(12, 12), Vector2i(-12, 12), Vector2i(12, -12), Vector2i(-12, -12)]:
			var at := c + off_v
			var opp := Combat._across(gs, at)
			ok(World.reachable(gs, opp.x, opp.y), "seed %d Combat._across(%s) -> %s reachable" % [s, at, opp])
	# Important #6: House.roof gates flying-eave corner finials away from 12x12 rampart pillars.
	var hs := FileAccess.get_file_as_string("res://ui/house.gd")
	ok(hs.contains("if w >= 24.0:"), "House.roof gates flying-eave finials on w >= 24.0")
	# Important #4: PeakView skips dusk/night lanterns over open-air buildings.
	var ps := FileAccess.get_file_as_string("res://ui/peak_view.gd")
	ok(ps.contains("not in Data.OPEN_AIR"), "PeakView guards dusk/night lanterns against OPEN_AIR plots")
