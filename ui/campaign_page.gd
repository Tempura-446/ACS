class_name CampaignPage
extends RefCounted
## War with an army: raising it, the camp below their mountain, and the days when somebody camps below ours.

var h: Hud
var g: Dictionary:
	get: return h.g
var _id := ""
var _team := -1  ## who is sent, in the camp
var _open := -1  ## the team that lies open

const SIZES := [8, 12, 16, 24, 32, 45, 60]

func show() -> void:
	if Campaign.ours(g): camp()
	elif Campaign.theirs(g): below()
	else: h.show_world()

# --- on the World page ---

func panel(into: VBoxContainer, id: String) -> void:
	if not Campaign.open(g): return
	if g.sects[id].has("branch"): into.add_child(h.lab("Our board hangs over their gate 分舵. They pay %d spirit stones every four days, and send fighters when we march." % Campaign.due(g.sects[id]), 17, Look.tone("good"), true))
	if Campaign.now(g).get("foe", "") == id: return into.add_child(h.btn("To our camp 大营" if Campaign.ours(g) else "They stand before our gate", func() -> void:
		h.close_modal()
		show(), true))
	var no := Campaign.barred(g, id)
	if no and no == War.barred(g, id): return
	var b := h.btn("Raise an army 宗门大战" if not no else no, func() -> void: raise(id))
	b.disabled = no != ""
	into.add_child(b)

## What the World page says before anything is chosen.
func news(into: VBoxContainer) -> void:
	var c := Campaign.now(g)
	if c.is_empty(): return
	var name: String = Sects.ALL[c.foe].name
	var line := ("Our army is on the road to the %s" if c.stage == "road" else "Our army camps below the %s") % name if c.by == "us" else ("The %s marches on us with everyone" if c.stage == "road" else "The %s camps below our gate") % name
	into.add_child(h._card(h.lab(line, 18, Look.tone("bad") if c.by == "them" else Look.GOLD, true), func() -> void:
		h.close_modal()
		show()))

# --- raising it ---

func raise(id: String) -> void:
	h.close_modal()
	_id = id
	_open = -1
	Campaign.tidy(g)
	if Campaign.going(g).is_empty():
		var n := SIZES[0]
		for x: int in SIZES: if x <= g.disciples.size() * 0.6: n = x
		Campaign.levy(g, n)
	h._tall = true
	h._open_sheet("army", "An army against the %s" % Sects.ALL[id].name, func() -> String: return str([g.host.draft, _open, Campaign.problem(g, _id), g.feud.size(), g.disciples.size()]), _raise)

func _raise() -> void:
	var id := _id
	var who := War.party(g, Campaign.going(g))
	h.hint("army", "An army camps below their mountain for days. Look around first, take what they live on, and storm the wall when you think it will fall. Those who stay at home have to manage alone.")
	var why := War.cause(g, id)
	if War.foe(g) != id: h.body.add_child(h.lab("%s. Nobody will blame us for this war." % why if why else "We have no reason that others would accept. Their friends and everyone who does not hate them will like us 7 less, and our name for virtue suffers.", 16, Look.MUTED if why else Look.tone("bad")))
	h.body.add_child(h.lab("With everyone called in, they can put %d on the wall." % Campaign.defence(g, id) + (" Our army: %d. %s." % [Region.might(who), Campaign.forecast(Campaign.balance(g, who, {"foe": id}))] if who else ""), 18, Look.TEXT, true))
	h.body.add_child(h.section("How many go, %d" % who.size()))
	var most := mini(Campaign.MOST, mini(Campaign.able(g).size(), g.disciples.size() - Campaign.HOME))
	var line := []
	for n: int in SIZES: if n <= most: line.append(h.chip(str(n), who.size() == n, func() -> void:
		_open = -1
		Campaign.levy(g, n)))
	if most >= Campaign.LEAST and most not in SIZES: line.append(h.chip("All %d" % most, who.size() == most, func() -> void:
		_open = -1
		Campaign.levy(g, most)))
	h.body.add_child(h.flow(line))
	var left: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.id not in Campaign.going(g))
	h.body.add_child(h.lab("%d stay at home, with a strength of %d." % [left.size(), Region.might(left)], 16, Look.MUTED))
	h.body.add_child(h.section("Teams"))
	for t: Dictionary in g.host.draft.teams: _one(t, true)
	if g.host.draft.teams.size() < Teams.MOST: h.body.add_child(h.btn("One more team", func() -> void: Campaign.add_team(g)))
	h.body.add_child(h.section("Provisions"))
	h.body.add_child(h.flow([0, 1, 2].map(func(i: int) -> Button: return h.chip("Rice for %d days" % Campaign.DAYS[i], g.host.draft.days == i, func() -> void: g.host.draft.days = i))))
	h.body.add_child(h.cost_row(Campaign.cost(g)))
	h.body.add_child(h.lab("About %d hours on the road. More rice can be sent for later." % roundi(Region.road(War.seat(g, id), who, g) * 1.25), 16, Look.MUTED))
	var friends := War.friends(g, id)
	if friends: h.body.add_child(h.lab("May come after us, or may not: the %s." % (" and the " if not Zh.on else "、").join(friends.map(func(o: String) -> String: return Zh.of(Sects.ALL[o].name) if Zh.on else Sects.ALL[o].name)), 16, Look.tone("good")))
	if g.raid_warned: h.body.add_child(h.lab("Attackers are a day away from our own valley.", 17, Look.tone("bad"), true))
	var no := Campaign.problem(g, id)
	var b := h.btn("March out" if not no else no, func() -> void:
		if not Campaign.march(g, id): return
		h.main.sfx.play("gong", 0.8, -3)
		h.main.save()
		h.close_sheet(), true)
	b.disabled = no != ""
	h.body.add_child(b)

## One team. draft: it still stands in our own yard, and people can be moved about.
func _one(t: Dictionary, draft: bool) -> void:
	var who: Array = t.who.map(func(id: int) -> Dictionary: return Person.any(g, id)).filter(func(d: Dictionary) -> bool: return not d.is_empty())
	var lead := Person.any(g, t.lead)
	var words := [h.row([h.lab(Campaign.title(t), 18, Look.GOLD, true, false), h.lab(Campaign.JOBS[t.job][0], 17, Look.TEXT, true, false)], 10)]
	if who.is_empty(): words.append(h.lab("Nobody yet.", 16, Look.MUTED))
	else:
		words.append(h.lab("%d people, strength %d" % [who.size(), Region.might(who)], 16))
		words.append(h.lab("Led by %s" % Lives.short(lead), 16, Look.MUTED))
	if t.form: words.append(h.lab(Forms.LIST[t.form].name, 16, Look.MUTED))
	if not draft and who:
		var well: int = who.filter(Campaign.fit).size()
		words.append(h.lab("%d of them can fight" % well, 16, Look.tone("good") if well * 3 > who.size() * 2 else Look.tone("bad")))
	var kids := [h.col(words, 0)]
	if lead: kids.push_front(Portrait.make(lead, 56))
	h.body.add_child(h._card(h.row(kids, 10), func() -> void: _open = -1 if _open == t.id else t.id))
	if _open != t.id: return
	h.body.add_child(h.flow(Campaign.JOBS.keys().map(func(k: String) -> Button: return h.chip(Campaign.JOBS[k][0], t.job == k, func() -> void: t.job = k))))
	h.body.add_child(h.lab(Campaign.JOBS[t.job][1], 16, Look.MUTED))
	var line := [h.chip("They choose", t.form == "", func() -> void: t.form = "")]
	var mine: Array = g.battle.known.keys()
	mine.sort_custom(func(x: String, y: String) -> bool: return Forms.LIST[x].tier > Forms.LIST[y].tier)
	for k: String in mine: line.append(h.chip(Forms.LIST[k].name, t.form == k, func() -> void: t.form = k))
	h.body.add_child(h.flow(line))
	for d: Dictionary in who: _person(d, t, draft, true)
	if not draft: return
	var others: Array = Campaign.able(g).filter(func(d: Dictionary) -> bool: return d.id not in t.who)
	if others: h.body.add_child(h.section("Everyone else"))
	for d: Dictionary in others.slice(0, 40): _person(d, t, draft, false)

func _person(d: Dictionary, t: Dictionary, draft: bool, inside: bool) -> void:
	var other := Campaign.team_of(g.host.draft.teams, d.id) if draft and not inside else {}
	var note := "Strength %d" % Person.might(d)
	if other: note = Campaign.title(other)
	elif not draft: note = "%d%% of their health" % roundi(d.hp / Person.max_hp(d) * 100)
	var kids := [Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.GOLD if t.lead == d.id else Look.TEXT, true), h.lab(note, 16, Look.MUTED)], 0)]
	if inside:
		var lead := h.chip("Leads", t.lead == d.id, func() -> void: t.lead = d.id)
		lead.size_flags_horizontal = Control.SIZE_SHRINK_END
		kids.append(lead)
	if draft:
		var b := h.btn("Take out" if inside else "Put in", func() -> void: Campaign.put(g, d.id, -1 if inside else t.id))
		b.disabled = not inside and t.who.size() >= Campaign.TEAM
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		kids.append(b)
	h.body.add_child(h.row(kids, 8))

# --- below their mountain ---

func camp() -> void:
	_open = -1
	h._tall = true
	h._open_sheet("campaign", "The %s" % Sects.ALL[Campaign.now(g).foe].name, func() -> String:
		var c := Campaign.now(g)
		if not Campaign.ours(g): return "over"
		return str([c.stage, c.busy, c.seen, c.posts, c.friends, c.teams, c.told.size(), c.convoy, roundi(c.force * 100), c.shaken, c.inner, _team, _open, War.on(g), Campaign.act_problem(g, "storm"), g.event.size()]), _camp)

func _meter(name: String, text: String, much: Callable, color: Color) -> Control:
	return h.col([h.row([h.lab(name, 17, Look.TEXT, true), h.lab(text, 16, Look.MUTED, false, false)]), h.bar(much, color, 9)], 2)

func _camp() -> void:
	var c := Campaign.now(g)
	if not Campaign.ours(g): return h.body.add_child(h.lab("The army is on its way home.", 18, Look.MUTED))
	var t := Campaign.trip(g)
	h.body.add_child(CampMap.make(g, c))
	if c.stage == "road":
		h.body.add_child(h.live(h.lab("", 18, Look.TEXT, true), "text", func() -> String: return "Still on the road. They will be there in %d hours." % maxi(0, ceili((t.at - g.time) / float(Data.HOUR)))))
		for x: Dictionary in c.teams: _one(x, false)
		h.body.add_child(h.btn("Call them back", _home))
		return
	h.hint("camp", "Green flags are ours, red ones still theirs. What you find out and what you take makes the storm easier, and every day costs rice.")
	h.body.add_child(_meter("Strength left to them", "%d%%" % roundi(c.force * 100), func() -> float: return c.force, Look.tone("bad")))
	h.body.add_child(_meter("Their gate", "%d%%" % roundi(c.gate * 100), func() -> float: return c.gate, Look.GOLD))
	h.body.add_child(_meter("Their great formation", "%d%%" % roundi(c.ward * 100), func() -> float: return c.ward, Look.MALACHITE))
	h.body.add_child(h.live(h.lab("", 17, Look.TEXT, true), "text", func() -> String: return "Rice for %s days. Day %d below the wall." % [snappedf(Campaign.hungry(g), 0.1), int((g.time - c.since) / Data.DAY) + 1] if Campaign.ours(g) else ""))
	for o: String in c.friends: if c.friends[o] == "here": h.body.add_child(h.lab("Three fighters of the %s stand with us." % Sects.ALL[o].name, 16, Look.tone("good")))
	if c.inner: h.body.add_child(h.lab("Tonight the gate will not be barred.", 17, Look.tone("good"), true))
	if c.shaken: h.body.add_child(h.lab("They lost the duel before the gate, and their hands shake.", 16, Look.tone("good")))
	h.body.add_child(h.section("Storm the mountain"))
	var front := Campaign._front(g, c)
	h.body.add_child(h.lab("%s. %d go up." % [Campaign.forecast(Campaign.balance(g, front, c)), front.size()], 17, Look.TEXT, true))
	var watch: String = {"cliff": "Most of them wait on top of the cliff. The gate is weaker for it.", "gate": "Most of them wait behind the gate. The cliff is thinly held."}[c.watch] if c.seen.has("watch") else "Nobody has seen yet where most of them wait."
	h.body.add_child(h.lab(watch, 16, Look.MUTED))
	h.body.add_child(h.row([_order("storm", "By daylight"), _order("dark", "At night")], 8))
	h.body.add_child(h.lab("At night the towers see half as far and they wake slowly. Our people arrive tired.", 16, Look.MUTED))
	if Campaign.act_problem(g, "storm"): h.body.add_child(h.lab(Campaign.act_problem(g, "storm") + ".", 16, Look.tone("bad")))
	h.body.add_child(h.section("Before that"))
	if c.busy:
		h.body.add_child(h.live(h.lab("", 17, Look.GOLD, true), "text", func() -> String: return "%s is out, for %d hours more." % [Campaign.title(Campaign.by_id(c, c.busy.team)), maxi(0, ceili((c.busy.until - g.time) / float(Data.HOUR)))] if c.busy and Campaign.by_id(c, c.busy.team) else ""))
	else:
		if Campaign.by_id(c, _team).is_empty(): _team = c.teams[0].id if c.teams else -1
		h.body.add_child(h.flow(c.teams.map(func(x: Dictionary) -> Button: return h.chip(Campaign.title(x), _team == x.id, func() -> void: _team = x.id))))
		var x := Campaign.by_id(c, _team)
		if x:
			_task("scout", "Look at the wall", "Where they wait, the path up the cliff, the flags of their formation, how many are left", Campaign.scout_odds(g, x), Campaign.SCOUT)
			for k: String in Campaign.POSTS: _task(k, Campaign.POSTS[k][0], Campaign.POSTS[k][1], Campaign.post_odds(g, c, x, k), Campaign.POSTS[k][2])
	h.body.add_child(h.section("The camp"))
	if c.convoy: h.body.add_child(h.live(h.lab("", 16, Look.GOLD), "text", func() -> String: return "Carts with %d rice are on their way, %d hours more." % [c.carts, maxi(0, ceili((c.convoy - g.time) / float(Data.HOUR)))]))
	h.body.add_child(h.row([_order("food", "Send for %d rice" % Campaign.ration(g)), _order("talk", "Send an envoy")], 8))
	for x: Dictionary in c.teams: _one(x, false)
	h.body.add_child(h.btn("Break camp and go home", _home))
	_log(c)

func _home() -> void:
	h._confirm("Give up the siege?", "The army comes home with what rice is left. The war goes on without a camp.", "Go home", func() -> void:
		if Campaign.camped(g): Campaign.act(g, "home")
		else: Campaign.home(g, "Riders catch up with the army and turn it round.")
		h.close_sheet(), "Stay")

func _order(k: String, text: String) -> Button:
	var b := h.btn(text, func() -> void:
		if not Campaign.act(g, k): return
		h.main.sfx.play("gong" if k in ["storm", "dark"] else "click", 1.0, -4)
		h.main.save()
		if k in ["storm", "dark"]: h.close_sheet(), k == "storm")
	b.disabled = Campaign.act_problem(g, k) != ""
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func _task(k: String, name: String, text: String, odds: int, hours: int) -> void:
	var c := Campaign.now(g)
	if c.posts.has(k): return h.body.add_child(h.lab("%s is ours." % name, 17, Look.tone("good"), true))
	var no := Campaign.act_problem(g, k, _team)
	var box := h._card(h.col([h.row([h.lab(name, 18, Look.TEXT, true), h.lab("%d%%, %d hours" % [odds, hours], 16, Look.GOLD, false, false)]), h.lab(no if no else text, 16, Look.MUTED)], 0), func() -> void:
		if Campaign.act(g, k, _team): h.main.sfx.play("click"))
	if no: box.modulate.a = 0.55
	h.body.add_child(box)

func _log(c: Dictionary) -> void:
	if c.told.is_empty(): return
	h.body.add_child(h.section("What has happened"))
	for i: int in range(c.told.size() - 1, -1, -1):
		var x: Array = c.told[i]
		h.body.add_child(h.lab("Day %d: %s" % [int(x[0] / Data.DAY) + 1, Zh.of(x[1])], 16, Look.TEXT if x[2] == "info" else Look.tone(x[2])))

# --- below our own ---

func below() -> void:
	h._tall = true
	h._open_sheet("below", "The %s before our gate" % Sects.ALL[Campaign.now(g).foe].name, func() -> String:
		var c := Campaign.now(g)
		if not Campaign.theirs(g): return "over"
		return str([c.stage, c.busy, c.told.size(), roundi(c.force * 100), g.enemies.is_empty(), g.stock.spirit, c.lost, Campaign.answer_problem(g, "burn")]), _below)

func _below() -> void:
	var c := Campaign.now(g)
	if not Campaign.theirs(g): return h.body.add_child(h.lab("The field below our gate is empty.", 18, Look.MUTED))
	h.hint("below", "They stay about a week and storm the wall more than once. Throw them back, or make their nights so bad that they leave by themselves. If they get in twice, they name the terms.")
	if c.stage == "road": h.body.add_child(h.live(h.lab("", 18, Look.tone("bad"), true), "text", func() -> String: return "They will be here in %d hours." % maxi(0, ceili((c.at - g.time) / float(Data.HOUR)))))
	else:
		h.body.add_child(_meter("Strength left to them", "%d%%" % roundi(c.force * 100), func() -> float: return c.force, Look.tone("bad")))
		h.body.add_child(h.live(h.lab("", 17), "text", func() -> String: return "They have food for %d days more. Below %d%% of their strength they go home." % [maxi(0, ceili((c.until - g.time) / float(Data.DAY))), 35]))
		h.body.add_child(h.lab("Thrown back from the wall: %d. Broken in: %d." % [c.beat, c.lost], 16, Look.MUTED))
	h.body.add_child(h.section("What we can do"))
	if c.busy: h.body.add_child(h.live(h.lab("", 17, Look.GOLD, true), "text", func() -> String: return "Under way, %d hours more." % maxi(0, ceili((c.busy.until - g.time) / float(Data.HOUR))) if c.busy else ""))
	for k: String in Campaign.RAID:
		var a: Array = Campaign.RAID[k]
		var no := Campaign.answer_problem(g, k)
		var odds := Campaign.answer_odds(g, k)
		var box := h._card(h.col([h.row([h.lab(a[0], 18, Look.TEXT, true), h.lab("%d%%, %d hours" % [odds, a[2]] if odds < 100 else "%d hours" % a[2], 16, Look.GOLD, false, false)]), h.lab(a[1], 16, Look.MUTED)] + ([h.lab(no, 16, Look.tone("bad"))] if no else []), 0), func() -> void:
			if Campaign.answer(g, k): h.main.sfx.play("click"))
		if no: box.modulate.a = 0.6
		h.body.add_child(box)
	h.body.add_child(h.row([h.btn("Battle plan", h.battle.show, true), h.btn("Walls, gates and towers", h.bastion.show)], 8))
	var fee := War.peace_price(g) + 6
	var pay := h.btn("Pay %d spirit stones for peace" % fee, func() -> void: h._confirm("Pay them to go?", "They leave with %d spirit stones, and everyone hears of it." % fee, "Pay", func() -> void:
		Campaign.give_way(g)
		h.close_sheet(), "Never"))
	pay.disabled = g.stock.spirit < fee or not g.enemies.is_empty()
	h.body.add_child(pay)
	_log(c)

# --- in the fight ---

## How the gate stands, and those who wait below. For the bar at the foot of the screen.
func bar() -> Control:
	if not Siege.on(g): return null
	var a: Dictionary = g.away
	var kids := []
	if a.hold > 0: kids.append(h.row([h.lab("Their gate", 16, Look.GOLD, true, false), h.bar(func() -> float: return g.away.hold / g.away.most if Siege.on(g) else 0.0, Look.GOLD, 9)], 8))
	if a.wait:
		var b := h.btn("Send in the reserve, %d" % a.wait.size(), func() -> void:
			if Siege.call_up(g): h.main.sfx.play("gong", 0.9, -5))
		b.add_theme_font_size_override("font_size", 16)
		kids.append(b)
	return h.col(kids, 4) if kids else null

func sig() -> String: return str([g.away.hold > 0, g.away.wait.size()]) if Siege.on(g) else ""
