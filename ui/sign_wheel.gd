class_name SignWheel
extends Control
## The twelve signs in a ring, the four guardians inside it on their own sides, the Qilin in the middle. Tap one to read of it.
## There is a dragon and a tiger among both, so a guardian is written with an @ in front.

signal picked(k: String)
const SIZE := Vector2(380, 380)
var g: Dictionary
var chosen := ""

static func make(g_: Dictionary, k: String) -> SignWheel:
	var w := SignWheel.new()
	w.g = g_
	w.chosen = k
	w.custom_minimum_size = SIZE
	w.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	w.mouse_filter = Control.MOUSE_FILTER_PASS
	return w

## The rat stands in the north, and the rest follow the sun.
static func place(k: String) -> Vector2:
	if k == "@qilin": return SIZE / 2
	if k[0] == "@": return SIZE / 2 + Four.LIST[k.substr(1)].side * 84.0
	return SIZE / 2 + Vector2.UP.rotated(Zodiac.ORDER.find(k) * TAU / 12) * 160.0

static func at(p: Vector2) -> String:
	for k: String in Zodiac.ORDER + Four.LIST.keys().map(func(f: String) -> String: return "@" + f) + ["@qilin"]: if place(k).distance_to(p) < 30: return k
	return ""

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and at(e.position): picked.emit(at(e.position))

func _draw() -> void:
	draw_circle(SIZE / 2, 126, Color(Look.INK, 0.6))
	draw_arc(SIZE / 2, 126, 0, TAU, 72, Look.LINE, 1.5, true)
	draw_arc(SIZE / 2, 188, 0, TAU, 72, Look.LINE, 1.5, true)
	if Zodiac.SIGNS.has(chosen):
		for o: String in Zodiac.ORDER:
			var f := Zodiac.fit(chosen, o)
			if f: draw_line(place(chosen), place(o), Color(Look.tone("bad") if f < 0 else Look.tone("good"), 0.9 if f == 2 or f < 0 else 0.5), 3 if f == 2 else 2, true)
	var have := Zodiac.ours(g)
	var now := Zodiac.now(g)
	for k: String in Zodiac.ORDER:
		if k == now: draw_circle(place(k), 32, Color(Look.GOLD, 0.35))
		SignSeal.stamp(self, place(k), 44, Zodiac.SIGNS[k].char, Look.EL.wood, have.has(k), k == chosen)
	for k: String in Four.LIST: SignSeal.stamp(self, place("@" + k), 54, Four.LIST[k].char, Look.EL[Four.LIST[k].el], Four.has(g, k), "@" + k == chosen)
	SignSeal.stamp(self, place("@qilin"), 50, "麒", Look.EL.earth, g.four.qilin, chosen == "@qilin")
