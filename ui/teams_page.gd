class_name TeamsPage
extends RefCounted
## Teams for a battle: who fights beside whom, in which formation, and who fights alone.

var h: Hud
var g: Dictionary:
	get: return h.g
var b: Dictionary:
	get: return h.g.battle
var _id := -1

func show() -> void:
	_id = -1
	h._open_sheet("teams", "Teams", func() -> String: return str([b.teams, b.rest, b.stations, b.known.keys(), g.disciples.size(), Battle.line(g).size()]), _body)

func _body() -> void:
	h.hint("teams", "Each formation holds only so many people. A large sect fights in several teams, each in its own formation, side by side.")
	h.body.add_child(h.section("Those in no team"))
	h.body.add_child(h.flow([h.chip("Form up by themselves", b.rest == "", func() -> void: b.rest = ""), h.chip("Fight alone", b.rest == "alone", func() -> void: b.rest = "alone")]))
	h.body.add_child(h.lab("They make as many teams as they can, each in the formation that suits it." if b.rest == "" else "They go where they like and hit 8% harder, but nobody covers them.", 16, Look.MUTED))
	h.body.add_child(h.section("Your teams"))
	if b.teams.is_empty(): h.body.add_child(h.lab("None yet. Make one yourself, or let them draw up a list and change what you like.", 16, Look.MUTED))
	for t: Dictionary in b.teams: _card(t)
	var add := h.btn("New team", func() -> void:
		var t := Teams.add(g)
		if t: open(t.id), true)
	add.disabled = b.teams.size() >= Teams.MOST
	h.body.add_child(add)
	h.body.add_child(h.btn("Make teams for everyone", func() -> void:
		if b.teams.is_empty(): Teams.draft(g)
		else: h._confirm("Make all teams anew?", "Your teams are taken apart, and everyone who will fight is put into new ones.", "Make them anew", func() -> void: Teams.draft(g))))
	if b.teams: h.body.add_child(h.btn("Take all teams apart", func() -> void: b.teams = []))
	h.body.add_child(h.btn("Battle plan", h.battle.show))

static func count(t: Dictionary) -> String:
	return "%d of %d people" % [t.who.size(), Teams.room(t)]

func _card(t: Dictionary) -> void:
	var words := [h.lab(Teams.title(t), 18, Look.GOLD, true), h.lab(Forms.LIST[t.form].name if t.form else "They choose their formation", 17), h.lab(count(t), 16, Look.MUTED)]
	var no := Teams.problem(g, t)
	if no: words.append(h.lab(no, 16, Look.tone("bad")))
	var kids := [h.col(words, 0)]
	if t.form: kids.append(FormSketch.make(t.form, Look.TIER[Forms.LIST[t.form].tier], clampi(t.who.size(), 3, Teams.room(t))))
	h.body.add_child(h._card(h.row(kids, 10), func() -> void: open(t.id)))

func open(id: int) -> void:
	_id = id
	h._open_sheet("team", Teams.title({"id": id}), func() -> String: return str([b.teams, b.stations, b.known.keys(), g.disciples.size()]), _team)

func _team() -> void:
	var t := Teams.by_id(g, _id)
	if t.is_empty(): return
	h.body.add_child(h.lab(count(t), 18, Look.GOLD, true))
	var no := Teams.problem(g, t)
	if no: h.body.add_child(h.lab(no, 16, Look.tone("bad")))
	h.body.add_child(h.section("Formation"))
	var line := [h.chip("They choose", t.form == "", func() -> void: Teams.set_form(t, ""))]
	var mine: Array = b.known.keys()
	mine.sort_custom(func(x: String, y: String) -> bool: return Forms.LIST[x].tier > Forms.LIST[y].tier)
	for k: String in mine: line.append(h.chip(Forms.LIST[k].name, t.form == k, func() -> void: Teams.set_form(t, k)))
	h.body.add_child(h.flow(line))
	if t.form:
		var f: Dictionary = Forms.LIST[t.form]
		h.body.add_child(h.row([h.col([h.lab(BattlePage.people(t.form), 16, Look.MUTED), h.lab(f.text, 16)], 0), FormSketch.make(t.form, Look.TIER[f.tier], clampi(t.who.size(), f.need, f.squad))], 10))
	h.body.add_child(h.section("Who is in it"))
	var fill := h.btn("Fill it with the strongest", func() -> void: Teams.fill(g, t), true)
	fill.disabled = t.who.size() >= Teams.room(t)
	h.body.add_child(fill)
	for d: Dictionary in Teams.people(g, t): _person(t, d, true)
	h.body.add_child(h.section("Everyone else"))
	var others: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.id not in t.who and Lives.age(g, d) >= 14)
	others.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Person.might(x) > Person.might(y))
	for d: Dictionary in others.slice(0, 60): _person(t, d, false)
	h.body.add_child(h.row([h.btn("Take this team apart", func() -> void:
		Teams.remove(g, t)
		show()), h.btn("All teams", show)], 8))

func _person(t: Dictionary, d: Dictionary, inside: bool) -> void:
	var other := Teams.of(g, d.id)
	var note := "Strength %d" % roundi(Person.might(d))
	if not Combat.wants_to_fight(g, d): note = "Still a beginner, stays back" if Combat.too_green(g, d) else "Will not fight now"
	elif Battle.station(g, d) not in ["", "gate"]: note = BattlePage.WHERE[Battle.station(g, d)]
	elif other and not inside: note = Teams.title(other)
	var turn := h.btn("Take out" if inside else "Put in", func() -> void:
		if inside: Teams.leave(g, d.id)
		elif Teams.put(g, t, d.id) and b.stations.get(d.id, "") not in ["", "gate"]: b.stations.erase(d.id))
	turn.disabled = not inside and t.who.size() >= Teams.room(t)
	turn.custom_minimum_size.x = 112
	turn.size_flags_horizontal = Control.SIZE_SHRINK_END
	h.body.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab(note, 16, Look.MUTED)], 0), turn], 10))
