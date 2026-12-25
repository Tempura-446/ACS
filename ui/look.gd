class_name Look
## Colours, type and shared styles. Mineral pigments of a blue-green landscape painting.

const INK := Color("0b2333")
const LACQUER := Color("0e2c3d")
const RAISED := Color("1a4a5f")
const LINE := Color("2f6b7c")
const TEXT := Color("e6f1e8")
const MUTED := Color("a3c4bd")
const GOLD := Color("e0b85f")
const MALACHITE := Color("3f9f82")
const CINNABAR := Color("d9563c")
const EL := {"wood": Color("5fb878"), "fire": Color("e2693f"), "earth": Color("cda055"), "metal": Color("d5dce0"), "water": Color("4f94d4")}

static func tone(t: String) -> Color:
	return {"good": Color("8fd6a8"), "bad": Color("f08a70")}.get(t, MUTED)

static func signed_color(v: float) -> Color:
	return Color("8fd6a8") if v >= 0 else Color("f08a70")

static func box(bg: Color, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	s.border_color = border
	s.set_border_width_all(width)
	return s

static func theme() -> Theme:
	var t := Theme.new()
	t.default_font = preload("res://fonts/alegreya-sans-latin-400-normal.woff2")
	t.default_font_size = 18
	t.set_color("font_color", "Label", TEXT)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var bg: Color = {"normal": RAISED, "hover": RAISED.lightened(0.05), "pressed": MALACHITE.darkened(0.25), "disabled": Color(RAISED, 0.35), "focus": Color.TRANSPARENT}[state]
		var b := box(bg, 6, 8, GOLD if state == "focus" else Color.TRANSPARENT, 2 if state == "focus" else 0)
		b.content_margin_left = 14
		b.content_margin_right = 14
		if state == "focus": b.draw_center = false
		t.set_stylebox(state, "Button", b)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: t.set_color(c, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color(MUTED, 0.75))
	t.set_stylebox("normal", "LineEdit", box(INK, 6, 12, LINE, 1))
	t.set_stylebox("focus", "LineEdit", box(INK, 6, 12, GOLD, 2))
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_stylebox("panel", "PanelContainer", box(LACQUER))
	t.set_stylebox("background", "ProgressBar", box(INK, 3, 0))
	t.set_stylebox("fill", "ProgressBar", box(MALACHITE, 3, 0))
	t.set_constant("separation", "VBoxContainer", 8)
	t.set_constant("separation", "HBoxContainer", 8)
	return t
