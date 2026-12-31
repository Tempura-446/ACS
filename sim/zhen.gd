class_name Zhen
## A formation on its feet 阵法. It has a middle and a front, and it moves as one body. Everyone in it has a place of their own, fixed by the
## kind of formation, and is linked to the places beside it. Nobody leaves it to strike: the links carry their blows further. Whoever falls is replaced from behind.
##
## g.battle.figs: {"us": [figures], "them": [figures]}, the first of them the main one. A figure: {form, at: Vector2, way: Vector2, who: [ids, in the
## order of the places], team (see Teams), up (does it stand well enough to count), hold (how much of it is in place), light (what it gathered), wide, off}

const SPACE := 1.45  ## steps between neighbours
const FAR := 2.2  ## how much further a blow carries from a place that is linked to others
const THEIRS := [0.0, 0.5, 1.0]  ## the same for the others, by difficulty: they come in greater numbers
const WIDE := 1.25  ## how loosely the figures are drawn on the ground
const TOUCH := 1.5  ## the front halts this close to an enemy: two lines meet, they do not walk through each other
const NEAR := 1.3  ## this close to it, one stands in one's place
const PACE := 0.075  ## the walk of the whole body, slower than one alone
const TURN := 0.09  ## how far the outermost of them walk in one step when it turns
const WHOLE := 0.6  ## as much of it has to be in place before it goes on

static func fresh() -> Dictionary: return {"us": [], "them": []}

static func all(g: Dictionary, side: String) -> Array: return g.battle.get("figs", {}).get(side, [])

## The main figure of one side, or {}.
static func of(g: Dictionary, side: String) -> Dictionary:
	var figs := all(g, side)
	return figs[0] if figs else {}

## The figure somebody stands in, or {}.
static func mine(g: Dictionary, side: String, id: int) -> Dictionary:
	for f: Dictionary in all(g, side): if id in f.who: return f
	return {}

## The formation that somebody has the good of, or "".
static func form_of(g: Dictionary, side: String, id: int) -> String:
	var f := mine(g, side, id)
	return f.form if f and f.up else ""

# --- the shapes ---

const STARS := [[1.0, 0.7], [3.2, 1.3], [3.3, -0.6], [1.2, -0.9], [-0.6, 0.9], [-2.1, 1.3], [-3.6, 0.5]]  ## Tianquan first, then the bowl, then the handle

## Where place i of n lies in one figure, from its middle, with the front along `way`.
static func place(form: String, i: int, n: int, way: Vector2) -> Vector2:
	var side := way.orthogonal()
	var left := 1.0 if i % 2 else -1.0
	match form:
		"sword":
			# A wedge: one, two, three abreast, and the strongest is its point.
			var row := 0
			var first := 0
			while i >= first + row + 1:
				first += row + 1
				row += 1
			var wide := mini(row + 1, n - first)
			return way * (_deep(n) * 0.5 - row) * SPACE * 0.9 + side * _out(i - first, wide) * SPACE
		"crane":
			# Two wings, bent forward around whoever stands before them.
			var v := (i + 1) / 2 * SPACE * 0.95
			return side * left * v * 0.92 + way * (v * v * 0.09 - 0.8)
		"geese":
			# One in front, and the others slant away behind, like a flock.
			var v := (i + 1) / 2 * SPACE
			return side * left * v * 0.8 + way * (1.2 - v * 0.6)
		"snake":
			var x := _out(i, n) * SPACE
			return side * x + way * sin(x * 0.75) * 0.8
		"three": return Vector2.from_angle(way.angle() + _turn(i, 3)) * 1.0
		"duck":
			# The leader, then two files: shields, bamboo, spears, spears, forks.
			if i == 0: return way * (n / 4.0) * SPACE * 0.85
			return side * left * 0.85 + way * (n / 4.0 - (i + 1) / 2) * SPACE * 0.85
		"maze":
			var row := i / 4
			return side * ((i % 4) - 1.5 + (0.5 if row % 2 else 0.0)) * 2.1 - way * (row - (ceili(n / 4.0) - 1) / 2.0) * 1.6
		"two":
			# Two eyes inside one ring.
			var r := maxf(2.3, (n - 2) * SPACE / TAU)
			if i < 2: return way.rotated(PI / 4) * (0.8 if i else -0.8)
			return Vector2.from_angle(way.angle() + _turn(i - 2, n - 2)) * r
		"five":
			# Five points of a wheel. Those beyond the fifth stand in a second wheel, between them.
			if i >= 5: return Vector2.from_angle(way.angle() + (i - 5) * TAU / maxi(1, n - 5) + PI / 5) * maxf(3.3, (n - 5) * SPACE / TAU)
			return Vector2.from_angle(way.angle() + _turn(i, mini(n, 5))) * 1.9
		"four":
			var out := way.rotated((i % 4) * PI / 2)
			return out * (2.5 if i < 4 else 2.9) + out.orthogonal() * [0.0, 1.35, -1.35][i / 4]
		"eight": return Vector2.ZERO if i == 0 else Vector2.from_angle(way.angle() + _turn(i - 1, maxi(1, n - 1))) * 2.4
		"dipper": return side * STARS[i][0] + way * STARS[i][1]
		"blood":
			# A heart, and three claws around it.
			if i == 0: return Vector2.ZERO
			return way.rotated([0.0, 2.2, -2.2][(i - 1) % 3] + (i - 1) / 3 * 0.3) * ((i - 1) / 3 + 1) * 1.45
		"nine": return Vector2.ZERO if i == 0 else (way * [1, 0, 0, -1, 1, 1, -1, -1][i - 1] + side * [0, 1, -1, 0, 1, -1, 1, -1][i - 1]) * 1.65
		"stars": return Vector2.from_angle(way.angle() + _turn(i, n)) * (maxf(1.6, n * 1.2 / TAU) + (0.5 if i % 4 in [1, 2] else -0.3))
		"gates": return way.rotated((i % 4) * PI / 2 + PI / 4) * (1.35 + i / 4 * 1.45)
		"grand":
			# One in the middle, and rings of eight, sixteen, twenty-four around them.
			if i == 0: return Vector2.ZERO
			var r := _round_of(i)
			return Vector2.from_angle(way.angle() + (i - 1 - 4 * r * (r - 1)) * TAU / (8 * r)) * (r * 1.55 + 0.4)
	# The tortoise: a closed shell, the shields in front.
	return Vector2.from_angle(way.angle() + _turn(i, n)) * maxf(1.3, n * SPACE / TAU)

## 0, 1, -1, 2, -2 … round a ring, so that the first places are those in front.
static func _turn(i: int, n: int) -> float: return (1 if i % 2 else -1) * ((i + 1) / 2) * TAU / n

static func _out(i: int, wide: int) -> float: return i - (wide - 1) / 2.0

## Which ring of the great formation place i lies in: ring r holds eight times r.
static func _round_of(i: int) -> int:
	var r := 1
	while i > 4 * r * (r + 1): r += 1
	return r

static func _deep(n: int) -> int:
	var row := 0
	while (row + 1) * (row + 2) / 2 < n: row += 1
	return row

## A closed ring over places numbered as in _turn: 0 is beside 1 and 2, 1 beside 3, and the last two meet behind.
static func _ring(from: int, n: int) -> Array:
	var out := []
	if n > 1: out.append([from, from + 1])
	for i in range(2, n): out.append([from + i, from + i - 2])
	if n > 2: out.append([from + n - 1, from + n - 2])
	return out

## Which places of one figure are linked, as pairs.
static func _linked(form: String, n: int) -> Array:
	var out := []
	match form:
		"sword":
			var row := 0
			var first := 0
			while first < n:
				for k in row + 1:
					var i := first + k
					if i >= n: break
					if k: out.append([i, i - 1])
					# to whoever stands to the left and to the right in the row in front
					if row and k > 0: out.append([i, first - row + k - 1])
					if row and k < row: out.append([i, first - row + k])
				first += row + 1
				row += 1
		"crane", "geese": for i in range(1, n): out.append([i, maxi(0, i - 2)])
		"snake": for i in range(1, n): out.append([i, i - 1])
		"duck":
			for i in range(1, n):
				out.append([i, maxi(0, i - 2)])
				if i % 2 == 0: out.append([i, i - 1])
		"maze":
			for i in range(1, n):
				if i % 4: out.append([i, i - 1])
				if i >= 4: out.append([i, i - 4])
		"two":
			if n > 1: out.append([0, 1])
			out.append_array(_ring(2, n - 2))
			if n > 2: out.append([1, 2])
			if n > 3: out.append([0, n - 1])
		"five":
			var one := mini(n, 5)
			out = _ring(0, one)
			if one == 5: out.append_array([[0, 3], [3, 2], [2, 1], [1, 4], [4, 0]])  # the star: each element masters the next but one
			for i in n - 5:
				if n - 5 > 2 or n - 5 == 2 and i == 0: out.append([5 + i, 5 + (i + 1) % (n - 5)])
				out.append([5 + i, [0, 1, 3, 4, 2][roundi(i * 5.0 / (n - 5)) % 5]])
		"four":
			for i in n:
				if i >= 4: out.append([i, i % 4])
				elif i: out.append([i, i - 1])
			if n > 3: out.append([3, 0])
			for i in range(8, n): out.append([i, 4 + (i + 1) % 4])
		"eight":
			out = _ring(1, n - 1)
			for i in range(1, n): out.append([i, 0])
		"dipper": for l: Array in [[1, 0], [2, 1], [3, 2], [3, 0], [4, 0], [5, 4], [6, 5]]: if l[0] < n: out.append(l)
		"blood":
			for i in range(1, n): out.append([i, maxi(0, i - 3)])
			if n > 3: out.append_array([[1, 2], [2, 3], [3, 1]])
		"nine": for l: Array in [[1, 0], [2, 0], [3, 0], [4, 0], [5, 1], [5, 2], [6, 1], [6, 3], [7, 4], [7, 2], [8, 4], [8, 3]]: if l[0] < n: out.append(l)
		"stars":
			out = _ring(0, n)
			for i in range(0, n - 4, 4): out.append([i, i + 4])
		"gates":
			for i in range(1, n): out.append([i, i - 4] if i >= 4 else [i, i - 1])
			if n > 3: out.append([3, 0])
		"grand":
			for i in range(1, n):
				var r := _round_of(i)
				var first := 1 + 4 * r * (r - 1)
				var k := i - first
				if k: out.append([i, i - 1])
				if k == 8 * r - 1: out.append([i, first])
				# Eight ways lead from the middle outwards.
				if k % r == 0: out.append([i, 0 if r == 1 else first - 8 * (r - 1) + k / r * (r - 1)])
		_: out = _ring(0, n)
	return out

# --- who stands where ---

static func spot(form: String, i: int, n: int, way: Vector2) -> Vector2: return place(form, i, n, way)

static func links(form: String, n: int) -> Array: return _linked(form, n)

## How far a figure reaches from its middle, about.
static func width(f: Dictionary) -> float:
	var n: int = f.who.size()
	var v := 0.0
	for i in n: v += place(f.form, i, n, f.way).length_squared()
	return sqrt(v / maxi(1, n)) * WIDE * 1.3

## Those linked to this one who stand in their own places.
static func beside(_g: Dictionary, f: Dictionary, x: Dictionary, all_: Array) -> Array:
	var i: int = f.who.find(x.id) if f else -1
	if i < 0 or not in_place(f, x): return []
	var ids := {}
	for l: Array in links(f.form, f.who.size()):
		if l[0] == i: ids[f.who[l[1]]] = true
		if l[1] == i: ids[f.who[l[0]]] = true
	return all_.filter(func(o: Dictionary) -> bool: return ids.has(o.id) and in_place(f, o))

static func seat(f: Dictionary, id: int) -> Variant:
	if not f: return null
	var i: int = f.who.find(id)
	return null if i < 0 else f.at + spot(f.form, i, f.who.size(), f.way) * WIDE

static func ours(g: Dictionary) -> Array:
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight" and Battle.station(g, d) in ["", "gate"] and not Siege.apart(g, d.id))

static func theirs(g: Dictionary) -> Array:
	return g.enemies.filter(func(e: Dictionary) -> bool: return e.aim == "people" and not e.get("resting", false) and e.get("astray", 0) <= g.time and not Siege.apart(g, e.id))

## The strongest in front. In the Five Elements each point of the wheel is held by another element, as far as there are five.
static func _order(_g: Dictionary, form: String, all_: Array, foe: bool) -> Array:
	var left := all_.duplicate()
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a.max_hp > b.max_hp) if foe else Person.might(a) > Person.might(b))
	if Forms.info(form).way == "shell": left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp > b.hp)
	var out := []
	if form == "five" and not foe:
		for el: String in Data.ELS:
			for d: Dictionary in left:
				if Elements.strikes(d) != el: continue
				out.append(d.id)
				left.erase(d)
				break
	for x: Dictionary in left: out.append(x.id)
	# Their captain does not stand in front: behind the point of the wedge, at the bend of the wings, at the back of a ring.
	for x: Dictionary in all_:
		if not foe or not x.get("captain", false): continue
		out.erase(x.id)
		out.insert(mini(out.size(), {"sword": 4, "crane": 0, "geese": 3, "snake": out.size() / 2, "five": 3, "eight": 0, "nine": 0, "blood": 0, "two": 0, "dipper": 0, "duck": 4}.get(form, out.size())), x.id)
	return out

## Those who fell or left go, the last in the figure steps into the gap, and newcomers join at the end.
static func fill(f: Dictionary, now: Array) -> void:
	var i := 0
	while i < f.who.size():
		if f.who[i] in now: i += 1
		elif i == f.who.size() - 1 or f.who[-1] not in now: f.who.pop_back()
		else: f.who[i] = f.who.pop_back()
	for id: int in now: if id not in f.who: f.who.append(id)

# --- how it moves ---

static func tick(g: Dictionary) -> void:
	var b: Dictionary = g.battle
	if not b.has("figs") or b.figs.us is Dictionary: b.figs = fresh()
	var us := ours(g)
	# When they run, everyone runs after them.
	var chase: bool = b.foe.get("fled", false) or g.enemies.all(func(e: Dictionary) -> bool: return e.aim == "away")
	_side(g, "us", us if (b.order != "back" or Grand.standing(g, "us")) and not chase else [], us, g.enemies)
	var them := theirs(g)
	_side(g, "them", them if b.foe.get("form", "") and not Battle.chief(g).is_empty() else [], them, us if us else g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed))

static func _side(g: Dictionary, side: String, all_: Array, _everyone: Array, against: Array) -> void:
	var b: Dictionary = g.battle
	if all_.size() < 3 or against.is_empty():
		b.figs[side] = []
		if b.has("drawn"): b.drawn.erase(side)
		return
	Teams.draw_up(g, side, all_, against)
	var by := {}
	for x: Dictionary in all_: by[x.id] = x
	var figs: Array = b.figs[side]
	for i in figs.size():
		var f: Dictionary = figs[i]
		var own: Array = f.who.map(func(id: int) -> Dictionary: return by[id])
		f.hold = held(g, f, own)
		f.up = own.size() >= 3 and f.hold >= 0.5
		if f.form != "grand": _tick(g, side, f, figs.slice(0, i), against)

## A new figure. Ours are drawn up between home and the enemy, theirs where they are, and each beside the others.
static func raise(g: Dictionary, side: String, form: String, who: Array, team: Variant, against: Array) -> Dictionary:
	var foe := side == "them"
	var mid := Battle._middle(who)
	var to := Battle._middle(against)
	if not foe and not War.on(g):
		var c := Vector2(World.center(g))
		mid = c + (to - c).limit_length(4)
	var way := (to - mid).normalized()
	var f := {"form": form, "at": mid, "way": way if way else Vector2.DOWN, "who": _order(g, form, who, foe), "team": team, "up": false, "hold": 0.0, "light": 0.0, "off": Vector2.ZERO}
	f.wide = width(f)
	if form == "grand": f.at = Grand.ground(g, side, f)
	else:
		f.at = _free(g, all(g, side), f)
		f.off = f.at - mid
	return f

## The nearest place beside or behind the others where it does not stand in their way.
static func _free(g: Dictionary, figs: Array, f: Dictionary) -> Vector2:
	var side: Vector2 = f.way.orthogonal()
	var step: float = maxf(3.0, f.wide * 1.1)
	for row in 5:
		for k: int in [0, 1, -1, 2, -2, 3, -3]:
			var p: Vector2 = f.at + side * k * step - f.way * row * step
			if (row or k) and not World.reachable(g, roundi(p.x), roundi(p.y)): continue
			if figs.all(func(o: Dictionary) -> bool: return o.at.distance_to(p) >= _apart(f, o)): return p
	return f.at

static func _apart(f: Dictionary, o: Dictionary) -> float: return (f.wide + o.wide) * 0.8

static func _tick(g: Dictionary, side: String, f: Dictionary, before: Array, against: Array) -> void:
	var foe := side == "them"
	# Two teams do not stand in each other's place: the later one makes room.
	for o: Dictionary in before:
		var gap: Vector2 = f.at - o.at
		if gap.length() >= _apart(f, o) * 0.85: continue
		var out: Vector2 = (gap.normalized() if gap.length() > 0.1 else f.way.orthogonal()) * PACE
		var p: Vector2 = f.at + out + out.orthogonal() * 0.4
		if World.reachable(g, roundi(p.x), roundi(p.y)): f.at = p
		break
	var said := {} if foe else Baton.figure(g, f)
	var line: Variant = null if foe or said else (Siege.rally(g, f) if War.on(g) else Bastion.rally(g))
	if line != null:
		f.way = line[1]
		var there: Vector2 = line[0] + f.off
		var step: Vector2 = f.at.move_toward(there, PACE * 2.5)
		if World.reachable(g, roundi(step.x), roundi(step.y)): f.at = step
		return
	var to := _goal(g, f, foe, against)
	if said.get("kind", "") == "foe": to = Baton.foe(g, said).pos
	elif said: to = (said.a as Vector2).lerp(said.b, 0.5)
	if Siege.on(g) and not _met(f, against):
		var bend: Variant = Siege.road(g, f, to)
		if bend != null:
			var on: Vector2 = bend - f.at
			if on.length() > 0.05: f.way = f.way.rotated(clampf(f.way.angle_to(on), -0.06, 0.06))
			f.at = f.at.move_toward(bend, PACE * (1.0 if f.hold >= 0.3 else 0.5))
			return
	if said.get("kind", "") == "line":
		# To the line that was drawn, and there they look the way it does.
		var way: Vector2 = said.way
		f.way = f.way.rotated(clampf(f.way.angle_to(way), -0.12, 0.12))
		if f.at.distance_to(to) < 0.05: return
		var on: Vector2 = f.at.move_toward(to, PACE * (2.0 if f.hold >= 0.3 else 1.0))
		f.at = on if World.reachable(g, roundi(on.x), roundi(on.y)) else _round(g, f.at, to)
		return
	var off: Vector2 = to - f.at
	var turn: float = f.way.angle_to(off) if off.length() > 0.2 else 0.0
	# It turns no faster than those at its edge can walk, only when they are in place, and not for a trifle.
	if absf(turn) > 0.35 and f.hold >= WHOLE:
		var edge := 1.0
		for i in f.who.size(): edge = maxf(edge, spot(f.form, i, f.who.size(), f.way).length() * WIDE)
		f.way = f.way.rotated(clampf(turn, -TURN / edge, TURN / edge))
	var keep := {"point": 0.6, "wing": 1.6, "wheel": 1.2}.get(Forms.info(f.form).way, 1.4) as float
	if side == "us" and g.battle.order == "protect" and before.is_empty(): keep = 0.0
	if off.length() <= keep or absf(turn) > 1.2 or f.hold < WHOLE or _met(f, against): return
	if not foe and g.battle.order == "hold": to = _stand(g, against) + f.off
	var next: Vector2 = f.at.move_toward(to, PACE)
	# Nobody walks through a team that stands in front of them.
	for o: Dictionary in before: if o.at.distance_to(next) < _apart(f, o) * 0.85 and o.at.distance_to(next) < o.at.distance_to(f.at): return
	if World.reachable(g, roundi(next.x), roundi(next.y)): f.at = next
	else: f.at = _round(g, f.at, to)

## Has its front met them? Wings let them in as far as their middle.
static func _met(f: Dictionary, against: Array) -> bool:
	var n: int = f.who.size()
	for i in n:
		if Forms.info(f.form).way == "wing" and f.form != "snake" and i > 2: continue
		var s: Vector2 = f.at + spot(f.form, i, n, f.way) * WIDE
		for x: Dictionary in against: if x.pos.distance_squared_to(s) < TOUCH * TOUCH: return true
	return false

## Where our own line waits when it holds.
static func _stand(g: Dictionary, against: Array) -> Vector2:
	var c: Vector2 = g.away.stand if War.on(g) else Vector2(World.center(g))
	return c if War.on(g) else c + (Battle._middle(against) - c).limit_length(5)

static func _goal(g: Dictionary, f: Dictionary, foe: bool, against: Array) -> Vector2:
	var near: Dictionary = against[0]
	var order: String = "" if foe else g.battle.order
	# One team stands around whoever is to be protected. The others keep the enemy busy.
	if order == "protect" and is_same(f, of(g, "us")):
		var w := Person.find(g, g.battle.ward)
		if w: return w.pos
	if order == "captain":
		var head := Battle.chief(g)
		if head: return head.pos
	if foe and g.battle.foe.get("order", "") == "hunt": for x: Dictionary in against: if x.id == g.battle.foe.get("mark", -1): return x.pos
	for x: Dictionary in against: if x.pos.distance_squared_to(f.at) < near.pos.distance_squared_to(f.at): near = x
	# At whoever is nearest, and those around them.
	var to := Battle._middle(against.filter(func(x: Dictionary) -> bool: return x.pos.distance_to(near.pos) < 4))
	# Left to themselves they meet the enemy near home, and do not chase across the valley.
	if order == "free" and not War.on(g):
		var c := Vector2(World.center(g))
		to = c + (to - c).limit_length(13)
	return to

## Water or rock in the way: the middle goes round it as a walker would.
static func _round(g: Dictionary, at: Vector2, to: Vector2) -> Vector2:
	var way := World.path(g, at, Vector2i(to.round()))
	return at.move_toward(Vector2(way[0]), PACE) if way else at

static func in_place(f: Dictionary, x: Dictionary) -> bool:
	var s: Variant = seat(f, x.id)
	return s != null and x.pos.distance_to(s) <= NEAR

## How much of it stands where it should, from 0 to 1.
static func held(_g: Dictionary, f: Dictionary, who: Array) -> float:
	if not f or f.who.is_empty(): return 0.0
	return who.filter(func(x: Dictionary) -> bool: return in_place(f, x)).size() / float(f.who.size())

## One step towards their own place: by the ways while it is far, straight while it is near.
static func go(g: Dictionary, d: Dictionary, to: Vector2) -> void:
	var far: float = d.pos.distance_to(to)
	if far < 0.05:
		d.task.path = []
		return
	if far < 2.5 and World.reachable(g, roundi(to.x), roundi(to.y)):
		d.task.path = []
		d.pos = d.pos.move_toward(to, Brain.pace(d) * World.pace(g, d.pos) * Flags.drag(g, d.pos, false))
		return
	if d.task.path.is_empty() or int(g.time) % 10 == d.id % 10: d.task.path = World.path(g, d.pos, Vector2i(to.round()))
	Brain.walk(g, d)
