class_name UiKit
## Pure UX helpers and lightweight shared UI widgets for navigation badges,
## room/paint categorization, Wu Xing material synergy, ghost nudging, and disciple cycling.

const BUILD_CATS := ["All", "Living", "Qi", "Craft", "Defense", "Grounds", "Great works"]
const PAINT_CATS := ["Floors", "Walls", "Decor", "Slopes"]

const ROOM_CAT := {
	"dorm": "Living", "long": "Living", "field": "Living", "kitchen": "Living", "garden": "Living",
	"infirmary": "Living", "cellar": "Living", "outer": "Living", "relay": "Living", "depot": "Craft", "great": "Living", "guest": "Living",
	"hall": "Qi", "library": "Qi", "teach": "Qi", "alchemy": "Qi", "frost": "Qi",
	"kiln": "Qi", "altar": "Qi", "stars": "Qi", "ancestral": "Qi",
	"forge": "Craft", "workshop": "Craft", "bank": "Craft", "loom": "Craft", "treasury": "Craft", "market": "Craft", "den": "Craft",
	"bell": "Great works", "lamps": "Great works", "mirror": "Great works", "swordwall": "Great works", "seasons": "Great works",
	"yard": "Defense", "tower": "Defense", "stage": "Defense", "law": "Defense", "cell": "Defense",
}

## Computes actionable badge counts per bottom-nav tab so no tab displays a phantom alert.
static func nav_counts(g: Dictionary, left := Steward.left(g)) -> Dictionary:
	var out := {"people": 0, "board": 0, "world": 0, "stores": 0, "build": 0, "desk": 0}
	if g.is_empty(): return out
	var people_keys := {}
	var world_keys := {}
	for a: Dictionary in left:
		var to: int = int(a.get("to", -99))
		if to >= 0:
			people_keys["d%d" % to] = true
		elif to in [-27, -28, -29, -30]:
			people_keys[str(a.get("key", ""))] = true
		elif to in [-5, -6]:
			people_keys["m%d" % to] = true
		elif to == -13:
			people_keys["core/%s" % str(a.get("key", ""))] = true
		elif to in [-3, -4]:
			out.board += 1
		elif to == -2:
			var k: String = str(a.get("key", ""))
			if k.begins_with("land"): k = "site" + k.trim_prefix("land")
			elif k.begins_with("captive"): k = "trip" + k.trim_prefix("captive")
			world_keys[k] = true
		elif to in [-8, -9, -12]:
			out.stores += 1
		elif to == -10:
			out.build += 1
	for d: Dictionary in g.get("disciples", []):
		if Cultivation.can_break(d) or (int(d.get("stage", 0)) >= 4 and str(d.get("path", "")) == ""):
			people_keys["d%d" % int(d.id)] = true
	for s: Dictionary in g.get("region", {}).get("sites", []):
		if s.get("owner", "") == "us" and not s.get("threat", {}).is_empty():
			world_keys["site%d" % int(s.id)] = true
	for t: Dictionary in g.get("region", {}).get("trips", []):
		if str(t.get("stage", "")) == "lost":
			world_keys["trip%d" % int(t.get("id", 0))] = true
	out.desk = g.tray.list.filter(func(x: Dictionary) -> bool: return not x.has("small")).size() + g.deeds.luck.size() if g.has("tray") and g.has("deeds") else 0
	out.people = people_keys.size()
	out.world = world_keys.size()
	return out

static func badge_label(n: int) -> String:
	if n <= 0: return ""
	return "9+" if n > 9 else str(n)

static func build_category(type: String) -> String:
	return ROOM_CAT.get(type, "Craft")

static func room_matches_category(type: String, cat: String) -> bool:
	if cat == "All": return true
	if cat == "Grounds": return false
	return build_category(type) == cat

static func paint_tools_for(cat: String) -> Array[String]:
	var out: Array[String] = []
	match cat:
		"Floors":
			for f: String in Data.FLOORS: out.append(f)
		"Walls":
			out.append("wall")
		"Decor":
			for o: String in Data.DECOR: out.append(o)
		"Slopes":
			for t: String in Slope.TOOLS: out.append(t)
	return out

static func paint_category_of(tool: String) -> String:
	if tool == "wall": return "Walls"
	if Data.DECOR.has(tool): return "Decor"
	if Slope.TOOLS.has(tool): return "Slopes"
	return "Floors"

## Exact Wu Xing material-to-room Feng Shui delta (+20 feeds, +14 matches, -20 stifles, -6 drains, 0 neutral).
static func material_synergy(room_type: String, mat: String) -> int:
	if not Data.ROOMS.has(room_type) or not Data.MATS.has(mat): return 0
	var el: String = Data.ROOMS[room_type].el
	if el == "": return 0
	var mel: String = Data.MATS[mat].el
	if Data.GENERATES.get(mel, "") == el: return 20
	if mel == el: return 14
	if Data.CONTROLS.get(mel, "") == el: return -20
	if Data.GENERATES.get(el, "") == mel: return -6
	return 0

## Picks the best affordable material when current_mat cannot be afforded or stifles the room's element.
static func best_material(g: Dictionary, room_type: String, current_mat: String) -> String:
	var can_cur := Data.MATS.has(current_mat) and Sim.can_afford(g, Sim.room_cost(room_type, current_mat))
	var cur_syn := material_synergy(room_type, current_mat) if can_cur else -999
	if can_cur and cur_syn >= 0: return current_mat
	var best := ""
	var best_score := -999
	for m: String in Data.MATS:
		if not Sim.can_afford(g, Sim.room_cost(room_type, m)): continue
		var syn := material_synergy(room_type, m)
		if syn > best_score:
			best_score = syn
			best = m
	if best != "": return best
	return current_mat if can_cur else "timber"

## Nudges a building placement ghost by delta tiles, clamped strictly inside map bounds.
static func nudge_ghost(ghost: Dictionary, delta: Vector2i, g: Dictionary) -> Vector2i:
	if ghost.is_empty() or not Data.ROOMS.has(ghost.get("type", "")): return Vector2i.ZERO
	var d: Dictionary = Data.ROOMS[ghost.type]
	var nx := clampi(int(ghost.x) + delta.x, 0, maxi(0, int(g.w) - int(d.w)))
	var ny := clampi(int(ghost.y) + delta.y, 0, maxi(0, int(g.h) - int(d.h)))
	ghost.x = nx
	ghost.y = ny
	return Vector2i(nx, ny)

## Steps to the previous (-1) or next (+1) live disciple ID, safely skipping dead/departed IDs.
static func step_disciple(order: Array, current_id: int, dir: int, live_ids: Array) -> int:
	if live_ids.is_empty(): return -1
	var live_set := {}
	for id: Variant in live_ids: live_set[int(id)] = true
	var clean: Array[int] = []
	for id: Variant in order:
		var i := int(id)
		if live_set.has(i) and not clean.has(i): clean.append(i)
	for id: Variant in live_ids:
		var i := int(id)
		if not clean.has(i): clean.append(i)
	if clean.is_empty(): return -1
	var idx := clean.find(current_id)
	if idx < 0: return clean[0]
	return clean[posmod(idx + (1 if dir >= 0 else -1), clean.size())]

static func divider() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(Look.LINE, 0.38)
	r.custom_minimum_size = Vector2(0, 1)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func badge_pill(count: int) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Look.badge_box())
	var l := Label.new()
	l.text = badge_label(count)
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color("fff8e8"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	p.visible = count > 0
	return p
