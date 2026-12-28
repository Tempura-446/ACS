class_name SignSeal
extends Control
## One of the twelve signs, or one of the guardians, as a carved seal. A picture in art/pictures/signs or art/pictures/guards
## takes its place as soon as there is one.

var han := ""
var tint := Color.WHITE
var lit := true
var ring := false

static func make(char_: String, el: String, px: int, on := true, gold := false) -> SignSeal:
	var s := SignSeal.new()
	s.han = char_
	s.tint = Look.EL.get(el, Look.GOLD)
	s.lit = on
	s.ring = gold
	s.custom_minimum_size = Vector2(px, px)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

static func jade(k: String, px: int) -> Control:
	var made := Pictures.find("signs/" + k, Vector2i(80, 80))
	return ItemArt.make(made, px, Look.LEGEND, Look.EL[Zodiac.SIGNS[k].el]) if made else make(Zodiac.SIGNS[k].char, "wood", px, true, true)

## A guardian for an event: the painting if there is one, else its two characters.
static func guard(k: String, px := 120) -> Control:
	var made := Pictures.find("guards/" + k, Vector2i(388, 236))
	if made:
		var t := TextureRect.new()
		t.texture = made
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(310, 189)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t
	if Wardens.LIST.has(k): return _centred(make(Wardens.LIST[k].char, Wardens.LIST[k].el, px, true, true))
	var s := make("麒" if k == "qilin" else Four.LIST[k].char, "earth" if k == "qilin" else Four.LIST[k].el, px, true, true)
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return s

static func _centred(s: SignSeal) -> SignSeal:
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return s

func _draw() -> void: stamp(self, custom_minimum_size / 2, custom_minimum_size.x, han, tint, lit, ring)

static func stamp(on: Control, mid: Vector2, px: float, char_: String, tint_: Color, lit_: bool, gold: bool) -> void:
	var r := Rect2(mid - Vector2.ONE * px / 2, Vector2.ONE * px)
	on.draw_rect(r, Look.INK)
	on.draw_rect(r.grow(-px * 0.05), tint_.darkened(0.5) if lit_ else Look.INK.lightened(0.05))
	on.draw_rect(r.grow(-px * 0.05), Look.GOLD if gold else (tint_ if lit_ else Color(Look.MUTED, 0.5)), false, 2)
	var font := on.get_theme_default_font()
	var size_ := int(px * 0.54)
	var w := font.get_string_size(char_, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
	on.draw_string(font, mid + Vector2(-w / 2, size_ * 0.37), char_, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, tint_.lightened(0.5) if lit_ else Look.MUTED)
