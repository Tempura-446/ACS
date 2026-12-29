class_name StaturePage
extends RefCounted
## The five forms of a sect 宗门五象: what we look like from the foot of the mountain, what the next form wants, and a picture to keep.

var h: Hud
var g: Dictionary:
	get: return h.g

static func open(land: Dictionary) -> bool: return land.goal > 0 and Stature.home(land)

func show() -> void:
	h.close_modal()
	h._open_sheet("stature", "Forms of the sect 宗门五象", func() -> String: return str([g.edit_n, g.stature.n, Person.folk(g).size(), int(g.time / Data.HOUR)]), _body)

func _body() -> void:
	var n := Stature.form(g)
	var x: Dictionary = Stature.FORMS[n - 1]
	h.hint("stature", "A sect grows from a camp under the trees to the immortal mountain. Each form wants more people, and some of the things on its list. Which of them is up to you. What has been reached stays.")
	h.body.add_child(_scene(n))
	h.body.add_child(h.lab("%s %s" % [Zh.of(x.name), x.han] if not Zh.on else x.han, 21, Look.GOLD, true))
	h.body.add_child(h.lab(x.text, 16, Look.MUTED))
	h.body.add_child(h.btn("Paint a picture of the mountain", h.postcard.take))
	if n < Stature.FORMS.size():
		var to: Dictionary = Stature.FORMS[n]
		h.body.add_child(h.section("Next: %s" % Zh.of(to.name)))
		var folk := Person.folk(g).size()
		_line("%d people" % Stature.PEOPLE[n], folk >= Stature.PEOPLE[n], str(folk), "")
		h.body.add_child(h.lab("And %d of these %d:" % [Stature.NEED[n], Stature.ASKS[n].size()], 16, Look.MUTED))
		for a: Dictionary in Stature.asks(g): _line(a.text, a.met, _so_far(a), a.to if Stature.can(g, a.k) else "")
	else: h.body.add_child(h.lab("There is nothing above this. There is only what you make of it.", 16, Look.MUTED))
	h.body.add_child(h.section("The road so far"))
	for b: Array in g.stature.book: h.body.add_child(h.row([h.lab(Stature.FORMS[b[0] - 1].name, 17, Look.TEXT, true), h.lab("Day %d" % (int(b[1]) + 1), 16, Look.MUTED, false, false)]))

static func _so_far(a: Dictionary) -> String:
	match a.k:
		"doors", "qi": return "%d%%" % a.have
		"peace": return "%d quarrels" % a.have if a.have else ""
		"square": return "%d by %d" % [a.have, a.have] if a.have else ""
		"wall", "great", "order", "name", "gate": return ""
	return str(a.have)

func _line(text: String, met: bool, has: String, to: String) -> void:
	var r := h.row([h.lab("✓" if met else "·", 18, Look.tone("good") if met else Look.MUTED, true, false), h.lab(text, 17, Look.TEXT if not met else Look.MUTED)], 8)
	if has: r.add_child(h.lab(has, 16, Look.tone("good") if met else Look.GOLD, true, false))
	if met or not to: h.body.add_child(r)
	else:
		r.add_child(Icon.make("chevron", 16, Look.GOLD))
		h.body.add_child(h._card(r, func() -> void: h._to(to)))

func _scene(n: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 150)
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: StatureArt.scene(c, c.size, n))
	return c
