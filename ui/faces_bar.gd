class_name FacesBar
extends HBoxContainer
## The people near the master, at the lower edge of the valley. A touch goes to them, a touch on the one already chosen opens their page.
## A gold rim: they want something of you. A red one: they are hurt. Pale: they are on the road.

const MOST := 7
const PX := 38.0

var h: Hud
var _sig := ""

func who() -> Array:
	return Cast.circle(h.g).slice(0, MOST)

func refresh(left: Array) -> void:
	var g := h.g
	var asks := {}
	for a: Dictionary in left: if a.to >= 0: asks[a.to] = true
	var them := who()
	# Whoever has enough people to lose sight of some is shown where to begin.
	var empty: bool = them.is_empty() and Person.folk(g).size() >= 8
	var sig := str([empty, them.map(func(d: Dictionary) -> Array: return [d.id, asks.has(d.id), d.downed or d.hp < Person.max_hp(d) * 0.5, Person.find(g, d.id).is_empty(), Rivalry.of(g, d.id).is_empty()])])
	if sig == _sig: return
	_sig = sig
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for d: Dictionary in them: add_child(_face(d, asks.has(d.id)))
	if empty:
		var b := h.btn("Choose people to keep near", func() -> void: h.cast.show())
		add_child(b)
	reset_size()
	h._sync_map_bar()

func _face(d: Dictionary, asks: bool) -> Control:
	var g := h.g
	var away: bool = Person.find(g, d.id).is_empty()
	var hurt: bool = d.downed or d.hp < Person.max_hp(d) * 0.5
	var b := Button.new()
	b.custom_minimum_size = Vector2(PX + 6, PX * 1.25 + 6)
	b.tooltip_text = d.name
	var rim := Look.CINNABAR if hurt else (Look.GOLD if asks else Look.GOLD.darkened(0.55))
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, Look.box(Color(Look.INK, 0.72), 6, 2, rim, 2))
	b.add_theme_stylebox_override("pressed", Look.box(Color(Look.LACQUER, 0.9), 6, 2, Look.GOLD, 2))
	var p := Portrait.make(d, PX)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.position = Vector2(3, 3)
	if away: p.modulate = Color(1, 1, 1, 0.45)
	b.add_child(p)
	if Rivalry.of(g, d.id):
		# Two who measure themselves by each other.
		var s := Tile.sign_of("banners/sword")
		s.scale = Vector2(0.6, 0.6)
		s.position = Vector2(PX - 12, -4)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(s)
	b.pressed.connect(func() -> void:
		h.main.sfx.play("tap")
		var at := Person.find(h.g, d.id)
		if at.is_empty() or h.main.valley.selected == d.id:
			h.main.valley.selected = -1
			h.open_disciple(d.id)
			return
		h.main.valley.selected = d.id
		h.main.focus_on(at.pos, true))
	return b
