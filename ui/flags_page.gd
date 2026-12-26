class_name FlagsPage
extends RefCounted
## The formations drawn around the valley: what they are, how strong and why, and who has seen them before.

var h: Hud
var g: Dictionary:
	get: return h.g

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("flags", "Formations", func() -> String: return str([g.flags.hash(), g.flag_auto, Flags.limit(g), int(g.stock.spirit) > 9, Flags.figures(g).map(func(x: Dictionary) -> bool: return x.lit)]), _body)

static func _both(k: String) -> String:
	var p: Dictionary = Flags.PATTERNS[k]
	return p.name if Zh.on else "%s %s" % [p.name, p.han]

func _body() -> void:
	h.hint("flags", "Three or more flags near one another make a formation. It works on whoever stands inside the lines, so plant it where raids meet us. The map shows those places while you plant.")
	if War.on(g):
		h.body.add_child(h.lab("Our flags stand at home.", 17, Look.MUTED))
		return
	var up: int = g.flags.filter(func(f: Dictionary) -> bool: return not f.down).size()
	h.body.add_child(h.row([h.lab("%d of %d flags" % [g.flags.size(), Flags.limit(g)], 17, Look.TEXT, true), h.lab("%s each" % Sim.cost_text(Flags.COST), 16, Look.MUTED, false, false)]))
	h.body.add_child(h.btn("Plant flags", func() -> void: h.start_paint("flag_wood"), true))
	var broken := Flags.broken(g)
	if broken:
		var b := h.btn("Mend a flag, %d broken: %s" % [broken.size(), Sim.cost_text(Flags.MEND)], func() -> void: if Flags.mend(g): h.main.sfx.play("good"))
		b.disabled = not Sim.can_afford(g, Flags.MEND)
		h.body.add_child(b)
	h.body.add_child(h.row([h.col([h.lab("Light them when a raid comes", 17, Look.TEXT, true), h.lab("They go out again when it is over", 16, Look.MUTED)], 0), h.chip("On" if g.flag_auto else "Off", g.flag_auto, func() -> void: g.flag_auto = not g.flag_auto)]))
	var all := Flags.figures(g)
	for x: Dictionary in all: _figure(x)
	var loose: int = up - all.reduce(func(n: int, x: Dictionary) -> int: return n + x.flags.size(), 0)
	if loose: h.body.add_child(h.lab("%d flags stand alone. They need two others within nine tiles." % loose, 16, Look.MUTED))
	_known()
	h.body.add_child(h.section("The patterns"))
	h.body.add_child(h.lab("Wood belongs in the east, fire in the south, metal in the west, water in the north. Earth is at home anywhere.", 16, Look.MUTED))
	for k: String in Flags.PATTERNS:
		var need: Dictionary = Flags.PATTERNS[k].need
		h.body.add_child(h.col([h.row([h.lab(_both(k), 17, Look.GOLD, true)] + need.keys().map(func(e: String) -> Label: return h.lab("%d %s" % [need[e], Data.EL_NAME[e].to_lower()], 16, Look.EL[e], true, false)), 6), h.lab(Flags.PATTERNS[k].text, 16, Look.MUTED)], 0))

func _figure(x: Dictionary) -> void:
	h.body.add_child(h.section(_both(x.kind) if x.kind else "Loose flags"))
	if not x.kind:
		h.body.add_child(h.lab("These %d flags do not make a pattern. See below what each one needs." % x.flags.size(), 16, Look.MUTED))
		return
	h.body.add_child(h.lab(Flags.PATTERNS[x.kind].text, 16))
	h.body.add_child(h.row([h.lab("Power %d%%" % roundi(Flags.power(g, x) * 100), 19, Look.GOLD, true), h.lab("Burning" if x.lit else "Dark", 16, Look.tone("good") if x.lit else Look.MUTED, true, false)]))
	h.body.add_child(h.reasons(x.why + Flags.hands(g)))
	var eye := Flags.by_id(g, x.eye)
	if eye: h.body.add_child(h.row([BeastView.flag(eye.el), h.lab("The %s flag is its weak point 阵眼. If that one falls, the rest hardly holds. Someone can be told to guard it in the battle plan." % Data.EL_NAME[eye.el].to_lower(), 16, Look.MUTED)]))
	var b := h.btn("Put it out" if x.lit else "Light it: %d spirit" % Flags.price(x), func() -> void:
		if x.lit: Flags.douse(g, x)
		elif Flags.light(g, x): h.main.sfx.play("gong", 1.2, -8), not x.lit)
	b.disabled = not x.lit and g.stock.spirit < Flags.price(x)
	h.body.add_child(h.row([b, h.btn("On the map", func() -> void:
		h.close_sheet()
		h.main.focus_on(x.mid, true))]))
	h.body.add_child(h.lab("It burns %d spirit stones every six hours, until you put it out." % Flags.price(x), 16, Look.MUTED))

func _known() -> void:
	var who: Array = g.sects.keys().filter(func(id: String) -> bool: return Flags.known(g, id) >= 0.05)
	if who.is_empty(): return
	h.body.add_child(h.section("Who has seen them"))
	for id: String in who: h.body.add_child(h.row([h.lab(Sects.ALL[id].name, 17, Look.TEXT, true), h.lab("Knows %d%%" % roundi(Flags.known(g, id) * 100), 16, Look.tone("bad"), true, false)]))
	h.body.add_child(h.lab("They walk around what they know, and bring people for it. Move the flags, and they have to learn again.", 16, Look.MUTED))
