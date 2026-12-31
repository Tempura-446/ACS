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
	if it.has("legend"): return LEGEND
	return TIER[it.tier]

static func tone(t: String) -> Color:
	return {"good": Color("8fd6a8"), "small": Color("8fd6a8"), "bad": Color("f08a70")}.get(t, MUTED)

static func signed_color(v: float) -> Color:
	return Color("8fd6a8") if v >= 0 else Color("f08a70")

## Blue for cold, green for comfortable, red for heat.
static func heat(t: float) -> Color:
	return Color("8fd6a8").lerp(Color("7cc8ff"), clampf((12.0 - t) / 14.0, 0, 1)).lerp(Color("ff9a5c"), clampf((t - 25.0) / 14.0, 0, 1))

## Pictures a second. More than sixty only warms the phone.
const SMOOTH := 60
const SAVING := 30
static var _boards := {}

static func box(bg: Color, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	var r := clampi(radius, 0, 6)
	s.bg_color = bg
	s.set_corner_radius_all(r)
	s.anti_aliasing = r > 0
	s.set_content_margin_all(pad)
	s.border_color = border
	s.set_border_width_all(width)
	return s

## Elevated tappable card with warm bronze top bevel highlight.
static func card_box(pressed := false) -> StyleBoxFlat:
	var s := box(RAISED.lightened(0.08) if pressed else RAISED.darkened(0.06), 5, 10, GOLD if pressed else LINE, 1)
	s.border_width_top = 2
	s.border_color = GOLD.lightened(0.1) if pressed else LINE.lightened(0.12)
	s.shadow_color = Color(0, 0, 0, 0.22)
	s.shadow_size = 2
	s.shadow_offset = Vector2(0, 1)
	return s

## High-emphasis antique-gold primary call-to-action button.
static func primary_box(state := "normal") -> StyleBoxFlat:
	var bg := GOLD
	if state == "hover": bg = GOLD.lightened(0.08)
	elif state == "pressed": bg = GOLD.darkened(0.18)
	elif state == "disabled": bg = Color(GOLD, 0.35)
	var s := box(bg, 5, 8, Color("5a3614") if state != "disabled" else Color(LINE, 0.35), 1)
	s.border_width_bottom = 2
	s.content_margin_left = 14
	s.content_margin_right = 14
	return s

## Compact rounded pill for tabs, filters, and toggle chips.
static func pill_box(active := false) -> StyleBoxFlat:
	var bg := MALACHITE.darkened(0.12) if active else INK.lightened(0.12)
	var border := GOLD if active else Color(LINE, 0.48)
	var s := box(bg, 6, 7, border, 2 if active else 1)
	s.content_margin_left = 10
	s.content_margin_right = 10
	return s

## Recessed dark ink well for non-interactive info summaries so read-only blocks never look like buttons.
static func well_box(pad := 10) -> StyleBoxFlat:
	return box(Color(INK, 0.72), 4, pad, Color(LINE, 0.32), 1)

## Rounded pill counter badge for bottom-nav notifications.
static func badge_box(bg := CINNABAR) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(9)
	s.anti_aliasing = true
	s.border_color = Color("ffdca0")
	s.set_border_width_all(1)
	s.content_margin_left = 5
	s.content_margin_right = 5
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	return s

## Floating translucent dark-lacquer control button for map-edge toolbar.
static func float_btn_box(active := false) -> StyleBoxFlat:
	var bg := Color(MALACHITE.darkened(0.22), 0.92) if active else Color(INK, 0.84)
	var s := box(bg, 6, 4, GOLD if active else Color(LINE, 0.78), 2 if active else 1)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 3
	s.shadow_offset = Vector2(0, 2)
	return s

static func bar_bg() -> StyleBoxFlat:
	return box(INK, 3, 0, Color(LINE, 0.42), 1)

static func bar_fill(color: Color) -> StyleBoxFlat:
	return box(color, 3, 0)

## A menu board: lacquer with a refined brocade pattern inside a gilded bronze frame (cached).
static func board(bg := LACQUER, pad := 14) -> StyleBoxTexture:
	var key := "%s/%d" % [bg.to_html(), pad]
	if _boards.has(key): return _boards[key]
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var e := mini(mini(x, y), mini(31 - x, 31 - y))
			var corner := mini(x, 31 - x) + mini(y, 31 - y)
			var weave := (x + y) % 8 == 0 or posmod(x - y, 8) == 0
			var c := bg.lightened(0.038) if weave else bg
			if e == 0: c = Color("120807")
			elif e == 1: c = Color("e0b254") if x + y < 32 else Color("8c5d28")
			elif e == 2: c = Color("6b3f1e")
			elif e == 3: c = Color("170b09")
			elif e == 4 and corner < 11: c = Color("b98a42")
			if corner < 3: c = Color("120807") if corner == 2 else Color.TRANSPARENT
			img.set_pixel(x, y, c)
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(img)
	s.set_texture_margin_all(16)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.set_content_margin_all(pad)
	_boards[key] = s
	return s

static func theme() -> Theme:
	var t := Theme.new()
	# The Latin fonts have no Chinese characters. Each borrows them from a face of its own weight, and
	# the few that this one lacks from a small one made for the game.
	for f: Array in [[preload("res://fonts/alegreya-sans-latin-400-normal.woff2"), preload("res://fonts/noto-sans-sc-chinese-simplified-400-normal.woff2"), preload("res://fonts/more-noto-sans-sc-400.woff2")], [preload("res://fonts/alegreya-sans-latin-700-normal.woff2"), preload("res://fonts/noto-sans-sc-chinese-simplified-700-normal.woff2"), preload("res://fonts/more-noto-sans-sc-700.woff2")], [preload("res://fonts/alegreya-latin-700-normal.woff2"), preload("res://fonts/noto-serif-sc-chinese-simplified-700-normal.woff2"), preload("res://fonts/more-noto-serif-sc-700.woff2")]]: f[0].fallbacks = [f[1], f[2]] as Array[Font]
	# Every control is first laid out in the engine's own font, before it learns of ours. That one has no Chinese either,
	# and would look through all fonts of the phone for it, for every single label.
	for f: Font in [ThemeDB.fallback_font, ThemeDB.get_default_theme().default_font]:
		if f is FontFile: (f as FontFile).allow_system_fallback = false
	t.default_font = preload("res://fonts/alegreya-sans-latin-400-normal.woff2")
	t.default_font_size = roundi(18 * scale)
	t.set_color("font_color", "Label", TEXT)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var bg: Color = {"normal": RAISED, "hover": RAISED.lightened(0.08), "pressed": MALACHITE.darkened(0.2), "disabled": Color(RAISED, 0.35), "focus": Color.TRANSPARENT}[state]
		var b := box(bg, 5, 8, GOLD if state == "focus" else (LINE if state != "disabled" else Color(LINE, 0.35)), 2 if state == "focus" else 1)
		if state == "normal" or state == "hover": b.border_width_bottom = 2
		b.content_margin_left = 14
		b.content_margin_right = 14
		if state == "focus": b.draw_center = false
		t.set_stylebox(state, "Button", b)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: t.set_color(c, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color(MUTED, 0.72))
	t.set_stylebox("normal", "LineEdit", box(INK, 5, 11, LINE, 1))
	t.set_stylebox("focus", "LineEdit", box(INK, 5, 11, GOLD, 2))
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_stylebox("panel", "PanelContainer", box(LACQUER, 5))
	t.set_stylebox("background", "ProgressBar", bar_bg())
	t.set_stylebox("fill", "ProgressBar", bar_fill(MALACHITE))
	t.set_constant("separation", "VBoxContainer", 8)
	t.set_constant("separation", "HBoxContainer", 8)
	return t
