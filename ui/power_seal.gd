class_name PowerSeal
extends Control
## One thing that can be done in a fight, as a round picture. A touch does it. What is dear asks for a second touch, and a finger that
## rests on it is told what it is. The words for both stand in one line above the seals (`BattlePage.said`).

const WIDE := 52.0
const REST := 0.35  ## seconds until a resting finger is answered

var id := ""
var page: BattlePage
var x := {}  ## {pic, name, does, act, [rim, full, badge, glyph, careful, off, on, face]}
var _tex: Texture2D
var _held := -1.0
var _told := false

static func make(p: BattlePage, key: String, what: Dictionary) -> PowerSeal:
	var s := PowerSeal.new()
	s.page = p
	s.id = key
	s.x = what
	s._tex = what.pic.call() if what.pic is Callable else Tile.picture(what.pic)
	s.custom_minimum_size = Vector2.ONE * WIDE
	s.tooltip_text = ""
	return s

static func face(d: Dictionary) -> Callable: return func() -> Texture2D: return Studio.me.picture(d, "bust")

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	if _held >= 0:
		_held += dt
		if _held > REST and not _told:
			_told = true
			page.tell(id, x, false)
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	if e.pressed:
		_held = 0.0
		_told = false
		return
	if _held < 0: return
	_held = -1.0
	if not _told and Rect2(Vector2.ZERO, size).grow(10).has_point(e.position): press()

func press() -> void:
	var no: String = x.get("off", "")
	if no:
		page.h.main.sfx.play("bad", 1.2, -8)
		page.tell(id, x.merged({"does": no}, true), false)
	elif x.get("careful", false) and page.armed != id:
		page.h.main.sfx.play("tap")
		page.tell(id, x, true)
	else:
		page.forget()
		x.act.call()

func _draw() -> void:
	var mid := size / 2
	var r := WIDE / 2 - 4
	var rim: Color = x.get("rim", Look.GOLD)
	var hot: bool = page.armed == id or x.get("on", false)
	if hot: draw_circle(mid, r + 4, Color(rim, 0.35 + 0.25 * sin(Time.get_ticks_msec() / 140.0)), true, -1, true)
	draw_circle(mid, r, Look.LACQUER.darkened(0.35), true, -1, true)
	var tint := Color(0.5, 0.48, 0.55) if x.get("off", "") else Color.WHITE
	if _tex and x.get("face", false): _round(mid, r - 1, tint)
	elif _tex: draw_texture_rect(_tex, Rect2(mid - Vector2.ONE * r * 0.74, Vector2.ONE * r * 1.48), false, tint)
	draw_arc(mid, r, 0, TAU, 40, Color(Look.INK, 0.9), 4, true)
	draw_arc(mid, r, -PI / 2, -PI / 2 + TAU * clampf(x.full.call() if x.has("full") else 1.0, 0, 1), 40, rim if not x.get("off", "") else Color(rim, 0.45), 3, true)
	var font := get_theme_default_font()
	if x.get("glyph", ""):
		var at := mid + Vector2(r * 0.68, r * 0.68)
		draw_circle(at, 10, Look.INK, true, -1, true)
		draw_arc(at, 10, 0, TAU, 24, rim, 1.5, true)
		draw_string(font, at + Vector2(-7, 5), x.glyph, HORIZONTAL_ALIGNMENT_CENTER, 14, 14, rim.lightened(0.3))
	if x.get("badge", ""):
		var wide := font.get_string_size(x.badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 8
		draw_style_box(Look.box(Look.INK, 6, 0), Rect2(size.x - wide, 0, wide, 18))
		draw_string(font, Vector2(size.x - wide + 4, 14), x.badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.GOLD)

## The upper part of a portrait, cut round.
func _round(mid: Vector2, r: float, tint: Color) -> void:
	var at := PackedVector2Array()
	var uv := PackedVector2Array()
	var tall := _tex.get_width() / float(_tex.get_height())
	for i in 28:
		var v := Vector2.from_angle(TAU * i / 28.0)
		at.append(mid + v * r)
		uv.append(Vector2(0.5 + v.x * 0.42, (0.5 + v.y * 0.42) * tall + 0.02))
	draw_colored_polygon(at, tint, uv, _tex)
