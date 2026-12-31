class_name Matters
extends RefCounted
## What waits for the master, as small pictures beside each other over the valley: a face where it is about somebody, else the page
## where it can be settled. What it is about is said once, when it comes, and again when it is pressed.

const MOST := 5
## The page a matter belongs to, by the number it carries in Sim.alerts.
const PAGE := {-2: "world", -3: "stores", -4: "board", -5: "outer", -6: "me", -7: "log", -8: "treasures", -9: "beasts", -10: "flags", -11: "dark", -12: "refine", -13: "core", -14: "souls",
	-15: "cell", -16: "faith", -17: "roam", -18: "outer", -19: "world", -20: "justice", -21: "charts", -22: "story", -23: "lines", -24: "anchors", -25: "oath", -26: "concord", -27: "life", -28: "life",
	-29: "life", -30: "life", -31: "stars", -32: "stars", -33: "handbook", -34: "log", -40: "beasts_guard"}

var h: Hud
var known := {}  ## what has been said: INF while it is still there, else when it went
var begun := false

func _init(hud: Hud) -> void: h = hud

func forget() -> void:
	known = {}
	begun = false

static func key(a: Array) -> String:
	if a[1] < 0 and PAGE.has(a[1]): return PAGE[a[1]]
	return "who%d" % a[1] if a[1] >= 0 else ("people" if a[0].begins_with("Nobody") else ("build" if a[0].begins_with("Not enough") else "stores"))

## Matters for the same page lie on one heap: [key, [matters]], as they come.
static func heaps(list: Array) -> Array:
	var out := []
	var at := {}
	for a: Array in list:
		var k := key(a)
		if not at.has(k):
			at[k] = out.size()
			out.append([k, []])
		out[at[k]][1].append(a)
	return out

func picture(k: String, px: int) -> Control:
	if k.begins_with("who"):
		var d := Person.any(h.g, int(k.substr(3)))
		if d: return Portrait.make(d, px)
	return Tile.page(k, Vector2(px, px))

func fill(box: Container, list: Array) -> void:
	var all := heaps(list)
	var shown: Array = all.slice(0, MOST if all.size() <= MOST else MOST - 1)
	for x: Array in shown: box.add_child(_chip(picture(x[0], 38), x[1].size(), func() -> void: _open(x[1])))
	if all.size() > shown.size():
		var left: int = all.slice(shown.size()).reduce(func(n: int, x: Array) -> int: return n + x[1].size(), 0)
		box.add_child(_chip(h.lab("+%d" % left, 18, Look.GOLD, true, false), 1, func() -> void: h.desk.show()))
	var there := {}
	for x: Array in all:
		for a: Array in x[1]:
			var id: String = x[0] + "/" + _plain(a[0])
			there[id] = true
			# What comes and goes within a day is the same matter. After that it is news again: another payday, another winter.
			var said: bool = known.has(id) and h.g.time - known[id] < Data.DAY
			known[id] = INF
			if begun and not said and shown.has(x): h.say_beside(picture(x[0], 32), a[0])
	for id: String in known: if not there.has(id) and known[id] == INF: known[id] = float(h.g.time)
	begun = true

## "7 hours" and "6 hours" are the same matter.
static func _plain(text: String) -> String:
	var out := ""
	for c: String in text: if not c.is_valid_int(): out += c
	return out

func _open(all: Array) -> void:
	h.follow(all[0][0], all[0][1])
	h.toast(all[0][0])

func _chip(pic: Control, n: int, cb: Callable) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(50, 50)
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.LACQUER, 0.95), 8, 5, Look.GOLD, 1))
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_child(pic)
	if n > 1:
		var many := h.lab(str(n), 14, Look.GOLD, true, false)
		many.size_flags_horizontal = Control.SIZE_SHRINK_END
		many.size_flags_vertical = Control.SIZE_SHRINK_END
		many.add_theme_constant_override("outline_size", 6)
		many.add_theme_color_override("font_outline_color", Look.INK)
		p.add_child(many)
	h._ignore(p)
	var b := Button.new()
	for s: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", Look.box(Color(1, 0.92, 0.72, 0.2), 8, 0))
	b.pressed.connect(func() -> void:
		h.main.sfx.play("tap")
		cb.call())
	p.add_child(b)
	return p
