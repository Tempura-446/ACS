class_name Shelf
extends Control
## One board in the storeroom: a heap of what lies there, as high as it is full, and the number painted on the edge.
## Light falls from the upper left, as everywhere in the valley.

const ORDER := ["rice", "meals", "herbs", "wood", "stone", "spirit", "ore", "hide"]
const MOST := 9  ## things in a full heap
const PX := 30.0
const WOOD := [Color("8a5a32"), Color("6b4226"), Color("4a2c1b"), Color("2b1a12")]  ## lit edge, face, shade, line

var full := 0.0
var low := false

static func heap(g: Dictionary, res: String) -> int:
	return 0 if g.stock[res] < 1 else maxi(1, ceili(Larder.full(g, res) * MOST))

static func make(h: Hud, res: String, cb: Callable) -> Control:
	var g := h.g
	var s := Shelf.new()
	s.full = Larder.full(g, res)
	s.low = res in Larder.low(g)
	s.custom_minimum_size = Vector2(110, 118)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.tooltip_text = Data.RES_NAME[res]
	# Two rows of three and four, then two on top: the lowest lie first, so that each stands before what is behind it.
	var left := heap(g, res)
	var rows := []
	for most: int in [4, 3, 2]:
		rows.append(mini(most, left))
		left -= rows[-1]
	for r: int in [2, 1, 0]:
		for i: int in rows[r]:
			var ic := Icon.make(res, PX)
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			var x: float = (i - (rows[r] - 1) / 2.0) * 23.0
			ic.position = Vector2(x - PX / 2, -40.0 - PX - r * 17.0)
			ic.size = Vector2(PX, PX)
			s.add_child(ic)
	var n := h.live(h.lab("", 18, Look.tone("bad").lightened(0.15) if s.low else Look.TEXT, true, false), "text", func() -> String: return str(int(g.stock[res]))) as Label
	n.text = str(int(g.stock[res]))
	var name_ := h.lab(Data.RES_NAME[res], 15, Look.TEXT, true, false)
	var line := h.row([name_, n], 6)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	line.offset_top = -31
	line.offset_bottom = -5
	s.add_child(line)
	h._ignore(line)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := Button.new()
	for k: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 0.92, 0.72, 0.16), 4, 0))
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.set_meta("says", Data.RES_NAME[res])
	b.pressed.connect(func() -> void:
		h.main.sfx.play("tap")
		cb.call())
	s.add_child(b)
	return s

func _draw() -> void:
	var w := size.x
	var y := size.y - 38
	# The back wall is dark, so that an empty board looks empty.
	draw_rect(Rect2(0, 0, w, y), WOOD[3].darkened(0.25))
	for i in range(1, 4): draw_rect(Rect2(roundf(w * i / 4.0), 0, 2, y), WOOD[3].darkened(0.5))
	draw_rect(Rect2(0, 0, 4, size.y), WOOD[2])
	draw_rect(Rect2(w - 4, 0, 4, size.y), WOOD[3])
	draw_rect(Rect2(0, y, w, 38), WOOD[1])
	draw_rect(Rect2(0, y, w, 4), WOOD[0])
	draw_rect(Rect2(0, size.y - 4, w, 4), WOOD[3])
	for i in 3: draw_rect(Rect2(roundf(w * (0.12 + i * 0.3)), y + 11 + i % 2 * 12, roundf(w * 0.16), 2), WOOD[2])
	draw_rect(Rect2(Vector2.ZERO, size), Look.CINNABAR if low else WOOD[3], false, 3.0 if low else 2.0)
