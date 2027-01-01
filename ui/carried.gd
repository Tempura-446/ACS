class_name Carried
## The weapon somebody carries, on their back or in their hand, and those that stand on the rack before the forge.
## Simple ones only come out for a fight. What is worth showing is shown: good pieces, those with a name, and those bound to their person.

const LONG := ["spear", "halberd", "staff", "bow", "zither"]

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

## before: called before the body is drawn. On the back it lies behind somebody who faces us, and over somebody who walks away.
static func draw(ci: CanvasItem, d: Dictionary, pose: String, before: bool) -> void:
	var fights := pose == "fight"
	var it: Dictionary = d.get("gear", {}).get("weapon", {}) if fights else shown(d)
	if it.is_empty() or pose == "sit": return
	if before == (fights or pose.begins_with("back")): return
	var pic := picture(it)
	if pic == null: return
	var px := 34.0 if it.kind in LONG else 27.0
	# The pictures lie with the grip at the lower left. On a back the grip looks over the shoulder.
	if fights: ci.draw_set_transform(Vector2(15, -29), 0.25, Vector2.ONE)
	else: ci.draw_set_transform(Vector2(-3, -30), 0.0 if it.kind in LONG else PI * 0.97, Vector2.ONE)
	if it.has("bound") or it.get("famed", ""): ci.draw_circle(Vector2.ZERO, px * 0.5, Color(Look.TIER[it.tier], 0.16), true, -1, true)
	ci.draw_texture_rect(pic, Rect2(Vector2.ONE * -px / 2, Vector2.ONE * px), false)
	ci.draw_set_transform(Vector2.ZERO)

## The best of what nobody carries, for everybody who walks past the forge.
static func on_rack(g: Dictionary) -> Array:
	var all: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.slot == "weapon")
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tier > b.tier if a.tier != b.tier else a.id < b.id)
	return all.slice(0, 5)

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
