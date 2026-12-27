class_name LifePage
extends RefCounted
## The life of the sect 门中百态: the disciples' market, their circles, what they owe each other, the small contest, and how
## the halls are led.

var h: Hud
var tab := "Market"
var g: Dictionary:
	get: return h.g

const TABS := ["Market", "Cliques", "Debts", "Contest", "Halls"]

func show(on := "") -> void:
	h.close_modal()
	h._tall = true
	if on: tab = on
	h._open_sheet("life", "Life in the sect 门中百态", func() -> String:
		var l: Dictionary = g.life
		return str([tab, int(g.time / 60), l.tax, l.ban, l.turn, l.stalls.size(), l.deals.size(), l.debts.size(), l.debts.map(func(x: Dictionary) -> Array: return [x.id, int(x.owe), x.work, x.late]), l.favours.size(),
			l.circles.map(func(c: Dictionary) -> Array: return [c.id, c.who.size(), c.lead, c.want]), l.contest.get("state", ""), l.contest.get("word", -1), l.contest.get("bet", -1), l.contest.get("prize", 0),
			Halls.HALLS.keys().map(func(k: String) -> Array: return [l.heads[k].aim, l.heads[k].pay, l.heads[k].report, l.heads[k].want, g.halls[k].head]), g.stock.spirit]), _body)

func _body() -> void:
	if not Halls.open(g):
		h.body.add_child(h.lab("There are too few of us for this yet. It begins with the first posts and wages.", 17, Look.MUTED))
		return
	h.body.add_child(h.tabs(TABS, tab, func(t: String) -> void: tab = t))
	match tab:
		"Market": _market()
		"Cliques": _circles()
		"Debts": _debts()
		"Contest": _contest()
		"Halls": _halls()

func _done(ok: bool, text := "") -> void:
	h.main.sfx.play("good" if ok else "bad")
	if text: h.toast(text, "good" if ok else "info")
	h.main.save()

func _pair(a: String, b: String, tone := Look.GOLD) -> Control: return h.row([h.lab(a, 17, Look.TEXT, true), h.lab(b, 17, tone, true, false)])

# --- the market ---

func _market() -> void:
	h.hint("bazaar", "Every payday evening people sell each other what they made, found or no longer wear. Healers and brewers grow rich, and now and then somebody sells chalk.")
	var l: Dictionary = g.life
	if not Bazaar.open(g): h.body.add_child(h.lab("It takes %d people for a market." % Bazaar.FEW, 17, Look.MUTED))
	elif Bazaar.on(g): h.body.add_child(h.lab("The stalls are open until late this evening.", 17, Look.MALACHITE, true))
	else:
		var n := Bazaar.days_left(g)
		h.body.add_child(h.lab("The stalls open this evening." if n == 0 else "The next market is in %d days." % n, 17))
	h.body.add_child(h.section("Your word on it"))
	h.body.add_child(h.flow([[-1, "Forbidden"]].map(func(x: Array) -> Button: return h.chip(x[1], l.ban, func() -> void: _rule(-1))) + range(Bazaar.TAX.size()).map(func(i: int) -> Button:
		return h.chip("No tax" if i == 0 else "%d%% to the sect" % Bazaar.TAX[i], not l.ban and l.tax == i, func() -> void: _rule(i)))))
	h.body.add_child(h.lab("What is forbidden goes on behind the wood pile, among those who mind least." if l.ban else ("Nobody grumbles about a free market." if l.tax == 0 else "What the sect takes, the sellers add to the price, and big circles may ask you to stop."), 16, Look.MUTED))
	for s: Dictionary in l.stalls:
		var by := Person.find(g, s.who)
		if s.who >= 0 and by.is_empty(): continue
		h.body.add_child(h.section(s.name))
		if by: h.body.add_child(h.row([Portrait.make(by, 48), h.lab("%s, trades with skill %d" % [Data.RANKS[by.rank], int(by.skills.talk)], 16, Look.MUTED)], 10))
		if s.goods.is_empty(): h.body.add_child(h.lab("Sold out.", 16, Look.MUTED))
		for w: Dictionary in s.goods: if Bazaar.there(g, s, w): h.body.add_child(h._card(_ware(w), func() -> void: _buy(s, w)))
	if l.deals:
		h.body.add_child(h.section("Heard at the stalls"))
		for t: String in l.deals.slice(0, 10): h.body.add_child(h.lab(t + ".", 16))

func _rule(i: int) -> void:
	if i < 0:
		g.life.ban = true
		for s: Dictionary in g.life.stalls.duplicate(): g.life.stalls.erase(s)
	else:
		g.life.ban = false
		g.life.tax = i
	h.main.sfx.play("tap")
	h.main.save()

func _icon(w: Dictionary, px: int) -> Control:
	match w.kind:
		"gear": return ItemArt.of(g, w.it, px)
		"pill": return ItemArt.pill(w.id, Data.PILLS[w.id].tier)
	return Icon.make("meals" if w.kind == "food" else "ore", px * 0.6)

func _ware(w: Dictionary) -> Control:
	var note := "It fills the stomach and lifts the mood"
	match w.kind:
		"gear": note = Items.cap(Items.tier_text(w.it))
		"pill": note = "%d left" % w.n
		"odd": note = "Nobody can say what it is"
	return h.row([_icon(w, 56), h.col([h.lab(Bazaar.good_name(w), 18, Look.TIER[w.it.tier] if w.kind == "gear" else Look.TEXT, true), h.lab(note, 16, Look.MUTED)], 0), h.lab("%d stones" % w.ask, 17, Look.GOLD, true, false)], 10)

func _buy(s: Dictionary, w: Dictionary) -> void:
	var text: String = Items.describe(g, w.it) + "." if w.kind == "gear" else (Data.PILLS[w.id].desc if w.kind == "pill" else ("Mostly such things are worth nothing. Mostly." if w.kind == "odd" else "You may eat it yourself."))
	var v := h._modal(Bazaar.good_name(w), text, true)
	v.add_child(_pair("They ask", "%d stones" % w.ask))
	v.add_child(_pair("In the stores", "%d stones" % g.stock.spirit, Look.MUTED))
	var no := Bazaar.can_buy(g, s, w)
	var b := h.btn(no if no else "Buy it for the sect", func() -> void:
		h.close_modal()
		var said := Bazaar.buy(g, s, w)
		_done(said != "", said), true)
	b.disabled = no != ""
	v.add_child(b)
	if s.who >= 0 and not w.get("tried", false) and w.ask > 1:
		v.add_child(h.btn("Haggle, %d%%" % Bazaar.haggle_odds(g), func() -> void:
			var ok := Bazaar.haggle(g, w)
			_done(ok, "They sigh, and name a better price." if ok else "Now it costs more, out of spite.")
			_buy(s, w)))
	v.add_child(h.btn("Close", h.close_modal))

# --- circles ---

func _circles() -> void:
	h.hint("circles", "Friends who meet often enough become a circle. They help each other and cover for each other, and once they are %d they begin to ask you for things." % Circles.BIG)
	if g.life.circles.is_empty():
		h.body.add_child(h.lab("Nobody has banded together yet." if Circles.open(g) else "It takes %d people before anybody bands together." % Circles.SECT, 17, Look.MUTED))
		return
	for c: Dictionary in g.life.circles: _circle(c)

func _circle(c: Dictionary) -> void:
	var by := Circles.lead(g, c)
	if by.is_empty(): return
	h.body.add_child(h.section(c.name))
	h.body.add_child(h.row([Portrait.make(by, 56), h.col([h.lab("%s speaks for them" % by.name, 17, Look.TEXT, true), h.lab(Circles.KINDS[c.kind].text, 16, Look.MUTED)], 0)], 10))
	if c.kind == "grudge":
		var foe := Person.any(g, c.key)
		if foe: h.body.add_child(h.lab("It is about %s." % foe.name, 16, Look.tone("bad")))
	h.body.add_child(_pair("Unrest among them", "%d" % int(c.heat), Look.tone("bad") if c.heat >= 60 else (Look.GOLD if c.heat >= 30 else Look.tone("good"))))
	h.body.add_child(h.bar(func() -> float: return c.heat / 100.0, Look.CINNABAR, 10))
	h.body.add_child(h.flow(Circles.people(g, c).map(func(d: Dictionary) -> Button: return h.chip(Lives.short(d), d.id == c.lead, func() -> void: h.open_disciple(d.id)))))
	var foes := Circles.find(g, c.foe)
	if foes: h.body.add_child(h.lab("They measure themselves against these: %s." % foes.name, 16, Look.MUTED))
	if c.purse >= 1: h.body.add_child(h.lab("%d stones in their common purse, for whoever cannot pay." % int(c.purse), 16, Look.MUTED))
	if c.want:
		var w: Array = Circles.WANTS[c.want.kind]
		h.body.add_child(h.lab("They ask for this: %s." % w[0].to_lower(), 18, Look.GOLD, true))
		h.body.add_child(h.lab(w[1] + ". %d days left to answer." % maxi(1, ceili((c.want.until - g.time) / float(Data.DAY))), 16))
		var no := Circles.problem(g, c)
		var yes := h.btn(no if no else "Grant it", _answer.bind(c, "grant"), true)
		yes.disabled = no != ""
		h.body.add_child(h.flow([yes, h.btn("Sit down with them, %d%%" % Circles.talk_odds(g, c), _answer.bind(c, "talk")), h.btn("Say no", _answer.bind(c, "refuse"))]))
	h.body.add_child(h.btn("Break them up", func() -> void: h._confirm("Forbid them to sit together?", "All %d of them will hold it against you. The more unrest there is, the worse it is." % c.who.size(), "Forbid it", _answer.bind(c, "end"))))

func _answer(c: Dictionary, how: String) -> void:
	var said := Circles.answer(g, c, how)
	_done(said != "" and how in ["grant", "talk"], said)

# --- debts ---

func _debts() -> void:
	h.hint("debts", "Stones that were lent, and favours that are remembered. Healers and generous friends end up being owed a great deal.")
	var l: Dictionary = g.life
	h.body.add_child(h.section("Spirit stones 灵石债"))
	if l.debts.is_empty(): h.body.add_child(h.lab("Nobody owes anybody anything.", 17, Look.MUTED))
	var all: Array = l.debts.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.late > b.late)
	for x: Dictionary in all:
		var a := Person.any(g, x.from)
		var b := Person.any(g, x.to)
		if a.is_empty() or b.is_empty(): continue
		var how := "Works it off" if x.work else ("%d days late" % x.late if x.late else "Due in %d days" % maxi(1, ceili((x.due - g.time) / float(Data.DAY))))
		h.body.add_child(h._card(h.row([Portrait.make(a, 48), h.col([h.lab("%s owes %s" % [Lives.short(a), Lives.short(b)], 17, Look.TEXT, true), h.lab(how, 16, Look.tone("bad") if x.late and not x.work else Look.MUTED)], 0), h.lab("%d stones" % ceili(x.owe), 17, Look.GOLD, true, false)], 10), func() -> void: _debt(x)))
	h.body.add_child(h.section("Favours 人情"))
	var some := []
	for k: String in l.favours:
		var two := k.split(":")
		var a := Person.any(g, int(two[0]))
		var b := Person.any(g, int(two[1]))
		if a and b: some.append([a, b, l.favours[k]])
	some.sort_custom(func(p: Array, q: Array) -> bool: return p[2] > q[2])
	if some.is_empty(): h.body.add_child(h.lab("No favours are open.", 17, Look.MUTED))
	for x: Array in some.slice(0, 20): h.body.add_child(_pair("%s owes %s" % [Lives.short(x[0]), Lives.short(x[1])], "one favour" if x[2] == 1 else "%d favours" % x[2]))
	if some.size() > 20: h.body.add_child(h.lab("And %d more" % (some.size() - 20), 16, Look.MUTED))

func _debt(x: Dictionary) -> void:
	var a := Person.any(g, x.from)
	var b := Person.any(g, x.to)
	if a.is_empty() or b.is_empty(): return
	var v := h._modal("%s owes %s" % [Lives.short(a), Lives.short(b)], "%d stones, %s." % [ceili(x.owe), x.why], true)
	v.add_child(h.row([Portrait.make(a, 84), Portrait.make(b, 84)], 14))
	for w: Array in [["pay", "Pay their %d" % ceili(x.owe), "Both will remember it well."], ["work", "Let them work it off", "They carry water until it is even."], ["drop", "Strike it out", "Good for one, and bitter for the other."]]:
		if w[0] == "work" and x.work: continue
		var k: String = w[0]
		var no: bool = k == "pay" and g.stock.spirit < ceili(x.owe)
		var bt := h.btn("Not enough spirit stones" if no else w[1], func() -> void:
			h.close_modal()
			_done(Debts.settle(g, x, k)))
		bt.disabled = no
		v.add_child(bt)
		v.add_child(h.lab(w[2], 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

# --- the small contest ---

func _contest() -> void:
	h.hint("contest", "Every ten days the outer court fights, crafts or debates until two are left. Whoever wins has earned a place in the inner court.")
	var c: Dictionary = g.life.contest
	var next: String = c.by if c else Contest.RINGS.keys()[g.life.bouts % 3]
	var ring: Dictionary = Contest.RINGS[next]
	if not Contest.open(g): h.body.add_child(h.lab("It takes %d young disciples for a contest." % Contest.FEW, 17, Look.MUTED))
	h.body.add_child(h.lab(ring.name if Zh.on else "%s %s" % [ring.name, ring.han], 19, Look.GOLD, true))
	h.body.add_child(h.lab(ring.text, 16, Look.MUTED))
	if Contest.now(g): _final(c)
	else:
		var n := Contest.days_left(g)
		h.body.add_child(h.lab("The contest is today." if n == 0 and c else "The next one is in %d days." % (n if n else Contest.EVERY), 17))
		if c: h.body.add_child(h.flow(range(Contest.PRIZE.size()).map(func(i: int) -> Button: return h.chip("Honour alone" if i == 0 else "A prize of %d" % Contest.PRIZE[i], c.prize == i, func() -> void:
			c.prize = i
			h.main.sfx.play("tap")))))
		var some := Contest.entrants(g)
		some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Contest.skill(a, next) > Contest.skill(b, next))
		if some: h.body.add_child(h.section("Those to watch"))
		for d: Dictionary in some.slice(0, 5): h.body.add_child(h._card(h.row([Portrait.make(d, 44), h.lab(d.name, 17, Look.TEXT, true), h.lab(str(roundi(Contest.skill(d, next))), 17, Look.GOLD, true, false)], 10), func() -> void: h.open_disciple(d.id)))
	var was: Dictionary = g.life.get("last", {})
	if was:
		h.body.add_child(h.section("The last one"))
		h.body.add_child(h.lab("Day %d: %s was first of %d. %s came second." % [was.day + 1, was.top, was.n, was.low], 16))

func _final(c: Dictionary) -> void:
	h.body.add_child(h.lab("Two of %d are left. The last bout is this afternoon." % c.who.size(), 17))
	for id: int in [c.a, c.b]:
		var d := Person.any(g, id)
		if d.is_empty(): continue
		var o := Contest.odds(g) if id == c.a else 100 - Contest.odds(g)
		h.body.add_child(h.row([Portrait.make(d, 72), h.col([h.lab(d.name, 19, Look.TEXT, true), h.lab("%d%% to win" % o, 17, Look.GOLD, true), h.lab("You spoke with them" if c.word == id else ("You have a wager on them" if c.bet == id else ""), 16, Look.MUTED)], 0)], 10))
		var acts := []
		if c.word < 0: acts.append(h.btn("A word in private", func() -> void: _done(Contest.whisper(g, id))))
		if c.bet < 0 and g.stock.spirit >= Contest.BET: acts.append(h.btn("Wager %d to win %d" % [Contest.BET, Contest.pays(g, id)], func() -> void: _done(Contest.bet(g, id))))
		if acts: h.body.add_child(h.flow(acts))
	h.body.add_child(h.lab("A word from you makes them stronger. If they win with it, the others will say that you had chosen beforehand.", 16, Look.MUTED))

# --- the halls ---

func _halls() -> void:
	h.hint("heads", "Tell each hall what matters, and give whoever leads it a purse. They spend it in their own way every payday, and tell you about it.")
	var elders: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.life.aims.has(d.id))
	if elders: h.body.add_child(h.section("What our elders want"))
	for d: Dictionary in elders:
		h.body.add_child(h._card(h.row([Portrait.make(d, 48), h.col([h.lab(d.name, 17, Look.TEXT, true), h.lab(Heads.wish_text(g, d), 16, Look.MUTED), h.bar(func() -> float: return clampf(Heads.part(g, d), 0, 1), Look.GOLD, 8)], 2)], 10), func() -> void: h.open_disciple(d.id)))
	for k: String in Halls.HALLS: _hall(k)

func _hall(k: String) -> void:
	var by := Elders.leader(g, k)
	var x: Dictionary = g.life.heads[k]
	var hall: Dictionary = Halls.HALLS[k]
	h.body.add_child(h.section(hall.name if Zh.on else "%s %s" % [hall.name, hall.han]))
	if by.is_empty():
		h.body.add_child(h.lab("Nobody leads it yet.", 16, Look.MUTED))
		return
	var m: Array = Heads.MANNERS[Heads.manner(by)]
	h.body.add_child(h.row([Portrait.make(by, 56), h.col([h.lab(by.name, 17, Look.TEXT, true), h.lab("%s. %s." % [m[0], m[1]], 16), h.lab("The purse goes on this: %s." % m[2].to_lower(), 16, Look.MUTED)], 0)], 10))
	var two := Heads.rivals(g, k)
	if two:
		h.body.add_child(h.lab("%s wants this chair. Who is to lead?" % two[1].name, 17, Look.CINNABAR, true))
		h.body.add_child(h.flow(two.map(func(d: Dictionary) -> Button: return h.btn(Lives.short(d), func() -> void: _done(Heads.seat(g, k, d.id))))))
	h.body.add_child(h.flow(Heads.AIMS.keys().map(func(a: String) -> Button: return h.chip(Heads.AIMS[a].name, x.aim == a, func() -> void:
		x.aim = a
		h.main.sfx.play("tap")
		h.main.save()))))
	h.body.add_child(h.lab(Heads.AIMS[x.aim].text, 16, Look.MUTED))
	h.body.add_child(h.flow(Heads.PAY.map(func(p: int) -> Button: return h.chip("No purse" if p == 0 else "%d each payday" % p, x.pay == p, func() -> void:
		x.pay = p
		h.main.sfx.play("tap")
		h.main.save()))))
	if x.report: h.body.add_child(h.lab("Last report: %s" % x.report, 16, Look.tone("bad") if x.missing else Look.TEXT))

# --- in the tab of ties ---

## Which circle somebody sits with, what they owe, and what they are owed.
func part(d: Dictionary) -> void:
	if not Halls.open(g) or Myself.is_me(d): return
	var lines := []
	var c := Circles.of(g, d.id)
	if c: lines.append([("%s, and speaks for them" if c.lead == d.id else "%s") % c.name, "Cliques"])
	for x: Dictionary in Debts.of(g, d.id):
		var o := Person.any(g, x.to if x.from == d.id else x.from)
		if o: lines.append([("Owes %s %d stones" if x.from == d.id else "Lent %s %d stones") % [Lives.short(o), ceili(x.owe)], "Debts"])
	for x: Array in Debts.favours_of(g, d.id).slice(0, 4): lines.append([("%s owes them a favour" if x[1] > 0 else "Owes %s a favour") % Lives.short(x[0]), "Debts"])
	if d.get("pack", {}): lines.append(["Carries for themselves: %s" % ", ".join(d.pack.keys().map(func(p: String) -> String: return Data.PILLS[p].name.to_lower())), "Market"])
	if g.life.aims.has(d.id): lines.append(["Wants this: %s" % Heads.wish_text(g, d).to_lower(), "Halls"])
	if lines.is_empty(): return
	h.body.add_child(h.section("Among the others"))
	for l: Array in lines: h.body.add_child(h.lab(l[0] + ".", 16))
	h.body.add_child(h.btn("Life in the sect 门中百态", func() -> void: show(lines[0][1])))
