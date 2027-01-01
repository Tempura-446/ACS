class_name Carried
## The weapon somebody carries, on their back or in their hand, and those that stand on the rack before the forge.
## Simple ones only come out for a fight. What is worth showing is shown: good pieces, those with a name, and those bound to their person.

const LONG := ["spear", "halberd", "staff", "bow", "zither"]
const SMALL := ["flute", "fan", "pen", "darts"]
const SWORDS := ["sword", "saber", "flying", "twins"]

static func shown(d: Dictionary) -> Dictionary:
	var it: Dictionary = d.get("gear", {}).get("weapon", {})
	return it if it and (it.tier >= 2 or it.get("famed", "") or it.has("bound") or it.get("unique", "")) else {}

## What the picture of somebody depends on.
static func key(d: Dictionary) -> String:
	var it: Dictionary = d.get("gear", {}).get("weapon", {})
	return "/%s%d%d%s" % [it.kind, it.tier, int(it.has("bound")), it.get("el", "")] if it else ""

static func picture(it: Dictionary) -> Texture2D:
	var t := ItemArt.picture("%s-%s" % [it.kind, it.el if it.get("el", "") in Data.ELS else "plain"])
	return t if t else ItemArt.picture("%s-plain" % it.kind)

## The painted fighters hold a sword. Whoever has something else in their hand stands, and holds that.
static func stance(d: Dictionary, pose: String) -> String:
	return "stand" if pose == "fight" and _held(d).get("kind", "sword") not in SWORDS else pose

static func _held(d: Dictionary) -> Dictionary: return d.get("gear", {}).get("weapon", {})

## before: called before the body is drawn. On the back it lies behind somebody who faces us, and over somebody who walks away.
## What is small hangs at the belt.
static func draw(ci: CanvasItem, d: Dictionary, pose: String, before: bool, at := Vector2.ZERO) -> void:
	var fights := pose == "fight"
	var it := _held(d) if fights else shown(d)
	if it.is_empty() or pose == "sit" or fights and it.kind in SWORDS: return
	var away := pose.begins_with("back")
	var small: bool = it.kind in SMALL
	if small and away or before == (fights or away or small): return
	var pic := picture(it)
	if pic == null: return
	var px := (36.0 if fights else 22.0) if small else (64.0 if it.kind in LONG else 52.0)
	# The pictures lie with the grip at the lower left. On a back the grip looks over the shoulder.
	if fights: ci.draw_set_transform(at + Vector2(18, -30), 0.2)
	elif small: ci.draw_set_transform(at + Vector2(9, -24), PI / 2)
	else: ci.draw_set_transform(at + Vector2(1, -38), 0.0 if it.kind in LONG else PI)
	ci.draw_texture_rect(pic, Rect2(Vector2.ONE * -px / 2, Vector2.ONE * px), false)
	ci.draw_set_transform(at)

## The best of what nobody carries, for everybody who walks past the forge.
static func on_rack(g: Dictionary) -> Array:
	var all: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.slot == "weapon")
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier if a.tier != b.tier else a.id < b.id)
	return all.slice(0, 5)

## A free tile beside each forge, in front of it if there is one.
static func spots(g: Dictionary) -> Dictionary:
	var out := {}
	for r: Dictionary in g.rooms:
		if r.type != "forge" or not r.done: continue
		var q := World.room_rect(r)
		var near := []
		for x in range(q.end.x - 1, q.position.x - 1, -1): near.append(Vector2i(x, q.end.y))
		for y in range(q.end.y - 1, q.position.y - 1, -1): near.append(Vector2i(q.end.x, y))
		for p: Vector2i in near:
			if not World.reachable(g, p.x, p.y) or World.room_at(g, p) or g.decor.any(func(o: Dictionary) -> bool: return Vector2i(o.x, o.y) == p): continue
			out[r.id] = p
			break
	return out

static func rack(ci: CanvasItem, all: Array) -> void:
	var wood := Color("6b4226")
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.4))
	ci.draw_circle(Vector2(0, -2), 34, Color(0, 0, 0, 0.22), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	for x: float in [-32.0, 32.0]:
		ci.draw_line(Vector2(x, 0), Vector2(x, -36), wood.darkened(0.35), 5)
		ci.draw_line(Vector2(x - 1, 0), Vector2(x - 1, -36), wood, 3)
		ci.draw_circle(Vector2(x, -37), 3, Look.GOLD.darkened(0.2), true, -1, true)
	for y: float in [-28.0, -9.0]:
		ci.draw_line(Vector2(-34, y), Vector2(34, y), wood.darkened(0.35), 5)
		ci.draw_line(Vector2(-34, y - 1), Vector2(34, y - 1), wood.lightened(0.12), 2)
	for i in all.size():
		var pic := picture(all[i])
		if pic == null: continue
		ci.draw_set_transform(Vector2(-26 + i * 13, -21), -PI / 4)
		ci.draw_texture_rect(pic, Rect2(-15, -15, 30, 30), false)
	ci.draw_set_transform(Vector2.ZERO)
