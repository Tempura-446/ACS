class_name Look
## Colours, type and shared styles: dark lacquer, bronze edges and old gold.

const INK := Color("1a0e0c")
const LACQUER := Color("37191a")
const RAISED := Color("5a2d26")
const LINE := Color("a87b3c")
const TEXT := Color("f8ebcb")
const MUTED := Color("d6b98e")
const GOLD := Color("f2c355")
const MALACHITE := Color("4d8a4a")
const CINNABAR := Color("dd4a30")
const EL := {"wood": Color("5fb878"), "fire": Color("e2693f"), "earth": Color("cda055"), "metal": Color("d5dce0"), "water": Color("4f94d4")}

static var scale := 1.0  ## of all text, for eyes that want it larger

## One colour for each tier, lowest to highest.
const TIER := [Color("d8cbb4"), Color("f0d060"), Color("86c5f2"), Color("cfa2f5"), Color("ff9a6c")]

const LEGEND := Color("ff7f6e")  ## things there is only one of
const MYTH := Color("fff0a0")

## The colour a thing's name is written in.
static func item(it: Dictionary) -> Color:
	if it.get("unique", ""): return MYTH if it.myth else LEGEND
	return TIER[it.tier]

static func tone(t: String) -> Color:
	return {"good": Color("8fd6a8"), "bad": Color("f08a70")}.get(t, MUTED)

static func signed_color(v: float) -> Color:
	return Color("8fd6a8") if v >= 0 else Color("f08a70")

## Blue for cold, green for comfortable, red for heat.
static func heat(t: float) -> Color:
	return Color("8fd6a8").lerp(Color("7cc8ff"), clampf((12.0 - t) / 14.0, 0, 1)).lerp(Color("ff9a5c"), clampf((t - 25.0) / 14.0, 0, 1))

static func box(bg: Color, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(0)
	s.anti_aliasing = false
	s.set_content_margin_all(pad)
	s.border_color = border
	s.set_border_width_all(width)
	return s

## A menu board: lacquer with a woven pattern inside a double bronze edge, in chunky pixels.
static func board(bg := LACQUER, pad := 14) -> StyleBoxTexture:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var e := mini(mini(x, y), mini(31 - x, 31 - y))
			var corner := mini(x, 31 - x) + mini(y, 31 - y)
			var weave := (x + y) % 8 == 0 or posmod(x - y, 8) == 0
			var c := bg.lightened(0.045) if weave else bg
			if e == 0: c = Color("120807")
			elif e == 1: c = Color("d9a94e") if x + y < 32 else Color("8a5a28")
			elif e == 2: c = Color("6b3f1e")
			elif e == 3: c = Color("120807")
			if corner < 3: c = Color("120807") if corner == 2 else Color.TRANSPARENT
			img.set_pixel(x, y, c)
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(img)
	s.set_texture_margin_all(16)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.set_content_margin_all(pad)
	return s

static func theme() -> Theme:
	var t := Theme.new()
	# The Latin fonts have no Chinese characters. Each borrows them from a face of its own weight.
	for f: Array in [[preload("res://fonts/alegreya-sans-latin-400-normal.woff2"), preload("res://fonts/noto-sans-sc-chinese-simplified-400-normal.woff2")], [preload("res://fonts/alegreya-sans-latin-700-normal.woff2"), preload("res://fonts/noto-sans-sc-chinese-simplified-700-normal.woff2")], [preload("res://fonts/alegreya-latin-700-normal.woff2"), preload("res://fonts/noto-serif-sc-chinese-simplified-700-normal.woff2")]]: f[0].fallbacks = [f[1]] as Array[Font]
	t.default_font = preload("res://fonts/alegreya-sans-latin-400-normal.woff2")
	t.default_font_size = roundi(18 * scale)
	t.set_color("font_color", "Label", TEXT)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var bg: Color = {"normal": RAISED, "hover": RAISED.lightened(0.05), "pressed": MALACHITE.darkened(0.25), "disabled": Color(RAISED, 0.35), "focus": Color.TRANSPARENT}[state]
		var b := box(bg, 6, 8, GOLD if state == "focus" else (LINE if state != "disabled" else Color(LINE, 0.4)), 2 if state == "focus" else 1)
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
