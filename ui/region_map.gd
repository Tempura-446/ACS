class_name RegionMap
extends Control
## The scroll of the lands around the valley: what stands on it, and where the fingers go. How it looks is in `region_art.gd`.
## Tap a place to choose it, drag to move, pinch or turn the wheel to come closer.

const SIZE := Vector2(784, 860)  ## the size of the world in its own units; the places in every save are kept in them
const NEAR := 6.0
const USUAL := 2.0  ## how close one stands when the map is opened: the home province fills the view
signal chosen(id: int)
signal met(id: int)  ## somebody on the road was tapped
static var _last := {}  ## how the map was left, for the next time it is opened
var g: Dictionary
var picked := -1:
	set(v):
		picked = v
		queue_redraw()
var mover := -1:
	set(v):
		mover = v
		queue_redraw()
var zoom := USUAL
var _due := 0.0
var middle := SIZE / 2  ## the point of the world in the middle of the view
var _press := Vector2.INF
var _moved := false
var _fingers := {}

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clip_contents = true

func _ready() -> void:
	_fit()
	get_viewport().size_changed.connect(_fit)
	if g and _last.get("seed", -1) == int(g.seed): look_at_place(_last.middle, _last.zoom)

func _exit_tree() -> void:
	if g: _last = {"seed": int(g.seed), "zoom": zoom, "middle": middle}

## Shrinks to leave room for the panel below it.
func _fit() -> void:
	var view := get_viewport().get_visible_rect().size
	var k := minf(1.0, minf((view.x - 34) / SIZE.x * 2, (view.y - 34 if view.x > view.y else view.y * 0.5) / SIZE.y * 2))
	custom_minimum_size = SIZE / 2 * k
	queue_redraw()

# --- where things are on the screen ---

func _k() -> float:
	var w := size.x if size.x > 0.0 else custom_minimum_size.x
	return w / SIZE.x

func to_view(p: Vector2) -> Vector2:
	return (p - middle) * _k() * zoom + SIZE * _k() / 2

func to_world(at: Vector2) -> Vector2:
	return (at - SIZE * _k() / 2) / (_k() * zoom) + middle

func look_at_place(p: Vector2, z: float) -> void:
	zoom = clampf(z, 1.0, NEAR)
	var half := SIZE / 2 / zoom
	middle = p.clamp(half, SIZE - half)
	queue_redraw()

## Comes closer without the point under the fingers moving away.
func _zoom_at(at: Vector2, by: float) -> void:
	var p := to_world(at)
	zoom = clampf(zoom * by, 1.0, NEAR)
	look_at_place(middle + p - to_world(at), zoom)

# --- roads ---

## Smooth arched quadratic-Bezier path between two map coordinates.
static func trail_points(a: Vector2, b: Vector2, steps := 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := maxi(1, steps)
	var d := b - a
	var dist := d.length()
	var perp := Vector2(-d.y, d.x).normalized() if dist > 0.001 else Vector2.ZERO
	if perp.y > 0.0: perp = -perp
	var ctrl := a.lerp(b, 0.5) + perp * clampf(dist * 0.16, 10.0, 32.0)
	for i in range(n + 1):
		var t := i / float(n)
		var it := 1.0 - t
		out.append(a * (it * it) + ctrl * (2.0 * it * t) + b * (t * t))
	return out

# --- fingers ---

func _gui_input(e: InputEvent) -> void:
	if g.is_empty() or _k() <= 0.0: return
	if e is InputEventScreenTouch:
		if e.pressed: _fingers[e.index] = e.position
		else: _fingers.erase(e.index)
		if _fingers.size() > 1: _moved = true
	elif e is InputEventScreenDrag:
		if not _fingers.has(e.index): return
		if _fingers.size() == 2:
			var other: Vector2 = _fingers[_fingers.keys().filter(func(i: int) -> bool: return i != e.index)[0]]
			var before: Vector2 = _fingers[e.index]
			_zoom_at((other + e.position) / 2, clampf(other.distance_to(e.position) / maxf(20, other.distance_to(before)), 0.5, 2.0))
			look_at_place(middle - (e.position - before) / 2 / (_k() * zoom), zoom)
		elif _fingers.size() == 1 and (_moved or _press.distance_to(e.position) > 16):
			_moved = true
			look_at_place(middle - (e.position - _fingers[e.index]) / (_k() * zoom), zoom)
		_fingers[e.index] = e.position
	elif e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if e.pressed: _zoom_at(e.position, 1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.15)
			accept_event()
			return
		if e.button_index != MOUSE_BUTTON_LEFT: return
		if e.pressed:
			_press = e.position
			_moved = false
			return
		if _moved or _press.distance_to(e.position) > 16: return
		var who := mover_at(e.position)
		if who >= 0:
			met.emit(who)
			return
		var got := at_point(e.position)
		if got >= 0: chosen.emit(got)

## The place under a finger, or -1.
func at_point(at: Vector2) -> int:
	var best := 60.0 * _k()
	var got := -1
	for s: Dictionary in g.region.sites:
		var far := to_view(Vector2(s.x, s.y)).distance_to(at)
		if far < best:
			best = far
			got = s.id
	return got

## Somebody on the road under a finger, unless a place is nearer to it. -1 for nobody.
func mover_at(at: Vector2) -> int:
	var best := 44.0 * _k()
	var place := at_point(at)
	if place >= 0: best = minf(best, to_view(Lands.spot(g, place)).distance_to(at))
	var got := -1
	for m: Dictionary in Afoot.all_seen(g):
		var far := to_view(Afoot.pos(g, m)).distance_to(at)
		if far < best:
			best = far
			got = m.id
	return got

## Something always moves out there, but not so fast that a phone has to draw all of it every frame.
func _process(dt: float) -> void:
	_due -= dt
	if g.is_empty() or _due > 0: return
	_due = 0.05
	queue_redraw()

# --- what there is to see ---

## Everything the picture needs to know, without a rule in it. A place nobody has found says nothing about itself.
func facts() -> Dictionary:
	var out := {"seed": int(g.seed), "season": Cultivation.season(g)[0], "places": [], "roads": [], "skies": Skies.fronts(g), "movers": []}
	var bell: String = Demonic.sect(g)
	for s: Dictionary in g.region.sites:
		var gate: bool = not g.get("realm", {}).is_empty() and g.realm.site == s.id
		var p := {"id": s.id, "at": Vector2(s.x, s.y), "known": s.known, "kind": s.kind if s.known else "mist", "sort": ("lodge" if s.has("small") else s.get("sort", "")) if s.known else "", "land": Lands.biome(s) if s.known else "",
			"town": s.known and Town.is_town(s), "sect": s.sect, "el": Sects.ALL[s.sect].el if s.sect else "", "demonic": s.sect != "" and s.sect == bell,
			"owner": s.owner if s.known else "", "owner_el": Sects.ALL[s.owner].el if s.owner not in ["", "us"] else "", "threat": not s.threat.is_empty() and s.owner == "us",
			"treasure": not Relics.here(g, s.id).is_empty() or Hunt.here(g, s.id), "gate": g.realm.el if gate else "", "gate_open": gate and g.realm.state != "near", "ready": s.ready <= g.time,
			"picked": s.id == picked, "label": "", "tone": "", "relay": s.known and s.get("relay", false)}
		if s.known and Concord.open(g) and g.concord.veins.has(s.id): p.vein_el = g.concord.veins[s.id].el
		if s.kind == "seat":
			var rel: float = g.sects[s.sect].rel
			p.label = s.name
			p.tone = "good" if rel >= 25 else ("bad" if rel <= -15 else "")
		elif g.peak and g.peak.site == s.id:
			p.label = g.peak.name
			p.tone = "gold"
		elif s.known and (p.picked or zoom > 1.6): p.label = s.name if zoom > 2.8 or p.picked else Region.word(s)
		out.places.append(p)
	if Concord.open(g):
		out.leagues = g.concord.leagues.map(func(l: Dictionary) -> Dictionary: return {"head": l.head, "of": l.of, "el": Sects.ALL[l.head].el if l.head != "us" else ""})
		if Nine.on(g):
			out.capital = {"at": Nine.CAPITAL}
			if g.concord.next: out.assembly = {"at": Nine.ASSEMBLY}
	out.home = {"id": -1, "at": Region.HOME, "known": true, "kind": "home", "sort": "", "land": "", "town": false, "sect": "", "el": "", "demonic": false, "owner": "", "owner_el": "", "threat": false,
		"treasure": false, "gate": "", "gate_open": false, "ready": true, "picked": false, "label": g.sect, "tone": "gold", "relay": false}
	for t: Dictionary in g.region.trips:
		if t.stage == "kept" or t.stage == "roam" and Upper.on(g): continue
		var ends := Afoot.trip_ends(g, t)
		var u := clampf((g.time - t.start) / maxf(1.0, t.at - t.start), 0.0, 1.0)
		out.roads.append({"from": ends[0], "to": ends[1], "at": 1.0 - u if t.stage == "back" else u, "walk": t.stage == "roam", "ride": "sword" if t.get("ride", "") == "void" else t.get("ride", "foot"), "n": maxi(1, t.get("party", []).size()),
			"left": (ends[1].x < ends[0].x) != (t.stage == "back"), "robe": t.get("party", []).slice(0, 3).map(func(d: Dictionary) -> Color: return Painter.robe(d))})
		# The master alone on the road leads nobody whose colours could be shown.
		if out.roads[-1].robe.is_empty(): out.roads[-1].erase("robe")
	for m: Dictionary in Afoot.all_seen(g):
		var a := Lands.spot(g, m.from)
		var b := Lands.spot(g, m.to)
		out.movers.append({"id": m.id, "kind": m.kind, "at": Afoot.pos(g, m), "from": a, "to": b, "part": clampf((g.time - m.start) / maxf(1.0, m.at - m.start), 0, 1), "left": b.x < a.x,
			"sect": m.sect, "el": Sects.ALL[m.sect].el if m.sect else "", "trouble": Afoot.trouble(g, m), "picked": m.id == mover})
	return out

func _draw() -> void:
	if g.is_empty() or not is_instance_valid(Studio.me) or _k() <= 0.0: return
	var f := facts()
	var k := _k() * zoom
	draw_set_transform(to_view(Vector2.ZERO), 0, Vector2.ONE * k)
	RegionArt.land(self, f)
	ProvinceArt.draw(self, zoom)
	var now := Time.get_ticks_msec() / 1000.0
	for r: Dictionary in f.roads: RegionArt.road(self, r)
	for m: Dictionary in f.movers: if m.picked: RegionSigns.way(self, m.from, m.to, m.part)
	# Signs and names grow slower than the land, so there is more room between them the closer one looks.
	var sign := _k() * 2 * pow(zoom / USUAL, 0.5)
	var name := _k() * 2 * pow(zoom / USUAL, 0.2)
	var all: Array = f.places + [f.home]
	for p: Dictionary in all:
		draw_set_transform(to_view(p.at), 0, Vector2.ONE * sign)
		RegionArt.place(self, p, now)
		if p.get("relay", false): TravelArt.post(self, now)
	draw_set_transform(to_view(Vector2.ZERO), 0, Vector2.ONE * k)
	for s: Dictionary in f.skies: RegionSigns.sky(self, s, now)
	for m: Dictionary in f.movers:
		draw_set_transform(to_view(m.at), 0, Vector2.ONE * sign * 1.2)
		RegionSigns.mover(self, m, now)
	for p: Dictionary in all:
		if p.label == "": continue
		var at := to_view(p.at)
		if not Rect2(Vector2.ZERO, SIZE * _k()).has_point(at): continue
		draw_set_transform(at + Vector2(0, 24 * (sign - name)), 0, Vector2.ONE * name)
		RegionArt.label(self, p, Vector2(at.x, SIZE.x * _k() - at.x) / name)
	for r: Dictionary in f.roads:
		draw_set_transform(to_view(Lands.trail(r.from, r.to, r.at)), 0, Vector2.ONE * sign)
		TravelArt.party(self, r, now)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
