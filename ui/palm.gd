class_name Palm
extends RefCounted
## The Master's Hand on the screen: somebody is held, a cloud carries them under the finger, the places
## where they could do something light up, and what they think of it is seen on their face, not read.

const WAIT := 260  ## how long a finger rests on somebody before they are lifted, in thousandths of a second
const HIGH := 58.0  ## how far above the finger they float, on the screen, so that the thumb does not hide them
const EDGE := 58.0  ## near the rim of the screen the view moves along
const PICTURE := {"build": "things/brick", "farm": "things/hoe", "cook": "things/wok", "alchemy": "things/pestle", "forge": "things/tongs", "make": "things/shuttle",
	"study": "things/inkstone", "teach": "things/inkstone", "train": "things/dummy", "spar": "things/dummy", "meditate": "things/censer", "sleep": "things/pillow",
	"treat": "things/needles", "tend": "things/needles", "trade": "things/abacus", "vault": "things/abacus", "chat": "things/bowl", "settle": "things/bowl", "take": "simples/orchid", "stand": "things/shoe"}

var main: Node
var front := Node2D.new()  ## the cloud and the sign, before everything else
var d := {}  ## whom the hand holds
var at := Vector2.ZERO  ## where their feet are, as drawn
var row := {}  ## the scene they were lifted out of
var places := {}  ## number of a house to what it offers them: {o, r}
var aim := {}  ## what lies under them now: {o, spot, r}
var react := {}  ## number to [yes, seconds]: a bow, or a shaken head
var stroke := PackedVector2Array()  ## what the finger draws on the land, as seen
var picked := {}  ## what that stroke has touched: {nodes, fields}
var notes := {}  ## number to [tone, seconds]: something has happened to them
var known := false  ## the hand has been used before, so nobody needs to be shown
var drawn := false  ## and has pointed at the land before
var _seat := {}  ## the tree the finger is drawn round, while that is being shown
var _age := 0.0
var _tried := false
var _all := false  ## every house has been asked once
var _turn := 0  ## the house that is looked at next
var _air := {}  ## how good every hall is for them, worked out once
var _tex := {}

func setup(m: Node) -> void:
	main = m
	front.z_index = 70
	front.draw.connect(_draw_front)
	m.valley.add_child(front)
	m.valley.palm = self
	known = m.config.get_value("play", "hand", false)
	drawn = m.config.get_value("play", "land", false)

func holds(id: int) -> bool: return not d.is_empty() and d.id == id

## Whether the hand can be used on this map now.
func able() -> bool:
	var g: Dictionary = main.g
	return main.playing and not main.hud.modal and main.tool == "" and main.casting.is_empty() and main.valley.ghost.is_empty() and not main.hud.draft.on \
		and not War.on(g) and not Roam.here(g) and g.trib.is_empty()

## Whoever stands at this point of the picture.
func person_at(c: Vector2, far: float, but := -1) -> Dictionary:
	var out := {}
	for o: Dictionary in main.g.disciples:
		var id := "d%d" % o.id
		if o.id == but or not main.valley.figs.has(id): continue
		var l: float = (main.valley.figs[id].position - Vector2(0, 28)).distance_to(c)
		if l < far:
			far = l
			out = o
	return out

func down() -> void: _tried = false

## Called for every picture. A finger that rests on somebody lifts them.
func tick(dt: float, touch: Dictionary, moved: float, since: int) -> void:
	for id: int in react.keys():
		react[id][1] += dt
		if react[id][1] > 1.1: react.erase(id)
	for id: int in notes.keys():
		notes[id][1] += dt
		if notes[id][1] > 6.0: notes.erase(id)
	if d:
		_age += dt
		if not able() or not main.g.disciples.has(d) or touch.size() != 1: let_go()
		else: _carry(dt, touch.values()[0])
	elif touch.size() == 1 and not _tried and moved < 12 and Time.get_ticks_msec() - since >= WAIT and able():
		_tried = true
		if main.baton.on():
			main.baton.rest()
			return
		var who := person_at(main.canvas_at(touch.values()[0]), main.reach(36.0))
		if who: lift(who)
		elif not main.scenes.lift(main.canvas_at(touch.values()[0])): _begin(main.canvas_at(touch.values()[0]))
	elif main.scenes.held:
		if touch.size() == 1: main.scenes.carry(dt, touch.values()[0])
	elif picked:
		if not able() or touch.size() != 1: _stop()
		else: _draw_on(dt, touch.values()[0])
	front.queue_redraw()

func lift(who: Dictionary) -> void:
	var no := Hand.problem(main.g, who)
	if no:
		react[who.id] = [false, 0.0]
		main.valley.speak(who.id, no, 2.2)
		main.sfx.play("bad", 1.3, -14)
		return
	d = who
	row = Scenes.with(main.g, d)
	_age = 0.0
	places = {}
	_turn = 0
	_all = false
	_air = Hand.air(main.g, d)
	main.hud.stand_aside(true)
	at = main.valley.figs["d%d" % d.id].position
	aim = {}
	main.hud.close_sheet()
	main.sfx.play("rise", 1.5, -14)
	Input.vibrate_handheld(18)
	if not known:
		known = true
		main.config.set_value("play", "hand", true)
		main.save_settings()

func let_go() -> void:
	d = {}
	places = {}
	aim = {}
	main.hud.stand_aside(false)

## Near the rim of the screen the view moves along.
func _slide(dt: float, finger: Vector2) -> void:
	var view: Vector2 = main.get_viewport().get_visible_rect().size
	var way := Vector2(float(finger.x > view.x - EDGE) - float(finger.x < EDGE), float(finger.y > view.y - EDGE) - float(finger.y < EDGE * 2.2))
	if way and _age > 0.35: main.cam.position += way * 420.0 * dt / main.cam.zoom.x

func _carry(dt: float, finger: Vector2) -> void:
	_slide(dt, finger)
	at = at.lerp(main.canvas_at(finger) - Vector2(0, HIGH) / main.cam.zoom.x, 1.0 - exp(-dt * 22.0))
	for i in 1 if _all else 6: survey()
	var was: Array = [aim.get("r", {}).get("id", -1), aim.get("o", {}).get("kind", ""), aim.get("o", {}).get("who", -1)]
	aim = under(at)
	if aim and was != [aim.get("r", {}).get("id", -1), aim.o.kind, aim.o.get("who", -1)] and aim.o.kind != "stand":
		main.sfx.play("tap", 1.4, -16)
		if not aim.o.no: Input.vibrate_handheld(8)

## What the next house would mean to them. A few are asked in every picture, so that none takes long.
func survey() -> void:
	var rooms: Array = main.g.rooms
	if rooms.is_empty(): return
	if _turn >= rooms.size():
		_turn = 0
		_all = true
		var ids := {}
		for r: Dictionary in rooms: ids[r.id] = true
		for id: int in places.keys(): if not ids.has(id): places.erase(id)
	var r: Dictionary = rooms[_turn]
	_turn += 1
	var o := Hand.at_room(main.g, d, r, _air)
	if o: places[r.id] = {"o": o, "r": r}
	else: places.erase(r.id)

## What lies under a point of the picture: a person first, then a tree or a stone, then a house, then the ground.
func under(c: Vector2) -> Dictionary:
	var g: Dictionary = main.g
	var tile := Vector2i(Art.ground_at(c).floor())
	var s := Scenes.under(g, d, Art.ground_at(c))
	if s: return {"o": Scenes.offer(g, d, s), "spot": main.scenes._over(s)}
	var room := {}
	for x: Dictionary in places.values():
		if World.room_rect(x.r).has_point(tile): room = x
	var o := person_at(c - Vector2(0, 28), 15.0 if room else 24.0, d.id)
	if o: return {"o": Hand.at_person(g, d, o), "spot": main.valley.figs["d%d" % o.id].position, "who": o}
	if room: return {"o": room.o, "r": room.r, "spot": Art.iso(Vector2(World.room_rect(room.r).get_center()))}
	for r: Dictionary in g.rooms: if World.room_rect(r).has_point(tile): return {}
	var best := {}
	var far := 30.0
	for dy in range(-2, 3): for dx in range(-2, 3):
		var n: Dictionary = main.valley.node_at(tile + Vector2i(dx, dy))
		if n.is_empty() or n.regrow > g.time: continue
		var l := Art.iso(Vector2(n.x + 0.5, n.y + 0.5)).distance_to(c)
		if l < far:
			far = l
			best = n
	if best: return {"o": Hand.at_node(g, d, best), "spot": Art.iso(Vector2(best.x + 0.5, best.y + 0.5)), "n": best}
	var stand := Hand.at_ground(g, tile)
	return {"o": stand, "spot": Art.iso(Vector2(tile) + Vector2(0.5, 0.5))} if stand else {}

# --- pointing at the land ---

func busy() -> bool: return not d.is_empty() or not picked.is_empty() or not main.scenes.held.is_empty()

## A finger that rests on a tree, a stone or ripe rice begins to draw. What is alike and lies under the stroke, or inside a ring, is marked.
func _begin(c: Vector2) -> void:
	var g: Dictionary = main.g
	var tile := Vector2i(Art.ground_at(c).floor())
	var f := _field(tile)
	if f:
		picked = {"res": "rice", "nodes": {}, "fields": {f.id: f}, "off": false}
	else:
		var n := _near(c, "", main.reach(34.0))
		if n.is_empty(): return
		picked = {"res": Data.NODES[n.kind].res, "nodes": {n.id: n}, "fields": {}, "off": Hand.marks(g).has(n.id)}
	stroke = PackedVector2Array([c])
	_age = 0.0
	main.hud.close_sheet()
	main.hud.stand_aside(true)
	main.sfx.play("tap", 1.5, -12)
	Input.vibrate_handheld(14)

func _field(tile: Vector2i) -> Dictionary:
	for r: Dictionary in main.g.rooms: if r.type in ["field", "garden"] and r.done and r.growth >= 1 and World.room_rect(r).has_point(tile): return r
	return {}

## The tree or stone whose trunk or crown is under a point of the picture.
func _near(c: Vector2, res := "", far := 34.0) -> Dictionary:
	var best := {}
	var wide := 2 if far < 40 else 4
	var tile := Vector2i(Art.ground_at(c + Vector2(0, 12)).floor())
	for dy in range(-wide, wide + 1): for dx in range(-wide, wide + 1):
		var n: Dictionary = main.valley.node_at(tile + Vector2i(dx, dy))
		if n.is_empty() or not Hand.may_mark(main.g, n) or res and Data.NODES[n.kind].res != res: continue
		var l := Art.iso(Vector2(n.x + 0.5, n.y + 0.5)).distance_to(c + Vector2(0, 14))
		if l < far:
			far = l
			best = n
	return best

func _draw_on(dt: float, finger: Vector2) -> void:
	_age += dt
	_slide(dt, finger)
	var c: Vector2 = main.canvas_at(finger)
	if c.distance_to(stroke[-1]) < 6.0: return
	# A quick finger skips over trees: the way between is looked at too.
	var steps := ceili(c.distance_to(stroke[-1]) / 24.0)
	var from := stroke[-1]
	for i in steps: _touch_on(from.lerp(c, (i + 1.0) / steps))
	stroke.append(c)

func _touch_on(c: Vector2) -> void:
	var had: int = picked.nodes.size() + picked.fields.size()
	if picked.res == "rice":
		var f := _field(Vector2i(Art.ground_at(c).floor()))
		if f: picked.fields[f.id] = f
	else:
		var n := _near(c, picked.res, maxf(34.0, 14.0 / main.cam.zoom.x))
		if n: picked.nodes[n.id] = n
	if picked.nodes.size() + picked.fields.size() > had:
		main.sfx.play("tap", 1.3 + minf(0.6, had * 0.04), -17)
		Input.vibrate_handheld(6)

## Whether the stroke comes back to where it began, so that it means everything inside.
func _ring() -> bool:
	if stroke.size() < 8: return false
	var long := 0.0
	for i in range(1, stroke.size()): long += stroke[i].distance_to(stroke[i - 1])
	return long > 150.0 and stroke[0].distance_to(stroke[-1]) < long * 0.22

func _finish() -> void:
	var g: Dictionary = main.g
	if _ring():
		var box := Rect2(stroke[0], Vector2.ZERO)
		for p in stroke: box = box.expand(p)
		if picked.res == "rice":
			for r: Dictionary in g.rooms:
				if r.type in ["field", "garden"] and r.done and r.growth >= 1 and Geometry2D.is_point_in_polygon(Art.iso(Vector2(World.room_rect(r).get_center())), stroke): picked.fields[r.id] = r
		else: for n: Dictionary in g.nodes:
			if Data.NODES[n.kind].res != picked.res or not Hand.may_mark(g, n): continue
			var at_n := Art.iso(Vector2(n.x + 0.5, n.y + 0.5)) - Vector2(0, 14)
			if box.has_point(at_n) and Geometry2D.is_point_in_polygon(at_n, stroke): picked.nodes[n.id] = n
	var nodes: Array = picked.nodes.keys()
	var fields: Array = picked.fields.keys()
	var off: bool = picked.off
	_stop()
	if off:
		Hand.unmark(g, nodes)
		main.sfx.play("tap", 0.8, -11)
		return
	if not drawn:
		drawn = true
		main.config.set_value("play", "land", true)
		main.save_settings()
	for id: int in Hand.point(g, nodes, fields, []): react[id] = [true, 0.0]
	main.sfx.play("good", 1.3, -12)
	Input.vibrate_handheld(14)

func _stop() -> void:
	picked = {}
	stroke = PackedVector2Array()
	main.hud.stand_aside(false)

## Goods that lie waiting under a tapped point. Whoever is free fetches them.
func tap_heap(c: Vector2) -> bool:
	var g: Dictionary = main.g
	if not g.has("goods") or not able(): return false
	for h: Dictionary in g.goods.heaps:
		if (Art.iso(Vector2(h.x + 0.5, h.y + 0.5)) - Vector2(0, 8)).distance_to(c) > main.reach(22): continue
		for id: int in Hand.point(g, [], [], [h.id]): react[id] = [true, 0.0]
		main.sfx.play("good", 1.3, -12)
		return true
	return false

## A small sign over everything that was pointed at, until it is done.
func _draw_marks(ci: CanvasItem) -> void:
	var g: Dictionary = main.g
	if War.on(g) or Roam.here(g): return
	for id: int in Hand.marks(g):
		var n := Crowd.node(g, id)
		if n and n.regrow <= g.time and not picked.get("nodes", {}).has(id): _pin(ci, Art.iso(Vector2(n.x + 0.5, n.y + 0.5)) - Vector2(0, 30), "icons/" + Data.NODES[n.kind].res, Look.GOLD)
	for r: Dictionary in g.rooms: if r.has("wish") and r.growth >= 1: _pin(ci, Art.iso(Vector2(World.room_rect(r).get_center())) - Vector2(0, 18), "things/hoe", Look.GOLD)
	if g.has("goods"): for h: Dictionary in g.goods.heaps: if h.has("wish"): _pin(ci, Art.iso(Vector2(h.x + 0.5, h.y + 0.5)) - Vector2(0, 34), "icons/" + h.res.keys()[0] if h.res else "things/shoe", Look.GOLD)

func _pin(ci: CanvasItem, c: Vector2, what: String, tint: Color) -> void:
	ci.draw_circle(c, 12, tint)
	ci.draw_circle(c, 10.5, Look.LACQUER.darkened(0.4))
	var tex := _image(what)
	if tex: ci.draw_texture_rect(tex, Rect2(c - Vector2(8.5, 8.5), Vector2(17, 17)), false)

func _image(what: String) -> Texture2D:
	if not _tex.has(what): _tex[what] = Tile.picture(what)
	return _tex[what]

func _draw_stroke() -> void:
	var tint := Look.CINNABAR.lightened(0.15) if picked.off else Look.GOLD
	if stroke.size() > 1:
		if _ring():
			var hull := Geometry2D.convex_hull(stroke)
			if hull.size() > 3: front.draw_colored_polygon(hull.slice(0, -1), Color(tint, 0.13))
		front.draw_polyline(stroke, Color(Look.INK, 0.5), 9.0 / main.cam.zoom.x, true)
		front.draw_polyline(stroke, tint, 5.0 / main.cam.zoom.x, true)
	for n: Dictionary in picked.nodes.values(): _pin(front, Art.iso(Vector2(n.x + 0.5, n.y + 0.5)) - Vector2(0, 30), "icons/" + Data.NODES[n.kind].res, tint)
	for r: Dictionary in picked.fields.values():
		var p: PackedVector2Array = main.valley._diamond(Vector2(r.x, r.y), Vector2(World.room_rect(r).size))
		front.draw_colored_polygon(p.slice(0, 4), Color(tint, 0.25))
		front.draw_polyline(p, tint, 3, true)
		_pin(front, Art.iso(Vector2(World.room_rect(r).get_center())) - Vector2(0, 18), "things/hoe", tint)

## The finger is lifted, and whoever was held is set down.
func release() -> void:
	if main.scenes.held:
		main.scenes.release()
		return
	if picked:
		_finish()
		return
	if d.is_empty(): return
	var who := d
	var goal := aim
	let_go()
	if goal.is_empty(): return
	var r := Hand.drop(main.g, who, goal.o)
	# Carried far enough away, one of two who quarrel has nobody left to quarrel with.
	if row and r.yes and who.pos.distance_to(Vector2(row.at)) > 3.0 and Scenes.part(main.g, row): react[who.id] = [false, 0.0]
	if goal.o.kind != "stand" or not r.yes: react[who.id] = [r.yes, 0.0]
	if r.line: main.valley.speak(who.id, r.line, 2.4)
	main.sfx.play("good" if r.yes and goal.o.kind != "stand" else ("tap" if r.yes else "bad"), 1.2, -11)
	Input.vibrate_handheld(14 if r.yes else 40)

# --- the picture ---

## Changes how somebody stands, after the valley has placed them.
func pose(who: Dictionary, f: Node2D) -> void:
	if holds(who.id):
		f.position = at + Vector2(0, -6 + sin(_age * 3.0) * 2.0)
		f.rotation = sin(_age * 2.1) * 0.05
		f.z_index = 69
		f.modulate = Color.WHITE
		return
	if f.z_index == 69: f.z_index = 0
	if not react.has(who.id): return
	var t: float = react[who.id][1]
	if react[who.id][0]:
		if t < 0.7: f.rotation = sin(t / 0.7 * PI) * 0.42 * signf(f.scale.x)
	elif t < 0.8: f.scale.x = 1.0 if int(t * 10.0) % 2 == 0 else -1.0

func _tint(o: Dictionary) -> Color:
	if o.no: return Look.CINNABAR
	return Look.tone("good") if o.fit < 0 or o.fit >= 55 else (Look.GOLD if o.fit >= 28 else Color("d98a4a"))

## Lies on the ground, under people and roofs' signs: the places, and the way from where they stood.
func draw_ground(ci: CanvasItem) -> void:
	_draw_marks(ci)
	if d.is_empty(): return
	var beat := 0.5 + 0.5 * sin(_age * 4.0)
	for s: Dictionary in main.g.scenes:
		if s.who.has(d.id) or s.kind == "one" or s.id == "rain" or s.kind == "pair" and not Scenes.there(main.g, s): continue
		var about := PackedVector2Array()
		for i in 33: about.append(Art.iso(Scenes.spot(main.g, s) + Vector2(0.5, 0.5)) + Vector2.from_angle(i * TAU / 32) * Vector2(1, 0.5) * (40 + 4 * beat))
		ci.draw_colored_polygon(about.slice(0, 32), Color(Look.GOLD, 0.12 + 0.08 * beat))
		ci.draw_polyline(about, Look.GOLD, 2.5, true)
	for x: Dictionary in places.values():
		if x.o.no: continue
		var here: bool = aim.get("r", {}).get("id", -1) == x.r.id
		var p: PackedVector2Array = main.valley._diamond(Vector2(x.r.x, x.r.y), Vector2(World.room_rect(x.r).size))
		var c := _tint(x.o)
		ci.draw_colored_polygon(p.slice(0, 4), Color(c, 0.34 if here else 0.1 + 0.08 * beat))
		ci.draw_polyline(p, Color(c, 1.0 if here else 0.7), 4.0 if here else 2.0, true)
	if aim.is_empty(): return
	var c := _tint(aim.o)
	if not aim.has("r"):
		var ring := PackedVector2Array()
		for i in 25: ring.append(aim.spot + Vector2.from_angle(i * TAU / 24) * Vector2(20, 10) * (1.0 + 0.1 * beat))
		ci.draw_polyline(ring, c, 2.5, true)
	elif aim.o.no: ci.draw_polyline(main.valley._diamond(Vector2(aim.r.x, aim.r.y), Vector2(World.room_rect(aim.r).size)), Color(c, 0.9), 3, true)
	# From where they stood to where they would go.
	var a := Art.iso(d.pos + Vector2(0.5, 0.5))
	var long := a.distance_to(aim.spot)
	var step := 16.0
	var k := fmod(_age * 30.0, step)
	while k < long - 14.0:
		ci.draw_circle(a.lerp(aim.spot, k / long), 2.4, Color(c, 0.75))
		k += step

func _draw_front() -> void:
	if main.g.is_empty(): return
	if picked:
		_draw_stroke()
		return
	if d.is_empty():
		for id: int in notes: if main.valley.figs.has("d%d" % id): _note(main.valley.figs["d%d" % id].position - Vector2(0, 88), notes[id][0], notes[id][1])
		_show_how()
		return
	var z: float = maxf(main.cam.zoom.x, 0.35)
	for x: Dictionary in places.values():
		if not x.o.no and (x.o.fit >= 0 or d.rest < 45) and aim.get("r", {}).get("id", -1) != x.r.id: _sign(Art.iso(Vector2(World.room_rect(x.r).get_center())) - Vector2(0, 30), x.o, 0.85 / z, false)
	_cloud(at + Vector2(0, 2))
	if aim.is_empty(): return
	# Over their head, but never off the screen or behind the bars above.
	var by: Transform2D = main.get_viewport().get_canvas_transform()
	var view: Vector2 = main.get_viewport().get_visible_rect().size
	var over: Vector2 = by.affine_inverse() * (by * (at - Vector2(0, 96)) - Vector2(0, 26)).clamp(Vector2(84, 206), view - Vector2(84, 40))
	_sign(over, aim.o, 1.25 / z, true)

## A small cloud under their feet.
func _cloud(c: Vector2) -> void:
	for i in 2: StatureArt.cloud(front, c + Vector2(sin(_age * 2.2 + i * 2.0) * 2.0, 3 - i * 2), 24.0 + sin(_age * 2.6 + i) * 1.4, 1.0)

## The tool of the trade and how well they would do; over the place in question also whether they want to.
func _sign(c: Vector2, o: Dictionary, k: float, near: bool) -> void:
	var font := preload("res://fonts/alegreya-sans-latin-700-normal.woff2") as Font
	var tint := _tint(o)
	var want: String = "icons/" + o.res if o.has("res") else PICTURE.get(o.kind, "things/shoe")
	var tex := _image(want)
	var num := "" if o.no or o.fit < 0 else str(o.fit)
	var face: bool = near and not o.no and o.kind not in ["stand", "sleep"] and not Myself.is_me(d)
	var wide := 30.0 + (font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 6 if num else 0.0) + (27.0 if face or o.no else 0.0)
	front.draw_set_transform(c, 0, Vector2(k, k))
	var box := Rect2(-wide / 2 - 3, -17, wide + 6, 34)
	front.draw_style_box(Look.box(Color(Look.LACQUER.darkened(0.4), 0.94 if near else 0.8), 17, 0, tint, 2), box)
	var x := -wide / 2
	if tex: front.draw_texture_rect(tex, Rect2(x, -14, 28, 28), false)
	x += 31
	if num:
		front.draw_string(font, Vector2(x, 7), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, tint.lightened(0.25))
		x += font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 5
	if o.no:
		for s: float in [-1.0, 1.0]: front.draw_line(Vector2(x + 5, -7 * s), Vector2(x + 19, 7 * s), Look.CINNABAR.lightened(0.15), 3.5, true)
	elif face: _face(Vector2(x + 11, 0), Hand.odds(main.g, d, o))
	if near:
		var text := Zh.of(o.no if o.no else Hand.NAMES.get(o.kind, ""))
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		front.draw_string_outline(font, Vector2(-w / 2, -23), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(Look.INK, 0.9))
		front.draw_string(font, Vector2(-w / 2, -23), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("fff3da"))
	front.draw_set_transform(Vector2.ZERO)

## Glad, in two minds, or unwilling.
func _face(c: Vector2, odds: int) -> void:
	var tint := Look.tone("good") if odds >= 70 else (Look.GOLD if odds >= 40 else Look.CINNABAR.lightened(0.15))
	front.draw_circle(c, 11, tint)
	for s: float in [-1.0, 1.0]: front.draw_circle(c + Vector2(4 * s, -3), 1.7, Look.INK)
	if odds >= 70: front.draw_arc(c + Vector2(0, 0.5), 5.5, 0.35, PI - 0.35, 10, Look.INK, 2, true)
	elif odds >= 40: front.draw_line(c + Vector2(-4.5, 4.5), c + Vector2(4.5, 4.5), Look.INK, 2, true)
	else: front.draw_arc(c + Vector2(0, 8.5), 5.5, PI + 0.45, TAU - 0.45, 10, Look.INK, 2, true)

## A gold star for good news over somebody's head, a red mark for bad.
func _note(c: Vector2, tone: String, t: float) -> void:
	var a := clampf(minf(t * 5.0, (6.0 - t) * 2.0), 0.0, 1.0)
	c.y -= absf(sin(t * 4.0)) * 6.0 * maxf(0.0, 1.0 - t * 0.6)
	front.draw_circle(c, 12, Color(Look.INK, 0.85 * a))
	if tone == "bad":
		front.draw_line(c + Vector2(0, -7), c + Vector2(0, 2), Color(Look.CINNABAR.lightened(0.2), a), 4, true)
		front.draw_circle(c + Vector2(0, 7), 2.4, Color(Look.CINNABAR.lightened(0.2), a))
		return
	var star := PackedVector2Array()
	for i in 10: star.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * (9.0 if i % 2 == 0 else 4.0))
	front.draw_colored_polygon(star, Color(Look.GOLD, a))

## Until the hand has been used once, a finger shows how, over whoever stands nearest to the middle of the picture.
func _show_how() -> void:
	if not able() or not main._touch.is_empty() or main.hud.sheet.visible: return
	if known:
		if not drawn and main.g.goal >= 2: _show_ring()
		return
	var mid: Vector2 = main.canvas_at(main.get_viewport().get_visible_rect().size * 0.5)
	var o := person_at(mid, 260.0)
	if o.is_empty() or Hand.problem(main.g, o): return
	var c: Vector2 = main.valley.figs["d%d" % o.id].position - Vector2(0, 28)
	var t := fmod(Time.get_ticks_msec() / 1000.0, 2.4) / 2.4
	var up := smoothstep(0.35, 0.8, t) * 26.0
	var a := 1.0 - smoothstep(0.85, 1.0, t)
	front.draw_arc(c, 24.0 + 5.0 * sin(t * TAU), -PI / 2, -PI / 2 + TAU * minf(1.0, t / 0.35), 32, Color(Look.GOLD, a), 3, true)
	_finger(c + Vector2(10, 14 - up), a)

## Later the finger rests on a tree and goes round it once, until the player has done the same.
func _show_ring() -> void:
	var mid: Vector2 = main.canvas_at(main.get_viewport().get_visible_rect().size * 0.5)
	if _seat.is_empty() or not Hand.may_mark(main.g, _seat) or Art.iso(Vector2(_seat.x + 0.5, _seat.y + 0.5)).distance_to(mid) > 320.0:
		_seat = {}
		if Engine.get_frames_drawn() % 30: return
		var far := 260.0
		for n: Dictionary in main.g.nodes:
			var l := Art.iso(Vector2(n.x + 0.5, n.y + 0.5)).distance_to(mid)
			if l < far and Data.NODES[n.kind].res == "wood" and Hand.may_mark(main.g, n):
				far = l
				_seat = n
		if _seat.is_empty(): return
	var c := Art.iso(Vector2(_seat.x + 0.5, _seat.y + 0.5)) - Vector2(0, 14)
	var t := fmod(Time.get_ticks_msec() / 1000.0, 3.4) / 3.4
	var a := 1.0 - smoothstep(0.88, 1.0, t)
	var on := smoothstep(0.2, 0.8, t)
	var line := PackedVector2Array()
	for i in int(on * 40) + 1: line.append(c + Vector2.from_angle(PI / 2 + i * TAU / 40) * Vector2(44, 34))
	if line.size() > 1: front.draw_polyline(line, Color(Look.GOLD, a), 4, true)
	else: front.draw_arc(line[0], 14, -PI / 2, -PI / 2 + TAU * t / 0.2, 24, Color(Look.GOLD, a), 3, true)
	_finger(line[-1], a)

func _finger(tip: Vector2, a: float) -> void:
	for s in 2:
		var c2 := Color(Look.INK if s == 0 else Color("fff0d8"), a)
		var g2 := 1.6 if s == 0 else 0.0
		front.draw_line(tip, tip + Vector2(6, 20), c2, 8 + g2 * 2, true)
		front.draw_circle(tip, 4 + g2, c2)
		front.draw_circle(tip + Vector2(10, 25), 10 + g2, c2)
