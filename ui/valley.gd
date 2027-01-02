class_name Valley
extends Node2D
## Draws the sect. Reads the game, never changes it (except draining its effect queue).

const T := Art.T
var g: Dictionary
var flat := Node2D.new()
var flat_mist := Node2D.new()
var growth := Node2D.new()
var tiles := Node2D.new()
var lush := PackedFloat32Array()
var _grounds_sig := ""
var _slow := 0.0
var paint_plan: Array[Vector2i] = []
var paint_pillars := false  ## while the pillars of the great formation are being placed
var paint_flags := false  ## while flags are being planted
var paint_ok := true
var floor_layer := Node2D.new()
var actors := Node2D.new()
var over := Node2D.new()
var glow := Node2D.new()
var tint := CanvasModulate.new()
var ground := ColorRect.new()
var figs := {}
var _trees := {}  ## node id to figure; checked a few at a time, since a valley has nearly two thousand
var _tree_i := 0
var _tree_n := -1
var _crystals: Array = []  ## the few that glitter, among nearly two thousand trees and stones
var _wood := {}  ## cell to node, for whatever can stand in front of a person
var tempo := 1.0  ## below 1 when the world runs slowly, so that people walk evenly instead of in little hops
var _shy := {}  ## node id to how far it has faded
var _veil := {}  ## how far each roof has faded for someone behind it, 0 to 1
var voice: Voice
var palm: Palm = null  ## the master's hand, and whoever it holds
var scenes: ScenePlay = null
var _talk := {}  ## what each person is saying: [text, age, seconds to show it]
var _chunks: Array[Node2D] = []
var _wet := Node2D.new()
var _plan := []
var _open := {}  ## how far each room has opened, 0 to 1
var selected := -1
var sight := 0.0
var want_sight := false
var currents := Node2D.new()  ## the flow of Qi, on the ground and behind the houses
var ghost := {}
var ghost_ok := false
var show_plan := false  ## the outlines of the plan lie on the ground; they always do while something is being placed
var _outs := []
var _outs_of := ""
var marks_best: Array = []
var marks: Array = []  ## where a spell could fall
var mark_ink := Color.WHITE
var _floats: Array[Dictionary] = []
var _bolts: Array[Dictionary] = []
var _showers: Array[Dictionary] = []  ## rain that somebody called
var _rings: Array[Dictionary] = []  ## Qi spreading out from an art
var _grain: NoiseTexture2D
var _glow_tex: GradientTexture2D
var shake := 0.0
var impact := Impact.new()
signal blow(w: int, with: String)
signal raid_at(pos: Vector2)
signal sound(clip: String)
signal burst_at(kind: String)
signal moment(x: Dictionary)  ## a great power is about to fall

var _mist: ColorRect
var light := Effects.new()
var roam := RoamView.new()
var war := WarLight.new()
var _gloom := 0.0  ## how dark a tribulation has made the day
var ambient := Node2D.new()
var _season_w := Vector4(1.0, 0.0, 0.0, 0.0)
var _season_sig := ""
var _bridges := {}  ## Vector2i -> "ns" | "ew"

static func season_weights(season_name: String) -> Vector4:
	match season_name:
		"Spring": return Vector4(1.0, 0.0, 0.0, 0.0)
		"Summer": return Vector4(0.0, 1.0, 0.0, 0.0)
		"Late summer": return Vector4(0.0, 0.55, 0.45, 0.0)
		"Autumn": return Vector4(0.0, 0.0, 1.0, 0.0)
		"Winter": return Vector4(0.0, 0.0, 0.0, 1.0)
		_: return Vector4(1.0, 0.0, 0.0, 0.0)

## Detects narrow walkable GRASS fords (1-3 tiles wide) spanning WATER and connecting land on both sides, without touching g.floors.
static var _spans := {}
static var _spans_of := -1

## Where land is a narrow neck between two waters. That hangs on the ground alone, and asking every tile of a valley takes long: it is
## done once for each valley.
static func _crossings(game: Dictionary) -> Dictionary:
	var key := hash([game.w, game.terrain])
	if key == _spans_of: return _spans
	var out := {}
	var w: int = game.w
	var h: int = game.h
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			if World.at(game, x, y) != World.GRASS: continue
			var p := Vector2i(x, y)
			# Check east-west water flanking (north-south bridge crossing).
			var dl := 0
			for k in range(1, 4):
				var t := World.at(game, x - k, y)
				if t == World.WATER:
					dl = k
					break
				if t != World.GRASS: break
			var dr := 0
			if dl > 0:
				for k in range(1, 4):
					var t := World.at(game, x + k, y)
					if t == World.WATER:
						dr = k
						break
					if t != World.GRASS: break
			if dl > 0 and dr > 0 and dl + dr <= 4:
				# Ensure the crossing connects continuous grass north and south (not a dead-end spit in a pond).
				var north_ok := World.at(game, x, y - 1) == World.GRASS
				var south_ok := World.at(game, x, y + 1) == World.GRASS
				if north_ok and south_ok:
					out[p] = "ns"
					continue
			# Check north-south water flanking (east-west bridge crossing).
			var du := 0
			for k in range(1, 4):
				var t := World.at(game, x, y - k)
				if t == World.WATER:
					du = k
					break
				if t != World.GRASS: break
			var dd := 0
			if du > 0:
				for k in range(1, 4):
					var t := World.at(game, x, y + k)
					if t == World.WATER:
						dd = k
						break
					if t != World.GRASS: break
			if du > 0 and dd > 0 and du + dd <= 4:
				var west_ok := World.at(game, x - 1, y) == World.GRASS
				var east_ok := World.at(game, x + 1, y) == World.GRASS
				if west_ok and east_ok:
					out[p] = "ew"
	_spans = out
	_spans_of = key
	return out

static func find_bridges(game: Dictionary) -> Dictionary:
	var out := {}
	if game.is_empty(): return out
	var blocked := {}
	for p: Vector2i in game.get("walls", {}): blocked[p] = true
	for w_item: Dictionary in game.get("wonders", []): blocked[Vector2i(w_item.x, w_item.y)] = true
	for dec: Dictionary in game.get("decor", []): blocked[Vector2i(dec.x, dec.y)] = true
	for fl: Dictionary in game.get("flags", []) + game.get("aegis", {}).get("pillars", []): blocked[Vector2i(fl.x, fl.y)] = true
	for nd: Dictionary in game.get("nodes", []): blocked[Vector2i(nd.x, nd.y)] = true
	if game.has("post") and game.post is Vector2i: blocked[game.post] = true
	for r: Dictionary in game.rooms:
		var s := World.room_rect(r)
		for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): blocked[Vector2i(x, y)] = true
	var all := _crossings(game)
	for p: Vector2i in all: if not blocked.has(p): out[p] = all[p]
	if game.get("lake", {}) and Precinct.home(game):
		for p: Vector2i in game.lake.deck: if World.at(game, p.x, p.y) == World.GRASS and not blocked.has(p): out[p] = "bend"
	return out

func _init() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	_grain = NoiseTexture2D.new()
	_grain.noise = noise
	_grain.seamless = true
	_grain.width = 256
	_grain.height = 256
	var grad := Gradient.new()
	grad.colors = [Color(1, 0.75, 0.4, 0.55), Color(1, 0.6, 0.25, 0.0)]
	_glow_tex = GradientTexture2D.new()
	_glow_tex.gradient = grad
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	_glow_tex.width = 96
	_glow_tex.height = 96

func _ready() -> void:
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	flat.transform = Art.ISO
	flat.add_child(ground)
	add_child(flat)
	tiles.draw.connect(_draw_tiles)
	add_child(growth)
	add_child(tiles)
	add_child(floor_layer)
	currents.draw.connect(func() -> void: if sight > 0.05 and g: QiArt.draw(currents, g, Time.get_ticks_msec() / 1000.0, sight))
	add_child(currents)
	_burnt.draw.connect(_draw_scars)
	add_child(_burnt)
	add_child(war.under)
	actors.y_sort_enabled = true
	add_child(actors)
	ambient.draw.connect(_draw_ambient)
	add_child(ambient)
	glow.material = CanvasItemMaterial.new()
	(glow.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.draw.connect(_draw_glow)
	add_child(glow)
	var mist := ColorRect.new()
	_mist = mist
	mist.position = Vector2(-18, -18) * T
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mist.material = ShaderMaterial.new()
	(mist.material as ShaderMaterial).shader = preload("res://ui/mist.gdshader")
	(mist.material as ShaderMaterial).set_shader_parameter("grain", _grain)
	flat_mist.transform = Art.ISO
	flat_mist.add_child(mist)
	add_child(flat_mist)
	_aloft.draw.connect(_draw_aloft)
	add_child(_aloft)
	over.draw.connect(_draw_over)
	add_child(over)
	_wet.draw.connect(_draw_weather)
	add_child(_wet)
	add_child(tint)
	add_child(light)
	add_child(war)

func show_game(game: Dictionary) -> void:
	g = game
	for f: Node in figs.values(): f.queue_free()
	figs = {}
	impact.clear()
	_built = {}
	for f: Node in _trees.values(): f.queue_free()
	_trees = {}
	for q: Dictionary in _falls: q.f.queue_free()
	_falls = []
	_tree_n = -1
	_near = {}
	_open = {}
	_veil = {}
	_wood = {}
	_shy = {}
	_talk = {}
	_nodes_key = []
	_bridges = {}
	_mist.size = Vector2(g.w + 36, g.h + 36) * T
	(_mist.material as ShaderMaterial).set_shader_parameter("wide", maxf(96, g.w))
	_floats.clear()
	_rings.clear()
	_bolts.clear()
	light.live.clear()
	war.clear()
	roam.v = self
	roam.clear()
	light.storm = {}
	selected = -1
	ghost = {}
	_season_sig = RoamView.season(g)
	_season_w = season_weights(_season_sig)
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/ground.gdshader")
	m.set_shader_parameter("grain", _grain)
	m.set_shader_parameter("tiles", Vector2(g.w, g.h))
	m.set_shader_parameter("season_w", _season_w)
	m.set_shader_parameter("center_tile", Vector2(World.center(g)))
	ground.material = m
	ground.size = Vector2(g.w, g.h) * T
	_grounds_sig = ""
	_slow = 0.0

## Repaints what only changes when something is built: spirit grass, undergrowth, floors and walls.
func _grounds() -> void:
	var sig := "%d %d %s" % [g.edit_n, g.rooms.size(), g.rooms.map(func(r: Dictionary) -> bool: return r.done)]
	if sig == _grounds_sig: return
	_grounds_sig = sig
	Art.high = g.get("high", PackedByteArray())
	Art.across = g.w
	Art.ramps = {}
	for p: Vector2i in g.get("stairs", {}): Art.ramps[p] = Slope.down(g, p)
	_heights()
	_bridges = find_bridges(g)
	lush.resize(g.w * g.h)
	lush.fill(0.0)
	var green := {}
	for r: Dictionary in g.rooms:
		if not r.done: continue
		var k := clampf(0.55 + FengShui.score(g, r).score / 90.0, 0.0, 1.0)
		var rect := World.room_rect(r)
		for y in range(maxi(0, rect.position.y - 3), mini(g.h, rect.end.y + 3)):
			for x in range(maxi(0, rect.position.x - 3), mini(g.w, rect.end.x + 3)):
				var dx := maxi(maxi(rect.position.x - x, x - rect.end.x + 1), 0)
				var dy := maxi(maxi(rect.position.y - y, y - rect.end.y + 1), 0)
				var v := k * clampf(1.15 - Vector2(dx, dy).length() / 3.2, 0, 1)
				lush[y * g.w + x] = maxf(lush[y * g.w + x], v)
				green[y * g.w + x] = true
	# Rock, water and veins stay as they are; only the spirit grass is new each time.
	if not is_same(_base_of, g.terrain) or _base.size() != g.w * g.h * 4:
		_base_of = g.terrain
		_base = PackedByteArray()
		_base.resize(g.w * g.h * 4)
		for i: int in g.w * g.h:
			var kind: int = g.terrain[i]
			if kind == World.ROCK: _base[i * 4] = 255
			elif kind == World.WATER: _base[i * 4 + 1] = 255
			_base[i * 4 + 2] = int(clampf(g.vein[i], 0, 1) * 255)
		_broad = Image.create_from_data(g.w, g.h, false, Image.FORMAT_RGBA8, _base)
		_broad.resize(g.w * 3, g.h * 3, Image.INTERPOLATE_CUBIC)
	var img: Image = _broad.duplicate()
	if green:
		# Only the part with something growing in it is made anew; four tiles more on every side, so that no seam shows.
		var part := Rect2i(green.keys()[0] % int(g.w), green.keys()[0] / int(g.w), 1, 1)
		for i: int in green: part = part.expand(Vector2i(i % int(g.w), i / int(g.w)))
		var whole := Rect2i(0, 0, g.w, g.h)
		part = Rect2i(part.position, part.size + Vector2i.ONE).grow(4).intersection(whole)
		var bytes := _base.duplicate()
		for i: int in green: bytes[i * 4 + 3] = int(lush[i] * 255)
		var piece := Image.create_from_data(g.w, g.h, false, Image.FORMAT_RGBA8, bytes).get_region(part)
		piece.resize(part.size.x * 3, part.size.y * 3, Image.INTERPOLATE_CUBIC)
		# The outermost tiles were stretched without knowing their neighbours, and nothing grows there: they stay as they were.
		var inner := Rect2i(part.position + Vector2i(2, 2), part.size - Vector2i(4, 4))
		img.blit_rect(piece, Rect2i(Vector2i(6, 6), inner.size * 3), inner.position * 3)
	(ground.material as ShaderMaterial).set_shader_parameter("map", ImageTexture.create_from_image(img))
	_regrow()
	tiles.queue_redraw()

## Tells the ground how high each tile is, and where there are stairs.
func _heights() -> void:
	var mat := ground.material as ShaderMaterial
	mat.set_shader_parameter("tallest", 0 if Art.high.is_empty() else int(Array(Art.high).max()))
	if Art.high.is_empty(): return
	var b := PackedByteArray()
	b.resize(Art.high.size() * 2)
	for i in Art.high.size(): b[i * 2] = Art.high[i]
	for p: Vector2i in Art.ramps: b[(p.y * Art.across + p.x) * 2 + 1] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP].find(Art.ramps[p]) + 1
	mat.set_shader_parameter("heights", ImageTexture.create_from_image(Image.create_from_data(Art.across, Art.high.size() / Art.across, false, Image.FORMAT_RG8, b)))

var _base := PackedByteArray()
var _base_of := PackedByteArray()
var _broad: Image  ## the same ground, three dots for every tile

## Undergrowth is split into squares so the phone only draws the ones in view.
const CHUNK := 12
func _regrow() -> void:
	var across := ceili(g.w / float(CHUNK))
	var need := across * ceili(g.h / float(CHUNK))
	while _chunks.size() > need: _chunks.pop_back().queue_free()
	while _chunks.size() < need:
		var c := Node2D.new()
		c.draw.connect(func() -> void: _draw_growth(c))
		growth.add_child(c)
		_chunks.append(c)
	for i in need:
		_chunks[i].set_meta("area", Rect2i(i % across * CHUNK, i / across * CHUNK, CHUNK, CHUNK).intersection(Rect2i(0, 0, g.w, g.h)))
		_chunks[i].set_meta("cell", Vector2i(i % across, i / across))
		_chunks[i].visible = _near.has(Vector2i(i % across, i / across))
		_chunks[i].queue_redraw()
	_busy = {}
	for n: Dictionary in g.nodes: _busy[Vector2i(n.x, n.y)] = true
	for o: Dictionary in g.decor + g.wonders: _busy[Vector2i(o.x, o.y)] = true
	_under = {}
	for n: Dictionary in g.nodes: if n.kind == "tree": for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: _under[Vector2i(n.x, n.y) + d] = true
	for p: Vector2i in Below.ground(g): _busy[p] = true
	for t: Dictionary in Giants.of(g): for y in range(t.y - 1, t.y + 2): for x in range(t.x - 1, t.x + 2): _busy[Vector2i(x, y)] = true
	for p: Vector2i in _bridges: _busy[p] = true
	for r: Dictionary in g.rooms:
		var rect := World.room_rect(r)
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x): _busy[Vector2i(x, y)] = true
	if Precinct.home(g):
		for c: Dictionary in g.courts:
			var s := Precinct.inner(c)
			for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x): _busy[Vector2i(x, y)] = true
var _busy := {}
var _under := {}  ## tiles beside a tree
var _tints := {}  ## wall tiles that belong to a court, in its colour

func _draw_growth(on: Node2D) -> void:
	if g.is_empty() or lush.size() != g.w * g.h: return
	var area: Rect2i = on.get_meta("area")
	for y in range(area.position.y, area.end.y): for x in range(area.position.x, area.end.x):
		var i: int = y * g.w + x
		var p := Vector2i(x, y)
		if g.terrain[i] == World.ROCK or _busy.has(p) or g.floors.has(p) or g.walls.has(p): continue
		var h := absi(hash(p))
		var at := Art.iso(Vector2(p) + Vector2(0.3 + (h % 41) / 100.0, 0.3 + (h / 41 % 41) / 100.0)).round()
		if g.terrain[i] == World.WATER:
			var pads := Woods.lotus(g, x, y, h, _season_sig) if not Upper.here(g) else ""
			if pads: Woods.draw(on, pads, at)
		elif lush[i] <= 0.3: for what: String in Woods.floor_of(g, x, y, h, _under.has(p), _season_sig): Woods.draw(on, what, at)

func _draw_tiles() -> void:
	if g.is_empty(): return
	for t: Dictionary in Giants.of(g): Woods.carpet(tiles, t.k, Art.iso(Vector2(t.x + 0.5, t.y + 0.5)))
	for p: Vector2i in _bridges:
		if g.floors.has(p): continue
		Art.sprite(tiles, "bridge_deck", Art.iso(Vector2(p) + Vector2(0.5, 0.5)))
		var o := Vector2(p)
		for e: Array in [[Vector2i.LEFT, Vector2(0, 0), Vector2(0, 1)], [Vector2i.RIGHT, Vector2(1, 0), Vector2(1, 1)], [Vector2i.UP, Vector2(0, 0), Vector2(1, 0)], [Vector2i.DOWN, Vector2(0, 1), Vector2(1, 1)]]:
			if World.at(g, p.x + e[0].x, p.y + e[0].y) == World.WATER:
				tiles.draw_line(Art.on_level(o + e[1], Art.stands(p)), Art.on_level(o + e[2], Art.stands(p)), Color("4d3624"), 2.4)
	if Precinct.home(g):
		for c: Dictionary in g.courts:
			var s := Precinct.inner(c)
			for y in range(s.position.y, s.end.y): for x in range(s.position.x, s.end.x):
				if World.at(g, x, y) == World.GRASS and not g.floors.has(Vector2i(x, y)): PrecinctArt.ground(tiles, c.kind, Vector2i(x, y))
	var ways: Dictionary = Roads.of(g).get("trail", {}).merged(g.floors)
	for p: Vector2i in Roads.of(g).get("trail", {}): if not g.floors.has(p): RoadArt.trail(tiles, p, ways)
	for p: Vector2i in g.floors:
		if g.floors[p] == "gravel": RoadArt.gravel(tiles, p, ways)
		else: Art.sprite(tiles, "fl_" + g.floors[p], Art.iso(Vector2(p) + Vector2(0.5, 0.5)))
	for p: Vector2i in g.floors:
		if g.floors[p] == "gravel": continue
		# a kerb where the paving meets something else
		var o := Vector2(p)
		for e: Array in [[Vector2i.LEFT, Vector2(0, 0), Vector2(0, 1)], [Vector2i.RIGHT, Vector2(1, 0), Vector2(1, 1)], [Vector2i.UP, Vector2(0, 0), Vector2(1, 0)], [Vector2i.DOWN, Vector2(0, 1), Vector2(1, 1)]]:
			if g.floors.get(p + e[0], "") == g.floors[p]: continue
			tiles.draw_line(Art.on_level(o + e[1], Art.stands(p)), Art.on_level(o + e[2], Art.stands(p)), Color("d9a94e") if g.floors[p] == "carpet" else Color("2a1c18"), 2)

func _joins(p: Vector2i) -> int:
	return int(g.walls.has(p + Vector2i.UP)) + int(g.walls.has(p + Vector2i.LEFT)) * 2 + int(g.walls.has(p + Vector2i.DOWN)) * 4 + int(g.walls.has(p + Vector2i.RIGHT)) * 8

func _fig(id: String, layer: Node2D, fn: Callable) -> Figure:
	if not figs.has(id):
		var f := Figure.make(fn)
		layer.add_child(f)
		figs[id] = f
	return figs[id]

var _floor_of := {}  ## tile to the room that covers it
var _worn := {}  ## number to how they look now
var _racks := {}  ## forge to the tile its rack stands on
var _hung := []
var _inside := {}  ## rooms with somebody in them

func refresh(dt: float, moving: bool) -> void:
	if g.is_empty(): return
	impact.undo(figs)
	var seen := {}
	_slow -= dt
	# What stands still is looked over a few times a second, and at once when something is built, moved or torn down.
	var plan := [g.rooms.size(), g.edit_n]
	var full := _slow <= 0 or plan != _plan
	_plan = plan
	if full:
		_slow = 0.35
		_grounds()
		_racks = Carried.spots(g)
		_hung = Carried.on_rack(g).map(func(it: Dictionary) -> int: return it.id)
	for o: Dictionary in (g.decor if full else []):
		var id := "o%d_%d" % [o.x, o.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.sprite(ci, o.kind))
		f.position = Art.iso(Vector2(o.x + 0.5, o.y + 0.5)) + Vector2(0, 4)
		f.show_as(o.kind)
	for w: Dictionary in (g.wonders if full else []):
		var id: String = "o_" + w.kind
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.sprite(ci, w.kind))
		f.position = Art.iso(Vector2(w.x + 0.5, w.y + 0.5)) + Vector2(0, 4)
		f.show_as(w.kind)
	for i: int in (Giants.of(g).size() if full else 0):
		var t: Dictionary = Giants.of(g)[i]
		var id := "o_giant%d" % i
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: Woods.great(ci, ci.key[0], ci.key[1]))
		f.position = Art.iso(Vector2(t.x + 0.5, t.y + 0.5)) + Vector2(0, 6)
		f.show_as([t.k, _season_sig])
	for i: int in (g.life.stalls.size() if full and not Roam.here(g) and g.has("life") else 0):
		var id := "stall%d" % i
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: StallArt.draw(ci, i))
		f.position = Art.iso(Vector2(g.life.stalls[i].pos) + Vector2(0.5, 1.4)) + Vector2(0, 4)
		f.show_as("stall")
	for s: Dictionary in (Mart.shops_seen(g) if full else []):
		var id := "shop%d" % s.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: StallArt.draw(ci, MartLore.TRADES.keys().find(s.k)))
		f.position = Art.iso(Vector2(s.pos) + Vector2(0.5, 1.4)) + Vector2(0, 4)
		f.show_as("shop")
	for x: Dictionary in (g.below.houses if full and Below.here(g) else []):
		var id := "town%d" % x.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: BelowDraw.draw(ci, ci.key))
		f.position = Art.iso(Vector2(x.x + 1, x.y + 1))
		f.show_as(BelowDraw.kind(x, g.time))
	roam.things(seen)
	roam.hands(seen, dt, moving)
	if full:
		if not Roam.here(g):
			seen["o_post"] = true
			var f := _fig("o_post", actors, func(ci: Figure) -> void: Art.sprite(ci, "post"))
			f.position = Art.iso(Vector2(g.post) + Vector2(0.5, 0.5)) + Vector2(0, 4)
			f.show_as("post")
		for p: Vector2i in _bridges:
			if g.floors.has(p): continue
			var orient: String = _bridges[p]
			if orient == "bend":
				# a lantern at every other turn is enough
				if (p.x * 3 + p.y) % 5: continue
				orient = "ns" if World.at(g, p.x - 1, p.y) == World.WATER else "ew"
			var sides: Array = [Vector2i.LEFT, Vector2i.RIGHT] if orient == "ns" else [Vector2i.UP, Vector2i.DOWN]
			for s_i in sides.size():
				var dir: Vector2i = sides[s_i]
				if World.at(g, p.x + dir.x, p.y + dir.y) != World.WATER: continue
				if (p.x + p.y) % 2 != 0: continue
				var pid := "bp%d_%d_%d" % [p.x, p.y, s_i]
				seen[pid] = true
				var pf := _fig(pid, actors, func(ci: Figure) -> void: Art.sprite(ci, "bridge_post"))
				var edge_off := Vector2(dir) * 0.42
				pf.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5) + edge_off) + Vector2(0, 2)
				pf.show_as("bridge_post")
	if full:
		_tints = {}
		if Precinct.home(g): for c: Dictionary in g.courts: for p: Vector2i in Precinct.ring(Precinct.rect(c)): _tints[p] = PrecinctArt.TINT[c.kind]
	for p: Vector2i in (g.walls if full else {}):
		var id := "w%d_%d" % [p.x, p.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: Art.sprite(ci, ci.key))
		f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5))
		f.show_as("wall%d" % _joins(p))
		f.modulate = _tints.get(p, Color.WHITE)
	var season_now := RoamView.season(g)
	var season_changed := season_now != _season_sig
	if season_changed:
		_season_sig = season_now
	_forest(dt, season_changed)
	Studio.way = Tenets.dress(g)
	Studio.season = season_now
	# Who is under which roof, found once for all of them.
	if full:
		_floor_of = {}
		for r: Dictionary in g.rooms:
			var rect := World.room_rect(r)
			for y in range(rect.position.y, rect.end.y): for x in range(rect.position.x, rect.end.x): _floor_of[Vector2i(x, y)] = r.id
	_inside = {}
	_look_ahead()
	for d: Dictionary in g.disciples:
		var at: int = _floor_of.get(Vector2i((d.pos + Vector2(0.5, 0.5)).floor()), -1)
		if at >= 0: _inside[at] = true
	_turn += 1
	if full or _turn % 3 == 0: _look_behind()
	for r: Dictionary in g.rooms:
		var id := "r%d" % r.id
		seen[id] = true
		if not full and figs.has(id):
			if r.done: _raise(r, seen, dt, false)
			if Works.wanted(r) and not r.has("remake"): _scaffold(r, seen)
			continue
		var f := _fig(id, floor_layer, func(ci: Figure) -> void:
			if ci.key.size() > 5: House.ruin(ci, Data.ROOMS[r.type].w * Art.T, Data.ROOMS[r.type].h * Art.T)
			else: ci.draw_texture(Studio.me.inside(r), -Studio.room_origin(r)))
		f.position = Art.iso(Vector2(r.x, r.y))
		f.show_as([r.done, snappedf(r.growth, 0.2), Works.grade(r), r.has("spec"), Studio.way if r.type == "great" else (season_now if r.type == "seasons" else "")] + (["ruin"] if r.has("ruin") and not r.done and r.type not in Data.OPEN_AIR else []))
		f.modulate.a = 0.22 if _going.has(r.id) else 1.0
		if r.done: _raise(r, seen, dt, full)
		if Works.wanted(r) and not r.has("remake"): _scaffold(r, seen)
	_flock(seen, dt, moving)
	var in_sight: Rect2 = (get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(220) if is_inside_tree() else Rect2(-1e6, -1e6, 2e6, 2e6)
	for d: Dictionary in g.disciples:
		var id := "d%d" % d.id
		seen[id] = true
		var fresh := not figs.has(id)
		# Nobody sees them: they only have to be where they are.
		if not (fresh or full or d.has("cart") or palm and palm.holds(d.id)) and not in_sight.has_point(Art.iso(d.pos)):
			(figs[id] as Figure).position = Art.iso(d.pos + Vector2(0.5, 0.5))
			continue
		var f := _fig(id, actors, func(ci: Figure) -> void:
			if ci.key.size() > 2 and ci.key[2] == -2: return  # inside the cabin on a beast's back
			Art.sprite(ci, "shadow")
			if ci.key.size() > 2 and ci.key[2] >= 0:
				# On the sword 御剑: the shadow stays below, the blade hums and everything behind it streams.
				if ci.key[2] >= 100:
					_mounted(ci, d)
					return
				var t: float = ci.key[2] / 8.0
				var up := Vector2(0, -20 - sin(t * TAU) * 1.6)
				TravelArt.streaks(ci, up, 1.0, t, 1.5)
				TravelArt.blade(ci, up + Vector2(2, 1), 1.0, 0.08, 23.0)
				Studio.figure(ci, Studio.me.picture(d, ci.key[1]), Vector2(-48, -72) + up)
				return
			if ci.key.size() > 6:
				var away: bool = ci.key[1].begins_with("back")
				if not away: WorkArt.burden(ci, ci.key[5], ci.key[6], false)
				Studio.figure(ci, Studio.me.picture(d, ci.key[1]), Vector2(-48, -72))
				WorkArt.burden(ci, ci.key[5], ci.key[6], true)
				return
			if ci.key.size() > 3:
				# At work 劳作: the body goes along with the tool.
				var u: float = ci.key[3] / float(WorkArt.FRAMES)
				ci.draw_set_transform_matrix(WorkArt.body(ci.key[4], u))
				Studio.figure(ci, Studio.me.picture(d, ci.key[1]), Vector2(-48, -72))
				WorkArt.draw(ci, ci.key[4], u, ci.key[5])
				if ci.key[2] < -3: LifeArt.master(ci, ci.key[4], u, -3 - ci.key[2], ci.key[5])
				ci.draw_set_transform_matrix(Transform2D.IDENTITY)
				return
			Carried.draw(ci, d, ci.key[1], true)
			Studio.figure(ci, Studio.me.picture(d, Carried.stance(d, ci.key[1])), Vector2(-48, -72))
			Carried.draw(ci, d, ci.key[1], false))
		var lying: bool = not d.has("aboard") and (d.downed or (d.task.get("kind", "") == "sleep" and d.task.path.is_empty()))
		var walking: bool = not lying and not d.task.is_empty() and not d.task.path.is_empty()
		_place(f, d.pos, dt, fresh, moving and walking, lying)
		if d.task.get("kind", "") == "bear" and d.task.has("ward") and walking: _litter(d, seen)
		if lying and not d.downed: _asleep(d, f, seen)
		var pose := _pose(d)
		if pose == "stand":
			if walking: pose = "walk%d" % (int(f.bob) % 2)
			if f.away and not lying: pose = "back_" + pose
		var carry := Haul.seen(d) if not lying and not d.has("cart") else ""
		# What somebody wears hardly ever changes: it is looked at a few times a second, not in every picture.
		if fresh or f.key == null or not _worn.has(d.id) or (_turn + int(d.id)) % 20 == 0: _worn[d.id] = Studio.look_key(d) + Carried.key(d)
		if d.has("aboard"): f.show_as([_worn[d.id], "stand", -2])
		elif walking and Travel.riding(d): f.show_as([_worn[d.id], "back_stand" if f.away else "sit", 100 + (Time.get_ticks_msec() / 90 + int(d.id)) % 10, d.gear.beast.kind])
		elif Relay.waiting(d): f.show_as([_worn[d.id], "stand"])
		elif walking and Travel.aloft(d): f.show_as([_worn[d.id], "back_stand" if f.away else "stand", (Time.get_ticks_msec() / 125 + int(d.id)) % 8])
		else:
			var act := WorkArt.act(g, d)
			if act and act != "sleep":
				_face_work(d, f)
				f.show_as([_worn[d.id], pose, -3 - WorkArt.level(d, act), WorkArt.frame(act, d.id, Time.get_ticks_msec() if moving else 0), act, Look.EL.get(Elements.own(d), Color("8fd3b8"))])
			elif carry: f.show_as([_worn[d.id], pose, -1, 0, "carry", carry, mini(3, d.loads)])
			else: f.show_as([_worn[d.id], pose])
		if palm:
			if palm.holds(d.id): f.show_as([_worn[d.id], "stand"])
			palm.pose(d, f)
		if d.gear.has("beast") and d.gear.beast.get("duty", "") != "guard" and not (walking and Travel.riding(d)): _beast(d, seen, dt, moving)
	if not War.on(g):
		_garden(seen, dt, moving)
		for n: int in _racks:
			var id := "rack%d" % n
			seen[id] = true
			var f := _fig(id, actors, func(ci: Figure) -> void: Carried.rack(ci, Carried.on_rack(g)))
			f.position = Art.iso(Vector2(_racks[n]) + Vector2(0.5, 0.6))
			f.show_as(_hung)
	if Precinct.home(g):
		for c: Dictionary in g.courts:
			var id := "court%d" % c.id
			seen[id] = true
			var f := _fig(id, actors, func(ci: Figure) -> void: PrecinctArt.gate(ci, ci.key[0], ci.key[1], ci.key[2]))
			f.position = Art.iso(Vector2(c.gate) + Vector2(0.5, 0.5))
			f.show_as([c.kind, c.grade, Precinct.facing(c).x == 0])
	var gate: Dictionary = Roads.of(g).get("gate", {})
	if gate:
		seen["gate"] = true
		var f := _fig("gate", actors, func(ci: Figure) -> void:
			if ci.key[2]: RoadArt.broken_gate(ci, ci.key[0], ci.key[1])
			else: RoadArt.gate(ci, ci.key[0], ci.key[1]))
		f.position = Art.iso(Vector2(gate.x + 0.5, gate.y + 0.5))
		f.show_as([gate.grade, g.sect, Bastion.home(g) and g.keep.broken.has(Roads.gate_rect(g).position)])
	if Bastion.home(g): _keep(seen)
	var tents := Siege.tents(g) if Siege.on(g) else Campaign.tents(g)
	if tents:
		for x: Array in tents:
			var id := "camp%d_%d" % [roundi(x[1].x * 10), roundi(x[1].y * 10)]
			seen[id] = true
			var f := _fig(id, actors, func(ci: Figure) -> void: CampArt.draw(ci, ci.key[0], ci.key[1], ci.key[2] * 0.2))
			f.position = Art.iso(x[1] + Vector2(0.5, 0.5))
			f.show_as([x[0], Look.CINNABAR if Siege.on(g) else Color("4a4f63"), int(Time.get_ticks_msec() / 200.0) if x[0] == "banner" and moving else 0])
	if Siege.shut(g):
		for p: Vector2i in g.away.gate:
			var id := "leaf%d_%d" % [p.x, p.y]
			seen[id] = true
			var f := _fig(id, actors, func(ci: Figure) -> void: BastionArt.leaf(ci, ci.key[0], ci.key[1]))
			f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5)) - Vector2(0, 0.5)
			f.show_as([true, snappedf(g.away.hold / g.away.most, 0.2)])
	for x: Dictionary in g.get("flags", []):
		var id := "f%d" % x.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void:
			if ci.key[1]: ci.draw_set_transform(Vector2(10, 0), 1.25, Vector2(1, 1))
			ci.draw_texture(BeastView.flag_picture(ci.key[0]), Vector2(-24, -66)))
		f.position = Art.iso(Vector2(x.x + 0.5, x.y + 0.5))
		f.modulate = Color(0.6, 0.6, 0.6) if x.down else (Color(1.12, 1.1, 1.05) if x.until > g.time else Color(0.86, 0.86, 0.86))
		f.show_as([x.el, x.down])
	for x: Dictionary in (g.aegis.pillars if Aegis.home(g) else []):
		var id := "ap%d" % x.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: AegisView.pillar(ci, ci.key[0], ci.key[1]))
		f.position = Art.iso(Vector2(x.x + 0.5, x.y + 0.5))
		f.show_as([x.down, g.aegis.up])
	for x: Dictionary in (g.goods.heaps if g.has("goods") and Precinct.home(g) else []):
		var id := "heap%d" % x.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: GoodsArt.heap(ci, ci.key[0], ci.key[1]))
		f.position = Art.iso(Vector2(x.x + 0.5, x.y + 0.5))
		f.show_as([Haul.seen({"load": x.res}), clampi(Goods.units(x.res) / 25, 0, 3)])
	for d: Dictionary in g.disciples:
		if not d.has("cart") or not figs.has("d%d" % d.id): continue
		var id := "ox%d" % d.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: GoodsArt.cart(ci, ci.key[0], ci.key[1], ci.key[2] / 6.0))
		var who: Figure = figs["d%d" % d.id]
		var way := Vector2.RIGHT
		if d.task.get("path", []): way = Art.iso(Vector2(d.task.path[0])) - Art.iso(d.pos)
		f.position = who.position + Vector2(-46 if way.x >= 0 else 46, 3)
		f.show_as([Haul.seen(d), 1.0 if way.x >= 0 else -1.0, (Time.get_ticks_msec() / 90) % 600 if moving and d.task.get("path", []) else 0])
	for c: Dictionary in g.children: _child(c, seen, dt, moving)
	for u: Dictionary in g.guests + Mart.folk(g) + Scenes.callers(g):
		if u.stage == "lead" and Myself.here(g): continue  # the master walks there in person
		var id := ("k%d" if u.stage == "shop" or u.has("from") else "g%d") % u.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Art.sprite(ci, "shadow")
			if ci.key is Array:
				var t: float = ci.key[1] / float(WorkArt.FRAMES)
				ci.draw_set_transform_matrix(WorkArt.body("fist", t))
				Studio.figure(ci, Studio.me.picture(Studio.outsider(u.person), "stand"), Vector2(-48, -72))
				WorkArt.draw(ci, "fist", t)
				return
			Studio.figure(ci, Studio.me.picture(Studio.outsider(u.person), ci.key), Vector2(-48, -72)))
		# In front of a counter they stand beside each other.
		var apart := Vector2((u.id % 3 - 1) * 0.34, (u.id / 3 % 2) * 0.3) if u.has("home") and u.path.is_empty() else Vector2.ZERO
		_place(f, u.pos + apart, dt, fresh, moving and not u.path.is_empty(), false)
		if u.stage == "wait" and scenes: scenes.pose(u, f)
		if u.get("said", ""):
			if moving: speak(-u.id, u.said, 5.0)
			u.said = ""
		var pose := "fight" if u.stage == "fight" and u.path.is_empty() else ("stand" if u.path.is_empty() else "walk%d" % (int(f.bob) % 2))
		if u.get("act", "") == "drill": f.show_as(["fist", WorkArt.frame("fist", 0, Time.get_ticks_msec() if moving else 0)])
		else: f.show_as("back_" + pose if f.away and pose != "fight" else pose)
	_townsfolk(seen, dt, moving)
	if Commons.home(g): _feast(seen)
	_pennants(seen)
	if not War.on(g):
		for p: Dictionary in g.cell:
			var id := "p%d" % p.id
			seen[id] = true
			var fresh := not figs.has(id)
			var f := _fig(id, actors, func(ci: Figure) -> void:
				Art.sprite(ci, "shadow")
				Studio.figure(ci, Studio.me.picture(Studio.outsider(p.person), ci.key), Vector2(-48, -72)))
			_place(f, p.pos, dt, fresh, false, false)
			f.show_as("stand")
	for e: Dictionary in g.enemies:
		var id := "e%d" % e.id
		seen[id] = true
		var fresh := not figs.has(id)
		var sprite_name := Art.foe_sprite(e)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Studio.me.foe(ci, ci.key))
		f.show_as(sprite_name)
		if e.get("old", false):
			f.scale = Vector2.ONE * e.size
			f.modulate = Color(0.62, 0.8, 1.15)
		if Roam.here(g) and not e.human: f.scale = Vector2.ONE * e.get("size", 1.0)
		if e.get("sky", false): f.modulate = Color(0.82, 0.95, 1.22)
		if Realm.fighting(g) and not e.human:
			f.scale = Vector2.ONE * e.get("size", 1.0) * (1.06 if e.get("drawing", false) and int(Time.get_ticks_msec() / 120) % 2 else 1.0)
			f.modulate = Color.WHITE.lerp(Look.EL[e.el], 0.45).lightened(0.12)
		_place(f, e.pos, dt, fresh, moving and not e.path.is_empty(), false)
	# Those who have just been beaten go down before they are gone.
	for x: Dictionary in g.fx:
		if x.kind != "hit" or not x.get("fell", false) or not figs.has("e%d" % x.id): continue
		impact.down(figs["e%d" % x.id], x.from, x.pos, x.human)
		figs.erase("e%d" % x.id)
	for id: String in (figs.keys() if full or _turn % 6 == 0 else []):
		if not seen.has(id) and (full or id[0] == "e"):
			figs[id].queue_free()
			figs.erase(id)
	for x: Dictionary in g.fx: _effect(x)
	g.fx.clear()
	for q in _mights: q.age += dt
	_mights = _mights.filter(func(q: Dictionary) -> bool: return q.age < q.long)
	_giants()
	impact.apply(figs, dt)
	_scarred()
	for f in _floats: f.age += dt
	_floats = _floats.filter(func(f: Dictionary) -> bool: return f.age < 1.1)
	for q in _rings: q.age += dt
	_rings = _rings.filter(func(q: Dictionary) -> bool: return q.age < 0.5)
	for b in _bolts: b.age += dt
	for r in _showers: r.age += dt
	_showers = _showers.filter(func(r: Dictionary) -> bool: return r.age < 3.0)
	_bolts = _bolts.filter(func(b: Dictionary) -> bool: return b.age < 0.25)
	for id: int in _talk.keys():
		_talk[id][1] += dt
		if _talk[id][1] > _talk[id][2]: _talk.erase(id)
	_wet.queue_redraw()
	ambient.queue_redraw()
	var saw := sight
	sight = move_toward(sight, float(want_sight or not ghost.is_empty()), dt * 4)
	if sight > 0 or saw > 0: currents.queue_redraw()
	var sw_target := season_weights(season_now)
	var sw_step := dt * 0.8
	_season_w = Vector4(move_toward(_season_w.x, sw_target.x, sw_step), move_toward(_season_w.y, sw_target.y, sw_step), move_toward(_season_w.z, sw_target.z, sw_step), move_toward(_season_w.w, sw_target.w, sw_step))
	var sw_sum := _season_w.x + _season_w.y + _season_w.z + _season_w.w
	if sw_sum > 0.001: _season_w /= sw_sum
	var gm := ground.material as ShaderMaterial
	gm.set_shader_parameter("sight", sight)
	gm.set_shader_parameter("cloudy", float(Upper.here(g)))
	gm.set_shader_parameter("season_w", _season_w)
	_gloom = move_toward(_gloom, float(not g.trib.is_empty()), dt * 1.5)
	if g.trib and not g.trib.result:
		var who := Person.find(g, g.trib.who)
		if who: light.storm = {"pos": Art.iso(who.pos + Vector2(0.5, 0.5)), "wave": g.trib.wave}
	else: light.storm = {}
	light.tick(dt)
	war.tick(dt, g, figs)
	tint.color = sky()
	over.queue_redraw()
	_aloft.queue_redraw()
	glow.queue_redraw()

## Banners along the main way, from the day there is a gate to follow it from.
func _pennants(seen: Dictionary) -> void:
	for p: Vector2i in Stature.banners(g):
		var id := "ban%d_%d" % [p.x, p.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: StatureArt.pennant(ci, ci.key[0], ci.key[1] / 8.0))
		f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5))
		f.show_as([Stature.form(g), (Time.get_ticks_msec() / 160 + p.x * 3) % 8])

## What has gathered over a mountain that has become one.
var _aloft := Node2D.new()
var _soft := _white()
var posing := false:  ## somebody paints a picture: no names, no bars, no talk
	set(v):
		posing = v
		over.visible = not v

static func _white() -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = Gradient.new()
	t.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t

var _reach := []
func _draw_aloft() -> void:
	if g.is_empty() or Stature.form(g) < 3 or not Stature.home(g): return
	if not _reach or _reach[0] != [g.edit_n, g.rooms.size()]:
		var b := World.room_rect(g.rooms[0]) if g.rooms else Rect2i(World.center(g), Vector2i.ONE)
		for r: Dictionary in g.rooms: b = b.merge(World.room_rect(r))
		_reach = [[g.edit_n, g.rooms.size()], Art.iso(Vector2(b.get_center())), clampf((b.size.x + b.size.y) * 0.5 * Art.T, 400, 2200)]
	StatureArt.sky(_aloft, _reach[1], _reach[2], Time.get_ticks_msec() / 1000.0, Stature.form(g), get_viewport().get_canvas_transform().get_scale().x < 0.62 or posing, _soft)

## Under the lanterns: poles round the square, put up for one evening.
func _feast(seen: Dictionary) -> void:
	if Commons.lanterns(g) <= 0.0: return
	var q := Commons.square(g)
	var s: Rect2i = q.rect.grow(1) if q else Rect2i(World.center(g) - Vector2i(4, 4), Vector2i(9, 9))
	var ring := Precinct.ring(s)
	for i in ring.size():
		var p: Vector2i = ring[i]
		if (p.x - s.position.x + p.y - s.position.y) % 4 or not World.reachable(g, p.x, p.y) or World.room_at(g, p): continue
		var id := "fl%d_%d" % [p.x, p.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: LifeArt.pole(ci, ci.key / 4.0))
		f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5))
		f.show_as(Time.get_ticks_msec() / 250 % 100)

func _litter(d: Dictionary, seen: Dictionary) -> void:
	var o := Person.find(g, d.task.with)
	if o.is_empty(): return
	var id := "lit%d" % d.id
	seen[id] = true
	var f := _fig(id, actors, func(ci: Figure) -> void: LifeArt.litter(ci))
	f.position = Art.iso(o.pos + Vector2(0.5, 0.5)) - Vector2(0, 3)
	var way := Art.iso(d.pos).x - Art.iso(o.pos).x
	if absf(way) > 1: f.scale.x = signf(way)
	f.show_as("litter")

## Up on their own beast 坐骑: the crane carries them through the air, the others run.
func _mounted(ci: Figure, d: Dictionary) -> void:
	var t: float = (ci.key[2] - 100) / 10.0
	var kind: String = ci.key[3]
	var man: Texture2D = Studio.me.picture(d, ci.key[1])
	if kind == "crane":
		var c := Vector2(0, -30 - sin(t * TAU) * 2)
		TravelArt.bird(ci, "crane", c, 1.0, sin(t * TAU), 30.0)
		ci.draw_texture_rect(man, Rect2(c + Vector2(-34, -58), Vector2(68, 81.6)), false)
		TravelArt.near_wing(ci, "crane", c, 1.0, sin(t * TAU), 30.0)
		return
	var up := Vector2(0, -absf(sin(t * TAU)) * 5)
	var b: Dictionary = d.gear.beast
	if Data.GREAT.has(kind): ci.draw_texture(RelicArt.walker(kind, b.tier), Vector2(-58, -82) + up)
	else:
		ci.draw_set_transform(up, sin(t * TAU) * 0.05, Vector2(1.15, 1.15))
		BeastView.paint(ci, [kind, b.tier, b.get("form", ""), b.get("rise", "")])
		ci.draw_set_transform(Vector2.ZERO)
	ci.draw_texture_rect(man, Rect2(up + Vector2(-36, -78), Vector2(72, 86.4)), false)

## A spirit beast trots a step behind its owner.
func _beast(d: Dictionary, seen: Dictionary, dt: float, moving: bool) -> void:
	var b: Dictionary = d.gear.beast
	var id := "b%d" % d.id
	seen[id] = true
	var fresh := not figs.has(id)
	var f := _fig(id, actors, func(ci: Figure) -> void:
		if Data.GREAT.has(ci.key[0]):
			ci.draw_texture(RelicArt.walker(ci.key[0], ci.key[1]), Vector2(-58, -82))
			return
		var k: float = 0.55 + ci.key[1] * 0.09
		ci.draw_set_transform(Vector2.ZERO, 0, Vector2(k, k))
		BeastView.paint(ci, ci.key))
	_place(f, d.pos + Vector2(-0.75, 0.55), dt * 0.45, fresh, moving and not d.task.is_empty() and not d.task.path.is_empty(), false)
	f.show_as([b.kind, b.tier, b.get("form", ""), b.get("rise", "")])

## Those who belong to nobody, or were told to stay, wander about the beast garden and go for whoever comes near it.
func _garden(seen: Dictionary, dt: float, moving: bool) -> void:
	var r := Beasts.garden(g)
	var mid := Vector2(r.x + 1.5, r.y + 1.0) if r else Vector2(World.center(g)) + Vector2(3, 3)
	var them: Array = g.den.duplicate()
	for d: Dictionary in g.disciples: if Beasts.of(d).get("duty", "") == "guard": them.append(d.gear.beast)
	for b: Dictionary in them:
		var id := "m%d" % b.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			var k: float = 0.55 + ci.key[1] * 0.09
			ci.draw_set_transform(Vector2.ZERO, 0, Vector2(k, k))
			BeastView.paint(ci, ci.key))
		var turn: float = floorf(g.time / 90.0 + b.id * 0.37) * 2.4 + b.id
		var leaping: bool = g.time - b.get("leap", -99) < 12 and b.has("at")
		var at: Vector2 = b.at if leaping else mid + Vector2(cos(turn) * 2.6, sin(turn) * 2.1)
		_place(f, at, dt * (1.0 if leaping else 0.14), fresh, moving, false)
		f.show_as([b.kind, b.tier, b.form, b.rise])
	for x: Dictionary in g.eggs:
		if Person.find(g, x.who): continue
		var id := "n%d" % x.id
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void:
			ci.draw_set_transform(Vector2(0, -8), 0, Vector2(0.7, 0.7))
			BeastView._egg(ci, Look.EL[ci.key]))
		f.position = Art.iso(mid + Vector2(-0.4 + x.id % 3 * 0.5, 0.5))
		f.show_as(x.el)

## The lines between the flags of a formation, brighter while it burns, and a ring around its weak point.
func _lines() -> void:
	var planting: bool = paint_flags
	for x: Dictionary in Flags.figures(g):
		var pts := PackedVector2Array()
		for p: Vector2 in x.hull: pts.append(Art.iso(p + Vector2(0.5, 0.5)))
		var c: Color = {"kill": Look.EL.metal, "thunder": Look.EL.fire, "wall": Look.EL.earth, "mist": Look.EL.water, "spring": Look.EL.wood, "five": Look.GOLD}.get(x.kind, Look.MUTED)
		if pts.size() > 3 and (x.lit or planting): over.draw_colored_polygon(pts.slice(0, -1), Color(c, (0.07 + 0.03 * sin(Time.get_ticks_msec() / 500.0)) if x.lit else 0.06))
		over.draw_polyline(pts, Color(c.lightened(0.25), 0.8 if x.lit else (0.5 if planting else 0.22)), 2.2 if x.lit else 1.4, true)
		var eye := Flags.by_id(g, x.eye)
		if eye and x.kind and (planting or g.enemies) and (not War.on(g) or g.away.get("eye", false)):
			var at := Art.iso(Flags.where(eye) + Vector2(0.5, 0.5))
			var ring := PackedVector2Array()
			for i in 25: ring.append(at + Vector2.from_angle(i * TAU / 24) * Vector2(20, 10))
			over.draw_polyline(ring, Look.CINNABAR.lightened(0.2), 2.2, true)
			_label(at + Vector2(0, 22), "Weak point", 14, Look.CINNABAR.lightened(0.35))
	if not planting: return
	for i: int in g.met.size():
		var m: Dictionary = g.met[i]
		var at := Art.iso(Vector2(m.x, m.y) + Vector2(0.5, 0.5))
		for s: float in [-1.0, 1.0]: over.draw_line(at - Vector2(12, 6 * s), at + Vector2(12, 6 * s), Color(Look.CINNABAR, 0.85), 3, true)
		if i == 0: _label(at + Vector2(0, 30), "The last raid met us here", 15, Look.CINNABAR.lightened(0.4))

## Children play around whichever parent is home, and grow a little every day.
func _child(c: Dictionary, seen: Dictionary, dt: float, moving: bool) -> void:
	var near := Vector2(World.center(g))
	for p: int in c.parents:
		var who := Person.find(g, p)
		if who:
			near = who.pos
			break
	var id := "c%d" % c.id
	seen[id] = true
	var fresh := not figs.has(id)
	var f := _fig(id, actors, func(ci: Figure) -> void:
		var k: float = 0.48 + ci.key[2] * 0.028
		ci.draw_set_transform(Vector2.ZERO, 0, Vector2(k, k))
		Art.sprite(ci, "shadow")
		Studio.figure(ci, Studio.me.picture(c, ci.key[1]), Vector2(-48, -72)))
	var turn: float = floorf(g.time / 70.0) * 2.4 + c.id
	var before := f.position
	_place(f, near + Vector2(cos(turn), sin(turn)) * 1.3, dt * 0.18, fresh, moving, false)
	var pose := "stand" if f.position.distance_to(before) < 0.25 else "walk%d" % (int(f.bob) % 2)
	f.show_as([Studio.look_key(c), "back_" + pose if f.away else pose, mini(18, int((g.time - c.since) / float(Data.DAY)))])

## The squares of the map that can be seen, or nearly. Only there do trees and undergrowth stand on the stage: a valley has
## up to six thousand of them, and the phone would have to sort them all for every picture.
var _near := {}
var _squares := {}  ## square to the trees and stones in it
var _shown: Array = []  ## those in the squares that can be seen
var _view := Rect2i()

func _look_round() -> bool:
	var to: Transform2D = get_viewport().get_canvas_transform().affine_inverse() if is_inside_tree() else Transform2D.IDENTITY
	var size := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	var box := Rect2()
	for i in 4:
		var p: Vector2 = Art.ISO.affine_inverse() * (to * (size * Vector2(i % 2, i / 2))) / T
		box = Rect2(p, Vector2.ZERO) if i == 0 else box.expand(p)
	box = box.grow(5)  # tall trees reach into the picture from below
	var a := Vector2i((box.position / CHUNK).floor()).clamp(Vector2i.ZERO, Vector2i(g.w, g.h) / CHUNK)
	var b := Vector2i((box.end / CHUNK).floor()).clamp(Vector2i.ZERO, Vector2i(g.w, g.h) / CHUNK)
	var view := Rect2i(a, b - a + Vector2i.ONE)
	if view == _view and _near: return false
	_view = view
	_near = {}
	# The box holds more than the slanted picture does, so its corners are left out.
	var mid := box.get_center()
	var reach := (size.x * to.get_scale().x / 64.0 + size.y * to.get_scale().y / 32.0) / 2.0 + CHUNK + 5
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			var at := (Vector2(x, y) + Vector2(0.5, 0.5)) * CHUNK - mid
			if absf(at.x) + absf(at.y) <= reach * 1.45: _near[Vector2i(x, y)] = true
	for c: Node2D in _chunks:
		var seen: bool = _near.has(c.get_meta("cell"))
		if c.visible != seen:
			c.visible = seen
			if seen: c.queue_redraw()
	return true

func _forest(dt: float, force_all := false) -> void:
	var moved := _look_round()
	var count: int = g.nodes.size()
	if count != _tree_n:
		_tree_n = count
		moved = true
		_squares = {}
		for n: Dictionary in g.nodes:
			var c := Vector2i(n.x, n.y) / CHUNK
			if not _squares.has(c): _squares[c] = []
			_squares[c].append(n)
	if moved:
		_wood = {}
		_shown = []
		for c: Vector2i in _near: _shown.append_array(_squares.get(c, []))
		_crystals = _shown.filter(func(n: Dictionary) -> bool: return n.kind == "crystal")
		var alive := {}
		for n: Dictionary in _shown:
			alive[n.id] = true
			if n.kind == "tree": _wood[Vector2i(n.x, n.y)] = n
			if not _trees.has(n.id): _tree(n)
		for id: int in _trees.keys():
			if alive.has(id): continue
			_trees[id].queue_free()
			_trees.erase(id)
	if force_all:
		for n: Dictionary in _shown: if n.kind == "tree": _tree(n)
	else:
		for k in mini(30, _shown.size()):
			_tree_i = (_tree_i + 1) % _shown.size()
			_tree(_shown[_tree_i])
	_part(dt)
	_falling(dt)

## Trees grow thin while someone stands behind them, as roofs do.
func _part(dt: float) -> void:
	if _turn % 3 == 0 or ghost: _hidden = _who_hides()
	for i: int in _thin:
		var f: Figure = figs.get("o_giant%d" % i)
		if f: f.modulate.a = move_toward(f.modulate.a, _thin[i], dt * 2)
	for id: int in _shy.keys():
		_shy[id] = move_toward(_shy[id], float(_hidden.has(id)), dt * 4)
		if _trees.has(id): _trees[id].modulate.a = lerpf(1.0, 0.35, _shy[id])
		if _shy[id] <= 0: _shy.erase(id)

var _hidden := {}  ## trees somebody stands behind
var _thin := {}  ## great trees and how clearly they should be seen

## Found once for everybody, a few times a second.
func _who_hides() -> Dictionary:
	var hide := {}
	_thin = {}
	for list: Array in [g.disciples, g.enemies, g.guests]:
		for d: Dictionary in list:
			var at := Vector2i((d.pos as Vector2).round())
			for k: Vector2i in [Vector2i(1, 1), Vector2i(2, 2), Vector2i(2, 1), Vector2i(1, 2), Vector2i(3, 3)]:
				var n: Dictionary = _wood.get(at + k, {})
				if n and n.regrow <= g.time and _trees.has(n.id):
					hide[n.id] = true
					if not _shy.has(n.id): _shy[n.id] = 0.0
	# The crown of a great tree hides a whole courtyard: it thins for whoever is being watched, and while something is being built.
	for i: int in Giants.of(g).size():
		var f: Figure = figs.get("o_giant%d" % i)
		if f == null: continue
		var want := 1.0
		for list: Array in [g.disciples, g.enemies]:
			for d: Dictionary in list:
				var off := Art.iso(d.pos + Vector2(0.5, 0.5)) - f.position
				if absf(off.x) < 165 and off.y < -34 and off.y > -300: want = minf(want, 0.35 if d.get("id", -1) == selected or g.enemies else 0.72)
		if ghost: want = minf(want, 0.35)
		_thin[i] = want
	return hide

func _tree(n: Dictionary) -> void:
	var f: Figure = _trees.get(n.id)
	if f == null:
		var wood := Woods.kind(g, n.x, n.y, Roam.biome(g) if Roam.here(g) else "") if n.kind == "tree" else ""
		f = Figure.make(func(ci: Figure) -> void: Art.node(ci, n.kind, n.id, ci.key[0], wood, ci.key[1]))
		f.position = Art.iso(Vector2(n.x + 0.5, n.y + 0.5)) + Vector2(0, 3)
		actors.add_child(f)
		_trees[n.id] = f
	f.visible = n.regrow != Precinct.NEVER
	f.show_as([n.regrow <= g.time, _season_sig])

## The upright parts of a building. Closed, it is a roofed house cut into columns, so people pass
## in front and behind correctly. When someone is inside it opens to two back walls and a low front.
var _built := {}  ## room id to how its pieces were last put up
var _pieces := {}  ## room id to the names of these pieces

## A great work is one figure, and grows faint when somebody stands behind it.
func _marvel(r: Dictionary, seen: Dictionary, dt: float) -> void:
	var id := "mv%d" % r.id
	seen[id] = true
	var area := Rect2(World.room_rect(r))
	var foot := area.position + area.size * 0.5 + Vector2(0.9, 0.9)
	var f := _fig(id, actors, func(ci: Figure) -> void: ci.draw_texture(Studio.me.outside(r), Art.iso(area.position) - Studio.room_origin(r) - ci.position))
	f.position = Art.iso(foot)
	f.show_as([Works.grade(r), r.x, r.y])
	var hiding := _anyone_behind(area)
	var veil := move_toward(_veil.get(r.id, float(hiding)), float(hiding), dt * 4)
	_veil[r.id] = veil
	f.modulate.a = 0.12 if _going.has(r.id) else lerpf(1.0, 0.45, veil)

## Poles and planks round whatever is being built or raised.
func _scaffold(r: Dictionary, seen: Dictionary) -> void:
	var share: float = r.up if r.has("up") else r.progress
	if share <= 0.0: return
	var s := World.room_rect(r).size
	var top: float = [0.0, 60.0, 90.0, 120.0][Works.grade(r) + int(r.has("up"))] if Marvels.is_one(r.type) else 52.0
	if r.type in Data.OPEN_AIR: top = 26.0
	if not r.has("up"): top *= 0.3 + 0.7 * share
	for front in 2:
		var id := "sc%d_%d" % [r.id, front]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: LifeArt.scaffold(ci, s.x, s.y, ci.key[0], front == 1))
		f.position = Art.iso(Vector2(r.x, r.y) + (Vector2(s) if front else Vector2.ZERO)) + Vector2(0, 2 if front else -2)
		f.show_as([snappedf(top, 6.0)])

func _raise(r: Dictionary, seen: Dictionary, dt: float, full := true) -> void:
	if r.type in Data.OPEN_AIR: return
	if Marvels.is_one(r.type):
		_marvel(r, seen, dt)
		return
	var w: int = Data.ROOMS[r.type].w
	var h: int = Data.ROOMS[r.type].h
	var tower: bool = r.type == "tower"
	var area := Rect2(World.room_rect(r))
	var going := _going.has(r.id)
	var busy: bool = not tower and not going and not posing and (r.id == selected or _inside.has(r.id) or r.type == "cell" and g.cell.any(func(p: Dictionary) -> bool: return area.has_point(p.pos + Vector2(0.5, 0.5))))
	var open := move_toward(_open.get(r.id, 1.0 if busy else 0.0), 1.0 if busy else 0.0, dt * 4)
	_open[r.id] = open
	var hiding := _anyone_behind(area)
	var veil := move_toward(_veil.get(r.id, float(hiding)), float(hiding), dt * 4)
	_veil[r.id] = veil
	# A building is many pieces, and most of the time nothing about them changes.
	var sig := [r.x, r.y, r.mat, Works.grade(r), Essence.element(r), r.get("spec", {}).get("key", ""), Studio.way if r.type == "great" else "", open, veil, going]
	if _built.get(r.id, []) == sig and (_turn + int(r.id)) % 40:
		if full: for id: String in _pieces.get(r.id, []): seen[id] = true
		return
	_built[r.id] = sig
	var mine := []
	_pieces[r.id] = mine
	var corner := Vector2(r.x, r.y)
	var top := Art.iso(corner)
	for i in w + h:
		var id := "h%d_%d_%d_%d" % [r.id, i, r.x, r.y]  # one that has moved is drawn afresh
		mine.append(id)
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void:
			var tex := Studio.me.outside(r)
			var org := Studio.room_origin(r)
			var x0 := org.x - h * 32 + i * 32
			var x1 := x0 + 32
			if i == 0: x0 = 0
			if i == w + h - 1: x1 = tex.get_width()
			ci.draw_texture_rect_region(tex, Rect2(Vector2(x0, 0) - org + top - ci.position, Vector2(x1 - x0, tex.get_height())), Rect2(x0, 0, x1 - x0, tex.get_height())))
		var foot := Vector2(i + 0.5, h) if i < w else Vector2(w, h - (i - w) - 0.5)
		f.position = Art.iso(corner + foot) + Vector2(0, 1)
		f.show_as([r.mat, Works.grade(r), Essence.element(r), r.has("spec"), Studio.way if r.type == "great" else ""])
		f.visible = open < 1
		f.modulate.a = (1 - open) * (0.12 if going else lerpf(1.0, 0.32, veil))
	if tower: return
	for i in w + h:
		for front in 2:
			if front and i == w / 2: continue
			var id := "s%d_%d_%d" % [r.id, i, front]
			mine.append(id)
			seen[id] = true
			var f := _fig(id, actors, func(ci: Figure) -> void: Art.sprite(ci, ci.key))
			var x := i < w
			var at := Vector2(i + 0.5, h if front else 0) if x else Vector2(w if front else 0, i - w + 0.5)
			f.position = Art.iso(corner + at)
			f.show_as("w%s_%s" % [("s" if front else "n") if x else ("e" if front else "w"), r.mat])
			f.visible = open > 0

## Is someone standing where this building's walls and roof would cover them? Up the screen is
## towards the top corner of the map, so step from each person towards the viewer and look for the plot.
func _anyone_behind(area: Rect2) -> bool: return not posing and _hides.has(_floor_of.get(Vector2i(area.position), -1))

var _hides := {}  ## rooms somebody stands behind
var _turn := 0

## Found once for everybody, by walking from each of them towards the viewer.
func _look_behind() -> void:
	_hides = {}
	for list: Array in [g.disciples, g.enemies, g.guests]:
		for d: Dictionary in list:
			var p: Vector2 = d.pos + Vector2(0.5, 0.5)
			var own: int = _floor_of.get(Vector2i(p.floor()), -1)
			for k: float in [0.6, 1.2, 1.8, 2.4, 3.0]:
				for near: float in [-0.25, 0.25]:
					var at: int = _floor_of.get(Vector2i((p + Vector2(k + near, k - near)).floor()), -1)
					if at >= 0 and at != own: _hides[at] = true

func speak(who: int, text: String, life := 3.6) -> void: _talk[who] = [text, 0.0, life]

const POSES := {"fight": "fight", "train": "fight", "meditate": "sit", "vigil": "sit", "study": "sit", "eat": "sit", "rest": "sit", "mourn": "sit", "visit": "sit", "tend": "sit", "spar": "fight", "read": "stand", "write": "sit", "forage": "sit", "copy": "sit", "letters": "sit", "treat": "sit", "hunt": "stand", "trade": "stand", "record": "sit", "divine": "sit", "play": "sit", "inscribe": "sit", "chart": "sit"}

## Whoever works on something looks at it.
func _face_work(d: Dictionary, f: Figure) -> void:
	var at := Vector2.INF
	if d.task.has("node"):
		var n := Crowd.node(g, d.task.node)
		if n: at = Vector2(n.x, n.y)
		# The tree shudders under the blow.
		if n and n.kind == "tree" and _trees.has(n.id): _trees[n.id].rotation = 0.035 * sin(Time.get_ticks_msec() / 28.0) if f.key != null and f.key.size() > 3 and f.key[3] in [6, 7] else 0.0
	elif d.task.get("with", -1) >= 0:
		var o := Person.find(g, d.task.with)
		if o: at = o.pos
	if at == Vector2.INF: return
	var x := Art.iso(at).x - Art.iso(d.pos).x
	if absf(x) > 1.0: f.scale.x = signf(x)
	# Two who quarrel lean in, one after the other.
	if d.task.kind == "row" and d.task.path.is_empty(): f.rotation = signf(x) * 0.14 * maxf(0.0, sin(Time.get_ticks_msec() / 420.0 + (PI if d.id < d.task.get("with", -1) else 0.0)))

func _pose(d: Dictionary) -> String:
	if d.downed or d.task.is_empty() or (d.task.kind != "fight" and not d.task.path.is_empty()): return "stand"
	return POSES.get(d.task.kind, "stand")

## In a bed under a blanket, head on the pillow. Without a bed: on a straw mat.
func _asleep(d: Dictionary, f: Figure, seen: Dictionary) -> void:
	var r := Brain.room(g, d.task.room) if d.task.get("bed", -1) >= 0 else {}
	var wide := 22.0
	var foot := Art.iso(d.pos + Vector2(0.5, 1.1))
	if r:
		var b := Beds.place(r.type, Works.seats(r), d.task.bed)
		wide = b.size.x - 1
		foot = Art.iso(Vector2(r.x, r.y)) + House.p3(b.get_center().x, b.end.y - 1, 8)
	f.position = foot + House.p3(0, -4, 0)
	f.scale.x = 1.0
	f.rotation = deg_to_rad(63)
	f.modulate = Color.WHITE
	var id := "z%d" % d.id
	seen[id] = true
	var over := _fig(id, actors, func(ci: Figure) -> void: House.quilt(ci, ci.key[0], ci.key[1]))
	over.position = foot + Vector2(0, 0.2)
	over.show_as([wide, int(d.task.get("bed", 0)) % 3 == 0])
	if r: return
	id = "y%d" % d.id
	seen[id] = true
	var mat := _fig(id, floor_layer, func(ci: Figure) -> void: House.mat(ci))
	mat.position = foot
	mat.show_as([0])

## Those who live below the gate, on their way from one door to another.
func _townsfolk(seen: Dictionary, dt: float, moving: bool) -> void:
	for u: Dictionary in Below.strollers(g):
		var id := "k%d" % u.id
		seen[id] = true
		var fresh := not figs.has(id)
		var f := _fig(id, actors, func(ci: Figure) -> void:
			Art.sprite(ci, "shadow")
			Studio.figure(ci, Studio.me.picture(Studio.outsider(ci.key[1]), ci.key[0]), Vector2(-48, -72)))
		var turn: int = f.get_meta("turn", -1)
		_place(f, u.pos, dt, fresh or turn != u.turn, moving and u.moving, false)
		var pose := "walk%d" % (int(f.bob) % 2) if u.moving else "stand"
		f.show_as(["back_" + pose if f.away else pose, u.person])
		f.set_meta("home", u.home)
		if turn == u.turn: continue
		f.set_meta("turn", u.turn)
		if moving and turn >= 0 and (u.turn + u.id) % 3 == 0: speak(-u.id, Below.says(g, u.turn * 31 + u.id), 5.0)

func _place(f: Figure, pos: Vector2, dt: float, snap: bool, walking: bool, lying: bool) -> void:
	var to := Art.iso(pos + Vector2(0.5, 0.5))
	var step := to - f.position
	f.position = to if snap or step.length() > 200 else f.position.lerp(to, 1 - exp(-dt * 12 * tempo))
	if absf(step.x) > 0.8: f.scale.x = signf(step.x)
	if walking and absf(step.y) > 0.4: f.away = step.y < 0
	elif not walking: f.away = false
	f.bob = f.bob + dt * 6 * (0.4 + 0.6 * tempo) if walking else 0.0
	f.rotation = PI / 2 * f.scale.x if lying else 0.0
	f.modulate = Color(1, 1, 1, 0.9) if lying else Color.WHITE

# --- great powers 大神通 ---

var _mights: Array = []  ## those that are falling: {k, a, b, foe, age, long}
var _burnt := Node2D.new()
var _burnt_n := []
var _big := {}  ## figures that are larger than people, or colder

func _scarred() -> void:
	var sig_ := [g.might.scars.size(), int(g.time / Data.DAY), War.on(g) or Roam.here(g)] if g.has("might") else []
	if g.has("might") and g.might.scars: sig_.append(g.might.scars[-1].t)
	if sig_ == _burnt_n: return
	_burnt_n = sig_
	_burnt.queue_redraw()

func _draw_scars() -> void:
	if g.is_empty() or not g.has("might") or War.on(g) or Roam.here(g): return
	for s: Dictionary in g.might.scars: MightArt.scar(_burnt, s.k, _mid(s.pos), clampf(1.15 - (g.time - s.t) / float(Might.LASTS * Data.DAY), 0.15, 1))

## Whoever stands as tall as the sky does so here as well, frozen people are blue, and a second body walks a step behind.
func _giants() -> void:
	var was := _big
	_big = {}
	for all: Array in [[g.disciples, "d"], [g.enemies, "e"]]: for x: Dictionary in all[0]:
		var id: String = all[1] + str(x.id)
		if not figs.has(id): continue
		if x.get("tall", 0) > g.time:
			_big[id] = true
			figs[id].scale = Vector2(signf(figs[id].scale.x), 1) * 4.0
			figs[id].modulate = Color(1.18, 1.08, 0.86)
		if x.get("glass", 0) > g.time: figs[id].modulate = Color(0.62, 0.86, 1.25)
	for id: String in was: if not _big.has(id) and figs.has(id): figs[id].scale = Vector2(signf(figs[id].scale.x), 1)

func _clings(at: Vector2, w: Dictionary) -> void:
	var t := Time.get_ticks_msec() / 300.0
	for i in 3: over.draw_circle(at + Vector2.from_angle(t + i * TAU / 3) * 7, 4.4, Look.INK)
	for i in 3: over.draw_circle(at + Vector2.from_angle(t + i * TAU / 3) * 7, 3.2, Look.EL[w.el].lightened(0.15))

## A soul that is away leaves a thread of light behind it, and whoever is one with the mountain can be seen to be.
func _souls() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for d: Dictionary in g.disciples:
		if not figs.has("d%d" % d.id): continue
		var at: Vector2 = figs["d%d" % d.id].position
		if Beyond.empty(g, d):
			var last := at - Vector2(0, 62)
			for i in range(1, 15):
				var p := at - Vector2(sin(t * 1.4 + i * 0.5) * (3 + i * 1.3), 62 + i * 9)
				over.draw_line(last, p, Color(0.55, 0.85, 1.0, 0.4 * (1.0 - i / 15.0)), 9.0 - i * 0.4, true)
				over.draw_line(last, p, Color(0.92, 1.0, 1.0, 0.95 * (1.0 - i / 15.0)), 3.4 - i * 0.16, true)
				last = p
			over.draw_texture_rect(_glow_tex, Rect2(at - Vector2(48, 114), Vector2(96, 96)), false, Color(0.65, 0.92, 1.0, 0.8 + 0.2 * sin(t * 2)))
		if Beyond.awake(g) and g.beyond.hill.who == d.id:
			for i in 2: over.draw_arc(at - Vector2(0, 4), 40 + fmod(t * 26 + i * 60, 120), 0, TAU, 48, Color(Look.EL.wood.lightened(0.3), 0.5 * (1.0 - fmod(t * 26 + i * 60, 120) / 120)), 2.5, true)

	# An ancestor does not hide what they are.
	for e: Dictionary in g.enemies: if e.get("ancestor", false) and figs.has("e%d" % e.id):
		var at: Vector2 = figs["e%d" % e.id].position
		over.draw_texture_rect(_glow_tex, Rect2(at - Vector2(70, 110), Vector2(140, 150)), false, Color(WarLight.THEIRS, 0.35 + 0.12 * sin(t * 3)))
		for i in 3: over.draw_arc(at - Vector2(0, 46), 34 + i * 9, t * (1.1 - i * 0.7), t * (1.1 - i * 0.7) + 2.2, 24, Color(WarLight.THEIRS.lightened(0.3), 0.8), 2.5, true)

func _powers() -> void:
	_souls()
	if not g.has("might"): return
	var now := Time.get_ticks_msec() / 1000.0
	var m: Dictionary = g.might
	for f: Dictionary in m.burn: MightArt.burning(over, _glow_tex, _mid(f.pos), now)
	if m.beans:
		for i in m.beans.men.size():
			var p: Dictionary = m.beans.men[i]
			var face := 1.0
			if g.enemies: face = signf(_mid(g.enemies[0].pos).x - _mid(p.pos).x + 0.01)
			MightArt.soldier(over, _mid(p.pos), face, now, i)
	if m.get("turned", 0) > g.time: for d: Dictionary in g.disciples: if not d.downed and d.task.get("kind", "") == "fight" and figs.has("d%d" % d.id): MightArt.turning(over, figs["d%d" % d.id].position, Color("dfeaff"), now)
	if m.get("theirs", 0) > g.time: for e: Dictionary in g.enemies: if figs.has("e%d" % e.id): MightArt.turning(over, figs["e%d" % e.id].position, WarLight.THEIRS, now)
	for d: Dictionary in g.disciples:
		if d.get("twin", 0) <= g.time or not figs.has("d%d" % d.id): continue
		var f: Figure = figs["d%d" % d.id]
		Studio.figure(over, Studio.me.picture(d, "back_stand" if f.away else "stand"), f.position + Vector2(-48 - 24 * f.scale.x, -76), Color(0.7, 0.9, 1, 0.5))
	if Might.gathering(g):
		var e := Spells._of(g.enemies, m.foe.id)
		if e and figs.has("e%d" % e.id):
			var at: Vector2 = figs["e%d" % e.id].position
			MightArt.gather(over, _glow_tex, at, Might.LIST[m.foe.k].el, 1.0 - (m.foe.until - g.time) / float(Might.GATHER * Might.BREATH), now)
			_label(at - Vector2(0, 122), str(Might.left(g)), 26, WarLight.THEIRS.lightened(0.4))
	for q in _mights:
		var u: float = q.age / q.long
		if q.k: MightArt.burst(over, _glow_tex, q.k, _mid(q.a), _mid(q.b), u, q.foe)
		else: MightArt.clash(over, _glow_tex, _mid(q.a) - Vector2(0, 60), _mid(q.b) - Vector2(0, 60), q.el[0], q.el[1], u)

func night() -> float:
	if paper and paper.on: return 0.0  # one draws by daylight
	var h := Brain.hour(g)
	return clampf(1.0 - smoothstep(4.5, 7.0, h) + smoothstep(18.5, 21.5, h), 0, 1)

func sky() -> Color:
	# No sun reaches a secret realm. It has a light of its own.
	if Realm.fighting(g): return Color(0.74, 0.74, 0.84).lerp(Look.EL[g.realm.el], 0.34).lerp(Color(1.35, 1.3, 1.2), (light.flash() if Impact.flashes else 0.0))
	var c := Color.WHITE.lerp(Color(0.42, 0.52, 0.80), night())
	c *= RoamView.light(g)
	var h := Brain.hour(g)
	var gold := maxf(0, 1 - absf(h - 18.3) / 1.6) + maxf(0, 1 - absf(h - 6.3) / 1.3)
	c = c.lerp(Color(1.0, 0.82, 0.66), gold * 0.6)
	if Sim.weather(g) == "rain": c = c.lerp(Color(0.62, 0.7, 0.8), 0.45)
	if RoamView.season(g) == "Winter": c = c.lerp(Color(0.88, 0.95, 1.05), 0.4)
	c = c.lerp(Color(0.3, 0.3, 0.55), _gloom * 0.75)
	return c.lerp(Color(1.35, 1.3, 1.2), (light.flash() if Impact.flashes else 0.0))

## The flying beasts of the relay stations 驿站. Whoever rides sits in the cabin on their back.
const PERCH := {"crane": [34.0, 74.0], "roc": [66.0, 112.0]}  ## half their length, how high they fly

func _flock(seen: Dictionary, dt: float, moving: bool) -> void:
	if not g.has("relay") or not Roads.home(g): return
	var per := {}
	for b: Dictionary in g.relay.beasts:
		if b.trip >= 0: continue
		var id := "rb%d" % b.id
		seen[id] = true
		var fresh := not figs.has(id)
		var up: bool = b.to != Relay.HERE
		var f := _fig(id, actors, func(ci: Figure) -> void:
			var long: float = PERCH[ci.key[0]][0]
			var high: float = ci.key[2]
			Art.oval(ci, Vector2(0, 2), Vector2(long * 0.7, long * 0.24), Color(0, 0, 0, 0.26 if high < 1 else 0.16))
			var flap := sin(ci.key[1] / 10.0 * TAU)
			TravelArt.bird(ci, ci.key[0], Vector2(0, -20.0 * long / 30.0 - high), 1.0, flap, long, high < 1))
		var wing := _fig(id + "w", actors, func(ci: Figure) -> void:
			if ci.key[2] >= 1: TravelArt.near_wing(ci, ci.key[0], Vector2(0, -20.0 * PERCH[ci.key[0]][0] / 30.0 - ci.key[2]), 1.0, sin(ci.key[1] / 10.0 * TAU), PERCH[ci.key[0]][0]))
		seen[id + "w"] = true
		# Those that stand at the same station keep out of each other's way.
		var n: int = per.get(b.at, 0) if not up else 0
		if not up: per[b.at] = n + 1
		var spot: Vector2 = b.pos + (Vector2.ZERO if up else Vector2(n % 3 - 1, 0.4 * (n % 2)))
		_place(f, spot, dt, fresh, false, false)
		# Up quickly at the start, down again before the end.
		var high: float = PERCH[b.kind][1] * smoothstep(0.0, 5.0, minf(b.pos.distance_to(b.goal), b.pos.distance_to(b.get("from", b.pos)))) if up else 0.0
		wing.position = f.position + Vector2(0, 0.6)
		wing.scale.x = f.scale.x
		var ms := Time.get_ticks_msec() if moving else 0
		var key := [b.kind, (int(ms / (90.0 if b.kind == "roc" else 60.0)) + int(b.id)) % 10 if high >= 1 else 0, snappedf(high, 2.0)]
		f.show_as(key)
		wing.show_as(key)

## A tree that falls away from the axe, or a boulder that comes apart. The stump is there at once; this lies over it for a moment.
var _falls := []

func _fell(x: Dictionary) -> void:
	var at := Art.iso(x.pos + Vector2(0.5, 0.5)) + Vector2(0, 3)
	if _falls.size() >= 8 or not _trees.has(x.node): return
	var f := Node2D.new()
	f.position = at
	if x.what == "tree":
		var kind := [x.node, Woods.kind(g, int(x.pos.x), int(x.pos.y), Roam.biome(g) if Roam.here(g) else ""), _season_sig]
		f.draw.connect(func() -> void: Art.node(f, "tree", kind[0], true, kind[1], kind[2]))
	else: f.draw.connect(func() -> void: WorkArt.shards(f, x.what, f.get_meta("u", 0.0)))
	actors.add_child(f)
	_falls.append({"f": f, "t": 0.0, "side": 1.0 if at.x >= Art.iso(x.from + Vector2(0.5, 0.5)).x else -1.0, "tree": x.what == "tree"})

func _falling(dt: float) -> void:
	for q: Dictionary in _falls.duplicate():
		q.t += dt
		var f: Node2D = q.f
		if q.tree:
			# Slow at first, and then all at once, with a little bounce.
			var u := minf(1.0, q.t / 1.1)
			f.rotation = q.side * deg_to_rad(84) * (pow(u, 3.0) - (0.05 * sin((q.t - 1.1) * 22) * exp(-(q.t - 1.1) * 7) if q.t > 1.1 else 0.0))
			if q.t >= 1.1 and not q.has("hit"):
				q.hit = true
				var dust := Node2D.new()
				dust.position = f.position
				dust.draw.connect(func() -> void: WorkArt.dust(dust, q.side, dust.get_meta("u", 0.0)))
				actors.add_child(dust)
				_falls.append({"f": dust, "t": 0.0, "tree": false})
			f.modulate.a = 1.0 - smoothstep(1.5, 2.3, q.t)
		else:
			f.set_meta("u", minf(1.0, q.t / 0.9))
			f.queue_redraw()
		if q.t > (2.3 if q.tree else 0.95):
			f.queue_free()
			_falls.erase(q)

func _effect(x: Dictionary) -> void:
	match x.kind:
		"fell": _fell(x)
		"might":
			_mights.append({"k": x.k, "a": x.pos, "b": x.to, "foe": x.foe, "age": 0.0, "long": MightArt.LONG[x.k]})
			shake = maxf(shake, 1.0)
			moment.emit(x)
		"beyond":
			sound.emit("thunder" if x.k == "sky" else "gong")
			burst("ascend", x.pos)
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 110), "text": x.text, "color": Look.EL[x.el].lightened(0.45), "age": -1.0, "size": 40 if x.k == "word" else 24})
			for i in 3: _rings.append({"pos": _mid(x.pos), "color": Look.EL[x.el].lightened(0.2), "age": 0.0, "wide": (420.0 if x.k in ["hill", "sense", "word"] else 150.0) * (1.0 - 0.3 * i)})
		"strike": burst("strike", x.pos)
		"clash":
			_mights.append({"k": "", "a": x.pos, "b": x.to, "el": [x.a, x.b], "foe": false, "age": 0.0, "long": 1.5})
			sound.emit("aegis_strike")
		"gather": sound.emit("aegis_raise")
		"answer":
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 96), "text": "相生" if x.how == "feeds" else "相克", "color": Look.EL[x.el].lightened(0.4), "age": -0.5, "size": 27})
			_rings.append({"pos": _mid(x.pos), "color": Look.EL[x.el].lightened(0.2), "age": 0.0, "wide": 100.0 if x.how == "feeds" else 46.0})
			shake = maxf(shake, 0.35)
			sound.emit("aegis_break")
		"mutter": speak(x.who, x.text)
		"say":
			if voice == null or not voice.takes(x): speak(x.who, x.text)
		"raid": raid_at.emit(Art.iso(x.pos + Vector2(0.5, 0.5)))
		"rise": burst("great" if x.big else "rise", x.pos, Look.EL[x.el].lightened(0.3))
		"layer": _floats.append({"pos": Art.iso(x.pos + Vector2(0.5, 0.5)) - Vector2(0, 78), "text": x.text, "color": Look.EL[x.el].lightened(0.35), "age": 0.0, "size": 19})
		"float": _floats.append({"pos": _mid(x.pos) - Vector2(0, 62), "text": x.text, "color": Look.GOLD, "age": -0.6, "size": 17})
		"camp":
			burst("rise", x.pos, Color("ffb45a"))
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 80), "text": "Night goes by", "color": Color("ffd9a0"), "age": -0.8, "size": 19})
		"rain": _showers.append({"pos": x.pos, "age": 0.0})
		"broke", "ascend": burst(x.kind, x.pos)
		"four":
			sound.emit("guard_" + x.k)
			burst("ascend", x.pos)
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 110), "text": Four.LIST[x.k].han, "color": Look.EL[Four.LIST[x.k].el].lightened(0.4), "age": -1.0, "size": 34})
			_rings.append({"pos": _mid(x.pos), "color": Look.EL[Four.LIST[x.k].el], "age": 0.0, "wide": 150.0})
		"warden", "grand":
			var el: String = Wardens.LIST[x.k].el if x.kind == "warden" else x.el
			sound.emit("aegis_strike" if x.kind == "warden" else "gong")
			burst("ascend", x.pos)
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 110), "text": Wardens.LIST[x.k].han if x.kind == "warden" else x.text, "color": Look.EL[el].lightened(0.4), "age": -1.0, "size": 34})
			_rings.append({"pos": _mid(x.pos), "color": Look.EL[el], "age": 0.0, "wide": 150.0 if x.kind == "warden" else 420.0})
		"dawn": burst("dawn", x.pos, Look.EL[x.el].lightened(0.35))
		"art":
			var col: Color = Look.EL[x.el].lightened(0.25)
			_floats.append({"pos": Art.iso(x.pos + Vector2(0.5, 0.5)) - Vector2(0, 78), "text": x.text, "color": col, "age": 0.0, "size": 19})
			_rings.append({"pos": Art.iso(x.pos + Vector2(0.5, 0.5)), "color": col, "age": 0.0, "wide": {"sweep": 90.0, "roar": 100.0, "ward": 34.0, "mend": 60.0, "strike": 44.0}.get(x.power, 26.0)})
			sound.emit("hit")
		"joint":
			var up := Vector2(0, 26)
			war.joint(x.from.map(func(p: Vector2) -> Vector2: return _mid(p) - up), _mid(x.pos) - up, x.to.map(func(p: Vector2) -> Vector2: return _mid(p) - up), WarLight.ink(x.el, x.foe), x.get("with", ["sword"]))
			_floats.append({"pos": _mid(x.pos) - Vector2(0, 92), "text": x.text, "color": WarLight.ink(x.el, x.foe).lightened(0.3), "age": -0.4, "size": 23})
			shake = maxf(shake, 0.45)
			sound.emit("thunder")
		"swing":
			if x.has("id"): impact.lunge(("e%d" if x.foe else "d%d") % x.id, x.pos, x.to, x.big)
			war.swing(_mid(x.pos) - Vector2(0, 26), _mid(x.to) - Vector2(0, 24), WarLight.ink(x.el, x.foe) if x.foe or x.el else Color("ffe2a0"), x.with, x.big)
		"bolt" when x.get("el", ""):
			war.beam(_mid(x.pos) - Vector2(0, 30), _mid(x.to) - Vector2(0, 22), WarLight.ink(x.el), x.get("with", ""))
			sound.emit("tap")
		"bolt":
			_bolts.append({"a": Art.iso(x.pos + Vector2(0.5, 0.5)) - Vector2(0, 108), "b": Art.iso(x.to + Vector2(0.5, 0.5)) - Vector2(0, 14), "age": 0.0})
			sound.emit("tap")
		_:
			var w := _felt(x) if x.has("share") else 0
			if x.kind == "hit" and not x.get("weak", false) and (x.text as String).is_valid_int(): war.spark(_mid(x.pos) - Vector2(0, 24), WarLight.ink(x.get("el", "")) if x.get("el", "") else Color("ffcf7a"), (0.8 if x.get("el", "") else 0.55) + 0.3 * w)
			_floats.append({"pos": Art.iso(x.pos + Vector2(0.5, 0.5)) - Vector2(0, 62), "text": x.text, "color": _ink(x), "age": 0.0, "size": (21 if x.get("el", "") else (13 if x.get("weak", false) else 16)) + 3 * w})

## A blow that landed, as it is felt.
func _felt(x: Dictionary) -> int:
	var w := Impact.weight(x)
	if not x.get("fell", false) or x.kind == "hurt": impact.struck(("e%d" if x.kind == "hit" else "d%d") % x.id, x.from, x.pos, w)
	impact.hold(w)
	shake = maxf(shake, Impact.QUAKE[w])
	blow.emit(w, x.with)
	return w

static func _mid(p: Vector2) -> Vector2: return Art.iso(p + Vector2(0.5, 0.5))

## A blow that beats the other element is written large in its own colour; one that is beaten, small and grey.
func _ink(x: Dictionary) -> Color:
	if x.get("weak", false): return Color("a8a09a")
	if x.get("el", ""): return Look.EL[x.el].lightened(0.3)
	return Color("fff1c4") if x.kind == "hit" else Look.CINNABAR.lightened(0.2)

## The element of someone in a fight, as a small seal.
## The disc and the ring of a seal, made once: in a big fight there are forty of them in every picture.
static var _seal_tex: Array = []

static func _round(from: float) -> ImageTexture:
	var img := Image.create(80, 80, false, Image.FORMAT_RGBA8)
	for y in 80:
		for x in 80:
			var r := (Vector2(x, y) - Vector2(39.5, 39.5)).length() / 4.0
			img.set_pixel(x, y, Color(1, 1, 1, clampf((9.25 - r) * 2 + 0.5, 0, 1) * (clampf((r - from) * 2 + 0.5, 0, 1) if from else 1.0)))
	return ImageTexture.create_from_image(img)

func _seal(at: Vector2, el: String) -> void:
	if el == "": return
	if not _seal_tex: _seal_tex = [_round(0.0), _round(7.75)]
	var box := Rect2(at - Vector2(10, 10), Vector2(20, 20))
	over.draw_texture_rect(_seal_tex[0], box, false, Look.INK)
	over.draw_texture_rect(_seal_tex[1], box, false, Look.EL[el])
	_label(at + Vector2(0, 4.5), Elements.HAN[el], 12, Look.EL[el].lightened(0.3))

## Light at a place on the map, with the sound and the shaking that belong to it.
func burst(kind: String, at: Vector2, color := Color("ffe9a8")) -> void:
	light.add(kind, Art.iso(at + Vector2(0.5, 0.5)), color)
	shake = maxf(shake, {"great": 0.6, "strike": 1.0, "ascend": 0.8, "broke": 0.35, "dawn": 0.25}.get(kind, 0.0))
	burst_at.emit(kind)

func float_text(pos: Vector2, text: String, color: Color) -> void:
	_floats.append({"pos": Art.iso(pos + Vector2(0.5, 0.5)) - Vector2(0, 62), "text": text, "color": color, "age": 0.0})

func _draw_glow() -> void:
	if g.is_empty(): return
	for x: Dictionary in g.get("flags", []):
		if x.down or x.until <= g.time: continue
		glow.draw_texture_rect(_glow_tex, Rect2(Art.iso(Vector2(x.x + 0.5, x.y + 0.5)) - Vector2(38, 70), Vector2(76, 84)), false, Color(Look.EL[x.el].lightened(0.2), 0.8))
	var k := night()
	if k > 0.05:
		for x: Dictionary in (g.below.houses if Below.here(g) else []):
			if Below.built(g, x): glow.draw_texture_rect(_glow_tex, Rect2(Art.iso(Vector2(x.x + 0.8, x.y + 2)) - Vector2(66, 56), Vector2(132, 88)), false, Color(1.0, 0.78, 0.42, k * (0.62 + 0.1 * x.tier)))
		for r: Dictionary in g.rooms:
			if not r.done or r.type in ["field", "garden"]: continue
			var size := Vector2(World.room_rect(r).size)
			var s := Vector2(2, 1.25) * (size.x + size.y) * 26
			glow.draw_texture_rect(_glow_tex, Rect2(Art.iso(Vector2(r.x, r.y) + size / 2) - s / 2, s), false, Color(1, 1, 1, k))
			# Warm amber eave-lantern pool flanking the south doorway of completed enclosed halls.
			if r.type not in Data.OPEN_AIR and r.type != "tower":
				var door_pt := Art.iso(Vector2(r.x + size.x * 0.5, r.y + size.y)) - Vector2(0, 14)
				glow.draw_texture_rect(_glow_tex, Rect2(door_pt - Vector2(72, 46), Vector2(144, 92)), false, Color(1.0, 0.78, 0.42, k * 0.82))
		for o: Dictionary in g.decor:
			if o.kind not in ["brazier", "pagoda"]: continue
			glow.draw_texture_rect(_glow_tex, Rect2(Art.iso(Vector2(o.x + 0.5, o.y + 0.5)) - Vector2(80, 70), Vector2(160, 110)), false, Color(1, 1, 1, k))
		for id: String in figs:
			if not id.begins_with("bp") and not id.begins_with("fl"): continue
			var p: Vector2 = figs[id].position - Vector2(0, 22 if id.begins_with("bp") else 44)
			glow.draw_texture_rect(_glow_tex, Rect2(p - Vector2(36, 26), Vector2(72, 52)), false, Color(1.0, 0.78, 0.40, k * 0.7))
	for d: Dictionary in g.disciples:
		if d.task.get("kind", "") == "meditate" and d.task.path.is_empty() and figs.has("d%d" % d.id):
			var p: Vector2 = figs["d%d" % d.id].position - Vector2(0, 20)
			var s := 74.0 + sin(Time.get_ticks_msec() / 350.0 + d.id) * 7
			glow.draw_texture_rect(_glow_tex, Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), false, Painter.robe(d).lightened(0.35))

	if k > 0.22 and is_inside_tree():
		var season := RoamView.season(g)
		if season != "Winter":
			var vp := get_viewport()
			if vp != null:
				var view := vp.get_visible_rect().size
				if view.x > 0.0 and view.y > 0.0:
					var t := Time.get_ticks_msec() / 1000.0
					glow.draw_set_transform_matrix(vp.get_canvas_transform().affine_inverse())
					for i in 18:
						var h := absi(hash(i * 881 + 31))
						var x := fposmod(float(h % 1013) * 1.3 + sin(t * 0.55 + i * 1.7) * 34.0, view.x)
						var y := fposmod(float(h / 11 % 997) * 1.1 + cos(t * 0.45 + i * 2.3) * 26.0, view.y)
						var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 2.4 + i * 1.9))
						var a := k * pulse
						glow.draw_circle(Vector2(x, y), 4.8, Color(0.98, 0.90, 0.38, a * 0.30))
						glow.draw_circle(Vector2(x, y), 1.8, Color(1.0, 0.97, 0.72, a * 0.92))
					glow.draw_set_transform(Vector2.ZERO)

## Lightweight seasonal petals/leaves and rising wonder/crystal qi motes.
func _draw_ambient() -> void:
	if g.is_empty() or not is_inside_tree(): return
	var t := Time.get_ticks_msec() / 1000.0
	# World-space rising qi wisps over valley wonders and grown spirit crystals.
	for w: Dictionary in g.get("wonders", []):
		var base := Art.iso(Vector2(w.x + 0.5, w.y + 0.5))
		for i in 3:
			var u := fposmod(t * 0.24 + i * 0.33 + float(w.x) * 0.13, 1.0)
			var p := base + Vector2(sin(u * TAU + i * 2.1) * 10.0, -14.0 - u * 44.0)
			var a := sin(u * PI) * 0.65
			ambient.draw_circle(p, 2.2 - u * 0.8, Color(0.76, 0.96, 0.88, a))
	for w: Dictionary in Giants.of(g):
		if not Woods.FALL.has(w.k) or not _near.has(Vector2i(w.x / CHUNK, w.y / CHUNK)): continue
		var root := Art.iso(Vector2(w.x + 0.5, w.y + 0.5))
		for i in 16:
			var h := absi(hash([w.x, i]))
			var u := fposmod(t * (0.05 + h % 40 / 1000.0) + h % 997 / 997.0, 1.0)
			var at := root + Vector2(h % 311 - 155 + u * 46 + sin(u * 17 + i) * 9, -210 + h / 311 % 90 + u * (225 - h / 311 % 90))
			ambient.draw_rect(Rect2(at.round(), Vector2(3, 2) if i % 3 else Vector2(2, 3)), Color(Woods.FALL[w.k][i % 2], minf(1, (1 - u) * 5) * minf(1, u * 8)))
	var shown_c := 0
	for n: Dictionary in _crystals:
		if n.regrow > g.time: continue
		if shown_c >= 14: break
		shown_c += 1
		var base := Art.iso(Vector2(n.x + 0.5, n.y + 0.5))
		var u := fposmod(t * 0.28 + float(n.id) * 0.19, 1.0)
		var p := base + Vector2(sin(u * 5.0 + float(n.id)) * 7.0, -10.0 - u * 30.0)
		ambient.draw_circle(p, 1.8, Color(0.56, 0.96, 0.92, sin(u * PI) * 0.55))
	# Viewport-space drifting seasonal petals and autumn leaves.
	var vp := get_viewport()
	if vp == null: return
	var view := vp.get_visible_rect().size
	if view.x <= 0.0 or view.y <= 0.0: return
	var inv := vp.get_canvas_transform().affine_inverse()
	ambient.draw_set_transform_matrix(inv)
	var season := RoamView.season(g)
	var sky_now := Sim.weather(g)
	if sky_now == "clear" and (season == "Spring" or season == "Autumn"):
		var count := 26
		for i in count:
			var h := absi(hash(i * 613 + 17))
			var speed := 26.0 + float(h % 24)
			var y := fposmod(float(h / 7 % 1000) + t * speed, view.y + 30.0) - 15.0
			var x := fposmod(float(h % 1009) * 1.4 + t * (18.0 + float(h % 14)) + sin(t * 1.6 + i) * 18.0, view.x + 30.0) - 15.0
			var col := (Color(0.98, 0.80, 0.84, 0.78) if i % 3 else Color(0.99, 0.93, 0.88, 0.72)) if season == "Spring" else (Color(0.86, 0.30, 0.19, 0.82) if i % 2 else Color(0.92, 0.68, 0.22, 0.82))
			var sz := Vector2(3.8, 2.2) if season == "Spring" else Vector2(4.4, 2.8)
			ambient.draw_rect(Rect2(Vector2(x, y), sz), col)
	ambient.draw_set_transform(Vector2.ZERO)

## A small red seal over the heads of those the master keeps close.
func _mark(at: Vector2) -> void:
	var r := PackedVector2Array([at + Vector2(0, -6), at + Vector2(5, 0), at + Vector2(0, 6), at + Vector2(-5, 0)])
	over.draw_colored_polygon(r, Look.CINNABAR)
	r.append(r[0])
	over.draw_polyline(r, Look.GOLD, 1.5, true)

func _label(at: Vector2, text: String, size: int, color: Color) -> void:
	text = Zh.of(text)
	var font := ThemeDB.fallback_font if not is_inside_tree() else (preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	over.draw_string_outline(font, at - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(Look.INK, 0.85))
	over.draw_string(font, at - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

## Speech, in a square-cornered paper bubble, kept the same size on screen at any zoom.
func _bubble(at: Vector2, text: String, a: float) -> void:
	var z := get_viewport().get_camera_2d().zoom.x if get_viewport().get_camera_2d() else 1.0
	if z < 0.55: return
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var lines := PackedStringArray([""])
	# Chinese breaks between any two characters, but never before a full stop or a comma.
	text = Zh.of(text)
	var gap := "" if Zh.on else " "
	for word: String in Zh.words(text) if Zh.on else text.split(" "):
		if lines[-1] and font.get_string_size(lines[-1] + gap + word, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 158: lines.append(word)
		else: lines[-1] += (gap if lines[-1] else "") + word
	var w := 0.0
	for l in lines: w = maxf(w, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
	var box := Vector2(w + 14, lines.size() * 16 + 9)
	over.draw_set_transform(at, 0, Vector2.ONE / maxf(z, 0.8))
	var r := Rect2(-box.x / 2, -box.y - 7, box.x, box.y)
	over.draw_rect(r.grow(2), Color(Look.INK, a))
	over.draw_rect(r, Color(0.96, 0.9, 0.76, a))
	over.draw_colored_polygon(PackedVector2Array([Vector2(-6, -8), Vector2(6, -8), Vector2(0, 0)]), Color(Look.INK, a))
	over.draw_colored_polygon(PackedVector2Array([Vector2(-3.5, -8), Vector2(3.5, -8), Vector2(0, -3)]), Color(0.96, 0.9, 0.76, a))
	for i in lines.size(): over.draw_string(font, Vector2(-w / 2, r.position.y + 16 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(Look.INK, a))
	over.draw_set_transform(Vector2.ZERO)

## Rain and snow fall over whatever is on the screen.
func _draw_weather() -> void:
	if g.is_empty(): return
	var sky_now := Sim.weather(g)
	if sky_now == "clear": return
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	var view := get_viewport().get_visible_rect().size
	_wet.draw_set_transform_matrix(inv)
	var t := Time.get_ticks_msec() / 1000.0
	var pts := PackedVector2Array()
	for i in 34 if WarLight.simple else 90:
		var h := absi(hash(i * 977))
		if sky_now == "rain":
			var y := fposmod(h / 1000 % 997 + t * (620 + h % 200), view.y + 40) - 20
			var x := fposmod(h % 1009 * 1.7 - y * 0.18, view.x)
			pts.append(Vector2(x, y))
			pts.append(Vector2(x - 2.6, y + 14))
		else:
			var y := fposmod(h / 1000 % 997 + t * (34 + h % 30), view.y + 20) - 10
			var x := fposmod(h % 1009 * 1.7 + sin(t + i) * 14, view.x)
			_wet.draw_rect(Rect2(Vector2(x, y).round(), Vector2.ONE * (2 + i % 2)), Color(0.95, 0.97, 1, 0.75))
	if pts: _wet.draw_multiline(pts, Color(0.75, 0.85, 0.95, 0.4), 1.2)

func _bar(at: Vector2, k: float, col: Color) -> void:
	over.draw_rect(Rect2(at.x - 13, at.y, 26, 4), Look.INK)
	over.draw_rect(Rect2(at.x - 12, at.y + 1, 24 * clampf(k, 0, 1), 2), col)

## The captain's pennant, so that nobody has to look for them.
func _banner(at: Vector2) -> void:
	var p := at + Vector2(16, -58)
	over.draw_line(p + Vector2(0, 40), p - Vector2(0, 14), Look.INK, 3)
	over.draw_line(p + Vector2(0, 40), p - Vector2(0, 14), Look.GOLD, 1.5)
	var wave := sin(Time.get_ticks_msec() / 260.0) * 2
	var cloth := PackedVector2Array([p - Vector2(0, 14), p + Vector2(20, -9 + wave), p + Vector2(12, -3 + wave * 0.5), p + Vector2(20, 3 + wave), p + Vector2(0, 4)])
	over.draw_colored_polygon(cloth, Look.CINNABAR)
	over.draw_polyline(cloth, Look.INK, 1.2, true)

var paper: DraftPage  ## the drawing board, when it is out
var _going := {}  ## the buildings that move away on the drawing: they are only a shadow while one draws
var _going_of := -1

func _look_ahead() -> void:
	var now: int = Draft._rev if paper != null and paper.on and g.has("draft") else -1
	if now == _going_of: return
	_going_of = now
	_going = {}
	if now >= 0: for it: Dictionary in Draft.items(g): if it.k == "move": _going[it.room] = true

## Gates that are shut while there are enemies, and what has been broken.
func _keep(seen: Dictionary) -> void:
	if g.enemies and g.band.get("kind", "") != "thief":
		for x: Dictionary in Bastion.survey(g).gates:
			var left := snappedf(Bastion.left(g, x.at), 0.2)
			for p: Vector2i in x.tiles:
				var id := "leaf%d_%d" % [p.x, p.y]
				seen[id] = true
				var f := _fig(id, actors, func(ci: Figure) -> void: BastionArt.leaf(ci, ci.key[0], ci.key[1]))
				f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5)) - Vector2(0, 0.5)
				f.show_as([x.way.y == 0, left])
	if g.keep.broken.is_empty(): return
	var busy := {}
	for d: Dictionary in g.disciples: if d.task.get("kind", "") == "mend" and d.task.path.is_empty() and d.task.has("tile"): busy[d.task.tile] = true
	for p: Vector2i in g.keep.broken:
		var id := "rubble%d_%d" % [p.x, p.y]
		seen[id] = true
		var f := _fig(id, actors, func(ci: Figure) -> void: BastionArt.rubble(ci, ci.key[0], ci.key[1], ci.key[2], ci.key[3]))
		f.position = Art.iso(Vector2(p) + Vector2(0.5, 0.5)) - Vector2(0, 1)
		f.show_as([g.keep.broken[p], g.keep.grade, (p.x * 7 + p.y * 3) % 19, busy.has(p)])

## Fire, water, and how much is left of a gate they are breaking.
func _draw_keep() -> void:
	if Siege.shut(g): _bar(Art.iso(Siege.at(g) + Vector2(0.5, 0.5)) - Vector2(0, 54), g.away.hold / g.away.most, Look.GOLD)
	if not Bastion.home(g): return
	var t := Time.get_ticks_msec() / 1000.0
	for id: int in g.keep.fires:
		var r := Brain.room(g, id)
		if r.is_empty(): continue
		var size := Vector2(World.room_rect(r).size)
		BastionArt.fire(over, Art.iso(Vector2(r.x, r.y) + size / 2), (size.x + size.y) * Art.T * 0.42, g.keep.fires[id], t)
	for d: Dictionary in g.disciples:
		if d.task.get("kind", "") != "douse" or d.task.path: continue
		var r := Brain.room(g, d.task.fire)
		if r and figs.has("d%d" % d.id): BastionArt.splash(over, figs["d%d" % d.id].position - Vector2(0, 24), Art.iso(Vector2(World.room_rect(r).get_center())) - Vector2(0, 18), t + d.id * 0.37)
	for p: Vector2i in g.keep.hurt: _bar(Art.iso(Vector2(p) + Vector2(0.5, 0.5)) - Vector2(0, 44), Bastion.left(g, p), Look.GOLD)
	# What a tower would see from here.
	var r: Dictionary = ghost if ghost and ghost.type == "tower" else (Brain.room(g, selected) if selected >= 0 and Brain.room(g, selected).get("type", "") == "tower" else {})
	if r:
		for p: Vector2i in Bastion.view(g, {"id": r.get("id", -1), "x": r.x, "y": r.y}): over.draw_colored_polygon(_diamond(Vector2(p), Vector2.ONE).slice(0, 4), Color(Look.GOLD, 0.13))
		for x: Dictionary in Bastion.survey(g).gates: if Bastion.sees(g, {"id": r.get("id", -1), "x": r.x, "y": r.y}, Vector2(x.at)):
			for p: Vector2i in x.tiles: over.draw_polyline(_diamond(Vector2(p), Vector2.ONE), Look.tone("good"), 2, true)

## The drawing on the ground: while one draws, and faintly while the builders follow it.
func _draw_paper() -> void:
	if not g.has("draft") or War.on(g) or Roam.here(g): return
	var drawing: bool = paper != null and paper.on
	if not drawing and not g.draft.on: return
	if drawing:
		var dust := paper.dust()
		for p: Vector2i in dust: over.draw_colored_polygon(_diamond(Vector2(p), Vector2.ONE).slice(0, 4), dust[p])
	var list := Draft.items(g)
	var held: int = ghost.get("plan", -1)
	for k: String in ["court", "way", "move", "room"]:
		for i: int in list.size():
			var it: Dictionary = list[i]
			if it.k != k or it.id == held: continue
			var mine: bool = drawing and paper.chosen == it.id
			match k:
				"court": DraftArt.court(over, it, mine)
				"way": DraftArt.way(over, it, mine)
				_:
					if k == "move":
						var r := Brain.room(g, it.room)
						# One sees where a few go. Where the whole sect moves the arrows would only be a tangle.
						if r and (_going.size() <= 8 or mine): DraftArt.arrow(over, Vector2(World.room_rect(r).get_center()), Vector2(Draft.rect(it).get_center()))
					DraftArt.building(over, it, mine)
			if drawing and k != "way" and list.size() <= 12: _label(Art.iso(Vector2(it.x, it.y) + Vector2(Draft.size_of(it)) * (0.5 if k != "court" else 0.06)) + Vector2(0, 6), str(i + 1), 18, DraftArt.LINE)

func _draw_over() -> void:
	if g.is_empty(): return
	if palm: palm.draw_ground(over)
	_draw_paper()
	_draw_keep()
	if g.get("flags", []) or paint_flags: _lines()
	if Aegis.home(g) and (g.aegis.up or paint_pillars): AegisView.dome(over, g, paint_pillars)
	for r: Dictionary in g.rooms:
		var size := Vector2(World.room_rect(r).size)
		var c := Art.iso(Vector2(r.x, r.y) + size / 2)
		if not r.done: _bar(c, r.progress, Look.GOLD)
		elif r.has("up"): _bar(c, r.up, Look.tone("good"))
		elif r.has("remake"): _bar(c, r.remake.p, Look.EL.get(Refit.LIST[r.remake.key].el, Look.GOLD))
		if Essence.turned(r) and r.id != selected: over.draw_polyline(_diamond(Vector2(r.x, r.y), size), Color(Look.EL[Essence.element(r)].lightened(0.2), 0.75), 2.5, true)
		if Essence.turned(r) and (sight > 0.5 or r.id == selected): _seal(c - Vector2(0, 26), Essence.element(r))
		if r.id == selected: over.draw_polyline(_diamond(Vector2(r.x, r.y), size), Look.GOLD, 2)
		if sight > 0.5 and r.id != ghost.get("id", -1):
			var s: int = FengShui.score(g, r).score
			_label(c + Vector2(0, 5), "%+d" % s, 24, Look.signed_color(s))
			if r.done: _label(c + Vector2(0, 24), "%d°" % roundi(Climate.air(g, r)), 17, Look.heat(Climate.air(g, r)))
	# In a fight one watches the swords: only the master and whoever was touched are named.
	var fight: bool = not g.enemies.is_empty() and Battle.on(g)
	# In a crowd the newest go without a name until one looks closer.
	var every := _going.size() <= 8 and not Crowd.many(g) or get_viewport().get_canvas_transform().get_scale().x > 1.25
	for d: Dictionary in g.disciples:
		if not figs.has("d%d" % d.id): continue
		var p: Vector2 = figs["d%d" % d.id].position
		if d.id == selected:
			var pts := PackedVector2Array()
			for i in 25: pts.append(p + Vector2.from_angle(i * TAU / 24) * Vector2(17, 8))
			over.draw_polyline(pts, Look.GOLD, 2, true)
		var dear := Cast.close(g, d)
		if (d.id == selected or Myself.is_me(d)) if fight else (every or d.rank > 0 or d.id == selected or d.downed or dear): _label(p + Vector2(0, 18), d.name if Myself.is_me(d) else d.name.get_slice(" ", 1), 14, Look.GOLD if Myself.is_me(d) or dear else Look.TEXT)
		if dear and d.task.get("kind", "") != "sleep": _mark(p + Vector2(0, -72))
		if g.enemies and d.task.get("kind", "") == "fight": _seal(p + Vector2(-23, -64), Elements.strikes(d))
		if d.hp < Person.max_hp(d) * 0.95: _bar(p - Vector2(0, 66), d.hp / Person.max_hp(d), Look.CINNABAR)
	for e: Dictionary in g.enemies:
		if figs.has("e%d" % e.id): 
			_bar(figs["e%d" % e.id].position - Vector2(0, 52), e.hp / e.max_hp, Look.CINNABAR)
			_seal(figs["e%d" % e.id].position + Vector2(-23, -50), e.get("el", ""))
			if e.has("wet") and e.wet.until > g.time: _clings(figs["e%d" % e.id].position + Vector2(24, -52), e.wet)
			if e.has("name"): _label(figs["e%d" % e.id].position + Vector2(0, 18), e.name, 15, Look.CINNABAR.lightened(0.35))
			if e.get("captain", false): _banner(figs["e%d" % e.id].position)
	for u: Dictionary in g.guests:
		if u.title and not fight and figs.has("g%d" % u.id): _label(figs["g%d" % u.id].position + Vector2(0, 18), u.title, 14, Look.GOLD)
	if not fight and get_viewport().get_canvas_transform().get_scale().x > 1.1:
		for u: Dictionary in Mart.folk(g):
			var o := Hearth.home(g, u.home) if u.has("home") else {}
			if o and o.seen and figs.has("k%d" % u.id): _label(figs["k%d" % u.id].position + Vector2(0, 18), o.who.name, 14, Look.MALACHITE.lightened(0.3) if o.regard >= 25 else (Look.CINNABAR.lightened(0.3) if o.regard < -10 else Color("c9b89a")))
	if Below.here(g) and g.below.fields:
		_label(Art.iso(Vector2((g.below.fields[0] as Rect2i).get_center()) + Vector2(0.5, -8.5)), g.below.name, 18, Look.GOLD)
		if get_viewport().get_canvas_transform().get_scale().x > 1.1:
			for x: Dictionary in g.below.houses:
				if x.ash or g.time < x.until: continue
				var o := Below.family(g, x) if x.k == "home" else {}
				if x.k != "home": _label(Art.iso(Vector2(x.x + 1, x.y + 2.2)) + Vector2(0, 16), BelowLore.NEEDS[x.k].name, 14, Look.GOLD)
				elif o and o.seen: _label(Art.iso(Vector2(x.x + 1, x.y + 2.2)) + Vector2(0, 16), "The %s family" % o.fam, 14, Look.MUTED)
	for s: Dictionary in Mart.shops_seen(g): if sight > 0.5: _label(Art.iso(Vector2(s.pos) + Vector2(0.5, 1.4)) + Vector2(0, 20), Mart.title(s), 15, Look.EL[MartLore.TRADES[s.k].el].lightened(0.35))
	roam.over()
	if Commons.home(g) and Commons.lanterns(g) > 0: LifeArt.sky(over, Art.iso(Vector2(Commons.square(g).get("rect", Rect2i(World.center(g), Vector2i.ONE)).get_center())), Time.get_ticks_msec() / 1000.0, Commons.lanterns(g))
	if Precinct.home(g):
		for c: Dictionary in g.courts: _label(Art.iso(Vector2(c.gate) + Vector2(0.5, 0.5)) - Vector2(0, 66), Precinct.title(c), 17, PrecinctArt.TINT[c.kind].lightened(0.2))
	for w: Dictionary in g.wonders:
		if sight > 0.5: _label(Art.iso(Vector2(w.x + 0.5, w.y + 1.4)), Data.WONDERS[w.kind].name, 15, Look.GOLD)
	for t: Dictionary in Giants.of(g):
		if sight > 0.5: _label(Art.iso(Vector2(t.x + 0.5, t.y + 1.4)), Giants.LIST[t.k].name, 15, Look.GOLD)
	if sight > 0.5 and g.get("lake", {}) and not Roam.here(g): _label(Art.iso(Vector2(g.lake.x, g.lake.y - 4)), g.lake.name, 17, Color("a9d6c4"))
	for id: int in _talk:
		if palm and palm.d: break  # the signs over the houses come first
		# Those who come to the market have numbers of their own, and speak below nought.
		var key := "k%d" % -id if id < 0 else ("d%d" % id if figs.has("d%d" % id) else "g%d" % id)
		if figs.has(key): _bubble(figs[key].position - Vector2(0, 66), _talk[id][0], clampf((_talk[id][2] - _talk[id][1]) * 3, 0, 1))
	for b in _bolts:
		var pts := PackedVector2Array([b.a])
		for i in range(1, 5): pts.append((b.a as Vector2).lerp(b.b, i / 5.0) + Vector2(randf_range(-6, 6), randf_range(-6, 6)))
		pts.append(b.b)
		over.draw_polyline(pts, Color("bff8f2", 1 - b.age * 4), 2.5, true)
	for r in _showers:
		var a := clampf(minf(r.age * 3, (3.0 - r.age) * 2), 0, 1)
		var c := Art.iso(r.pos + Vector2(0.5, 0.5))
		for i in 7: over.draw_circle(c + Vector2((i - 3) * 38, -150 + absf(i - 3) * 6 + sin(r.age * 2 + i) * 3), 34 - absf(i - 3) * 4, Color(0.5, 0.56, 0.64, 0.3 * a))
		for i in 90:
			var x := fposmod(i * 71.3, 260.0) - 130
			var fall := fposmod(i * 37.7 + r.age * 420, 150.0)
			var at := c + Vector2(x - fall * 0.12, -140 + fall + sqrt(maxf(0, 1 - pow(x / 130, 2))) * (fposmod(i * 13.1, 120.0) - 60))
			over.draw_line(at, at + Vector2(-1.4, 11), Color(0.75, 0.87, 0.97, 0.6 * a), 1.4)
	for q in _rings:
		var u: float = q.age / 0.5
		var pts := PackedVector2Array()
		for i in 33: pts.append(q.pos + Vector2.from_angle(i * TAU / 32) * Vector2(1, 0.5) * q.wide * sqrt(u))
		over.draw_polyline(pts, Color(q.color, 1 - u), 5 * (1 - u) + 1, true)
	for f in _floats: _label(f.pos - Vector2(0, f.age * 26), f.text, f.get("size", 16), Color(f.color, 1.2 - f.age))
	_powers()
	for at: Vector2 in marks_best + marks:
		var c := Art.iso(at + Vector2(0.5, 0.5))
		var pts := PackedVector2Array()
		var best := at in marks_best
		var wide := (31.0 if best else 22.0) + 3.0 * sin(Time.get_ticks_msec() / 160.0)
		for i in 33: pts.append(c + Vector2.from_angle(i * TAU / 32) * Vector2(1, 0.5) * wide)
		over.draw_polyline(pts, Look.GOLD if best else mark_ink, 5 if best else 3, true)
	for p in paint_plan: over.draw_colored_polygon(_diamond(Vector2(p), Vector2.ONE), Color(Look.GOLD if paint_ok else Look.CINNABAR, 0.5))
	if Layout.drawn(g) and (show_plan or ghost) and not War.on(g) and not Roam.here(g): _plan_lines()
	if ghost:
		var at := Vector2(ghost.x, ghost.y)
		var size := Vector2(World.room_rect(ghost).size)
		var col := Color("8fe08a") if ghost_ok else Look.CINNABAR
		over.draw_colored_polygon(_diamond(at, size), Color(col, 0.35))
		var open: bool = ghost.type in Data.OPEN_AIR
		if ghost.type not in Layout.FIELD: over.draw_colored_polygon(_diamond(Vector2(Roads.door(ghost)), Vector2.ONE), Color(Look.GOLD, 0.45))
		over.draw_texture(Studio.me.inside(ghost) if open else Studio.me.outside(ghost), Art.iso(at) - Studio.room_origin(ghost), Color(1, 1, 1, 0.8))
		over.draw_polyline(_diamond(at, size), col, 3)
		# the front, which feng shui calls south
		var door := Art.iso(at + Vector2(size.x / 2, size.y + 0.25))
		var tip := Art.iso(at + Vector2(size.x / 2, size.y + 0.95))
		over.draw_line(door, tip, Look.GOLD, 4)
		var side := Vector2(8, 4)
		over.draw_colored_polygon(PackedVector2Array([tip + Vector2(-9, 4.5), tip + side, tip - side]), Look.GOLD)

## The plan of the sect as chalk lines: what is still to be built, with its name, and the edge of the court.
func _plan_lines() -> void:
	var of := str([g.layout.kind, g.layout.x, g.layout.y, g.rooms.map(func(r: Dictionary) -> Array: return [r.id, r.x, r.y]), g.edit_n])
	if of != _outs_of:
		_outs_of = of
		_outs = Layout.empty(g)
	var chalk := Color("f3ead2")
	for s: Dictionary in _outs:
		var size := Vector2(Layout.rect(s).size)
		var mine: bool = ghost and Data.ROOMS[ghost.type].w == size.x and Data.ROOMS[ghost.type].h == size.y
		var pts := _diamond(Vector2(s.x, s.y) + Vector2.ONE * 0.08, size - Vector2.ONE * 0.16)
		over.draw_colored_polygon(pts, Color(Look.GOLD if mine else chalk, 0.16))
		over.draw_polyline(pts, Color(Look.GOLD if mine else chalk, 0.85 if mine else 0.55), 2.5 if mine else 1.6, true)
		_label(Art.iso(Vector2(s.x, s.y) + size / 2) + Vector2(0, 5), Data.ROOMS[s.type].name, 14, Color(chalk, 0.9))

## The outline under a touch, or {}.
func outline_at(tile: Vector2i) -> Dictionary:
	if not show_plan or not Layout.drawn(g): return {}
	for s: Dictionary in _outs: if Layout.rect(s).has_point(tile): return s
	return {}

var _nodes_at := {}
var _nodes_key := []

## The tree or stone on this tile, or nothing.
func node_at(p: Vector2i) -> Dictionary:
	var key := [g.nodes.size(), g.nodes[-1].id if g.nodes else -1, g.nodes[0].id if g.nodes else -1]
	if key != _nodes_key:
		_nodes_key = key
		_nodes_at = {}
		for n: Dictionary in g.nodes: _nodes_at[Vector2i(n.x, n.y)] = n
	return _nodes_at.get(p, {})

func _diamond(at: Vector2, size: Vector2) -> PackedVector2Array:
	var h := Art.stands(Vector2i((at + Vector2(0.01, 0.01)).floor()))
	return PackedVector2Array([at, at + Vector2(size.x, 0), at + size, at + Vector2(0, size.y), at].map(func(p: Vector2) -> Vector2: return Art.on_level(p, h)))
