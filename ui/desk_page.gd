class_name DeskPage
extends RefCounted
## The master's desk: what waits for an answer, what happened since yesterday, and orders that stand by themselves.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Today"

func show(at := "Today") -> void:
	g.report.show = false
	tab = at
	h._open_sheet("desk", "Day %d" % (int(g.time / Data.DAY) + 1), func() -> String: return str([tab, Steward.asks(g), g.standing, g.karma, g.want, g.plan, g.raid_warned, g.vault.size(), g.disciples.map(func(d: Dictionary) -> String: return Elements.strikes(d) + Elements.guards(d)), g.report.get("at", 0), Steward.unread(g)]), _body)

func _body() -> void:
	var tabs := ["Today", "Standing orders"]
	if Steward.unread(g) or tab == "To read": tabs.append("To read")
	h.body.add_child(h.tabs(tabs, tab, func(t: String) -> void: tab = t))
	if tab == "Today": _today()
	elif tab == "To read": _reading()
	else: _orders()

## What has turned up lately and can be read about in one's own time.
func _reading() -> void:
	var list := Steward.unread(g)
	if list.is_empty(): h.body.add_child(h.lab("You have read everything.", 17, Look.MUTED))
	for id: String in list: h.body.add_child(h.btn(Steward.LESSONS[id][0], func() -> void: teach(id)))
	if list.size() > 1: h.body.add_child(h.btn("Put it all away", func() -> void:
		for id: String in list: Steward.learned(g, id)))

func _today() -> void:
	h.campaign.news(h.body)
	if g.raid_warned and g.plan:
		h.body.add_child(h.col([h.lab(Combat.PLANS[g.plan].name, 19, Look.tone("bad"), true), h.lab(Combat.sign_text(g) + " " + Combat.PLANS[g.plan].tip, 16)], 0))
	if g.raid_warned and Elements.raid(g): _coming(Elements.raid(g))
	h.body.add_child(h.row([h.btn("Battle plan", h.battle.show, g.raid_warned), h.btn("Wait for news", _wait)]))
	if Demonic.stirring(g): h.body.add_child(h.btn("Whispers", h.dark.show))
	if g.tablets or g.jars or Husk.astir(g): h.body.add_child(h.btn("Ancestral hall", h.soul.show))
	if Faith.villages(g): h.body.add_child(h.btn("Incense 香火", h.faith.show))
	if Outer.open(g): h.body.add_child(h.btn("The outer court 外院", h.outer.show))
	if Roam.on(g): h.body.add_child(h.btn("Our own journey 云游", h.roam.show))
	if g.cell: h.body.add_child(h.btn("Prisoners", h.cell.show))
	_karma()
	_quest()
	_story()
	h.body.add_child(h.section("The year 四时"))
	h.body.add_child(h.live(h.lab("", 16), "text", func() -> String: return Year.text(g)))
	var soon := Year.next(g)
	if soon: h.body.add_child(h.lab(("%s, today. %s." % [Year.LIST[soon.id].name, Year.LIST[soon.id].soon]) if soon.days == 0 else "%s in %d days. %s." % [Year.LIST[soon.id].name, soon.days, Year.LIST[soon.id].soon], 16, Look.GOLD))
	var wood := Foresight.winter_need(g)
	if wood: h.body.add_child(h.lab("The stoves will still burn about %d timber this winter. We have %d." % [wood, g.stock.wood], 16, Look.tone("bad") if g.stock.wood < wood else Look.MUTED))
	if g.want: h.body.add_child(h.col([h.lab(Hardship.LIST[g.want.id].name, 19, Look.tone("bad"), true), h.lab(Hardship.text(g), 16)], 0))
	h.body.add_child(h.section("Waiting for your word"))
	var list := Steward.asks(g)
	if list.is_empty(): h.body.add_child(h.lab("Nothing. The mountain can look after itself today.", 17, Look.MUTED))
	var easy := Steward.simple(g).size()
	if easy > 1 and Steward.aide(g).is_empty() and Steward.aides(g): h.body.add_child(h.btn("Let somebody keep the desk", _pick))
	if easy > 1: h.body.add_child(h.btn("Settle the %d simple ones" % easy, func() -> void:
		if Steward.settle_simple(g): h.main.sfx.play("good")
		h.main.save(), true))
	for a: Dictionary in list:
		if a.to == -7: continue
		var buttons := []
		for x: Array in a.acts:
			buttons.append(h.btn(x[0], func() -> void:
				if Steward.settle(g, a, x[1]): h.main.sfx.play("good")
				h.main.save(), buttons.is_empty()))
		buttons.append(h.btn("Look", func() -> void: h.follow(a.text, a.to)))
		var words := h.lab(a.text, 18, Look.TEXT, true)
		var who := Person.find(g, a.to) if a.to >= 0 else {}
		h.body.add_child(h.col([h.row([Portrait.make(who, 48), words], 10) if who else words, h.flow(buttons)], 6))
	var did := Steward.did(g)
	if did:
		h.body.add_child(h.section("Settled without you"))
		for x: Dictionary in did.slice(0, 6): h.body.add_child(h.row([h.lab(x.text, 16), h.lab(x.how, 16, Look.MUTED)], 10))
		if did.size() > 6: h.body.add_child(h.lab("And %d more" % (did.size() - 6), 16, Look.MUTED))
	if g.report.get("news", []):
		h.body.add_child(h.section("Since yesterday"))
		for l: Dictionary in g.report.news: h.body.add_child(h.lab(l.text, 16, Look.tone(l.tone)))

## Who is coming, in elements: who should meet them, who should not, and what in the stores would help.
func _coming(el: String) -> void:
	var words := h.col([h.lab("%s attackers" % Data.EL_NAME[el], 19, Look.EL[el], true), h.lab(Elements.text(el), 16)], 0)
	h.body.add_child(h._card(h.row([words, h.lab(Elements.HAN[el], 34, Look.EL[el], true, false)], 10), func() -> void: Ladder.ring(h, el)))
	var well: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Elements.standing(d, el) > 0.01)
	var ill: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Elements.standing(d, el) < -0.01)
	for x: Array in [[well, "Well matched: %s", "good"], [ill, "Badly matched: %s", "bad"]]:
		if x[0]: h.body.add_child(h.lab(x[1] % ", ".join(x[0].map(func(d: Dictionary) -> String: return Lives.short(d))), 16, Look.tone(x[2])))
	var aid: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.slot in ["weapon"] + Arms.BODY and Items.element(it) == Elements.answer(el))
	aid.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.rank(a) > Items.rank(b))
	for it: Dictionary in aid.slice(0, 2): h.body.add_child(h.btn("%s in the stores would help" % it.name, func() -> void: h.stores._item(it)))

## What our decisions have left behind: what holds for some days, what is still to come, and how much the gate can take.
func _karma() -> void:
	var some := Karma.threads(g)
	var now: Array = g.karma.yokes.filter(func(y: Dictionary) -> bool: return y.until > g.time)
	var hurt: bool = Karma.toll(g) and g.karma.falls > 0
	if not some and not now and not hurt: return
	h.body.add_child(h.section("Cause and effect 因果"))
	if hurt: h.body.add_child(h.lab(Karma.standing(g), 18, Look.tone("bad"), true))
	for x: Array in some: h.body.add_child(h.col([h.lab(x[0] + ".", 17), h.lab(Karma.when(x[1]) + ".", 16, Look.MUTED)], 0))
	for y: Dictionary in now:
		var text := Karma.yoke_text(y.k, y.v, (y.until - g.time) / Data.DAY)
		h.body.add_child(h.lab(text[0].to_upper() + text.substr(1) + ".", 16, Look.tone("good" if (y.v > 1) != (y.k == "raid") else "bad")))

## What the sect has said it will do, or the three things it might.
func _quest() -> void:
	var q: Dictionary = g.quest
	if q.now:
		h.body.add_child(h.section("Our undertaking 宏愿"))
		h.body.add_child(h.row([h.lab(Quest.text(q.now), 18, Look.TEXT, true), h.live(h.lab("", 17, Look.GOLD, true, false), "text", func() -> String: return "%d of %d" % [Quest.done(g), g.quest.now.n] if g.quest.now else "")]))
		h.body.add_child(h.bar(func() -> float: return Quest.done(g) / float(g.quest.now.n) if g.quest.now else 1.0, Look.GOLD, 10))
		h.body.add_child(h.lab("%d days left. %s" % [Quest.days_left(g), Quest.gift_text(g, q.now)], 16, Look.MUTED))
	elif q.offers:
		h.body.add_child(h.section("Choose an undertaking 宏愿"))
		h.hint("quest", "Say one of them aloud, and the sect has ten days for it. The other two are forgotten.")
		for i: int in q.offers.size():
			var x: Dictionary = q.offers[i]
			h.body.add_child(h._card(h.col([h.row([h.lab(Quest.KINDS[x.kind].name, 18, Look.TEXT, true)]), h.lab(Quest.text(x) + ".", 16), h.lab(Quest.gift_text(g, x), 16, Look.GOLD)], 0), func() -> void:
				if Quest.swear(g, i): h.main.sfx.play("gong", 1.1, -6)
				h.main.save()))

## Lets the days run until there is something only the master can decide.
func _wait() -> void:
	h.close_sheet()
	h.main.wait()

## Where the long scroll stands.
func _story() -> void:
	if not Story.open(g):
		h.body.add_child(h.btn("The long scroll 长卷", h.story.show))
		return
	var s: Dictionary = g.story
	var line := "The scroll is still rolled up." if s.chapter == 0 else Story.heading(g)
	var who: String = "%s, %s" % [s.name, Story.foe(g).name] if s.known else "%d clues, and %d people it might be" % [s.clues.size(), Story.left(g).size()]
	h.body.add_child(h._card(h.col([h.lab("The long scroll 长卷", 18, Look.GOLD, true), h.lab(line, 17), h.lab(who if s.chapter else "Something will come of it.", 16, Look.MUTED)], 0), h.story.show))

## Who should answer the small things.
func _pick() -> void:
	var v := h._modal("Who keeps the desk? 掌案", "They answer whatever has one sensible answer and costs little, and take paid work. Everything that matters still comes to you. When they are away or hurt, the desk waits for you again.", true)
	for d: Dictionary in Steward.aides(g).slice(0, 8):
		v.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 18, Look.TEXT, true), h.lab("Loyalty %d" % int(d.loyal), 16, Look.MUTED)], 0)], 10), func() -> void:
			Steward.set_aide(g, d.id)
			h.main.sfx.play("good")
			h.close_modal()
			h.main.save()))

func _orders() -> void:
	h.body.add_child(h.section("Who keeps the desk 掌案"))
	var who := Person.find(g, g.standing.aide) if g.standing.aide >= 0 else {}
	if who:
		h.body.add_child(h.row([Portrait.make(who, 48), h.col([h.lab(who.name, 18, Look.TEXT, true), h.lab("Answers the small things" if Steward.aide(g) else "Away or hurt, so the desk waits for you", 16, Look.MUTED)], 0)], 10))
		h.body.add_child(h.row([h.btn("Somebody else", _pick), h.btn("I will do it myself", func() -> void: g.standing.aide = -1)]))
	elif Steward.aides(g): h.body.add_child(h.btn("Let somebody keep the desk", _pick))
	else: h.body.add_child(h.lab("Nobody here has begun to cultivate yet.", 16, Look.MUTED))
	h.hint("standing", "What is switched on here happens by itself, and never reaches your desk.")
	for k: String in Steward.STANDING:
		h.body.add_child(h.row([h.col([h.lab(Steward.STANDING[k][0], 17, Look.TEXT, true), h.lab(Steward.STANDING[k][1], 16, Look.MUTED)], 0), h.chip("On" if g.standing[k] else "Off", g.standing[k], func() -> void: g.standing[k] = not g.standing[k])]))
	for x: Array in [["ask", "Small matters are settled for you", "Whoever it concerns answers, the way they are. What has a price still comes to you."], ["tend", "Fires are tended without you", "Pills and gear are made by whoever holds the bellows. Only the lightning asks."]]:
		h.body.add_child(h.row([h.col([h.lab(x[1], 17, Look.TEXT, true), h.lab(x[2], 16, Look.MUTED)], 0), h.chip("Off" if g.karma[x[0]] else "On", not g.karma[x[0]], func() -> void: g.karma[x[0]] = not g.karma[x[0]])], 10))
	h.body.add_child(h.section("Never sell below"))
	h.hint("keep", "Holds for the market, for carts and for paid orders.")
	for res: String in Market.GOODS:
		if not g.standing.keep.has(res): g.standing.keep[res] = 0
		h.body.add_child(h._stepper(res, Data.RES_NAME[res], "", g.standing.keep, res, 10, 300))
	h.body.add_child(h.section("Open this page by itself"))
	h.body.add_child(h.flow(Steward.WHEN.keys().map(func(k: String) -> Button: return h.chip(Steward.WHEN[k], g.standing.report == k, func() -> void: g.standing.report = k))))
	h.body.add_child(h.section("Explanations"))
	h.body.add_child(h.row([h.lab("A few words the first time something new comes up", 16, Look.MUTED), h.chip("On" if g.standing.teach else "Off", g.standing.teach, func() -> void: g.standing.teach = not g.standing.teach)]))

# --- explained once ---

func teach(id: String) -> void:
	var l: Array = Steward.LESSONS[id]
	var v := h._modal(l[0], l[1])
	h.main.sfx.play("good", 0.8, -14)
	Steward.learned(g, id)
	v.add_child(h.btn("Understood", h.close_modal, true))
	if l[2]: v.add_child(h.btn("Show me", func() -> void:
		h.close_modal()
		_go(id, l[2])))
	v.add_child(h.btn("No more explanations", func() -> void:
		g.standing.teach = false
		h.close_modal()))

func _go(id: String, where: String) -> void:
	match where:
		"campaign": h.campaign.show()
		"world":
			h._site = -1
			h.show_world()
		"posts": h.board.show("Posts")
		"roam": h.roam.show()
		"outer": h.outer.show()
		"build": h.show_build()
		"roads": h.roads.show()
		"bastion": h.bastion.show()
		"court": h.court.show()
		"aegis": h.aegis.show()
		"charts": h.charts.show()
		"story": h.story.show()
		"justice": h.justice.show()
		"life": h.life.show("Market")
		"circles": h.life.show("Cliques")
		"heads": h.life.show("Halls")
		"market": h.stores.show("Market")
		"people": h.show_people()
		"me": h.me.show()
		"battle": h.battle.show()
		"peak": h.peak.show()
		"treasures": h.treasure.show()
		"signs": h.signs.show()
		"teach": h.lecture.show()
		"anchors": h.anchors.show()
		"oath": h.oath.show()
		"concord": h.concord.show()
		"guest": h.concord.show("Guests")
		"stars": h.stars.show("Sky")
		"gate_up": h.stars.show("Gate")
		"lines": h.lines.show()
		"beasts": h.beasts.show()
		"flags": h.flags.show()
		"whispers": h.dark.show()
		"souls": h.soul.show()
		"core": h.core.show()
		"talismans": h.talisman.show()
		"refine": h.refine.show()
		"cell": h.cell.show()
		"faith": h.faith.show()
		"desk": show()
		"person":
			for d: Dictionary in g.disciples:
				if id == "law" and not d.law and d.qi >= 40 or id == "break" and Cultivation.can_break(d) or id == "fork" and d.stage >= 4 and not d.path or id == "trib" and d.stage >= 6 or id == "loyal" and d.loyal < 40 or id == "marks" and Laws.points(d) > 0 or id == "flesh" and Flesh.suits(d):
					h._tab = "Talk" if id == "loyal" else "Qi"
					h.open_disciple(d.id)
					return
