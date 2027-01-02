class_name BattlePage
extends RefCounted
## The plan before a raid, the orders during it, and the account afterwards.

var h: Hud
var g: Dictionary:
	get: return h.g
var b: Dictionary:
	get: return h.g.battle

const RANK := ["Mortal tier", "Yellow tier", "Profound tier", "Earth tier", "Heaven tier"]
const WHERE := {"": "Fights where needed", "gate": "Goes out to meet them", "stores": "Keeps to the stores", "eye": "Stays by the weak flag of our formation", "heart": "Sits under the great hall and holds up the great formation", "alone": "Fights alone, and hits a little harder", "back": "Does not fight"}

const TABS := ["Preparation", "Formations", "Places"]
var _tab := "Preparation"

func show(tab := "Preparation") -> void:
	_tab = tab
	h._open_sheet("battle", "Battle plan", func() -> String: return str([_tab, b.stations, b.choose, b.teams, b.known.keys(), b.books, b.book, b.ware, b.asked, b.act, b.auto, b.foe.get("said", ""), g.raid_warned, g.disciples.size(), Battle.line(g).size(), b.report.get("day", 0)]), _body)

func _body() -> void:
	h.pinned.add_child(h.tabs(TABS, _tab, func(k: String) -> void:
		_tab = k
		h.redo()))
	if g.raid_warned: _coming()
	match _tab:
		"Preparation": _orders()
		"Formations": _forms()
		"Places": _places()

## Who leads, what the first team stands in, and what the master does with their own hand.
func _orders() -> void:
	h.body.add_child(h.section("Who gives the orders"))
	h.body.add_child(h.flow([h.chip("The steadiest of them", b.auto, func() -> void: b.auto = true), h.chip("I will", not b.auto, func() -> void: b.auto = false)]))
	h.body.add_child(h.lab("They fight soundly without you. They miss about half of what the enemy captain is up to." if b.auto else "Orders appear at the foot of the screen when they come.", 16, Look.MUTED))
	h.body.add_child(h.section("Formation of the first team"))
	var now: Control = h.lab("They choose from what the scouts say", 17, Look.TEXT, true) if b.choose == "" else h.row([h.col([_title(b.choose), _kind(b.choose)], 0), FormSketch.make(b.choose, Look.TIER[Forms.LIST[b.choose].tier])], 10)
	h.body.add_child(h._card(now, func() -> void:
		_tab = "Formations"
		h.redo()
		h._scroll_top()))
	h.body.add_child(h.section("Your own hand, once in each raid"))
	h.body.add_child(h.grid(Battle.ACTS.keys().map(func(k: String) -> Control: return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture({"sword": "items/flying-metal", "bell": "items/bell", "spring": "items/talisman-mend"}[k]), Vector2(80, 60)), Battle.ACTS[k][0], func() -> void:
		h.main.sfx.play("tap")
		b.act = k, {"call": b.act == k, "soft": b.act != k})), 3))
	h.body.add_child(h.lab(Battle.ACTS[b.act][1], 16, Look.MUTED))
	h.body.add_child(h.section("Teams"))
	h.body.add_child(h._card(h.lab("Each formation holds only so many people. The others make teams of their own beside it." if b.teams.is_empty() else "%d teams of yours, %d people in them" % [b.teams.size(), b.teams.reduce(func(v: int, t: Dictionary) -> int: return v + t.who.size(), 0)], 16, Look.MUTED), h.teams.show))
	if g.goal >= Wardens.GOAL[0]: h.body.add_child(h.btn("Guardian beasts 护山灵兽", h.grand.beasts))
	if b.report: h.body.add_child(h.btn("The last battle, day %d" % b.report.day, report))

## What we know, the best answer to what the scouts saw first, and the manuals.
func _forms() -> void:
	h.hint("battle", "In a formation everyone has a place of their own, and is linked to those beside them. A point beats wings, wings beat a shell, a shell beats a point. A wheel beats nobody, and nothing beats it.")
	h.body.add_child(h.chip("Let them choose from what the scouts say", b.choose == "", func() -> void: b.choose = ""))
	var said: String = b.foe.get("said", "") if g.raid_warned else ""
	var order := {}
	for k: String in b.known: order[k] = Forms.LIST[k].tier + (100 if k == b.choose else 0) + (20 if said and Battle.beats(k, said) else 0) - (40 if Battle.problem(g, k) else 0)
	var mine: Array = b.known.keys()
	mine.sort_custom(func(x: String, y: String) -> bool: return order[x] > order[y])
	var few: Array = h.few("forms", mine, _form, 9, Callable(), "%d more we know")
	var rest: Control = few.pop_back() if few and few[-1] is Button else null
	h.body.add_child(h.grid(few, 3))
	if rest: h.body.add_child(rest)
	_books()

## Those with a place of their own come first, then the strongest.
func _places() -> void:
	h.body.add_child(h.lab("Tap somebody to give them a place. Whoever has none fights where they are needed.", 16, Look.MUTED))
	var might := {}
	for d: Dictionary in g.disciples: might[d.id] = Person.might(d) + (100000 if Battle.station(g, d) != "" else 0)
	var line: Array = g.disciples.duplicate()
	line.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return might[x.id] > might[y.id])
	var few: Array = h.few("places", line, _place, 16)
	var rest: Control = few.pop_back() if few and few[-1] is Button else null
	h.body.add_child(h.grid(few, 4))
	if rest: h.body.add_child(rest)

func _coming() -> void:
	var foe: Dictionary = b.foe
	var lines := []
	if foe:
		var f: Dictionary = Battle.FORMS[foe.said]
		lines.append(h.lab("%s, in %s %s" % [Sects.ALL[g.raid_sect].name, f.name, f.han], 19, Look.tone("bad"), true))
		lines.append(h.lab("The scouts are certain of it." if foe.sure >= 100 else "The scouts are %d%% sure. It may be a show put on for them. Spies, night watchers and a formation master see more." % foe.sure, 16))
		var most := Battle.usual(g, g.raid_sect)
		if most: lines.append(h.lab("They have seen our %s before, and may come ready for it." % Battle.FORMS[most].name, 16, Look.GOLD))
		if g.hard: lines.append(h.lab("They have counted our fighters, and bring enough for a real fight.", 16))
	else: lines.append(h.lab("Beasts. They have no captain and no plan.", 19, Look.tone("bad"), true))
	lines.append(h.lab(Battle.forecast(g) + ".", 17, Look.TEXT, true))
	h.body.add_child(h.col(lines, 2))
	_arms()
	if Baton.ring_problem(g) == "": h.body.add_child(h.btn("Ring the bell and call everyone", h.main.hands.bell, true))

## What they strike with, what is good against it, and how many of us carry that.
func _arms() -> void:
	var theirs := Clash.carried(g, g.raid_sect) if b.foe else ""
	h.body.add_child(h.section("Weapon against weapon 兵器相克"))
	h.body.add_child(h.clash.rings([theirs] if theirs else []))
	if not theirs: return
	var good := Clash.answer(theirs)
	var who: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Clash.fam(Combat.arm(d)) == good)
	h.body.add_child(h.lab("They carry: %s. Good against them: %s." % [Clash.FAM[theirs].name.to_lower(), Clash.FAM[good].name.to_lower()], 17, Look.GOLD))
	if who: h.body.add_child(h.faces("clash", who, func(_d: Dictionary) -> bool: return false, func(d: Dictionary) -> void: h.open_disciple(d.id), Callable(), 4, true))
	else: h.body.add_child(h.lab("Nobody of ours carries one.", 16, Look.tone("bad")))

func _title(k: String) -> Control:
	var f: Dictionary = Forms.LIST[k]
	return h.lab("%s %s" % [f.name, f.han], 18, Look.TIER[f.tier], true)

func _kind(k: String) -> Control:
	var f: Dictionary = Forms.LIST[k]
	return h.lab(("，" if Zh.on else ", ").join([RANK[f.tier], Forms.SCHOOL[f.school][0].to_lower().replace("dao", "Dao"), Forms.WAY[f.way].to_lower(), people(k)].map(func(t: String) -> String: return Zh.of(t) if Zh.on else t)), 16, Look.MUTED)

static func people(k: String) -> String:
	var f: Dictionary = Forms.LIST[k]
	return "%d people" % f.need if f.need == f.squad else "%d to %d people" % [f.need, f.squad]

func _middle(text: String, c: Color) -> Control:
	var l := h.lab(text, 15, c, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## A formation as its plate in the manual. Red: we cannot. Green: it beats what is coming. Gold rim: the first team stands in it.
func _form(k: String) -> Control:
	var f: Dictionary = Forms.LIST[k]
	var said: String = b.foe.get("said", "") if g.raid_warned else ""
	var why := Battle.problem(g, k)
	var note := ""
	var c := Look.MUTED
	if b.choose == k:
		note = "Chosen"
		c = Look.GOLD
	elif why == "" and Battle.beats(k, said):
		note = "Beats them"
		c = Look.tone("good")
	elif why == "" and Battle.beats(said, k):
		note = "Loses to them"
		c = Look.tone("bad")
	else: note = people(k)
	return h.tile(FormSketch.make(k, Look.TIER[f.tier], 0, 88.0), f.name if not Zh.on else f.han, _look.bind(k), {"rim": Look.TIER[f.tier], "call": b.choose == k, "soft": why != "", "under": h.col([_middle(note, c), h.bar(func() -> float: return b.known.get(k, 0.0) / 100.0, Look.GOLD, 5)], 2)})

## One formation, large: what it does, and whether we stand in it.
func _look(k: String) -> void:
	h.main.sfx.play("tap")
	var f: Dictionary = Forms.LIST[k]
	var said: String = b.foe.get("said", "") if g.raid_warned else ""
	var v := h._scene("%s %s" % [f.name, f.han], "")
	h.modal.set_meta("closable", true)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", Look.box(Look.LACQUER.darkened(0.45), 4, 6, Look.TIER[f.tier], 2))
	plate.add_child(FormSketch.make(k, Look.TIER[f.tier], 0, 178.0))
	h._stand(plate)
	v.add_child(_kind(k))
	v.add_child(h.lab(f.text, 17))
	if b.known.has(k):
		var why := Battle.problem(g, k)
		if why: v.add_child(h.lab(why, 16, Look.tone("bad")))
		elif Battle.beats(k, said): v.add_child(h.lab("Beats what the scouts saw", 16, Look.tone("good")))
		elif Battle.beats(said, k): v.add_child(h.lab("What the scouts saw beats this", 16, Look.tone("bad")))
		v.add_child(h.lab("Practice %d%%" % int(b.known[k]), 16, Look.MUTED))
		if b.choose == k: v.add_child(h.lab("The first team stands in this one", 16, Look.GOLD, true))
		else: v.add_child(h.btn("The first team takes this one", func() -> void:
			b.choose = k
			h.main.sfx.play("good")
			h.close_modal(), true))
	elif b.books.has(k):
		var no := Forms.problem(g, k)
		v.add_child(h.lab(f.from, 16, Look.MUTED))
		if no: v.add_child(h.lab(no, 16, Look.tone("bad")))
		if b.book == k: v.add_child(h.lab("Being read, %d%%" % _read(k), 16, Look.GOLD, true))
		else: v.add_child(h.btn("Have it read first", func() -> void:
			b.book = k
			h.main.sfx.play("tap")
			h.close_modal(), true))
	v.add_child(h.btn("Close", h.close_modal))

func _read(k: String) -> int: return int(b.books[k] / Forms.STUDY[Forms.LIST[k].tier] * 100)

## The manuals we hold and do not understand yet, and where to look for more.
func _books() -> void:
	h.body.add_child(h.section("Formation manuals"))
	if b.books.is_empty(): h.body.add_child(h.lab("No manual lies open. They turn up at our gate, on the road, in secret realms, in the sleeves of fallen captains, and with sects that like us.", 16, Look.MUTED))
	h.body.add_child(h.grid(b.books.keys().map(func(k: String) -> Control:
		var now: bool = b.book == k
		var under := h.col([_middle("Being read" if now else "Waiting", Look.GOLD if now else Look.MUTED), h.bar(func() -> float: return _read(k) / 100.0 if b.books.has(k) else 1.0, Look.GOLD, 5)], 2)
		return h.tile(FormSketch.make(k, Color(Look.TIER[Forms.LIST[k].tier], 0.6), 0, 88.0), Forms.LIST[k].name if not Zh.on else Forms.LIST[k].han, _look.bind(k), {"rim": Look.TIER[Forms.LIST[k].tier], "call": now, "soft": Forms.problem(g, k) != "", "under": under})), 3))
	if b.books: h.body.add_child(h.lab("A formation master reads much faster than the rest of us.", 16, Look.MUTED))
	if b.ware:
		var w: Dictionary = b.ware
		var buy := h.btn("Buy it for %d spirit stones" % w.price, func() -> void: if Forms.buy(g): h.main.sfx.play("good"), true)
		buy.disabled = g.stock.spirit < w.price
		h.body.add_child(h.col([h.lab("The seller of old books has", 16, Look.MUTED), h.row([h.col([_title(w.form), _kind(w.form), h.lab(Forms.LIST[w.form].text, 16)], 0), FormSketch.make(w.form, Look.TIER[Forms.LIST[w.form].tier])], 10), buy], 4))
	for s: String in g.sects:
		if g.sects[s].rel < Forms.LIKE and not g.sects[s].ally: continue
		var no := Forms.ask_problem(g, s)
		var ask := h.btn("Ask the %s: %d spirit stones" % [Sects.ALL[s].name, Forms.GIFT], func() -> void: Forms.ask(g, s))
		ask.disabled = no != ""
		h.body.add_child(ask)
		if no: h.body.add_child(h.lab(no + ".", 16, Look.MUTED))
	var more: int = b.pool.filter(func(k: String) -> bool: return not Forms.holds(g, k)).size()
	if more: h.body.add_child(h.lab("There are %d more in this world that we have never seen." % more, 16, Look.MUTED))

func _place(d: Dictionary) -> Control:
	var at := Battle.station(g, d)
	var keys: Array = Battle.STATIONS.keys().filter(func(k: String) -> bool: return k == at or (k != "eye" or not Flags.figures(g).is_empty()) and (k != "heart" or g.aegis.laid))
	var note: String = WHERE[at]
	if at != "back" and not Combat.wants_to_fight(g, d): note = "Still a beginner, stays back" if Combat.too_green(g, d) else "Will not fight now"
	var c := Look.tone("bad") if note == "Will not fight now" else (Look.GOLD if at else Look.MUTED)
	return h.tile(Portrait.make(d, 64), Lives.short(d), func() -> void:
		h.main.sfx.play("tap")
		var v := h._scene(Lives.short(d), "")
		h.modal.set_meta("closable", true)
		h._stand(Portrait.make(d, 152))
		if note == "Will not fight now": v.add_child(h.lab(note, 16, c))
		for k: String in keys:
			v.add_child(h._card(h.col([h.lab(Battle.STATIONS[k], 18, Look.GOLD if k == at else Look.TEXT, true), h.lab(WHERE[k], 16, Look.MUTED)], 0), func() -> void:
				b.stations[d.id] = k
				h.main.sfx.play("good")
				h.close_modal())), {"call": at != "", "soft": at == "back", "under": _middle(Battle.STATIONS[at], c)})

# --- during ---

## The same signs mean something slightly different to those who hold a mountain.
const SAID := {"lure": "Half of them leave the line to get around us. Charge while they are split.", "brace": "Shoulder to shoulder in the gate, waiting for us to run onto their blades. Hold, and give them nothing."}

var _sig := ""

func open() -> bool:
	return Battle.on(g) and h.main.playing and not h.sheet.visible and not h.place.visible

## Called a few times a second. The bar is rebuilt only when something on it has changed, and never under a finger.
func refresh() -> void:
	if h.roam.open():
		h.roam.refresh()
		return
	h.roam._sig = ""
	var on := open()
	if h.orders.visible != on:
		h.orders.visible = on
		if on:
			h._goal_open = false
			h._build_top()
		h._layout()
	if not on: return
	if said and Time.get_ticks_msec() > said.until: forget()
	if not g.hints.has("seals"):
		g.hints.seals = -1
		tell("", {"name": "Rest a finger on a seal, and it says what it does", "does": "A touch does it"}, false)
		said.until += 8000
	var sig := str([full, armed, said, h.campaign.sig(), h.aegis.sig(), h.grand.sig(), h.spell.ready(), g.disciples.map(func(d: Dictionary) -> bool: return not d.has("might") or d.might.is_empty() or Might.problem(g, d) == "").count(true), h.might.sig(), h.beyond.sig(), h.clash.sig(), b.order, b.ward, b.auto, b.used, h.main.baton.signing, b.act, b.foe.get("order", ""), b.foe.get("mark", -1), b.foe.get("fled", false), Battle.chief(g).is_empty(), b.now, Realm.drawing(g), b.get("flags", true), Flags.target(g).is_empty(), Talisman.in_fight(g).map(func(k: String) -> int: return Talisman.count(g, k)), g.fu.thrown, g.time - g.fu.at < Talisman.GAP])
	if sig == _sig and h.orders.get_child_count(): return
	_sig = sig
	for c in h.orders.get_children():
		h.orders.remove_child(c)
		c.queue_free()
	h.orders.add_child(h.col(_bar(), 6))
	h._layout.call_deferred()

## All the orders, or only a line about the fight and the few buttons that matter most, so that the fight can be seen.
var full := false

## The seal that waits for a second touch, and the line that says what a seal is.
var armed := ""
var said := {}

func tell(id: String, x: Dictionary, wait: bool) -> void:
	armed = id if wait else ""
	said = {"id": id, "name": x.name, "does": x.does, "wait": wait, "until": Time.get_ticks_msec() + 4000}
	_sig = ""

func forget() -> void:
	armed = ""
	said = {}
	_sig = ""

func _seal(id: String, pic: String, name: String, does: String, act: Callable, more := {}) -> PowerSeal:
	return PowerSeal.make(self, id, {"pic": pic, "name": name, "does": does, "act": act}.merged(more, true))

func _said() -> Control:
	var line: String = said.name + (". " + said.does + "." if said.does else ".")
	return h.lab(Zh.of(said.name + ".") + ("" if Zh.on else " ") + Zh.of(said.does + ".") + ((("" if Zh.on else " ") + Zh.of("Touch it again.")) if said.wait else "") if said.does else line, 16, Look.GOLD, true)

## Everything that can be done, as round pictures in one field: what the player's own hand does comes first.
func _powers() -> Control:
	var all := []
	if not b.used: all.append(_seal("sign", "items/brush", "Put the brush down" if h.main.baton.signing else "Draw a sign", "Once in a battle, a sign drawn over the field", h.main.baton.arm, {"on": h.main.baton.signing}))
	all.append_array(h.might.seals())
	all.append_array(h.beyond.seals())
	all.append_array(h.aegis.seals())
	all.append_array(h.signs.seals())
	all.append_array(h.grand.seals())
	all.append_array(h.spell.seals(6 if full else 3))
	if full or b.used: all.append(_seal("auto", "banners/book", "They decide" if b.auto else "Let them decide", "Whether they choose for themselves when you give no word", func() -> void: b.auto = not b.auto, {"on": b.auto}))
	if full:
		for k: String in (Talisman.in_fight(g) if g.fu.thrown < Talisman.THROWN and not b.auto else []):
			all.append(_seal("fu" + k, "items/talisman-" + k, SHORT[k], "One sheet is thrown into the fight", func() -> void:
				if Talisman.throw(g, k): h.main.sfx.play("gong", 1.5, -8), {"badge": str(Talisman.count(g, k)), "off": Talisman.throw_problem(g, k), "rim": Look.EL[Talisman.KINDS[k].el]}))
		if Flags.target(g): all.append(_seal("flags", "banners/craft", "Their flags", "Two of us break their flags" if b.get("flags", true) else "We leave their flags alone", func() -> void: b.flags = not b.get("flags", true), {"on": b.get("flags", true)}))
	if War.on(g): all.append(_seal("leave", "relics/lastgate", "Retreat", "Everyone who can walk goes home", _leave))
	all.append(_seal("more", "banners/sword", "Less" if full else "Command", "What the whole line does", func() -> void: full = not full, {"on": full}))
	var f := h.flow(all)
	f.add_theme_constant_override("h_separation", 5)
	f.add_theme_constant_override("v_separation", 5)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	return f

func _slim(out: Array) -> Array:
	# One line of what is going on: what a finger asks about, their sign if they gave one, else how the formations meet.
	var line: Control = out[0] if out else h.lab("They are coming.", 17, Look.MUTED)
	for c: Control in out: if c is Label and (c.text.begins_with("It draws") or c.text.begins_with("Their captain:")): line = c
	for c: Control in out: if c != line: c.queue_free()
	# While they gather for a move of their own, nothing else needs saying.
	if Clash.state(g).coming:
		line.queue_free()
		return []
	return [line]

func _leave() -> void:
	h._confirm("Call them back?", "Everyone who can walk goes home. Those who are down may be kept there.", "Retreat", func() -> void: War.retreat(g), "Fight on")

func _bar() -> Array:
	var out := []
	var head := Battle.chief(g)
	var foe: Dictionary = b.foe
	var us: String = b.now.get("us", "")
	var them: String = b.now.get("them", "")
	if them or us:
		if Zhen.all(g, "us").size() > 1: out.append(h.lab("%d teams of ours, %d of theirs" % [Zhen.all(g, "us").size(), Zhen.all(g, "them").size()], 16, Look.MUTED))
		var good := Battle.beats(us, them)
		var bad := Battle.beats(them, us)
		out.append(h.lab("%s against %s" % [Forms.info(us).name if us else "No formation", Forms.info(them).name if them else "no formation"], 16, Look.tone("good") if good else (Look.tone("bad") if bad else Look.TEXT), true))
	if Realm.drawing(g): out.append(h.lab("It draws breath. Fall back, now!", 18, Look.tone("bad"), true))
	if foe.get("fled", false): out.append(h.lab("They are leaving.", 17, Look.tone("good"), true))
	elif head and foe.get("order", ""):
		var o: Array = Battle.FOE[foe.order]
		var who := Person.find(g, foe.get("mark", -1))
		out.append(h.lab("Their captain: %s" % o[0].to_lower(), 18, Look.tone("bad"), true))
		if War.on(g) and foe.order in SAID: o = [o[0], SAID[foe.order]]
		out.append(h.lab(o[1] % (Lives.short(who) if who else "one of us") if "%s" in o[1] else o[1], 16))
	elif head: out.append(h.lab("Their captain is watching us.", 17, Look.MUTED))
	elif foe: out.append(h.lab("Their captain is down. They fight each for themselves.", 17, Look.tone("good")))
	if not full: out = _slim(out)
	else:
		var leader := h.peers.bar()
		if leader: out.append(leader)
	for part: Control in [h.campaign.bar(), h.grand.bar(), h.might.bar(), h.clash.bar()]: if part: out.append(part)
	if full: out.append(_commands())
	if said: out.append(_said())
	out.append(_powers())
	return out

const ORDER_PIC := {"free": "banners/sword", "hold": "items/helm-metal", "charge": "items/spear-fire", "captain": "items/crown-metal", "back": "relics/lastgate", "protect": "items/parasol-wood"}

func _commands() -> Control:
	var head := Battle.chief(g)
	var ward := _ward()
	return h.grid(Battle.ORDERS.keys().filter(func(k: String) -> bool: return (k != "captain" or not head.is_empty()) and (k != "protect" or not ward.is_empty())).map(func(k: String) -> Control:
		return h.tile(Tile.pic(func() -> Texture2D: return Tile.picture(ORDER_PIC[k]), Vector2(44, 34)), "Protect %s" % Lives.short(ward).get_slice(" ", 0) if k == "protect" else Battle.ORDERS[k][0],
			func() -> void: Battle.order(g, k, ward.id if k == "protect" else -1), {"rim": Look.GOLD if b.order == k else Look.MUTED.darkened(0.5)})), 3)

## Talismans in one word, for a bar as wide as a phone.
const SHORT := {"ward": "Guard paper", "flame": "Fire paper", "mend": "Spring paper", "bind": "Binding paper", "thunder": "Thunder paper"}

## Whoever they are hunting, or else the one of ours who is worst off.
func _ward() -> Dictionary:
	var who := Person.find(g, b.foe.get("mark", -1)) if b.foe.get("order", "") == "hunt" else {}
	if who and not who.downed: return who
	var kept := Person.find(g, b.ward)
	if b.order == "protect" and kept and not kept.downed: return kept
	var best := {}
	for d: Dictionary in Battle.line(g): if best.is_empty() or d.hp / Person.max_hp(d) < best.hp / Person.max_hp(best): best = d
	return best

# --- after ---

func report() -> void:
	b.unseen = false
	var r: Dictionary = b.report
	if r.is_empty(): return
	var v := h._modal(("Their gate is open" if r.won else "The gate held") if r.get("war", false) else ("The valley held" if r.won else "They have gone"), "%s, day %d" % [r.who, r.day], true)
	for l: Array in r.lines: v.add_child(h.lab(l[0], 17, Look.tone(l[1]), true))
	if not r.get("war", false): h.bastion.account(v, r.get("where", {}))
	if r.best:
		v.add_child(h.section("Who did what"))
		var top: float = maxf(1, r.best[0].hit)
		for x: Dictionary in r.best:
			v.add_child(h.col([h.row([h.lab(x.name, 17, Look.TEXT, true), h.lab("%d damage%s" % [roundi(x.hit), ", %d down" % x.down if x.down else ""], 16, Look.MUTED, false, false)]), h.bar(func() -> float: return x.hit / top, Look.GOLD, 6)], 2))
	if r.marks:
		v.add_child(h.section("What turned it"))
		for m: Array in r.marks: v.add_child(h.lab("%s: %s" % ["At once" if m[0] < Data.HOUR else "After %d hour%s" % [m[0] / Data.HOUR, "" if int(m[0]) / Data.HOUR == 1 else "s"], m[1]], 16))
	if r.down: v.add_child(h.lab("Down: %s" % ", ".join(r.down), 17, Look.tone("bad"), true))
	elif r.won: v.add_child(h.lab("Nobody of ours is down.", 17, Look.tone("good")))
	v.add_child(h.row([h.btn("Battle plan", func() -> void:
		h.close_modal()
		show()), h.btn("Close", h.close_modal, true)]))
