class_name BygonePage
extends RefCounted
## Another life 来生 on the screen: whose world a new sect is founded in, the fate it is dealt, and what is left of the old one
## (sim/bygone.gd). Everything is a picture first.

var h: Hud
var g: Dictionary:
	get: return h.g

## The master of a sect that is gone, as they looked.
static func face(w: Dictionary, px: int) -> Control:
	return Portrait.make({"look": w.look, "law": w.me.get("law", ""), "stage": maxi(5, w.me.get("stage", 5)), "mood": 60, "scars": [], "focus": "balanced"}, px)

static func seal(k: String, px: int, on := true) -> Control: return SignSeal.make(Bygone.LIVES[k].glyph, Bygone.LIVES[k].el, px, on, on)

static func thing(k: String, px: int, on := true) -> Control: return SignSeal.make(Bygone.THINGS[k].han, Bygone.THINGS[k].el, px, on, on)

# --- before the first day ---

static func fresh() -> Dictionary: return {"id": "", "life": "", "deal": [], "again": true}

static func chosen(how: Dictionary) -> Dictionary:
	for w: Dictionary in Cycle.wills(): if w.id == how.id: return w
	return {}

## `how` is changed in place; `again` draws the page once more.
func choose(into: Control, how: Dictionary, again: Callable) -> void:
	var all := Cycle.wills()
	if all.is_empty(): return
	into.add_child(h.section("Whose world 前尘"))
	var tiles := [h.tile(SignSeal.make("新", "wood", 54, how.id == "", how.id == ""), "A new world", func() -> void:
		how.merge(fresh(), true)
		again.call(), {"rim": Look.GOLD if how.id == "" else Look.MUTED.darkened(0.5)})]
	for w: Dictionary in all: tiles.append(h.tile(face(w, 54), w.sect, func() -> void:
		how.id = w.id
		if how.deal.is_empty(): how.deal = Bygone.deal()
		again.call(), {"rim": Look.GOLD if how.id == w.id else Look.MUTED.darkened(0.5)}))
	into.add_child(h.grid(tiles, 4))
	var w := chosen(how)
	if w.is_empty(): return
	into.add_child(h.lab(("Some hundred years after %s. Your old sect still stands there, and does not know you." if w.stood else "Some hundred years after %s. Only ruins are left of it.") % w.sect, 16, Look.MUTED))
	var dear: Array = w.souls.slice(0, 5)
	if dear:
		into.add_child(h.lab("They will be born again", 16, Look.GOLD, true))
		into.add_child(h.flow(dear.map(func(p: Dictionary) -> Control: return Portrait.make(p.merged({"mood": 60, "scars": [], "focus": "balanced"}), 46))))
	into.add_child(h.section("A fate for this life 命格"))
	into.add_child(h.grid(how.deal.map(func(k: String) -> Control: return h.tile(seal(k, 60, how.life == k), "%s %s" % [Bygone.LIVES[k].name, Bygone.LIVES[k].han], func() -> void:
		how.life = "" if how.life == k else k
		again.call(), {"rim": Look.GOLD if how.life == k else Look.MUTED.darkened(0.5)})), 3))
	into.add_child(h.lab(Bygone.LIVES[how.life].text + "." if how.life else "Take one of the three, or none for an ordinary life.", 16, Look.TEXT if how.life else Look.MUTED))
	if how.again: into.add_child(h.btn("Deal again, once", func() -> void:
		var old: Array = how.deal
		how.deal = Bygone.LIVES.keys().filter(func(k: String) -> bool: return k not in old)
		how.deal.shuffle()
		how.deal = how.deal.slice(0, 3)
		how.life = ""
		how.again = false
		h.main.sfx.play("tap")
		again.call()))

# --- during a life ---

## On the desk: how much of the old life has been found.
func card(into: Control) -> void:
	if not Bygone.on(g): return
	var b: Dictionary = g.bygone
	into.add_child(h.section("A former life 前尘"))
	into.add_child(h.row([face(b.will, 64), h.col([h.lab(b.will.sect, 19, Look.GOLD, true), h.lab("%d years ago. Its master was %s." % [b.years, b.will.master], 16, Look.MUTED)], 0)], 10))
	if b.life: into.add_child(h.row([seal(b.life, 44), h.col([h.lab("%s %s" % [Bygone.LIVES[b.life].name, Bygone.LIVES[b.life].han], 17, Look.GOLD, true), h.lab(Bygone.LIVES[b.life].text + ".", 16, Look.MUTED)], 0)], 10))
	if b.done:
		into.add_child(h.lab({"seat": "Your old house is yours again.", "friend": "Your old house goes its own way, as a friend.", "foe": "Your old house will not forgive you.", "banner": "The old banner flies again.", "rest": "The old house sleeps.", "stones": "The old stones hold up our roof."}[b.done], 17))
		return
	into.add_child(h.lab("Signs of who you were: %d of %d" % [mini(Bygone.NEED, b.signs.size()), Bygone.NEED], 17, Look.TEXT, true))
	const GLYPH := {"blade": ["剑", "metal"], "seal": ["印", "earth"], "book": ["书", "wood"], "face": ["故", "fire"], "self": ["我", "water"]}
	into.add_child(h.grid(Bygone.SIGNS.keys().map(func(k: String) -> Control:
		var on: bool = k in b.signs
		var gone: bool = not on and k in b.dug
		return h.tile(SignSeal.make(GLYPH[k][0], GLYPH[k][1], 48, on, on), Bygone.SIGNS[k].name, func() -> void:
			h.toast("Found." if on else ("Lost under the roof." if gone else Bygone.SIGNS[k].how + ".")), {"soft": not on, "rim": Look.GOLD if on else Look.MUTED.darkened(0.5)})), 5))
	if Region.site(g, b.site).known and Bygone.left(g): into.add_child(h.btn("Show it on the map", func() -> void:
		h._site = b.site
		h.show_world()))

## On the map, at the door itself.
func place(into: Control, site: int) -> void:
	if not Bygone.here(g, site): return
	var line := h.row([], 8)
	for k: String in Bygone.THINGS: line.add_child(thing(k, 44, k not in g.bygone.dug))
	into.add_child(line)
	var n := Bygone.risk(g)
	into.add_child(h.lab("Your name is over the door. One thing can be carried out on each visit." + ("" if n == 0 else " %d%% that the roof comes down." % n), 16, Look.MUTED))

## What stands above the question.
func stand() -> Control:
	var e: Dictionary = g.event
	if e.tale != "tomb": return null
	var line := h.row(Bygone.left(g).map(func(k: String) -> Control: return thing(k, 84)), 14)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	return line
