class_name CommonsPage
extends RefCounted
## Life on the mountain 人间烟火: where people gather and why there, and what strangers told at home about their visit.

var h: Hud
var g: Dictionary:
	get: return h.g

static func open(land: Dictionary) -> bool: return land.goal >= 4 and Commons.home(land)

func show() -> void:
	h.close_modal()
	h._open_sheet("commons", "Life on the mountain 人间烟火", func() -> String: return str([g.edit_n, g.commons.on, g.tours.n, g.tours.has("now"), Commons.today(g), g.commons.get("last", {})]), _body)

func _body() -> void:
	h.hint("commons", "People use what you lay out for them. Pave a square and they practise there at dawn; put a way to the water and they sit by it; build something great and strangers come to see it.")
	h.body.add_child(h.section("Morning practice 晨课"))
	h.body.add_child(h.chip("The gong sounds at %d" % Commons.FROM if g.commons.on else "No morning practice", g.commons.on, func() -> void:
		g.commons.on = not g.commons.on))
	var q := Commons.square(g)
	if q.is_empty():
		h.body.add_child(h.lab("There is nowhere to practise. Pave a square of %d by %d tiles and leave it empty." % [Commons.LEAST, Commons.LEAST], 17, Look.tone("warn")))
	else:
		var n := Commons.places(g).size()
		h.body.add_child(h.lab("The training yard has room for %d. A paved square of %d by %d holds many more." % [n, Commons.LEAST, Commons.LEAST] if q.yard else "The square measures %d by %d and has room for %d." % [q.rect.size.x, q.rect.size.y, n], 17, Look.TEXT))
		var last: Dictionary = g.commons.get("last", {})
		if last: h.body.add_child(h.lab("%d came the last time." % last.n, 16, Look.MUTED))
		if g.commons.get("far", 0) > 0: h.body.add_child(h.lab("%d were too far away to hear the gong. It carries %d tiles, and further from a bell tower." % [g.commons.far, Commons.heard(g)], 16, Look.tone("warn")))
		h.body.add_child(_to("Show the square" if not q.yard else "Show the yard", Vector2(q.rect.get_center())))
	h.body.add_child(h.section("Places to sit"))
	var some := Commons.nooks(g).slice(0, 5)
	if some.is_empty(): h.body.add_child(h.lab("Nowhere is pleasant yet. A lotus basin, a blossom tree or a paved bank by the water is a beginning.", 16, Look.MUTED))
	for x: Dictionary in some:
		h.body.add_child(_to(x.name, Vector2(x.pos)))
		h.body.add_child(h.lab(", ".join(x.why.map(func(w: Array) -> String: return "%s %+d" % [Zh.of(w[0]), w[1]])), 16, Look.MUTED))
	if g.goal < Sightseers.FIRST: return
	h.body.add_child(h.section("Visitors 游人"))
	if g.tours.has("now"): h.body.add_child(h.lab("%s: on the mountain now." % Zh.of(Sightseers.FACES[g.tours.now.who]), 17, Look.GOLD))
	else: h.body.add_child(h.lab("The next ones come in about %d days, if the weather holds and nobody is fighting." % maxi(1, ceili((g.tours.next - g.time) / float(Data.DAY))), 16, Look.MUTED))
	var walk := Sightseers.route(g)
	h.body.add_child(h.lab("They would go to see: %s." % ", ".join(walk.map(func(x: Dictionary) -> String: return Zh.of(x.name))) if walk.size() > 1 else "There is hardly anything to see here yet, so nobody comes.", 16, Look.TEXT))
	var last: Dictionary = g.tours.last
	if last.is_empty(): return
	h.body.add_child(h.section("What they told at home"))
	h.body.add_child(h.lab(last.who, 17, Look.GOLD))
	for l: Array in last.lines: h.body.add_child(h.lab("%s %s (%+d)" % [Zh.of(l[0]), Zh.of(l[2]), l[1]], 16, Look.tone("good" if l[1] > 0 else "bad")))

func _to(text: String, at: Vector2) -> Control:
	return h.btn(text, func() -> void:
		h.close_sheet()
		h.main.focus_on(at, true))
