class_name StarsPage
extends RefCounted
## The star terrace 观星台: the sky over us and what is on its way, the gate to the upper realm,
## those who live up there, and what was brought home.

var h: Hud
var g: Dictionary:
	get: return h.g
var tab := "Sky"
var _pick := -1
var _who: Array = []
var _packs := 4
var _stones := 10
var _deputy := -1

func tabs() -> Array:
	return ["Sky", "Gate"] + (["Those above", "Brought home"] if Upper.known(g) else [])

func show(to := "") -> void:
	if to: tab = to
	if tab not in tabs(): tab = "Sky"
	h.close_modal()
	h._tall = true
	h._open_sheet("stars", "Star terrace 观星台", _key, _body)

func _key() -> String:
	return str([tab, _pick, Stars.grade(g), g.stars.on.get("id", ""), g.stars.who, g.stars.list.map(func(x: Dictionary) -> Array: return [x.id, x.known, x.tried, x.days, ceili((x.at - g.time) / float(Data.DAY))]), int(g.stock.spirit / 5),
		_who, _packs, _stones, _deputy, Upper.gate_problem(g), g.upper.jade, g.upper.home.size(), g.upper.folk.size(), g.upper.gifts.size(), g.upper.turn, Roam.on(g)])

func _say(text: String, tone := "", size := 16) -> void:
	h.body.add_child(h.lab(text, size, Look.tone(tone) if tone else Look.MUTED))

func _body() -> void:
	h.hint("stars", "Signs come over us one after another, good ones and bad ones. Whoever keeps the terrace makes them out by night, and each can be wrestled with once.")
	h.body.add_child(h.flow(tabs().map(func(t: String) -> Button: return h.chip(t, tab == t, func() -> void: show(t)))))
	if not Stars.grade(g) and tab in ["Sky", "Gate"]:
		_say("Build a star terrace, and somebody can keep watch there." if Goals.unlocked(g, "stars") else "A star terrace can be built after this: %s." % Goals.LIST[Data.ROOMS.stars.unlock - 1][0], "", 17)
		return
	match tab:
		"Sky": _sky()
		"Gate": _gate()
		"Those above": _above()
		"Brought home": _home()

# --- the sky ---

func _sky() -> void:
	var s: Dictionary = g.stars
	h.body.add_child(StarsView.Chart.new(g, _pick, func(id: int) -> void:
		h.main.sfx.play("tap")
		_pick = id
		show()))
	if s.on:
		var k: Dictionary = Stars.SIGNS[s.on.id]
		h.body.add_child(h.section(k.name if Zh.on else "%s %s" % [k.name, k.han]))
		_say("%s." % k.text, "good" if k.good else "bad", 17)
		_say("%s. It stays for %d more days." % [_does(k), maxi(1, ceili((s.on.until - g.time) / float(Data.DAY)))])
	else: _say("Nothing stands over us tonight. Tap a sign to see what it is.")
	var x := Stars.find(g, _pick)
	if x.is_empty() and s.list: x = s.list[0]
	if x: _one(x)
	h.body.add_child(h.section("Who keeps the terrace"))
	var all := Stars.readers(g).slice(0, 5)
	var d := Stars.reader(g)
	if d.is_empty(): _say("Nobody here can read the sky yet.")
	else:
		h.body.add_child(h.flow(all.map(func(o: Dictionary) -> Button: return h.chip(Lives.short(o), o.id == d.id, func() -> void: g.stars.who = o.id))))
		_say("Makes out one sign a night with a chance of %d%%, and half as often under clouds. Sharp senses and a feeling for Qi help." % Stars.read_odds(g))
	var ahead := Stars.ahead(g)
	if ahead:
		h.body.add_child(h.section("What else can be seen from here"))
		for a: Array in ahead: h.body.add_child(h.row([h.lab(a[0], 17, Look.tone(a[2]) if a[2] == "bad" else Look.TEXT, true), h.lab("%d days" % a[1] if a[1] != 1 else "Tomorrow", 16, Look.MUTED, false, false)]))
	if s.turned + s.failed: _say("Signs moved: %d. Times the sky pushed back: %d." % [s.turned, s.failed])

## What a sign does, in numbers.
static func _does(k: Dictionary) -> String:
	var out := []
	var words := {"qi": "Qi %+d%%", "coin": "what we sell %+d%%", "take": "blows against us %+d%%", "work": "work %+d%%", "hit": "our blows %+d%%", "break": "breakthroughs %+d%%", "ward": "wards against lightning %+d%%", "mood": "mood %+d", "insight": "insight %+d a night"}
	for w: String in words: if k.has(w): out.append(words[w] % (-k[w] if w == "take" else k[w]))
	if k.has("raid"): out.append("attacks are %d%% larger" % roundi((k.raid - 1) * 100))
	if k.has("demon"): out.append("inner demons grow by the hour")
	if k.has("steal"): out.append("a tenth of our spirit stones goes missing")
	if k.has("ore"): out.append("ore +%d, star iron +%d" % [k.ore, k.star])
	return _up(", ".join(out))

static func _up(s: String) -> String: return s[0].to_upper() + s.substr(1) if s else s

func _one(x: Dictionary) -> void:
	var days := maxi(1, ceili((x.at - g.time) / float(Data.DAY)))
	if not x.known:
		h.body.add_child(h.section("Something is coming, in %d days" % days))
		_say("Nobody has made it out yet. Whoever keeps the terrace tries every night.")
		return
	var k: Dictionary = Stars.SIGNS[x.id_]
	h.body.add_child(h.section("%s, in %d days" % [k.name, days]))
	_say("%s." % k.text, "good" if k.good else "bad", 17)
	_say("%s. It will stay for %d days." % [_does(k), maxi(1, roundi(x.days))])
	var no := Stars.problem(g, x)
	if no:
		_say("%s." % no)
		return
	_say("It can be tried once, and costs %d spirit stones. If it fails, %s loses blood and three years of life, and the sign gets worse." % [Stars.COST, Lives.short(Stars.reader(g))])
	for w: String in Stars.ways(x):
		var way: Array = Stars.WAYS[w]
		h.body.add_child(h.btn("%s, %d%%" % [way[0], Stars.odds(g, w)], func() -> void: _ask(x, w)))
		_say("%s." % way[2], "", 15)

func _ask(x: Dictionary, w: String) -> void:
	var way: Array = Stars.WAYS[w]
	h._confirm("%s?" % way[0], "%s. The chance is %d%%, and there is no second try." % [way[2], Stars.odds(g, w)], way[0], func() -> void:
		var how := Stars.turn(g, x.id, w)
		if how: h.main.sfx.play("good" if how == "good" else "bad")
		h.main.save()
		show(), "Leave it alone")

# --- the gate ---

func _gate() -> void:
	_say("When the stars stand right, a gate opens over the terrace, and behind it lies a second world. Whoever is past the golden core can go there on foot.")
	if Roam.on(g):
		_say("We are on the road already.", "", 17)
		return
	if Upper.known(g):
		_say("We have reached %s. %s." % [Upper.NAMES[g.upper.heaven].to_lower(), Upper.air(g).text], "", 17)
		_say("The islands change places in %d days." % maxi(1, ceili((g.upper.turn_at - g.time) / float(Data.DAY))))
	var closed := Upper.gate_problem(g)
	if closed:
		_say("%s." % closed, "bad", 17)
		return
	var all := Upper.able(g)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	_who = _who.filter(func(id: int) -> bool: return all.any(func(d: Dictionary) -> bool: return d.id == id))
	h.body.add_child(h.section("Who goes through, %d of %d" % [_who.size(), Roam.PARTY]))
	if Myself.here(g) and Myself.here(g).stage < Upper.STAGE: _say("The gate lets you through on somebody's arm.")
	for d: Dictionary in all: _row(d)
	h.body.add_child(h.section("Who keeps the seal"))
	var them := Roam.deputies(g, _who)
	if not them.any(func(d: Dictionary) -> bool: return d.id == _deputy): _deputy = them[0].id if them else -1
	h.body.add_child(h.flow(them.slice(0, 5).map(func(d: Dictionary) -> Button: return h.chip(Lives.short(d), d.id == _deputy, func() -> void: _deputy = d.id))))
	h.body.add_child(h.section("What we carry"))
	h.body.add_child(h.roam._step("rice", Roam.food(_packs), "%d rice" % Roam.pack_cost(maxi(1, _who.size()), _packs), func(by: int) -> void: _packs = clampi(_packs + by, 0, Roam.MOST)))
	h.body.add_child(h.roam._step("spirit", "%d spirit stones" % _stones, "of %d" % int(g.stock.spirit), func(by: int) -> void: _stones = clampi(_stones + by * 5, 0, int(g.stock.spirit))))
	if Upper.toll(g): _say("The gate itself takes %d spirit stones, and rests for some days afterwards." % Upper.toll(g))
	if _who: _say("%s asks for a strength of about %d. These have %d." % [Upper.NAMES[1], roundi(Upper.NEED[1]), roundi(Region.might(_who.map(func(id: int) -> Dictionary: return Person.find(g, id))))])
	if g.raid_warned: _say("Attackers are a day away from our own valley.", "bad", 17)
	var no := Upper.problem(g, _who, _packs, _stones)
	var b := h.btn("Go through the gate" if not no else no, func() -> void:
		if not Upper.set_out(g, _who, _packs, _stones, _deputy): return
		_who = []
		h.main.sfx.play("gong", 0.8, -4)
		h.main.save()
		h.close_sheet(), true)
	b.disabled = no != ""
	h.body.add_child(b)

func _row(d: Dictionary) -> void:
	var on: bool = _who.has(d.id)
	var c := h.chip("Comes along" if on else "Stays", on, func() -> void:
		if on: _who.erase(d.id)
		elif _who.size() < Roam.PARTY: _who.append(d.id))
	c.custom_minimum_size.x = 96
	c.size_flags_horizontal = Control.SIZE_SHRINK_END
	h.body.add_child(h.row([Portrait.make(d, 44), h.col([h.lab(Lives.short(d), 17, Look.TEXT, true), h.lab("%s, strength %d" % [Cultivation.title(d), Person.might(d)], 15, Look.MUTED)], 0), c], 8))

# --- those above ---

func _above() -> void:
	_say("People who rose before us, and people of ours. Talk to them, bring them what they miss from below, and in time they come down for a while and teach.")
	if g.upper.home:
		h.body.add_child(h.section("With us now"))
		for x: Dictionary in g.upper.home:
			var f := Upper.folk(g, x.id)
			if f: _soul(f, "Stays for %d more days. Every morning somebody learns from them, and all gather Qi 8%% faster" % maxi(1, ceili((x.until - g.time) / float(Data.DAY))))
	for ours in [true, false]:
		var some: Array = g.upper.folk.filter(func(f: Dictionary) -> bool: return not f.down and (f.kind == "ours") == ours)
		if some.is_empty(): continue
		h.body.add_child(h.section("Ours" if ours else "Those who were there before"))
		for f: Dictionary in some:
			var at := Upper.site(g, f.at)
			if f.talked < 0 and not ours: _soul(f, "We have not met", true)
			else: _soul(f, "%s. %s%s" % [at.name if at.known else "Somewhere above", Upper.warmth(f), "" if f.gave else ". Misses: %s" % Sim.cost_text({Upper.wants(f)[0]: Upper.wants(f)[1]})])

func _soul(f: Dictionary, text: String, hidden := false) -> void:
	h.body.add_child(h.row([Portrait.make(f.person, 44), h.col([h.lab(Upper.title(f) if not hidden else "Somebody", 17, Look.TEXT, true), h.lab(text + ".", 15, Look.MUTED)], 0)], 8))

# --- what was brought home ---

func _home() -> void:
	_say("We have %d sky jade. The sky market in White Jade City takes nothing else, and what it sells works at home for good." % g.upper.jade, "", 17)
	if g.upper.throne:
		h.body.add_child(h.section("The empty throne"))
		_say({"sit": "We sat on it. Every sign is known to us, and the sky lets itself be moved more easily.", "take": "We carry its seal. Everyone gathers Qi 15% faster, and those who want it back come in greater numbers.", "leave": "It faces the wall. No bad sign rises over us any more."}[g.upper.throne])
	for own in [true, false]:
		var some: Array = Upper.GIFTS.keys().filter(func(k: String) -> bool: return g.upper.gifts.has(k) == own)
		if some.is_empty(): continue
		h.body.add_child(h.section("Brought home" if own else "Still up there"))
		for k: String in some:
			var x: Dictionary = Upper.GIFTS[k]
			h.body.add_child(h.col([h.row([h.lab(x.name, 17, Look.GOLD if own else Look.TEXT, true)] + ([] if own else [h.lab("%d sky jade" % Upper.price(g, k), 16, Look.MUTED, false, false)])), h.lab(x.text + ".", 15, Look.MUTED)], 0))
