class_name AfootPage
extends RefCounted
## The World map's word on whoever is on the roads, and what can be done about them. Also the sky and the harm over a place.

var h: Hud
var g: Dictionary:
	get: return h.g
var pick := -1  ## who is chosen on the map
var _how := ""

func choose(id: int) -> void:
	pick = id
	_how = ""
	h._site = -1
	if h.modal and h.modal.has_meta("map"):
		var map: RegionMap = h.modal.get_meta("map")
		map.picked = -1
		map.mover = id
	h._site_panel()

func ink(m: Dictionary) -> Color:
	if m.kind in ["raid", "threat", "tide"] or Afoot.trouble(g, m): return Look.tone("bad")
	return Look.tone("good") if m.to < 0 else Look.TEXT

## Everybody we know of, the ones that matter to us first.
func list(into: VBoxContainer) -> void:
	var all := Afoot.all_seen(g)
	if all.is_empty(): return
	var rank := func(m: Dictionary) -> int: return 0 if m.kind in ["raid", "threat"] else (1 if Afoot.trouble(g, m) else (2 if m.to < 0 else (3 if m.kind == "tide" else 4)))
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [rank.call(a), a.id] < [rank.call(b), b.id])
	into.add_child(h.section("On the roads 行路"))
	var few: Array = h.few("roads", all, func(m: Dictionary) -> Control: return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(PIC.get(m.kind, "things/shoe")), Vector2(70, 48)), Afoot.name_of(g, m), choose.bind(m.id), {"lines": 3, "rim": ink(m)}), 9, h._site_panel)
	var rest: Control = few.pop_back() if few and few[-1] is Button else null
	into.add_child(h.grid(few, 3))
	if rest: into.add_child(rest)

const PIC := {"cart": "items/satchel", "envoy": "tenets/letters", "army": "banners/field", "tide": "guards/tiger", "raid": "banners/sword", "threat": "banners/sword"}

## True when somebody on the road is chosen, and the panel is about them.
func panel(into: VBoxContainer) -> bool:
	if h._site >= 0: pick = -1
	var m := Afoot.by_id(g, pick)
	if m.is_empty() or not Afoot.seen(g, m):
		pick = -1
		return false
	into.add_child(h.lab(Afoot.name_of(g, m), 21, Look.GOLD, true))
	into.add_child(h.lab(Afoot.KINDS[m.kind], 16, Look.MUTED))
	into.add_child(h.lab(Afoot.line(g, m), 17, ink(m)))
	if m.goods: into.add_child(h.lab("On the cart: %s." % Sim.cost_text(m.goods), 16))
	if m.kind == "army": into.add_child(h.lab("Their chance to win there: %d%%." % roundi(Afoot.chance(g, m) * 100), 16))
	var sky := Skies.at(g, Afoot.pos(g, m))
	if sky and m.kind not in ["raid", "threat"]: into.add_child(h.lab("%s over them. %s" % [Skies.KINDS[sky].name, Skies.KINDS[sky].text], 16, Look.MUTED))
	if m.met:
		into.add_child(h.lab("Our people have met them already.", 16, Look.MUTED))
		into.add_child(h.btn("Back to the map", choose.bind(-1)))
		return true
	var ways := Afoot.ways(g, m)
	if not ways.has(_how): _how = ways[0]
	into.add_child(h.section("Send a party to meet them"))
	into.add_child(h.flow(ways.map(func(w: String) -> Button: return h.chip(Afoot.WAYS[w][0], _how == w, func() -> void:
		_how = w
		h._site_panel()))))
	into.add_child(h.lab(Afoot.WAYS[_how][1], 16, Look.MUTED))
	into.add_child(h.choose_party())
	var party: Array = h._party.map(func(id: int) -> Dictionary: return Person.find(g, id))
	var much := Afoot.danger(g, m, _how)
	if much == 0: into.add_child(h.lab("No fighting is expected.", 16))
	elif party: into.add_child(h.lab("Party strength %d against %d. If it comes to a fight: %d%%." % [Region.might(party), much, Afoot.odds(g, party, m, _how)], 16))
	else: into.add_child(h.lab("Danger %d. The number beside each name is their strength." % much, 16))
	var spot := Afoot.intercept(g, party, m)
	if spot: into.add_child(h.lab("They can meet them in %d hours, and need as long to come home." % spot.hours, 16, Look.MUTED))
	var no := Afoot.problem(g, h._party, m, _how)
	var go := h.btn("Set out" if not no else no, func() -> void:
		if Afoot.send(g, h._party, m.id, _how):
			h.main.sfx.play("good")
			h._party = []
			h.main.save()
			h._site_panel(), true)
	go.disabled = no != ""
	into.add_child(go)
	into.add_child(h.btn("Back to the map", choose.bind(-1)))
	return true

## The sky over a place, and what the beasts left of it.
func place(into: VBoxContainer, s: Dictionary) -> void:
	var sky := Skies.at(g, Vector2(s.x, s.y))
	if sky: into.add_child(h.lab("%s over it today. %s" % [Skies.KINDS[sky].name, Skies.KINDS[sky].text], 16, Look.MUTED))
	if not s.known or not Afoot.hurt(g, s): return
	into.add_child(h.lab("The beast tide went through here. %d days until they are on their feet again." % ceili((s.hurt - g.time) / float(Data.DAY)), 17, Look.tone("bad"), true))
	var no := Afoot.aid_problem(g, s)
	var b := h.btn("Send help, %s" % Sim.cost_text(Afoot.AID) if not no else no, func() -> void:
		if Afoot.aid(g, s): h.main.sfx.play("good")
		h._site_panel())
	b.disabled = no != ""
	into.add_child(b)
