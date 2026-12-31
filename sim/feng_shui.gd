class_name FengShui
## Every point of a room's score comes with a reason the player can read.

static func element(type: String, mat: String) -> String:
	var el: String = Data.ROOMS[type].el
	return el if el else Data.MATS[mat].el

## `r` needs type, mat, x, y, and id when the room already exists.
static func score(g: Dictionary, r: Dictionary) -> Dictionary:
	var d: Dictionary = Data.ROOMS[r.type]
	var el := Essence.element(r)
	var mat: String = Data.MATS[r.mat].el
	var why := []
	if d.el or Essence.turned(r):
		var m: String = Data.EL_NAME[mat]
		var e: String = Data.EL_NAME[el]
		if Data.GENERATES[mat] == el:
			why.append(["%s material feeds %s" % [m, e], 20])
		elif mat == el:
			why.append(["%s material matches the room" % m, 14])
		elif Data.CONTROLS[mat] == el:
			why.append(["%s material stifles %s" % [m, e], -20])
		elif Data.GENERATES[el] == mat:
			why.append(["%s material drains %s" % [m, e], -6])

	var q := 0.0
	for j in range(r.y, r.y + d.h):
		for i in range(r.x, r.x + d.w):
			if i >= 0 and j >= 0 and i < g.w and j < g.h:
				q += g.vein[j * g.w + i]
	var ley := roundi(q / (d.w * d.h) * 35)
	if ley:
		why.append(["Ley line beneath", ley])
	if _has(g, r, r.y - 4, r.y - 1, World.ROCK):
		why.append(["Mountain at its back (north)", 10])
	if _has(g, r, r.y + d.h, r.y + d.h + 3, World.WATER):
		why.append(["Water at its front (south)", 10])
	if _has(g, r, r.y - 4, r.y - 1, World.WATER):
		why.append(["Water at its back (north)", -6])

	why.append_array(Slope.why(g, r))
	var near := 0
	var mine := Rect2i(r.x, r.y, d.w, d.h).grow(3)
	for o: Dictionary in g.rooms:
		if o.id == r.get("id", -1) or not mine.intersects(World.room_rect(o)):
			continue
		var oe := Essence.element(o)
		var v := 8 if Data.GENERATES[oe] == el else (-9 if Data.CONTROLS[oe] == el else 0)
		var limited := clampi(near + v, -24, 24)
		if limited != near:
			why.append([("Fed by the %s nearby" if v > 0 else "Stifled by the %s nearby") % Data.ROOMS[o.type].name.to_lower(), limited - near])
		near = limited
	var charm := 0
	for o: Dictionary in g.decor:
		if not mine.has_point(Vector2i(o.x, o.y)): continue
		var oe: String = Data.DECOR[o.kind].el
		var v := 5 if Data.GENERATES[oe] == el else (-6 if Data.CONTROLS[oe] == el else 1)
		var limited := clampi(charm + v, -18, 18)
		if limited != charm:
			why.append(["%s nearby" % Data.DECOR[o.kind].name, limited - charm])
		charm = limited
	var order := Layout.luck(g, r)
	if order: why.append(["Stands where the plan has it", order])
	why.append_array(Precinct.why(g, r))
	why.append_array(Giants.why(g, r))
	why.append_array(Streets.why(g, r))
	why.append_array(QiFlow.why(g, r))
	var total := 0
	for w: Array in why:
		total += w[1]
	if Essence.turned(r):
		var from := why.size()
		Essence.weigh(r, total, why)
		for w: Array in why.slice(from): total += w[1]
	return {"score": total, "why": why}

static func _has(g: Dictionary, r: Dictionary, y0: int, y1: int, kind: int) -> bool:
	for j in range(maxi(0, y0), mini(g.h - 1, y1) + 1):
		for i in range(maxi(0, r.x), mini(g.w, r.x + Data.ROOMS[r.type].w)):
			if g.terrain[j * g.w + i] == kind:
				return true
	return false

static var _lucks := {}  ## room to [the room, step, changes made to the land, score]

## What the place is worth to somebody who is looking for one. A crowd looks all day long, so there the answer holds for two
## hours or until something is built. A page always gets the true sum from `score`.
static func sensed(g: Dictionary, r: Dictionary) -> int:
	if not Crowd.many(g) or not Crowd.thinking(): return score(g, r).score
	var was: Array = _lucks.get(r.id, [])
	if was and is_same(was[0], r) and g.time >= was[1] and g.time - was[1] < 2 * Data.HOUR and was[2] == g.edit_n: return was[3]
	var v: int = score(g, r).score
	_lucks[r.id] = [r, g.time, g.edit_n, v]
	return v

static var _powers := {}  ## room to [the room, step, changes made to the land, power]

## How well work goes in a room. Where many people work it is weighed anew every other hour, and when something is built.
static func power(g: Dictionary, r: Dictionary) -> float:
	if not Crowd.many(g): return _power(g, r)
	var was: Array = _powers.get(r.id, [])
	if was and is_same(was[0], r) and g.time >= was[1] and g.time - was[1] < 2 * Data.HOUR and was[2] == g.edit_n: return was[3]
	var v := _power(g, r)
	_powers[r.id] = [r, g.time, g.edit_n, v]
	return v

static func _power(g: Dictionary, r: Dictionary) -> float:
	return clampf(1.0 + score(g, r).score / 100.0, 0.5, 1.8) * Works.force(r) * Essence.force(g, r)

static func grade(s: int) -> String:
	if s >= 50: return "Blessed"
	if s >= 25: return "Auspicious"
	if s >= 5: return "Fair"
	return "Plain" if s >= -5 else "Ill-omened"

## Percent bonus a hall of one element gives a law of another.
static func harmony(room_el: String, law_el: String) -> int:
	if Data.GENERATES[room_el] == law_el: return 30
	if room_el == law_el: return 20
	return -25 if Data.CONTROLS[room_el] == law_el else 0
