class_name DeskPage
extends RefCounted
## The master's desk: what waits for an answer, what happened since yesterday, and orders that stand by themselves.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Today"

const TABS := ["Today", "Letters", "Pages", "Routine", "Chronicle"]

func show(at := "") -> void:
	g.report.show = false
	if at == "To read": at = "Today"
	tab = at if at else ("Letters" if g.tray.list else "Today")
	if h.sheet.visible and h._sheet_kind == "desk":
		h._rebuild(h._sheet_sig.call())
		h._scroll_top()
		return
	h._open_sheet("desk", "Day %d" % (int(g.time / Data.DAY) + 1), _key, _body, [], show_again)

## Coming back from a page finds the desk as it was left.
func show_again() -> void: show(tab)

func toggle() -> void:
	if not h._toggle("desk"): show()

## What the open tab looks like. Only what stands on it, so that a list one is reading does not start again from the top.
func _key() -> String:
	var all := [tab, g.standing, g.karma, g.tray.list.size(), g.tray.stop, g.tray.help, g.tray.trust]
	match tab:
		"Today": all += [shelf, h.left(), g.want, g.plan, g.raid_warned, g.vault.size(), g.report.get("at", 0), Steward.unread(g), g.deeds.luck, g.deeds.now, g.deeds.done]
		"Letters": all += [g.tray.done.map(func(x: Dictionary) -> int: return x.said), g.tray.done.size(), g.tray.n, int(g.time / Data.HOUR)]
		"Pages": all = [tab, g.index.pins, g.index.fresh, g.index.known.size()]
		"Chronicle": all = [tab, g.log_n, h._log_important]
	return str(all)

func _body() -> void:
	h.pinned.add_child(h.tabs(TABS, tab, func(t: String) -> void: tab = t))
	match tab:
		"Today": _today()
		"Letters": _letters()
		"Pages": h.index.into(h.body)
		"Routine": _orders()
		"Chronicle": h.log_into(h.pinned, h.body)

# --- letters ---

func _letters() -> void:
	if g.tray.list.is_empty(): h.body.add_child(h.lab("No letters. What can wait is laid here instead of stopping the day.", 17, Look.MUTED))
	var by := Tray.elder(g)
	for x: Dictionary in g.tray.list:
		var who := Person.any(g, x.e.get("who", -1))
		var face: Dictionary = x.e.get("face", x.e.get("recruit", who))
		var note: String = Tray.KINDS[x.kind][0]
		var words := h.col([h.lab(x.title, 19, Look.TEXT, true), h.lab(("%s, and only you can answer" % note) if x.heavy and not g.tray.trust else note, 16, Look.GOLD if x.heavy else Look.MUTED), h.live(h.lab("", 16, Look.MUTED), "text", func() -> String: return Tray.when(g, x))], 0)
		h.body.add_child(h._card(h.row(([Portrait.make(face, 56)] if face else []) + [words], 10), _open.bind(x)))
	if by.is_empty() and Steward.aides(g): h.body.add_child(h.btn("Let somebody keep the desk", _pick))
	elif by and g.tray.list: h.body.add_child(h.lab("%s will answer the light ones if you do not." % Lives.short(by), 16, Look.MUTED) if g.tray.help else h.lab("%s waits for you to answer." % Lives.short(by), 16, Look.MUTED))
	if g.tray.done.is_empty(): return
	h.body.add_child(h.section("Answered for you"))
	h.hint("judge", "Tell them what you think of it. They remember, and the next time they lean your way a little more.")
	for x: Dictionary in g.tray.done.slice(0, 6):
		var d := Person.any(g, x.who)
		if d.is_empty(): continue
		var words := h.col([h.lab(x.title, 18, Look.TEXT, true), h.lab(x.how + ".", 17), h.lab(Tray.why(g, x), 16, Look.MUTED)], 0)
		h.body.add_child(h.row([Portrait.make(d, 48), words], 10))
		if x.said: h.body.add_child(h.lab("You told them it was well judged." if x.said > 0 else "You told them you would have done otherwise.", 16, Look.tone("good" if x.said > 0 else "bad")))
		elif Person.find(g, x.who): h.body.add_child(h.flow([h.btn("Well judged", _judge.bind(x, true)), h.btn("I would have done otherwise", _judge.bind(x, false))]))

func _open(x: Dictionary) -> void:
	h.main.sfx.play("tap")
	if not Tray.open(g, x): h.toast("%s. Time has settled it before you could." % x.title, "info")

func _judge(x: Dictionary, good: bool) -> void:
	Tray.judge(g, x, good)
	h.main.sfx.play("good" if good else "tap")
	h.main.save()

## What has turned up lately and can be read about in one's own time.
func _reading() -> void:
	var list := Steward.unread(g)
	h.body.add_child(h.grid(list.slice(0, 6).map(func(id: String) -> Control: return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture("items/page"), Vector2(60, 40)), Steward.LESSONS[id][0], teach.bind(id))), 3))
	if list.size() > 1: h.body.add_child(h.btn("Put it all away", func() -> void:
		for id: String in list: Steward.learned(g, id)))

func _today() -> void:
	h.campaign.news(h.body)
	_luck()
	if g.raid_warned and g.plan:
		h.body.add_child(h.col([h.lab(Combat.PLANS[g.plan].name, 19, Look.tone("bad"), true), h.lab(Combat.sign_text(g) + " " + Combat.PLANS[g.plan].tip, 16)], 0))
	if g.raid_warned and Elements.raid(g): _coming(Elements.raid(g))
	if g.index.pins: h.body.add_child(h.index.shortcuts())
	if g.want: h.body.add_child(h.col([h.lab(Hardship.LIST[g.want.id].name, 19, Look.tone("bad"), true), h.lab(Hardship.text(g), 16)], 0))
	h.body.add_child(h.section("Waiting for your word"))
	var list := Steward.left(g)
	if list.is_empty(): h.body.add_child(h.lab("Nothing. The mountain can look after itself today.", 17, Look.MUTED))
	# The same matter several times over is one picture with a number on it.
	var many := {}
	for a: Dictionary in list: if a.to != -7: many[a.text] = many.get(a.text, []) + [a]
	var shown: Array = many.values().map(func(x: Array) -> Array: return [x[0], x.size()])
	h.body.add_child(h.grid(shown.slice(0, 9).map(func(x: Array) -> Control: return _wants(x[0], x[1])), 3))
	if shown.size() > 9: h.body.add_child(h.lab("And %d more" % (shown.size() - 9), 16, Look.MUTED))
	# The faces come first. What settles many of them at once stands below.
	var below := []
	var easy := Steward.simple(g, list).size()
	if easy > 1 and Steward.aide(g).is_empty() and Steward.aides(g): below.append(h.btn("Let somebody keep the desk", _pick))
	if easy > 1: below.append(h.btn("Settle the %d simple ones" % easy, func() -> void:
		if Steward.settle_simple(g): h.main.sfx.play("good")
		h.main.save(), true))
	below.append(h.btn("Wait for news", _wait))
	# Before the first raid nobody needs a plan for one.
	if g.raid_warned or g.raids > 0 or g.goal >= 3: below.append(h.btn("Battle plan", h.battle.show, g.raid_warned))
	h.body.add_child(h.flow(below))
	_shelf()

var shelf := ""  ## what has been taken down from the shelf

## Everything that is good to know and waits for nobody stands on a shelf as a picture, and is taken down with a touch.
func _shelf() -> void:
	var did := Steward.did(g)
	var news: Array = g.report.get("news", [])
	var unread := Steward.unread(g).size()
	var karma: bool = Karma.threads(g).size() + g.karma.yokes.size() > 0 or Karma.toll(g) and g.karma.falls > 0
	var things := [
		["deeds", "Within reach 近功", "items/hammer-plain", not g.deeds.now.is_empty(), 0, false, _deeds],
		["quest", "Our undertaking 宏愿", "tenets/letters", not g.quest.now.is_empty() or not g.quest.offers.is_empty(), 0, g.quest.now.is_empty(), _quest],
		["story", "The long scroll 长卷", "items/map", true, 0, false, _story],
		["bygone", "A former life 前尘", "finds/jade", Bygone.on(g), 0, false, func() -> void: h.bygone.card(h.body)],
		["karma", "Cause and effect 因果", "items/mirror", karma, 0, false, _karma],
		["year", "The year 四时", "trees/" + ["cherry", "pine", "wisteria", "maple", "pine-snow"][int(g.time / Data.DAY / Data.SEASON_DAYS) % 5], true, 0, false, _year],
		["did", "Settled without you", "things/abacus", not did.is_empty(), did.size(), false, _settled.bind(did)],
		["news", "Since yesterday", "tenets/incense", not news.is_empty(), news.size(), false, _news.bind(news)],
		["read", "Worth reading", "items/page", unread > 0, unread, false, _reading],
	].filter(func(x: Array) -> bool: return x[3])
	h.body.add_child(h.section("On the shelf"))
	h.body.add_child(h.grid(things.map(func(x: Array) -> Control: return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(x[2]), Vector2(56, 44)), x[1], func() -> void:
		h.main.sfx.play("tap")
		shelf = "" if shelf == x[0] else x[0], {"count": x[4] if x[4] > 1 else 0, "call": x[5], "rim": Look.GOLD if shelf == x[0] else Look.MUTED.darkened(0.5)})), 4))
	for x: Array in things: if x[0] == shelf: x[6].call()

func _year() -> void:
	h.body.add_child(h.section("The year 四时"))
	h.body.add_child(h.live(h.lab("", 16), "text", func() -> String: return Year.text(g)))
	var soon := Year.next(g)
	if soon: h.body.add_child(h.lab(("%s, today. %s." % [Year.LIST[soon.id].name, Year.LIST[soon.id].soon]) if soon.days == 0 else "%s in %d days. %s." % [Year.LIST[soon.id].name, soon.days, Year.LIST[soon.id].soon], 16, Look.GOLD))
	var wood := Foresight.winter_need(g)
	if wood: h.body.add_child(h.lab("The stoves will still burn about %d timber this winter. We have %d." % [wood, g.stock.wood], 16, Look.tone("bad") if g.stock.wood < wood else Look.MUTED))

func _settled(did: Array) -> void:
	h.body.add_child(h.section("Settled without you"))
	for x: Dictionary in did.slice(0, 4): h.body.add_child(h.brief(Tile.page(_about({"to": x.get("to", 0), "text": x.text}), Vector2(34, 34)) if x.get("to", 0) < 0 else (Portrait.make(Person.any(g, x.to), 34) if x.has("to") and Person.any(g, x.to) else Tile.page("annals", Vector2(34, 34))), x.text, "info", x.how))
	if did.size() > 4: h.body.add_child(h.lab("And %d more" % (did.size() - 4), 16, Look.MUTED))

func _news(news: Array) -> void:
	h.body.add_child(h.section("Since yesterday"))
	for l: Dictionary in news:
		var who := Person.any(g, l.get("who", -1))
		h.body.add_child(h.brief(Portrait.make(who, 34) if who else Icon.make("log", 24, Look.tone(l.tone)), l.text, l.tone))

## The page a matter without a face belongs to. See Hud.follow.
func _about(a: Dictionary) -> String:
	const AT := {-2: "world", -3: "board", -4: "board", -5: "roads", -6: "me", -8: "treasures", -9: "beasts", -10: "flags", -11: "dark", -12: "refine", -13: "core", -14: "souls", -15: "cell", -16: "faith", -17: "roam", -18: "outer", -19: "world",
		-20: "justice", -21: "aegis", -22: "story", -23: "lines", -24: "anchors", -25: "oath", -26: "concord", -27: "life", -28: "life", -29: "life", -30: "life", -31: "stars", -32: "stars", -40: "beasts_guard"}
	if a.to == -21 and str(a.text).contains("chart"): return "charts"
	return AT.get(a.to, "stores")

## One thing that waits, as the face it is about. Pressing it asks for the answer.
func _wants(a: Dictionary, many := 1) -> Control:
	var who := Person.find(g, a.to) if a.to >= 0 else {}
	var pic: Control = Portrait.make(who, 74) if who else Tile.page(_about(a), Vector2(84, 74))
	return h.tile(pic, a.text, _ask.bind(a), {"call": not a.acts.is_empty(), "lines": 4, "count": many if many > 1 else 0})

## The matter itself: whoever it is about stands there and waits.
func _ask(a: Dictionary) -> void:
	if a.acts.is_empty():
		# Nothing to decide from here: it leads there.
		h.follow(a.text, a.to)
		return
	var v := h._scene("Waiting for your word", a.text)
	h.modal.set_meta("closable", true)
	var who := Person.find(g, a.to) if a.to >= 0 else {}
	if who: h._stand(Portrait.make(who, 152))
	for x: Array in a.acts: v.add_child(h.btn(x[0], func() -> void:
		h.close_modal()
		if Steward.settle(g, a, x[1]): h.main.sfx.play("good")
		h.main.save(), x == a.acts[0]))
	v.add_child(h.btn("Look", func() -> void:
		h.close_modal()
		h.follow(a.text, a.to)))
	v.add_child(h.btn("Later", h.close_modal))

## What stands for a stroke of fortune, a small aim or an undertaking.
const PIC := {
	"work": "items/hammer-plain", "qi": "things/censer", "grow": "things/hoe", "raid": "banners/sword", "insight": "items/page", "loyal": "tenets/hearth", "stones": "icons/spirit", "gear": "items/sword-metal", "herbs": "icons/herbs", "past": "items/lantern",
	"folk": "things/bowl", "rooms": "things/brick", "brew": "items/pill-qi", "craft": "things/tongs", "raids": "banners/sword", "trips": "items/satchel", "tasks": "tenets/letters", "steps": "trees/pine", "base": "items/pill-foundation", "gold": "items/pill-gold",
	"wise": "items/page", "hands": "things/shuttle", "friends": "tenets/hearth", "wed": "items/lantern", "fame": "things/gong", "land": "banners/field", "ally": "items/fan-plain", "spells": "items/talisman-flame", "casts": "items/talisman-thunder", "arts": "items/pen-plain",
	"raised": "things/tile", "courts": "trees/maple", "realms": "items/lantern", "beasts": "guards/tiger", "lessons": "things/inkstone", "prayers": "tenets/incense",
	"people": "things/bowl", "rise": "trees/pine", "answer": "tenets/incense",
}

func _pic(k: String, px := Vector2(84, 66)) -> Control: return Tile.pic(func() -> Texture2D: return Tile.picture(PIC.get(k, "things/gong")), px)

## A picture that is asked about before it is chosen, or that leads somewhere.
func _offer(k: String, name: String, text: String, act: String, does: Callable) -> void:
	var v := h._scene(name, text)
	h.modal.set_meta("closable", true)
	var pic := _pic(k, Vector2(150, 130))
	h._stand(pic)
	v.add_child(h.btn(act, func() -> void:
		h.close_modal()
		does.call(), true))
	v.add_child(h.btn("Later", h.close_modal))

## A stroke of fortune: one of three.
func _luck() -> void:
	if g.deeds.luck.is_empty(): return
	h.body.add_child(h.section("A stroke of fortune 机缘"))
	h.hint("luck", "Take one of them. The other two were never there.")
	var all := []
	for i: int in g.deeds.luck[0].size():
		var k: String = g.deeds.luck[0][i]
		var what := Deeds.boon_text(g, k) + "."
		var under := h.lab(what, 15, Look.MUTED)
		under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		all.append(h.tile(_pic(k), Deeds.BOONS[k][0], _offer.bind(k, Deeds.BOONS[k][0], what, "Take it", func() -> void:
			if Deeds.take(g, i): h.main.sfx.play("gong", 1.1, -6)
			h.main.save()), {"call": true, "under": under}))
	h.body.add_child(h.grid(all, 3))

## What the sect could do next: three small things, each with its bar.
func _deeds() -> void:
	if g.deeds.now.is_empty(): return
	h.body.add_child(h.section("Within reach 近功"))
	h.hint("deeds", "Small things that are nearly done. Each brings a gift, and every fourth a stroke of fortune.")
	var all := []
	for k: String in g.deeds.now:
		if Deeds.need(g, k) == 0: continue
		var how := h.live(h.lab("", 15, Look.GOLD, true, false), "text", func() -> String: return "%d of %d" % [mini(Deeds.have(g, k), Deeds.need(g, k)), Deeds.need(g, k)])
		how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		all.append(h.tile(_pic(k), Deeds.LIST[k][0], func() -> void:
			_offer(k, Deeds.LIST[k][0], "%s. Gift: %s." % [Deeds.text(g, k), Sim.cost_text(Deeds.gift(g, k))], "Go there", h._to.bind(Deeds.where(k))),
			{"under": h.col([how, h.bar(func() -> float: return Deeds.share(g, k), Look.GOLD, 6)], 2)}))
	h.body.add_child(h.grid(all, 3))
	# One light for every deed on the way to the next stroke of fortune.
	var lit: int = g.deeds.done % Deeds.EVERY
	var lights := h.row([], 6)
	for i in Deeds.EVERY: lights.add_child(Icon.make("qi", 22, Look.GOLD if i < lit else Look.MUTED.darkened(0.45)))
	lights.add_child(h.lab("%d more until the next stroke of fortune." % (Deeds.EVERY - lit), 16, Look.MUTED))
	h.body.add_child(lights)
	var kept: Array = g.deeds.boons.keys().filter(func(k: String) -> bool: return k in Deeds.KEPT)
	if kept: h.body.add_child(h.grid(kept.map(func(k: String) -> Control:
		var gain := "%d%%" % absi(roundi((Deeds.mod(g, k) - 1) * 100))
		return h.tile(_pic(k, Vector2(60, 40)), gain, func() -> void: h.toast("%s. %s." % [Deeds.BOONS[k][0], Deeds.BOONS[k][1] % absi(roundi((Deeds.mod(g, k) - 1) * 100))], "good"), {"soft": true})), 4))

## Who is coming, in elements: who should meet them, who should not, and what in the stores would help.
func _coming(el: String) -> void:
	var words := h.col([h.lab("%s attackers" % Data.EL_NAME[el], 19, Look.EL[el], true), h.lab(Elements.text(el), 16)], 0)
	h.body.add_child(h._card(h.row([words, h.lab(Elements.HAN[el], 34, Look.EL[el], true, false)], 10), func() -> void: Ladder.ring(h, el)))
	var well: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Elements.standing(d, el) > 0.01)
	var ill: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Elements.standing(d, el) < -0.01)
	for x: Array in [[well, "Well matched: %s", "good"], [ill, "Badly matched: %s", "bad"]]:
		if x[0]: h.body.add_child(h.lab(x[1] % ", ".join(x[0].slice(0, 6).map(func(d: Dictionary) -> String: return Lives.short(d)) + (["%d more" % (x[0].size() - 6)] if x[0].size() > 6 else [])), 16, Look.tone(x[2])))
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
		var k: String = q.now.kind
		var pic := _pic(k, Vector2(72, 62))
		pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		h.body.add_child(h._card(h.row([pic, h.col([h.row([h.lab(Quest.text(q.now), 18, Look.TEXT, true), h.live(h.lab("", 17, Look.GOLD, true, false), "text", func() -> String: return "%d of %d" % [Quest.done(g), g.quest.now.n] if g.quest.now else "")]),
			h.bar(func() -> float: return Quest.done(g) / float(g.quest.now.n) if g.quest.now else 1.0, Look.GOLD, 10),
			h.lab("%d days left. %s" % [Quest.days_left(g), Quest.gift_text(g, q.now)], 16, Look.MUTED)], 4)], 10), func() -> void: h.toast(Quest.KINDS[k].name)))
	elif q.offers:
		h.body.add_child(h.section("Choose an undertaking 宏愿"))
		h.hint("quest", "Say one of them aloud, and the sect has ten days for it. The other two are forgotten.")
		var all := []
		for i: int in q.offers.size():
			var x: Dictionary = q.offers[i]
			var gift := h.lab(Quest.gift_text(g, x), 15, Look.GOLD)
			gift.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			all.append(h.tile(_pic(x.kind), Quest.text(x), _offer.bind(x.kind, Quest.KINDS[x.kind].name, "%s. %s" % [Quest.text(x), Quest.gift_text(g, x)], "Swear it", func() -> void:
				if Quest.swear(g, i): h.main.sfx.play("gong", 1.1, -6)
				h.main.save()), {"lines": 3, "under": gift}))
		h.body.add_child(h.grid(all, 3))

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

## Which questions may stop the day, and what whoever keeps the desk may answer.
func _may_stop() -> void:
	h.body.add_child(h.section("What may stop the day"))
	h.hint("stop", "What is switched off waits as a letter for up to two days. Attacks, storms, visitors with a sword and whatever you began yourself always come at once.")
	for k: String in Tray.KINDS:
		var on: bool = g.tray.stop.get(k, false) or not g.tray.on
		h.body.add_child(h.row([h.col([h.lab(Tray.KINDS[k][0], 17, Look.TEXT, true), h.lab(Tray.KINDS[k][1], 16, Look.MUTED)], 0), h.chip("Stops the day" if on else "Waits", on, func() -> void:
			g.tray.on = true
			g.tray.stop[k] = not on)], 10))
	if Steward.aide(g).is_empty(): return
	for x: Array in [["help", "They answer light letters", "After ten hours, if you have not. They answer as the person they are."], ["trust", "They answer weighty letters too", "Then very little will ever wait for you, for better or worse."]]:
		h.body.add_child(h.row([h.col([h.lab(x[1], 17, Look.TEXT, true), h.lab(x[2], 16, Look.MUTED)], 0), h.chip("On" if g.tray[x[0]] else "Off", g.tray[x[0]], func() -> void: g.tray[x[0]] = not g.tray[x[0]])], 10))

func _orders() -> void:
	h.body.add_child(h.section("Who keeps the desk 掌案"))
	var who := Person.find(g, g.standing.aide) if g.standing.aide >= 0 else {}
	if who:
		h.body.add_child(h.row([Portrait.make(who, 48), h.col([h.lab(who.name, 18, Look.TEXT, true), h.lab("Answers the small things" if Steward.aide(g) else "Away or hurt, so the desk waits for you", 16, Look.MUTED)], 0)], 10))
		h.body.add_child(h.row([h.btn("Somebody else", _pick), h.btn("I will do it myself", func() -> void: Steward.alone(g))]))
	elif Steward.aides(g): h.body.add_child(h.btn("Let somebody keep the desk", _pick))
	else: h.body.add_child(h.lab("Nobody here has begun to cultivate yet.", 16, Look.MUTED))
	_may_stop()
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
		"clans": h.clans.show()
		"mart": h.mart.show()
		"trade": h.trade.show()
		"hearth": h.hearth.show()
		"below": h.below.show()
		"wares": h.wares.show()
		"bank": h.bank.show()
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
