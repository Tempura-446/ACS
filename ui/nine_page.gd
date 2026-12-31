class_name NinePage
extends RefCounted
## The nine provinces 九州: how each of them fares, who leads it, and what is happening there.

var h: Hud
var g: Dictionary:
	get: return h.g

## The short list on the world map, when no place is chosen.
func panel(into: VBoxContainer) -> void:
	if not Nine.on(g): return
	var now: Array = g.region.nine.affairs
	if now.is_empty(): return
	into.add_child(h.section("Affairs of the provinces 州中大事"))
	into.add_child(h.grid(now.map(_affair), 3))

func _affair(a: Dictionary) -> Control:
	var s := Region.site(g, a.site)
	var def: Dictionary = Nine.AFFAIRS[a.id]
	var days := h.lab("%d days left" % _days(a), 15, Look.tone("bad") if _days(a) < 2 else Look.MUTED, true)
	days.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(PIC[a.id]), Vector2(80, 62)), def.name if not Zh.on else def.han, func() -> void: go(a.site), {"lines": 3, "under": days, "rim": Look.EL.water if s.known else Look.LINE})

const PIC := {"flood": "things/umbrella", "plague": "things/needles", "bandits": "items/saber-plain", "beast": "guards/tiger", "mine": "icons/ore", "treasure": "items/pagoda", "wedding": "items/lantern", "heretic": "story/foe-demon", "drought": "things/can", "scholar": "things/inkstone", "refugees": "items/bundle", "grave": "relics/lastgate", "duel": "items/sword-plain", "market": "items/satchel"}

func _days(a: Dictionary) -> int: return maxi(0, ceili((a.until - g.time) / float(Data.DAY)))

## What is happening at a chosen place.
func place(into: VBoxContainer, s: Dictionary) -> void:
	if not Nine.on(g): return
	var k := Nine.of(s)
	into.add_child(h.lab("%s %s, %s" % [Nine.LANDS[k].name, Nine.LANDS[k].han, Nine.word(Nine.mood(g, k)).to_lower()], 16, Look.MUTED))
	if s.has("small") and s.known and Concord.open(g): into.add_child(h.btn("The wide world 天下大势", func() -> void:
		h.close_modal()
		h.concord.show()))
	if s.known and Lands.peak(s):
		var look: Dictionary = Mounts.PEAKS[Lands.peak(s)]
		into.add_child(h.lab("%s %s" % [look.style, look.han], 17, Look.TEXT, true))
		into.add_child(h.lab(look.text, 16, Look.MUTED))
	var a := Nine.affair(g, s.id)
	if a.is_empty(): return
	var def: Dictionary = Nine.AFFAIRS[a.id]
	for l: Label in [h.lab("%s %s" % [def.name, def.han], 19, Look.GOLD, true), h.lab(def.text, 17), h.lab("%d days left. Choose \"Settle it\" below to help." % _days(a), 16, Look.MUTED)]: into.add_child(l)

## Opens the map with this place chosen.
func go(site: int) -> void:
	h._site = site
	h._aim = "affair" if Nine.affair(g, site) else "journey"
	RegionMap._last = {"seed": int(g.seed), "zoom": 3.0, "middle": Lands.spot(g, site)}
	h.show_world()

func show() -> void:
	h.close_modal()
	h._open_sheet("nine", "The nine provinces 九州", func() -> String: return str([g.region.nine, g.sects.size(), int(g.time / Data.DAY)]).md5_text(), _body)

func _body() -> void:
	h.hint("nine", "Provinces in flower pay more for a cart, and pay best for what they lack. Settle what troubles them, and the sect that leads there will remember it.")
	for a: Dictionary in g.region.nine.affairs: h.body.add_child(_affair(a))
	for k: String in Nine.LANDS:
		var def: Dictionary = Nine.LANDS[k]
		var all := Nine.sites(g, k)
		var known := all.filter(func(s: Dictionary) -> bool: return s.known)
		var v := Nine.mood(g, k)
		var lines: Array = [h.row([h.lab("%s %s" % [def.name, def.han], 20, Look.GOLD, true), h.lab(Nine.word(v), 16, Look.tone("good") if v >= 55 else (Look.tone("bad") if v < 35 else Look.TEXT), true, false)]),
			h.lab(def.text, 16, Look.MUTED)]
		var top := Nine.lord(g, k)
		var seats: Array = all.filter(func(s: Dictionary) -> bool: return s.sect != "").map(func(s: Dictionary) -> String: return Sects.ALL[s.sect].name)
		if top: lines.append(h.lab("Led by the %s. Seats here: %s." % [Sects.ALL[top].name, ", ".join(seats)] if seats.size() > 1 else "Led by the %s." % Sects.ALL[top].name, 16))
		elif def.seats.any(func(id: String) -> bool: return Far.SECTS.has(id) and not g.sects.has(id)): lines.append(h.lab("A great sect is said to live here. Nobody we know has met it.", 16))
		lines.append(h.lab("%d of %d places known." % [known.size(), all.size()] + (" Short of %s." % Market.good_name(def.wants).to_lower() if k != "cloud" else ""), 16, Look.MUTED))
		h.body.add_child(h._card(h.col(lines, 2), func() -> void:
			h._site = -1
			RegionMap._last = {"seed": int(g.seed), "zoom": 2.6, "middle": def.heart}
			h.show_world()))
