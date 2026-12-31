class_name VigilBar
extends PanelContainer
## What stands below the valley while somebody is at the gate of a new stage: how likely it is, how long it still takes, and
## the one thing the master can do. The valley above it stays free, because that is where it happens.

const WHAT := {"lend": ["Lend them Qi", "Costs half of yours"], "call": ["Call %s closer", "Hurt too, if it breaks"], "speak": ["Say their name", "It counts for as much as they trust you"]}
var h: Hud
var _for := ""

func _init(hud: Hud) -> void:
	h = hud
	hide()

func _ready() -> void:
	theme = h.root.theme
	add_theme_stylebox_override("panel", Look.board(Look.LACQUER, 14))

func tick() -> void:
	var g: Dictionary = h.g
	var now := Vigil.on(g) and not h.modal
	if not now:
		visible = false
		_for = ""
		return
	var sig := "%d %s %s" % [g.vigil.who, g.vigil.help, g.vigil.until > 0]
	if sig != _for:
		_for = sig
		_build(g)
	visible = true
	# As wide as the screen, or a hand's breadth on a wide one, and only as tall as it has to be.
	var room := get_parent_area_size()
	var wide := minf(room.x - 16, 460)
	size = Vector2(wide, get_combined_minimum_size().y)
	position = Vector2((room.x - wide) / 2, room.y - size.y - 8)

func _build(g: Dictionary) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var v: Dictionary = g.vigil
	var d := Person.find(g, v.who)
	var sat: bool = v.until > 0
	var pct := h.lab("%d%%" % Vigil.chance(g), 30, Look.GOLD, true, false)
	var body: Array = [h.row([Portrait.make(d, 64), h.col([
		h.lab("%s at the gate of Foundation" % Lives.short(d), 19, Look.TEXT, true),
		h.bar(func() -> float: return 1.0 - clampf((g.vigil.until - g.time) / float(Vigil.LONG), 0, 1) if Vigil.on(g) and g.vigil.until else 0.0, Look.GOLD, 10),
		h.lab(("You have done what you could. Now it is theirs" if v.help else "They need nobody for this" if Vigil.chance(g) >= Vigil.BEST else "You can do one thing for them, once") if sat else "They are looking for a quiet place", 16, Look.MUTED)], 4), pct], 10)]
	if sat and not v.help:
		for k: String in Vigil.HELPS:
			var why := Vigil.barred(g, k)
			if why: continue
			var name_: String = WHAT[k][0] % Lives.short(Vigil.friend(g, d)) if k == "call" else WHAT[k][0]
			body.append(h._card(h.row([h.col([h.lab(name_, 18, Look.TEXT, true), h.lab(WHAT[k][1], 16, Look.MUTED)], 0), h.lab("%+d%%" % Vigil.gain(g, k), 20, Look.GOLD if Vigil.gain(g, k) > 0 else Look.CINNABAR.lightened(0.3), true, false)]), func() -> void:
				if Vigil.help(g, k): h.main.sfx.play("good", 0.8)))
	add_child(h.col(body, 8))
