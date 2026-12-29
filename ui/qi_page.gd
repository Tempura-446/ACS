class_name QiPage
extends RefCounted
## Feng shui of the whole mountain 风水大局: how much of the sect the Qi reaches, what stops it, and which courts feed each other.

const FIX := {
	"Its door opens on a wall, and no Qi comes in": "Move the house, or whatever stands before its door.",
	"No Qi finds its door": "Lay a way to its door. Ways carry Qi three times as far as bare ground.",
	"A long straight way runs at its door": "Put a wall or a bend in the way before the door.",
	"A court beside its own stifles it": "Turn one of the two courts to another purpose, or move it.",
}

var h: Hud
var g: Dictionary:
	get: return h.g

static func open(land: Dictionary) -> bool: return land.goal > 0 and QiFlow.home(land)

func show() -> void:
	h.close_modal()
	h._open_sheet("qi", "Feng shui of the mountain 风水大局", func() -> String: return str([g.edit_n, g.rooms.size(), g.walls.size(), g.floors.size(), g.get("courts", []).size(), h.main.valley.want_sight]), _body)

func _body() -> void:
	h.hint("qi", "Qi rises where a ley line leaves the rock, and runs down to your doors. It runs far along ways and water, badly over bare ground, and never through a wall or a house.")
	var on: bool = h.main.valley.want_sight
	h.body.add_child(h.btn("Hide the flow of Qi" if on else "Show the flow of Qi", func() -> void:
		h.main.valley.want_sight = not on
		if not on: h.close_sheet(), not on))
	var all := []
	var bad := {}
	for r: Dictionary in g.rooms:
		if r.type in Data.OPEN_AIR or not r.done: continue
		all.append(r)
		for w: Array in QiFlow.why(g, r): if FIX.has(w[0]): bad.get_or_add(w[0], []).append(r)
	var fed := all.filter(func(r: Dictionary) -> bool: return QiFlow.at(g, Roads.door(r)) * QiFlow.FULL >= QiFlow.SOME).size()
	h.body.add_child(h.lab("Qi reaches the doors of %d of %d houses." % [fed, all.size()], 18, Look.tone("good" if fed * 3 >= all.size() * 2 else "warn")))
	for k: String in FIX:
		if not bad.has(k): continue
		h.body.add_child(h.section("%s: %d" % [Zh.of(k), bad[k].size()]))
		h.body.add_child(h.lab(FIX[k], 16, Look.MUTED))
		h.body.add_child(h.flow(bad[k].slice(0, 8).map(func(r: Dictionary) -> Control: return _to(r))))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return QiFlow.at(g, Roads.door(a)) > QiFlow.at(g, Roads.door(b)))
	var rich := all.filter(func(r: Dictionary) -> bool: return QiFlow.at(g, Roads.door(r)) * QiFlow.FULL >= QiFlow.RICH)
	if rich:
		h.body.add_child(h.section("Where the most Qi arrives"))
		h.body.add_child(h.flow(rich.slice(0, 6).map(func(r: Dictionary) -> Control: return _to(r))))
	if g.get("courts", []).is_empty(): return
	h.body.add_child(h.section("The five elements of the courts 五行相生"))
	h.body.add_child(h.lab("Wood feeds fire, fire earth, earth metal, metal water, water wood. A court beside one that feeds it does better.", 16, Look.MUTED))
	for c: Dictionary in g.courts:
		var el := QiFlow.court_el(g, c)
		h.body.add_child(h.lab("%s: %s" % [Zh.of(Precinct.title(c)), Zh.of(Data.EL_NAME[el] if el else "no element yet")], 17, Look.EL.get(el, Look.MUTED)))
	for t: Array in QiFlow.ties(g):
		h.body.add_child(h.lab(("%s feeds %s" if t[2] > 0 else "%s stifles %s") % [Zh.of(Precinct.title(t[0])), Zh.of(Precinct.title(t[1]))], 16, Look.tone("good" if t[2] > 0 else "bad")))

## A button that shows a building with the flow of Qi around it.
func _to(r: Dictionary) -> Control:
	return h.btn(Data.ROOMS[r.type].name, func() -> void:
		h.main.valley.want_sight = true
		h.close_sheet()
		h.main.focus_on(Vector2(Roads.door(r)), true))
