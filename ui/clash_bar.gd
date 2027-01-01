class_name ClashBar
extends RefCounted
## The seals of the weapon families below a battle. A ring closes around each with every blow; full, a touch makes the move.
## When they prepare one of theirs, its seal burns, and so does the one that breaks it.

const PIC := {"edge": "sword-metal", "long": "spear-metal", "heavy": "hammer-metal", "far": "bow-metal", "soft": "fan-metal", "sound": "flute-metal"}
var h: Hud
var g: Dictionary:
	get: return h.g

## What the bar looks like changes only when a family comes or goes, is ready, or theirs is coming.
func sig() -> String:
	var s := Clash.state(g)
	return str([Clash.ours(g).map(func(f: String) -> Array: return [f, Clash.ready(g, f)]), s.coming.get("fam", "")])

func bar() -> Control:
	var all := Clash.ours(g)
	if all.is_empty(): return null
	var out := h.row([], 8)
	out.alignment = BoxContainer.ALIGNMENT_CENTER
	var s := Clash.state(g)
	for f: String in all: out.add_child(Seal_.make(self, f))
	if s.coming.is_empty(): return out
	var f: String = s.coming.fam
	return h.col([h.lab("They draw together: %s" % Clash.FAM[f].move, 17, Look.tone("bad"), true), h.row([Seal_.make(self, f, true), out], 14)], 4)

func press(f: String) -> void:
	if Clash.ready(g, f):
		h.main.sfx.play("gong", 1.2)
		Clash.cast(g, f)
	else:
		h.main.sfx.play("tap", 0.8)
		h.battle.tell(f, {"name": Clash.FAM[f].move, "does": "Every blow with such a weapon fills the ring"}, false)

## Both rings of three, drawn: who beats whom. `mark` are families to light up.
func rings(mark := []) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 176)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		for n in 2:
			var ring: Array = [["long", "edge", "heavy"], ["soft", "far", "sound"]][n]
			var mid := Vector2(c.size.x * (0.25 + 0.5 * n), 92)
			var at := ring.map(func(f: String) -> Vector2: return mid + Vector2.from_angle(-PI / 2 + TAU * ring.find(f) / 3) * 54)
			for i in 3:
				var a: Vector2 = at[i]
				var b: Vector2 = at[(i + 1) % 3]
				var way := (b - a).normalized()
				var from := a + way * 30
				var to := b - way * 30
				c.draw_line(from, to, Look.GOLD, 3, true)
				c.draw_colored_polygon(PackedVector2Array([to + way * 6, to - way * 6 + way.orthogonal() * 6, to - way * 6 - way.orthogonal() * 6]), Look.GOLD)
			for i in 3: face(c, at[i], 25, ring[i], 1.0, ring[i] in mark))
	return c

static func face(c: CanvasItem, at: Vector2, r: float, f: String, full := 1.0, hot := false) -> void:
	c.draw_circle(at, r, Look.LACQUER.darkened(0.35), true, -1, true)
	var pic := ItemArt.picture(PIC[f])
	if pic: c.draw_texture_rect(pic, Rect2(at - Vector2.ONE * r * 0.72, Vector2.ONE * r * 1.44), false, Color.WHITE if full >= 1 else Color(0.62, 0.6, 0.66))
	c.draw_arc(at, r, 0, TAU, 40, Color(Look.INK, 0.9), 4, true)
	if full > 0: c.draw_arc(at, r, -PI / 2, -PI / 2 + TAU * minf(1, full), 40, Look.CINNABAR.lightened(0.2) if hot else Look.GOLD, 4, true)

class Seal_ extends Control:
	var bar: ClashBar
	var fam := ""
	var theirs := false
	var picture: Texture2D
	var _since := 0
	var _told := 0

	static func make(b: ClashBar, f: String, them := false) -> Seal_:
		var s := Seal_.new()
		s.bar = b
		s.fam = f
		s.theirs = them
		s.picture = ItemArt.picture(PIC[f])
		s.custom_minimum_size = Vector2(58, 58)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE if them else Control.MOUSE_FILTER_STOP
		s.set_meta("says", Clash.FAM[f].move)
		return s

	func _process(_dt: float) -> void:
		if not is_visible_in_tree(): return
		queue_redraw()
		# A finger that rests is told what the move does.
		if not theirs and _since > _told and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Time.get_ticks_msec() - _since > PowerSeal.REST * 1000:
			_told = _since
			bar.h.battle.tell(fam, {"name": Clash.FAM[fam].move, "does": Clash.FAM[fam].does}, false)

	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
		accept_event()
		if e.pressed: _since = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - _since < PowerSeal.REST * 1000: bar.press(fam)

	func _draw() -> void:
		if not Battle.on(bar.g): return
		var s := Clash.state(bar.g)
		var mid := size / 2
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 130.0)
		if theirs:
			draw_circle(mid, 28, Color(Look.CINNABAR, 0.25 + 0.35 * beat), true, -1, true)
			ClashBar.face(self, mid, 24, fam, clampf((s.coming.get("at", 0) - bar.g.time) / float(Clash.WARNING), 0.02, 1.0), true)
			return
		var full: float = s.us.get(fam, 0.0)
		var key: bool = not s.coming.is_empty() and Clash.beats(fam, s.coming.fam)
		if full >= 1.0: draw_circle(mid, 28, Color(Look.GOLD, (0.3 + 0.5 * beat) if key else 0.25), true, -1, true)
		ClashBar.face(self, mid, 24, fam, full)
		if key: draw_arc(mid, 28, 0, TAU, 40, Color(Look.GOLD, 0.4 + 0.6 * beat), 2, true)
