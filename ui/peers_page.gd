class_name PeersPage
extends RefCounted
## The rivers and lakes 江湖恩怨: who out there remembers us, what lies between us, and where everybody stands.

const STATE := {"home": "In their own house", "shut": "Behind a stone door", "held": "In our cell", "road": "On the road, without a house"}

var h: Hud
var g: Dictionary:
	get: return h.g
var _all := false

static func open(g_: Dictionary) -> bool: return g_.has("peers") and (Region.open(g_) or not g_.peers.list.is_empty())

func show() -> void:
	h.close_modal()
	h._tall = true
	h._open_sheet("peers", "Rivers and lakes 江湖", func() -> String: return str([Peers.alive(g).map(func(p: Dictionary) -> Array: return [p.id, int(p.feel), p.state, p.stage]), int(g.time / Data.DAY), _all]), _body)

func _body() -> void:
	h.hint("peers", "Whoever leads a raid against us is somebody. They remember how it ended, grow, and come back. What you do with them when they lie in the grass is worth more thought than the raid was.")
	var them := Peers.alive(g)
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Peers._weight(a) > Peers._weight(b) if Peers._weight(a) != Peers._weight(b) else a.id < b.id)
	h.body.add_child(h.section("Those who remember us"))
	if them.is_empty(): h.body.add_child(h.lab("Nobody yet. It will not stay that way.", 17, Look.MUTED))
	for p: Dictionary in them: h.body.add_child(_card(p))
	h.body.add_child(h.section("The ranking of all under heaven 江湖榜"))
	var all := Peers.ranking(g)
	var most := 30 if _all else 10
	for i in mini(most, all.size()): h.body.add_child(_place(all[i], i + 1))
	var mine := -1
	for i in all.size(): if mine < 0 and all[i].sect == "us": mine = i
	if mine >= most: h.body.add_child(_place(all[mine], mine + 1))
	h.body.add_child(h.btn("Only the first ten" if _all else "The first thirty", func() -> void:
		_all = not _all
		h.main.save()))

## Their house and how far they have come, in one line.
func _who(p: Dictionary) -> String:
	return ("%s，%s" if Zh.on else "%s, %s") % [Zh.of(Peers.house(g, p) if p.sect else "No house"), Zh.of(Data.STAGES[p.stage].name)]

func _place(x: Dictionary, n: int) -> Control:
	var ours: bool = x.sect == "us"
	var was: int = g.peers.rank.get(x.name, 0)
	var move := "" if was == 0 or was == n else ("▲" if was > n else "▼")
	var house: String = g.sect if ours else (Sects.ALL[x.sect].name if x.sect else "No house")
	var at := h.lab("%d%s" % [n, move], 18, Look.GOLD if n <= 3 else Look.MUTED, true, false)
	at.custom_minimum_size.x = 38
	var c := h.row([at, Portrait.make(x.face, 44), h.col([h.lab(x.name, 17, Look.GOLD if ours else Look.TEXT, true), h.lab(house, 16, Look.MUTED)], 0),
		h.col([h.lab(Data.STAGES[x.stage].name, 16, Look.TEXT, false, false), h.lab("Strength %d" % x.n, 16, Look.MUTED, false, false)], 0)], 8)
	if x.p >= 0: return h._card(c, func() -> void: person(x.p))
	if x.id >= 0: return h._card(c, func() -> void: h.open_disciple(x.id))
	return h._card(c, func() -> void: h.toast("We have never met.", "info"))

func _card(p: Dictionary) -> Control:
	var tone := Look.signed_color(p.feel) if absf(p.feel) >= 6 else Look.MUTED
	var parts := [h.lab(p.name, 18, Look.TEXT, true), h.lab(_who(p), 16, Look.MUTED), h.lab(Peers.word(p), 16, tone)]
	if p.eye >= 0: parts.append(h.lab("Measures themselves by %s" % p.eyed, 16, Look.GOLD))
	return h._card(h.row([Portrait.make(Peers.face(p), 60), h.col(parts, 1)], 10), func() -> void: person(p.id))

## Everything between them and us.
func person(id: int) -> void:
	var p := Peers.find(g, id)
	if p.is_empty(): return
	var t: Dictionary = Peers.TEMPERS[p.temper]
	var v := h._modal(p.name, "", true)
	v.add_child(CastPage._middle(Portrait.make(Peers.face(p), 128)))
	v.add_child(h.lab(_who(p), 17, Look.TEXT, true))
	v.add_child(h.lab("Strength %d" % Peers.might(g, p), 16, Look.MUTED))
	v.add_child(h.lab("Sits in the high seat of their house" if p.seat else STATE.get(p.state, "Gone"), 16, Look.MUTED))
	v.add_child(h.lab(("%s：%s。" if Zh.on else "%s. %s.") % [Zh.of(t.name), Zh.of(t.desc)], 16))
	v.add_child(h.row([h.lab("What they think of us", 16, Look.MUTED, false, false), h.bar(func() -> float: return (p.feel + 100) / 200.0, Look.signed_color(p.feel), 10), h.lab("%+d" % int(p.feel), 16, Look.TEXT, true, false)]))
	v.add_child(h.lab(Peers.word(p) + ".", 17, Look.signed_color(p.feel), true))
	if p.k: v.add_child(h.lab("A great power has woken in them: %s." % Zh.of(Might.LIST[p.k].name), 16, Look.EL[p.el]))
	if p.sworn: v.add_child(h.lab("Sworn family of %s. They will never march against us." % p.eyed, 16, Look.tone("good")))
	elif p.owe: v.add_child(h.lab("They owe us a life.", 16, Look.tone("good")))
	elif p.blood: v.add_child(h.lab("They have sworn to see blood for it.", 16, Look.tone("bad")))
	if p.eye >= 0: v.add_child(h.lab("Measures themselves by %s" % p.eyed, 16, Look.GOLD))
	if p.won + p.lost: v.add_child(h.lab("Against us they have won %d times and lost %d times." % [p.won, p.lost], 16, Look.MUTED))
	v.add_child(h.section("What lies between us"))
	for i: int in range(p.told.size() - 1, -1, -1): v.add_child(h.lab("Day %d: %s." % [int(p.told[i][0] / Data.DAY) + 1, Zh.of(p.told[i][1])], 16))
	if p.told.is_empty(): v.add_child(h.lab("Nothing yet.", 16, Look.MUTED))
	if p.state in ["home", "road"]:
		for k: String in Peers.ACTS:
			var a: Dictionary = Peers.ACTS[k]
			var no := Peers.problem(g, p, k)
			var says: String = a.desc
			match k:
				"gift": says = "What they think of us %+d" % Peers.TEMPERS[p.temper].gift
				"ask": if no == "": says = "%d%% that they come" % Peers.ask_odds(p)
			var head := [h.lab(a.name, 18, Look.TEXT if no == "" else Look.MUTED, true)]
			if a.cost: head.append(h.cost_row(a.cost))
			var c := h._card(h.col([h.row(head), h.lab(no if no else says, 16, Look.MUTED)], 0), func() -> void:
				if Peers.problem(g, p, k): return
				if k == "duel": return _whom(p)
				_do(p, k))
			if no: c.modulate.a = 0.55
			v.add_child(c)
	v.add_child(h.btn("Close", h.close_modal, true))

func _do(p: Dictionary, k: String, who := -1) -> void:
	h.close_modal()
	Peers.act(g, p, k, who)
	h.main.sfx.play("good")
	h.main.save()
	if not g.bout: person(p.id)

func _whom(p: Dictionary) -> void:
	var v := h._modal("Who shall go to the ford?", "%s has a strength of %d." % [p.name, Peers.might(g, p)])
	for d: Dictionary in Peers.able(g).slice(0, 6):
		v.add_child(h._card(h.row([Portrait.make(d, 52), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("Strength %d. Even stances give us %d%%." % [Person.might(d), Peers.odds(g, p, d)], 16, Look.MUTED)], 0)], 10), func() -> void: _do(p, "duel", d.id)))
	v.add_child(h.btn("Nobody, then", h.close_modal, true))

# --- elsewhere ---

## On the page of one of ours: who out there measures themselves by them.
func section(d: Dictionary) -> void:
	var them := Peers.rivals(g, d)
	if them.is_empty(): return
	h.body.add_child(h.section("Out there somebody knows this name 江湖"))
	for p: Dictionary in them: h.body.add_child(_card(p))

## Whoever leads those who are fighting us right now.
func bar() -> Control:
	var p := Peers.find(g, g.get("peers", {}).get("now", {}).get("id", -1))
	if p.is_empty() or g.peers.now.fell: return null
	var line := "%s leads them, for the first time." % p.name if p.won + p.lost == 0 else "%s leads them. Against us they have won %d times and lost %d times." % [p.name, p.won, p.lost]
	return h.row([Portrait.make(Peers.face(p), 40), h.lab(line, 16, Look.tone("bad"))], 8)
