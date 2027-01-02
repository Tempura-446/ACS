class_name BeyondPage
extends RefCounted
## What the realms above the Golden Core open (sim/beyond.gd): on somebody's Qi page, over the map, and as seals in a fight.

var h: Hud
var g: Dictionary:
	get: return h.g

func storm(into: VBoxContainer, stage: int) -> void:
	var f := Beyond.face(stage)
	if f: into.add_child(h.col([h.lab(f[0], 18, Look.EL.metal.lightened(0.2), true), h.lab(f[1], 16, Look.MUTED)], 0))

func _seal(k: String) -> Control:
	var x: Dictionary = Beyond.LIST[k]
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(54, 54)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.draw.connect(func() -> void:
		var tint: Color = Look.EL[x.el]
		disc.draw_circle(Vector2(27, 27), 26, tint.darkened(0.55), true, -1, true)
		disc.draw_arc(Vector2(27, 27), 25, 0, TAU, 48, tint.lightened(0.2), 2.5, true)
		var font := h.root.theme.default_font if h.root.theme and h.root.theme.default_font else ThemeDB.fallback_font
		var w := font.get_string_size(x.glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
		disc.draw_string(font, Vector2(27 - w.x / 2, 27 + font.get_ascent(28) / 2 - font.get_descent(28) / 2), x.glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, tint.lightened(0.5)))
	return disc

static func title(k: String) -> String:
	var x: Dictionary = Beyond.LIST[k]
	return x.han if Zh.on else "%s %s" % [x.name, x.han]

## On their own page: everything their realm has opened.
func section(d: Dictionary) -> void:
	var all := Beyond.gifts(d)
	if all.is_empty(): return
	h.body.add_child(h.section("Above the Golden Core 金丹之上"))
	if Beyond.empty(g, d):
		h.body.add_child(h.lab("The soul is at %s, and only the body sits here. %d hours left." % [Region.site(g, d.soul.site).name, ceili((d.soul.until - g.time) / float(Data.HOUR))], 17, Look.EL.water.lightened(0.2)))
		h.body.add_child(h.btn("Call the soul back", func() -> void:
			Beyond.return_soul(g, d)
			h.main.save()))
	for k: String in all:
		var no := Beyond.problem(g, d, k)
		var b := h.btn("", func() -> void: start(d, k), true)
		h.live(b, "text", func() -> String:
			var why := Beyond.problem(g, d, k)
			return why if why else ("Choose a place on the map" if k == "soul" else ("Speak" if k == "word" else "Do it")))
		h.live(b, "disabled", func() -> bool: return Beyond.problem(g, d, k) != "")
		b.disabled = no != ""
		h.body.add_child(h.row([_seal(k), h.col([h.lab(title(k), 18, Look.EL[Beyond.LIST[k].el].lightened(0.2), true), h.lab(Beyond.LIST[k].does + ".", 16, Look.MUTED), b], 3)], 10))

func start(d: Dictionary, k: String) -> void:
	if Beyond.problem(g, d, k): return
	match k:
		"soul":
			h.close_sheet()
			h.show_world()
			h.toast("Choose a place, and send the soul there.", "info")
		"word": _words(d)
		_: _use(d, k)

func _words(d: Dictionary) -> void:
	var v := h._modal("One word 言出法随", "%s takes a breath. The valley has gone quiet." % Lives.short(d))
	for w: String in Beyond.WORDS:
		var no := Beyond.word_problem(g, w)
		var x: Array = Beyond.WORDS[w]
		var card := h._card(h.row([h.lab(x[1], 38, Look.GOLD if not no else Look.MUTED, true, false), h.col([h.lab(x[0], 19, Look.TEXT, true), h.lab((no if no else x[2]) + ".", 16, Look.MUTED)], 0)], 14), func() -> void:
			if Beyond.word_problem(g, w): return
			h.close_modal()
			_use(d, "word", {"word": w}))
		if no: card.modulate.a = 0.5
		v.add_child(card)
	v.add_child(h.btn("Say nothing", h.close_modal))

func _use(d: Dictionary, k: String, aim := {}) -> void:
	h.close_modal()
	h.close_sheet()
	if not Beyond.use(g, d, k, aim): return
	h.main.focus_on(d.pos)
	h.main.save()

# --- the map ---

func _ready_for(k: String) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return Beyond.can(d, k) and Beyond.problem(g, d, k) == "")

## A place is chosen: who could be there this moment, without their body.
func place(into: VBoxContainer, s: Dictionary) -> void:
	for d: Dictionary in g.disciples: if Beyond.empty(g, d) and d.soul.site == s.id:
		into.add_child(h.lab("%s sits here unseen. A party of ours does %d%% better." % [Lives.short(d), Beyond.HELP], 17, Look.EL.water.lightened(0.25), true))
		return
	var them := _ready_for("soul")
	if them.is_empty(): return
	var all := []
	for d: Dictionary in them.slice(0, 3): all.append(h._card(h.row([Portrait.make(d, 44), h.lab("%s's soul sits down here" % Lives.short(d), 17, Look.EL.water.lightened(0.25), true)], 8), func() -> void:
		if Beyond.use(g, d, "soul", {"site": s.id}):
			h.main.sfx.play("rise", 1.3, -6)
			h.main.save()
		h._site_panel()))
	for c: Control in all: into.add_child(c)

## Nothing is chosen: what can be done for the whole map.
func over_map(into: VBoxContainer) -> void:
	if Beyond.senses(g): into.add_child(h.lab("Every road lies open to us for %d hours more." % ceili((g.beyond.sense - g.time) / float(Data.HOUR)), 17, Look.EL.metal.lightened(0.2), true))
	for k: String in ["sense", "home"]:
		var them := _ready_for(k)
		if them.is_empty() or k == "sense" and Beyond.senses(g): continue
		var d: Dictionary = them[0]
		into.add_child(h._card(h.row([_seal(k), h.col([h.lab("%s: %s" % [Lives.short(d), Zh.of(Beyond.LIST[k].name)], 18, Look.TEXT, true), h.lab(Beyond.LIST[k].does + ".", 16, Look.MUTED)], 0)], 10), func() -> void:
			if Beyond.use(g, d, k):
				h.main.sfx.play("gong", 1.2, -4)
				h.main.save()
			h._site_panel()))

# --- a fight ---

const WAR := ["home", "hill", "word", "sky"]

func sig() -> String:
	return str(g.disciples.filter(func(d: Dictionary) -> bool: return d.stage >= 8).map(func(d: Dictionary) -> Array: return WAR.map(func(k: String) -> bool: return Beyond.problem(g, d, k) == "")))

func seals() -> Array:
	var out := []
	for k: String in WAR:
		var them := _ready_for(k)
		if them.is_empty() or k == "hill" and Beyond.awake(g): continue
		var d: Dictionary = them[0]
		var x: Dictionary = Beyond.LIST[k]
		out.append(PowerSeal.make(h.battle, "beyond" + k, {"pic": PowerSeal.face(d), "face": true, "glyph": x.glyph, "rim": Look.EL[x.el], "name": "%s: %s" % [Lives.short(d), Zh.of(x.name)], "does": x.does, "careful": k != "word", "act": func() -> void: start(d, k)}))
	return out
