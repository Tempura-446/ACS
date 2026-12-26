class_name ThingSeal
extends Control
## An everyday thing about to become a treasure. Until there is a picture in art/pictures/things, its character stands for it.

const HAN := {"brick": "砖", "broom": "帚", "shoe": "鞋", "umbrella": "伞", "pillow": "枕", "hoe": "锄", "wok": "锅", "censer": "炉", "can": "壶", "pestle": "杵", "dummy": "桩", "tile": "瓦", "abacus": "算", "inkstone": "砚", "needles": "针", "tongs": "钳", "shuttle": "梭", "padlock": "锁", "bowl": "盆", "gong": "锣", "rod": "雷"}
var key := ""
var el := "earth"

static func make(k: String, el_: String, px: int) -> Control:
	var made := Pictures.find("things/" + k, Vector2i(px, px)) if HAN.has(k) else null
	if made:
		var r := TextureRect.new()
		r.texture = made
		r.custom_minimum_size = Vector2(px, px)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return r
	var s := ThingSeal.new()
	s.key = k
	s.el = el_ if Look.EL.has(el_) else "earth"
	s.custom_minimum_size = Vector2(px, px)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, custom_minimum_size)
	var col: Color = Look.EL[el]
	draw_rect(r, Look.INK)
	draw_rect(r.grow(-3), col.darkened(0.55))
	draw_rect(r.grow(-3), col, false, 2)
	draw_rect(r.grow(-6), Color(Look.GOLD, 0.35), false, 1)
	var font := get_theme_default_font()
	var han: String = HAN.get(key, "宝")
	var px := int(r.size.x * 0.52)
	var w := font.get_string_size(han, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(font, Vector2(r.size.x / 2 - w / 2, r.size.y / 2 + px * 0.37), han, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col.lightened(0.45))
