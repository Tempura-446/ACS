class_name SpellPage
extends RefCounted
## Spells: what each person knows and could learn, and choosing where one falls. Aiming stops the world, so that a finger
## has as much time in a battle as it needs.

var h: Hud
var g: Dictionary:
	get: return h.g

## On someone's own page.
func section(d: Dictionary) -> void:
	if not Spells.room_for(d): return
	var body := h.body
	body.add_child(h.section("Spells 神通, %d of %d" % [d.spells.size(), Spells.room_for(d)]))
	body.add_child(h.row([h.lab("Force", 17), h.bar(func() -> float: return d.force / Spells.FULL, Look.EL.water, 10), h.live(h.lab("", 16, Look.TEXT, true, false), "text", func() -> String: return str(int(d.force)))]))
	h.hint("force", "Force comes back by itself, and faster while they sleep or meditate.")
	for k: String in d.spells: body.add_child(_known(d, k))
	if Spells.can_learn(d):
		body.add_child(h.lab("Choose what they learn. Left alone, they choose for themselves in %d days." % Spells.WAIT, 16, Look.GOLD))
		for k: String in Spells.offers(g, d): body.add_child(h._card(h.col([_head(d, k, "Learn"), h.lab(Spells.does(d, k) + ".", 16, Look.MUTED)], 0), func() -> void:
			if Spells.learn(g, d, k): h.main.sfx.play("rise", 1.2, -10)))

func _head(d: Dictionary, k: String, note: String) -> Control:
	var x: Dictionary = Spells.KINDS[k]
	return h.row([h.lab("%s %s" % [x.name, x.han], 18, Look.EL[x.el], true), h.lab(note, 16, Look.GOLD, true, false)])

func _known(d: Dictionary, k: String) -> Control:
	var x: Dictionary = Spells.KINDS[k]
	var go := h.btn("Cast", func() -> void: start(d, k), true)
	go.custom_minimum_size.x = 84
	h.live(go, "disabled", func() -> bool: return Spells.problem(d, k) != "" or x.aim == "foe" and g.enemies.is_empty() or x.aim == "held" and g.cell.is_empty())
	return h.row([h.col([_head(d, k, "Force %d" % x.force), h.lab(Spells.does(d, k) + ".", 16, Look.MUTED)], 0), go], 10)

# --- choosing where ---

func start(d: Dictionary, k: String) -> void:
	var x: Dictionary = Spells.KINDS[k]
	h.close_modal()
	if x.aim == "place":
		h._site = -1
		h.show_world()
		h.toast("Tap a place, then send the spell there.")
		return
	h.close_sheet()
	h.main.casting = {"id": d.id, "k": k}
	for c in h.place.get_children():
		h.place.remove_child(c)
		c.queue_free()
	var what: String = {"ground": "Tap the ground.", "ours": "Tap one of us.", "foe": "Tap an enemy.", "held": "Tap a prisoner."}[x.aim]
	var stop := h.btn("Cancel", h.cancel_place)
	stop.size_flags_horizontal = Control.SIZE_SHRINK_END
	h.place.add_child(h.col([h.row([Portrait.make(d, 48), h.col([h.lab("%s: %s" % [Lives.short(d), x.name], 19, Look.EL[x.el], true), h.lab(what + " " + Spells.does(d, k) + ".", 16, Look.MUTED)], 0), stop], 10)], 6))
	h.place.show()
	h.nav.hide()
	h.main.valley.mark_ink = Look.EL[x.el].lightened(0.3)
	h.main.valley.marks = _marks(d, k)
	if x.aim == "held" and g.cell: h.main.focus_on(g.cell[0].pos)
	h._layout()

## Everywhere it would do something.
func _marks(d: Dictionary, k: String) -> Array:
	match Spells.KINDS[k].aim:
		"ours", "foe", "held":
			var all: Array = {"ours": g.disciples, "foe": g.enemies, "held": g.cell}[Spells.KINDS[k].aim]
			return all.filter(func(x: Dictionary) -> bool: return Spells.aim_problem(g, d, k, {"id": x.id}) == "").map(func(x: Dictionary) -> Vector2: return x.pos)
	if k != "rain": return []
	return g.rooms.filter(func(r: Dictionary) -> bool: return r.done and r.type in ["field", "garden"] and r.growth >= 0 and r.growth < 1).map(func(r: Dictionary) -> Vector2: return Vector2(World.room_rect(r).get_center()) - Vector2(0.5, 0.5))

## A finger has come down at this spot of the valley, in tiles.
func fall(at: Vector2) -> void:
	var c: Dictionary = h.main.casting
	var d := Person.find(g, c.id)
	if d.is_empty():
		h.cancel_place()
		return
	# People stand in the middle of their tile, and are taller than it: a tap on their head counts too.
	var aim := {"pos": at}
	if Spells.KINDS[c.k].aim != "ground":
		aim = {}
		for up: float in [0.0, 1.0, 2.0]:
			if aim.is_empty(): aim = Spells.target(g, c.k, at + Vector2(up - 0.5, up - 0.5))
	var no := Spells.aim_problem(g, d, c.k, aim)
	if no:
		h.toast(no + ".", "bad")
		return
	if c.k == "soul":
		h.cancel_place()
		_sure(d, aim)
		return
	_cast(d, c.k, aim)

func _cast(d: Dictionary, k: String, aim: Dictionary) -> void:
	h.cancel_place()
	if Spells.cast(g, d, k, aim): h.main.sfx.play({"metal": "thunder", "fire": "anvil", "earth": "gong"}.get(Spells.KINDS[k].el, "rise"), 1.3, -8)
	h.main.save()

func _sure(d: Dictionary, aim: Dictionary) -> void:
	var p := Captives.find(g, aim.id)
	h._confirm("Search the soul of %s?" % p.person.name, "%s will know everything they know. It takes years of their life's work from them, and one in four does not wake up. Virtue -12, %s's inner demon +18, and gentle people here will think less of us." % [Lives.short(d), Lives.short(d)], "Search it", func() -> void:
		_cast(d, "soul", aim)
		h.cell.show(aim.id), "Leave them be")

# --- in a battle, and on the World map ---

## Spells that could be cast now, the strongest caster of each. For the bar under a battle.
func ready() -> int:
	return Spells.KINDS.keys().reduce(func(n: int, k: String) -> int: return n * 2 + int(not Spells.who(g, k).is_empty()), 0)

func bar(most := 4) -> Control:
	var line := []
	for k: String in Spells.KINDS:
		if not Spells.KINDS[k].aim in ["foe", "ours", "ground"] or k == "rain": continue
		var them := Spells.who(g, k)
		if them.is_empty(): continue
		var c := h.chip("%s: %s" % [Lives.short(them[0]), Spells.KINDS[k].name.to_lower()], false, func() -> void: start(them[0], k))
		c.add_theme_font_size_override("font_size", 16)
		c.add_theme_color_override("font_color", Look.EL[Spells.KINDS[k].el])
		line.append(c)
	return h.flow(line.slice(0, most)) if line else null

func panel(into: VBoxContainer, s: Dictionary) -> void:
	var all := []
	for k: String in ["letter", "eye"]:
		var them := Spells.who(g, k)
		if them.is_empty() or Spells.aim_problem(g, them[0], k, {"site": s.id}): continue
		all.append(h.btn("%s: %s" % [Lives.short(them[0]), Spells.KINDS[k].name.to_lower()], func() -> void:
			if Spells.cast(g, them[0], k, {"site": s.id}): h.main.sfx.play("rise", 1.3, -10)
			h.main.save()
			h._site_panel()))
	if all: into.add_child(h.flow(all))
