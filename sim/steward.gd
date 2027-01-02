class_name Steward
## Keeps the master's desk short: what needs a decision today, orders that stand until changed,
## and a word of explanation the first time something new turns up.

const HOUR := 6  ## when the morning report is laid on the table
const STANDING := {
	"halls": ["Let the halls run themselves", "Whoever leads a hall hands out the work each morning, and new hands go where they are needed"],
	"raise": ["Agree to fair raises", "As long as the stores can cover the next payday"],
	"rank": ["Raise those who have earned it", "Nobody waits for a rank they have reached"],
	"work": ["Take paid work", "Accept what outsiders ask of our halls, and hand it over when it is ready"],
	"champion": ["Send our strongest to the contest", "Whoever is fit when the entry closes"],
	"land": ["Defend our land", "Two of our strongest go, if the odds are better than even"],
	"stoves": ["Light the stoves", "One timber a night for every cold room where people live"],
	"pray": ["Answer prayers", "With a spell if someone can, or from the stores while we have three times as much"],
}
const WHEN := {"new": "When something new comes up", "daily": "Every morning", "never": "Only when I tap it"}

static func fresh() -> Dictionary:
	return {"halls": true, "raise": false, "rank": false, "work": false, "champion": false, "land": false, "pray": false, "stoves": true, "keep": {}, "report": "new", "teach": true, "aide": -1, "alone": false, "doors": "fed", "did": [], "call": {}}

# --- what needs a decision ---

## Everything only the master can decide: {key, text, to, acts: [[label, key]]}.
## `to` says where to look: a disciple's id, or -1 stores, -2 world, -3 orders, -4 posts, -5 the gate, -6 the master, -11 the whispers, -12 the refining, -13 the golden core, -14 the ancestral hall, -15 the prisoners, -16 the incense.
static func asks(g: Dictionary) -> Array:
	var out := []
	if War.on(g): return out
	var add := func(key: String, text: String, to: int, acts := []) -> void: out.append({"key": key, "text": text, "to": to, "acts": acts})
	var letters: int = g.tray.list.filter(func(x: Dictionary) -> bool: return not x.has("small")).size()
	if g.tray.help and aide(g): letters = g.tray.list.filter(func(x: Dictionary) -> bool: return x.heavy).size()
	if letters: add.call("letters%d" % g.tray.n, "A letter waits for you" if letters == 1 else "%d letters wait for you" % letters, -34)
	if g.gate: add.call("gate", "The gate is open: %d hopefuls" % g.gate.people.size(), -5)
	for d: Dictionary in Person.folk(g):
		var n: String = d.name
		if not d.law and d.qi >= 40:
			var law := best_law(d)
			add.call("law%d" % d.id, "%s needs a law" % n, d.id, [[Data.LAWS[law].name, "law"]])
		elif Cultivation.can_break(d): add.call("break%d" % d.id, "%s can break through" % n, d.id)
		elif d.stage >= 6 and Cultivation.grows(g, d) and Cultivation.is_full(d): add.call("trib%d" % d.id, "%s is ready for the tribulation" % n, d.id)
		if d.despair >= 24 or d.get("packing", 0) >= 2: add.call("leave%d" % d.id, "%s may leave" % n, d.id, [["Sit with them", "comfort"]] if Lives.can_say(g, d, "comfort") else [])
		if d.oath and d.oath.until - g.time < Data.DAY: add.call("oath%d" % d.id, "%s waits for your promise" % n, d.id)
		if d.demon >= 75: add.call("demon%d" % d.id, "%s's inner demon stirs" % n, d.id, [["Sit with them", "comfort"]] if Lives.can_say(g, d, "comfort") else [])
		if d.stage >= 4 and not d.path: add.call("fork%d" % d.id, "%s stands at a fork" % n, d.id)
		if Spells.can_learn(d):
			var some := Spells.offers(g, d)
			if some: add.call("spell%d" % d.id, "%s can learn a spell" % n, d.id, [[Spells.KINDS[some[0]].name, "learn"]])
		if Might.of(d) and not Might.LIST[d.might.k].war and d.might.charge >= Might.FULL and Might.problem(g, d) == "": add.call("might%d" % d.id, "%s could call down a great power" % n, d.id)
		var ripe: Array = d.spells.keys().filter(func(k: String) -> bool: return Spells.can_turn(d, k))
		if ripe and out.filter(func(a: Dictionary) -> bool: return a.key.begins_with("turn")).size() < 2: add.call("turn%d" % d.id, "%s can make a spell their own" % n, d.id, [[Spells.TURNS[ripe[0]][0][0], "turn0"], [Spells.TURNS[ripe[0]][1][0], "turn1"]])
		if d.job.get("ask", 0): add.call("raise%d" % d.id, "%s asks for a raise" % n, d.id, [["Agree to %d" % d.job.ask, "yes"], ["Let them go", "no"]])
		if Lives.may_rise(g, d): add.call("rank%d" % d.id, "%s has earned a rank" % n, d.id, [["Make them %s" % Data.RANKS[d.rank + 1].to_lower(), "yes"]])
	for s: Dictionary in g.region.sites:
		if s.owner != "us" or not s.threat: continue
		var party := defenders(g, s)
		var out_there: bool = g.region.trips.any(func(t: Dictionary) -> bool: return t.site == s.id and t.aim == "hold" and t.stage == "out")
		if not out_there: add.call("land%d" % s.id, "%s is threatened" % s.name, -2, [["Send %s, %d%%" % [Region.names(party), Region.odds(g, party, s, "hold")], "send"]] if party else [])
	for m: Dictionary in Afoot.all_seen(g):
		if not Afoot.trouble(g, m) or m.met: continue
		var party := _fit(g).slice(0, 2)
		if Afoot.problem(g, party.map(func(d: Dictionary) -> int: return d.id), m, "guard"): party = []
		if party or m.to < 0: add.call("beset%d" % m.id, "%s is beset by bandits" % Afoot.name_of(g, m), -19, [["Send %s, %d%%" % [Region.names(party), Afoot.odds(g, party, m, "guard")], "send"]] if party else [])
	for x: Dictionary in g.stars.list:
		if x.known and not x.tried and not Stars.SIGNS[x.id_].good and x.at - g.time < 2 * Data.DAY and Stars.problem(g, x) == "": add.call("sign%d" % x.id, "A bad sign is near: %s" % Stars.SIGNS[x.id_].name, -31)
	if g.wardens.guest and g.wardens.kept.size() < Wardens.most(g): add.call("warden" + g.wardens.guest.k, "%s watches our gate" % Wardens.LIST[g.wardens.guest.k].name, -40)
	if Story.open(g) and Story.left(g).size() == 1 and Story.name_problem(g) == "": add.call("story", "We could name the one behind it all", -22)
	if Cup.open(g) and g.cup.next and Cup.days_left(g) <= 4 and g.cup.who < 0:
		var top := champion(g)
		add.call("cup%d" % g.cup.next, "Choose a champion", -2, [["Send %s" % Lives.short(top), "send"]] if top else [])
	if g.fair.kind and not g.fair.ours and g.fair.party.is_empty() and not Fairs.problem(g, g.fair.kind, g.fair.host): add.call("fair%d" % g.fair.at, "An invitation: %s" % Fairs.LIST[g.fair.kind].name, -2)
	for p: Dictionary in g.faith.prayers:
		var acts := []
		var by := Faith.caster(g, p)
		if by: acts.append(["%s: %s" % [Lives.short(by[0]), Spells.KINDS[by[1]].name], "spell"])
		if Sim.can_afford(g, Faith.PRAYERS[p.kind].cost): acts.append(["Send %s" % Sim.cost_text(Faith.PRAYERS[p.kind].cost), "give"])
		add.call("pray%d" % p.id, "A prayer from %s" % Region.site(g, p.site).name, -16, acts)
	if Outer.open(g):
		if g.outer.n == 0 and g.outer.waiting.is_empty() and Outer.call_problem(g) == "": add.call("hands", "The outer court stands empty", -18, [["Send a crier, 3 spirit stones", "call"]])
		elif Outer.idle(g) > 0: add.call("idle", "%d hands have nothing to do" % Outer.idle(g), -18, [["Put them where they are needed", "place"]])
	if Faith.villages(g) and Faith.chosen(g).is_empty(): add.call("incense", "Nobody receives the incense", -16)
	for p: Dictionary in g.cell:
		if p.sect and not p.kept and not p.searched and g.time - p.since >= Data.DAY: add.call("cell%d" % p.id, "The %s want %s back" % [Sects.ALL[p.sect].name, p.person.name], -15, [["Trade for %d spirit" % Captives.price(p), "sell"], ["Not now", "keep"]])
	if g.quest.offers and not g.quest.now: add.call("quest%d" % g.quest.done, "Choose an undertaking", -7)
	var ready: Array = g.market.orders.filter(func(o: Dictionary) -> bool: return o.taken and Market.order_ready(g, o))
	var open: Array = g.market.orders.filter(func(o: Dictionary) -> bool: return not o.taken)
	if ready: add.call("ready%d" % ready[0].id, "A paid order is ready", -3, [["Hand it over for %d" % ready[0].fee, "give"]])
	elif open: add.call("order%d" % open[0].id, "Someone wants to hire a hall", -3, [["%s, for %d" % [Market.order_text(open[0]), open[0].fee], "take"], ["Decline", "drop"]])
	for id: String in Relics.with(g, "rumour"):
		var e := Relics.entry(g, id)
		if not g.region.trips.any(func(t: Dictionary) -> bool: return t.site == Relics.next_stop(e) and t.stage == "out"): add.call("trail" + id + str(e.step), "The trail of %s is warm" % Relics.name_of(g, id), -8)
	for id: String in Relics.with(g, "ours"):
		if Relics.is_myth(id) and Relics.entry(g, id).spirit.who >= 0 and Relics.entry(g, id).spirit.trust < 30: add.call("spirit" + id, "%s is unhappy" % Relics.MYTH[id].spirit, -8)
	if Halls.payday_in(g) <= 2 and Halls.bill(g) > g.stock.spirit: add.call("pay", "Not enough for payday", -4)
	for t: Dictionary in g.region.trips:
		if not t.get("captive", ""): continue
		add.call("captive%d" % t.id, "%s held by the %s" % [Region.names(t.party), Sects.ALL[t.captive].name], -2, [["Pay %d for them" % War.ransom(g, t), "pay"]] if g.stock.spirit >= War.ransom(g, t) else [])
	if Realm.open(g) and not Realm.coming(g): add.call("realm%d" % g.realms, "%s is open for %d hours" % [Realm.name_of(g), Realm.hours_left(g)], -2)
	for b: Dictionary in Beasts.all(g):
		if Beasts.awaits(b): add.call("beast%d" % b.id, "%s is about to change form" % Beasts.call_name(b), -9)
	if Flags.broken(g) and g.enemies.is_empty(): add.call("flags", "A formation flag is broken", -10, [["Mend it: %s" % Sim.cost_text(Flags.MEND), "mend"]] if Sim.can_afford(g, Flags.MEND) else [])
	if g.enemies.is_empty() and Aegis.broken(g): add.call("pillar", "A formation pillar is broken", -21, [["Mend it: %s" % Sim.cost_text(Aegis.MEND), "mend"]] if Sim.can_afford(g, Aegis.MEND) else [])
	for o: Dictionary in g.charts.offers: add.call("chart%d" % o.id, "Formation charts to choose from", -21)
	if g.charts.ware: add.call("ware%d" % g.charts.ware.until, "A chart seller waits at the gate", -21)
	for c: Dictionary in g.justice.cases:
		var by := Person.find(g, c.who)
		if by: add.call("case%d" % c.id, "%s is accused" % by.name, -20)
	if Halls.open(g):
		for c: Dictionary in g.life.circles:
			if c.want: add.call("circle%d" % c.id, "They ask for something: %s" % c.name, -27, ([["Grant it", "grant"]] if Circles.problem(g, c) == "" else []) + [["Say no", "refuse"]])
		for x: Dictionary in Debts.sour(g):
			add.call("owed%d" % x.id, "%s does not pay %s back" % [Lives.short(Person.any(g, x.from)), Lives.short(Person.any(g, x.to))], -28, [["Let them work it off", "work"]] + ([["Pay their %d" % ceili(x.owe), "pay"]] if g.stock.spirit >= x.owe + 1 else []))
		if Contest.now(g) and g.life.contest.word < 0 and g.life.contest.bet < 0: add.call("small%d" % g.life.contest.day, "Two are left in the small contest", -29)
		var halls: Array = Halls.HALLS.keys()
		for i: int in halls.size():
			var two := Heads.rivals(g, halls[i])
			if two: add.call("chair%d" % i, "Two people want to lead the %s" % Halls.HALLS[halls[i]].name, -30, [[Lives.short(two[0]), "first"], [Lives.short(two[1]), "second"]])
	if Demonic.astir(g):
		var sure := Person.find(g, g.dark.sure)
		if sure: add.call("dark%d" % sure.id, "%s walks the demonic way" % sure.name, -11, [["Say it to their face", "face"]])
		else: add.call("sign%d" % g.dark.clues.size(), "Someone here walks the demonic way", -11)
	for d: Dictionary in Demonic.walkers(g):
		if not d.fell.allowed: add.call("judge%d" % d.id, "%s waits for judgement" % d.name, -11, [["Go to them", "face"]])
		elif d.fell.depth >= 85: add.call("deep%d" % d.id, "%s is nearly lost" % d.name, -11, [["Go to them", "face"]])
	if Husk.astir(g):
		var sure := Person.find(g, g.husk.sure)
		if sure: add.call("husk%d" % sure.id, "%s is not who they say" % sure.name, -14, [["Ask who they really are", "face"]])
		else: add.call("face%d" % g.husk.clues.size(), "Someone here is not who they say", -14)
	for d: Dictionary in Husk.guests(g):
		if not d.seized.allowed: add.call("stray%d" % d.id, "A stray soul holds %s" % d.name, -14, [["Speak with it", "face"]])
	for j: Dictionary in g.jars:
		if j.power < Husk.WEAK and not j.ready: add.call("jar%d" % j.id, "The soul of %s is fading" % Souls.find(g, j.id).name, -14, [["Feed them, %s" % Sim.cost_text(Husk.FEED), "feed"]] if Sim.can_afford(g, Husk.FEED) else [])
	for t: Dictionary in Souls.sought(g):
		if not t.life.promise and not t.life.site in t.life.tried and not g.region.trips.any(func(x: Dictionary) -> bool: return x.aim == "seek"): add.call("child%d" % t.id, "%s may have been born again" % t.name, -14)
	for d: Dictionary in g.disciples:
		if Golden.near(d) and not d.prep.shut and d.prep.gifts.is_empty() and d.prep.still < 1 and d.qi >= Cultivation.need(d) * 0.3: add.call("prep%d" % d.id, "%s can prepare for a golden core" % d.name, -13)
		if Flesh.ripe(d):
			var part := Flesh.fancy(g, d)
			if part: add.call("bath%d" % d.id, "%s is ready for a medicine bath" % d.name, d.id, [["Temper: %s" % Flesh.PARTS[part][0].to_lower(), "bath"]])
	if g.refine and g.refine.offer: add.call("rune", "The %s wants a rune" % g.refine.thing.name, -12)
	for d: Dictionary in g.disciples: if Fabao.of(d) and Fabao.of(d).fab.offer: add.call("etch%d" % Fabao.of(d).id, "%s wants a rune" % Fabao.of(d).name, -12)
	for l: Dictionary in Lineage.peaks(g):
		if l.peak.wish: add.call("peak%d" % l.id, "%s: %s" % [Lineage.peak_name(l), Lineage.wish_text(l)], -23, [[Lineage.WISHES[l.peak.wish.kind].act, "grant"]] if Lineage.wish_problem(g, l) == "" else [])
	if g.anchors.offer: add.call("anchor%d" % g.anchors.offer.until, "Somebody has a rare material to sell", -24)
	if g.oath.offer and Tenets.room(g): add.call("oath%d" % g.oath.next, "The sect could swear to something", -25)
	if g.concord.doom: add.call("doom%d" % g.concord.doom, "Our mountain will be sealed in %d days" % Concord.days(g, g.concord.doom), -26)
	elif Concord.open(g):
		var glad: Array = g.concord.small.keys().filter(func(k: String) -> bool: return g.concord.small[k].lord == "" and Concord.take_problem(g, k) == "")
		if glad: add.call("wing", "The %s would serve us" % Concord.SMALL[glad[0]].name, -26)
	if Heir.pressing(g): add.call("heir", "Name an heir", -6)
	var cold: Array = g.disciples.filter(func(d: Dictionary) -> bool: return absf(Climate.strain(d)) >= Climate.CARE)
	if cold.size() * 12 >= Person.folk(g).size() and cold: add.call("air", ("%s is freezing" if Climate.strain(cold[0]) < 0 else "%s is overheated") % cold[0].name if cold.size() == 1 else ("%d people are freezing" if Climate.strain(cold[0]) < 0 else "%d people are overheated") % cold.size(), cold[0].id)
	var lacking := Sim.unstaffed(g)
	if lacking: add.call("staff" + lacking, "Nobody is set to %s" % Data.JOB_NAME[lacking].to_lower(), -1)
	if g.stock.rice + g.stock.meals < g.disciples.size(): add.call("food", "Food is running out", -1)
	if Events.beds(g) < Person.everyone(g).size() and g.goal > 0: add.call("beds", "Not enough beds", -1)
	return out

## What is left for the master when somebody else sees to the small things: nothing flashes up only to vanish within the hour.
static func left(g: Dictionary) -> Array:
	var list := asks(g)
	if aide(g).is_empty(): return list
	var theirs := _theirs(g, list).map(func(x: Array) -> String: return x[0].key)
	return list.filter(func(a: Dictionary) -> bool: return not a.key in theirs)

## Settles a matter straight from the desk. Returns false when it can no longer be done.
static func settle(g: Dictionary, a: Dictionary, what: String) -> bool:
	if not asks(g).any(func(x: Dictionary) -> bool: return x.key == a.key and x.acts.any(func(y: Array) -> bool: return y[1] == what)): return false
	var kind: String = a.key.rstrip("0123456789")
	var d := Person.find(g, a.to) if a.to >= 0 else {}
	match kind:
		"law": Cultivation.choose_law(g, d, best_law(d))
		"bath":
			var part := Flesh.fancy(g, d)
			return part != "" and Flesh.temper(g, d, part)
		"leave", "demon": Lives.tell(g, d, "comfort")
		"raise": Halls.answer_raise(g, d, what == "yes")
		"spell": return Spells.learn(g, d, Spells.offers(g, d)[0])
		"turn":
			for k: String in d.spells: if Spells.can_turn(d, k): return Spells.take_turn(g, d, k, int(what == "turn1"))
		"pray": return Faith.answer(g, int(a.key.trim_prefix("pray")), what)
		"cell":
			var p := Captives.find(g, int(a.key.trim_prefix("cell")))
			if what == "sell": return Captives.hand_back(g, p, "sell")
			p.kept = true
		"rank": Lives.promote(g, d)
		"cup": g.cup.who = champion(g).id
		"hands": return Outer.call_for(g)
		"circle": return Circles.answer(g, Circles.find(g, int(a.key.trim_prefix("circle"))), what) != ""
		"owed": return Debts.settle(g, Debts.find(g, int(a.key.trim_prefix("owed"))), what)
		"chair":
			var hall: String = Halls.HALLS.keys()[int(a.key.trim_prefix("chair"))]
			return Heads.seat(g, hall, Heads.rivals(g, hall)[0 if what == "first" else 1].id)
		"idle": while Outer.idle(g) > 0: Outer._place(g)
		"flags": return Flags.mend(g)
		"pillar": return Aegis.mend(g)
		"peak": return Lineage.grant(g, Lineage.line(g, int(a.key.trim_prefix("peak"))))
		"dark", "judge", "deep": return Demonic.confront(g, int(a.key.lstrip("abcdefghijklmnopqrstuvwxyz")))
		"husk", "stray": return Husk.confront(g, int(a.key.lstrip("abcdefghijklmnopqrstuvwxyz")))
		"jar": return Husk.feed(g, int(a.key.trim_prefix("jar")))
		"captive": return War.buy_back(g, Region.trip(g, int(a.key.trim_prefix("captive"))).captive)
		"beset": return Afoot.send(g, _fit(g).slice(0, 2).map(func(d: Dictionary) -> int: return d.id), int(a.key.trim_prefix("beset")), "guard")
		"land":
			var s := Region.site(g, int(a.key.trim_prefix("land")))
			return Region.send(g, defenders(g, s).map(func(x: Dictionary) -> int: return x.id), s.id, "hold")
		"ready", "order":
			for o: Dictionary in g.market.orders.duplicate():
				if a.key != kind + str(o.id): continue
				if what == "give": return Market.deliver(g, o)
				if what == "take": Market.accept(g, o)
				else: g.market.orders.erase(o)
	return true

## Matters with one sensible answer that costs little: [ask, act]. Everything else stays on the desk.
static func simple(g: Dictionary, list := asks(g)) -> Array:
	var out := []
	for a: Dictionary in list:
		if a.acts.is_empty(): continue
		match (a.key as String).rstrip("0123456789"):
			"law", "bath", "rank", "spell", "turn", "ready", "leave", "demon", "flags", "pillar", "jar", "owed": out.append([a, a.acts[0][1]])
			"raise": if Halls.bill(g) + a_raise(g, a.to) <= g.stock.spirit: out.append([a, "yes"])
			"pray":
				var how := _pray(g, a)
				if how: out.append([a, how])
	return out

## Answers all of those. Returns how many were settled.
static func settle_simple(g: Dictionary) -> int:
	var n := 0
	for x: Array in simple(g): n += int(settle(g, x[0], x[1]))
	return n

## How a prayer can be answered without anybody missing what it takes, or "".
static func _pray(g: Dictionary, a: Dictionary) -> String:
	if a.acts.any(func(x: Array) -> bool: return x[1] == "spell"): return "spell"
	var p := Faith.prayer(g, int((a.key as String).trim_prefix("pray")))
	var cost: Dictionary = Faith.PRAYERS[p.kind].cost
	return "give" if cost.keys().all(func(r: String) -> bool: return g.stock[r] - kept(g, r) >= cost[r] * 3) else ""

static func best_law(d: Dictionary) -> String:
	var best := "greenwood"
	for l: String in Data.LAWS: if not Data.LAWS[l].has("lost") and d.roots[Data.LAWS[l].el] > d.roots[Data.LAWS[best].el]: best = l
	return best

static func _fit(g: Dictionary) -> Array:
	var out: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "")
	var might := {}
	for d: Dictionary in out: might[d.id] = Person.might(d)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return might[a.id] > might[b.id])
	return out

static func champion(g: Dictionary) -> Dictionary:
	var fit := _fit(g)
	return fit[0] if fit else {}

static func defenders(g: Dictionary, s: Dictionary) -> Array:
	var party := _fit(g).filter(func(d: Dictionary) -> bool: return d.id != g.cup.who).slice(0, 2)
	return party if party and Region.problem(g, party.map(func(d: Dictionary) -> int: return d.id), s, "hold") == "" else []

# --- a word to everyone ---

## What the whole sect can be told at once 传令: [name, what they do, the focus it means].
const CALLS := {
	"arms": ["To arms", "Everyone trains, and meets raiders first", "guard"],
	"doors": ["Closed doors", "Everyone meditates and studies", "cultivate"],
	"harvest": ["All hands", "Everyone builds, farms and gathers", "labor"],
}

## Tells everyone at home, and remembers what each was doing. "" sends them back to it. Whoever has been told something
## else since keeps to that.
static func call_all(g: Dictionary, k: String) -> void:
	var now: Dictionary = g.standing.call
	if now:
		for d: Dictionary in Person.everyone(g):
			if not now.was.has(d.id) or d.focus != CALLS[now.kind][2]: continue
			d.focus = now.was[d.id][0]
			d.prio = now.was[d.id][1].duplicate()
	g.standing.call = {}
	if not k: return
	var was := {}
	for d: Dictionary in Person.folk(g):
		was[d.id] = [d.focus, d.prio.duplicate()]
		Person.set_focus(d, CALLS[k][2])
	g.standing.call = {"kind": k, "was": was}

# --- someone else at the desk ---

## Who could keep the desk: anyone at home who has begun to cultivate, the most trusted and best spoken first.
static func aides(g: Dictionary) -> Array:
	var out: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return d.stage >= 1 and not d.downed)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.loyal + a.rank * 20 > b.loyal + b.rank * 20)
	return out

## Whoever keeps the desk, when they are here and fit to. {} otherwise, and everything waits for the master again.
static func aide(g: Dictionary) -> Dictionary:
	for d: Dictionary in Person.folk(g): if d.id == g.standing.aide and not d.downed: return d
	return {}

static func set_aide(g: Dictionary, id: int) -> void:
	g.standing.aide = id
	g.standing.alone = false
	var d := aide(g)
	if d.is_empty(): return
	Person.feel(g, d, "Trusted with the desk", 6, 3)
	Sim.say(g, "%s keeps the desk from today." % d.name, "good", d.id)

## The master would rather do it all in person.
static func alone(g: Dictionary) -> void:
	g.standing.aide = -1
	g.standing.alone = true

const CROWD := 10  ## from so many people on somebody sees to the small things unasked

## Once there are many of us somebody begins to sort the letters, and goes on until they are told not to.
static func _step_in(g: Dictionary) -> void:
	if g.standing.alone or not g.tray.on or g.goal < 3 or Person.folk(g).size() < CROWD: return
	if g.disciples.any(func(d: Dictionary) -> bool: return d.id == g.standing.aide): return
	for d: Dictionary in aides(g):
		if Myself.is_me(d): continue
		g.standing.aide = d.id
		Sim.say(g, "%s has begun to sort the letters. Small matters no longer come to you. The desk says who does it, under Routine." % d.name, "good", d.id)
		return

## The small matters, answered without the master. Each is written down, to be read later.
static func _aided(g: Dictionary) -> void:
	_step_in(g)
	if aide(g).is_empty(): return
	var list := _theirs(g, asks(g))
	for x: Array in list:
		var how: String = x[0].acts.filter(func(y: Array) -> bool: return y[1] == x[1])[0][0]
		if settle(g, x[0], x[1]): g.standing.did.append({"t": g.time, "text": x[0].text, "to": x[0].to, "how": how})
	while g.standing.did.size() > 30: g.standing.did.remove_at(0)

## What somebody at the desk answers of `list`: [[ask, act], ...]. Nobody becomes an elder without a word from the master.
static func _theirs(g: Dictionary, list: Array) -> Array:
	var out := simple(g, list).filter(func(x: Array) -> bool: return not (x[0].key as String).begins_with("rank") or Person.find(g, x[0].to).get("rank", 0) + 2 < Data.RANKS.size())
	for a: Dictionary in list:
		var kind: String = (a.key as String).rstrip("0123456789")
		if a.acts and (kind == "idle" or kind == "order" and not _big(g, a)): out.append([a, a.acts[0][1]])
	return out

## What was settled at the desk within the last day, the newest first.
static func did(g: Dictionary) -> Array:
	var out: Array = g.standing.did.filter(func(x: Dictionary) -> bool: return g.time - x.t < Data.DAY)
	out.reverse()
	return out

## An order for gear in numbers takes the forge for days, so nobody accepts it but the master.
static func _big(g: Dictionary, a: Dictionary) -> bool:
	return g.market.orders.any(func(o: Dictionary) -> bool: return a.key == "order%d" % o.id and o.kind == "gear" and o.n >= 3)

# --- standing orders ---

## How much of something is never sold, whoever asks.
static func kept(g: Dictionary, res: String) -> int:
	return int(g.standing.keep.get(res, 0))

static func hourly(g: Dictionary) -> void:
	var st: Dictionary = g.standing
	_lay_out(g)
	if Region.open(g) or Halls.open(g):
		for a: Dictionary in asks(g):
			match a.key.rstrip("0123456789"):
				"raise":
					if st.raise and Halls.bill(g) + a_raise(g, a.to) <= g.stock.spirit: settle(g, a, "yes")
				"rank": if st.rank: settle(g, a, "yes")
				"ready": if st.work: settle(g, a, "give")
				"order":
					if st.work and not _big(g, a): settle(g, a, "take")
				"pray":
					var how := _pray(g, a) if st.pray else ""
					if how: settle(g, a, how)
				"cup": if st.champion and Cup.days_left(g) <= 1: settle(g, a, "send")
				"land":
					var s := Region.site(g, int(a.key.trim_prefix("land")))
					var party := defenders(g, s)
					if st.land and party and g.disciples.size() > 3 and not g.enemies and Region.odds(g, party, s, "hold") > 50: settle(g, a, "send")
	_aided(g)
	if int(g.time / Data.HOUR) % 24 == HOUR: _lay(g)

static func a_raise(g: Dictionary, id: int) -> int:
	var d := Person.find(g, id)
	return d.job.ask - d.job.wage if d and d.job else 0

# --- the morning report ---

## What happened since yesterday's report, the worst of it first.
static func news(g: Dictionary, since: int) -> Array:
	var out: Array = g.log.filter(func(l: Dictionary) -> bool: return l.t > since and l.tone != "info")
	var bad: Array = out.filter(func(l: Dictionary) -> bool: return l.tone == "bad")
	var good: Array = out.filter(func(l: Dictionary) -> bool: return l.tone == "good")
	var pick: Array = bad.slice(-3)
	pick.append_array(good.slice(-(5 - pick.size())))
	pick.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.n < b.n)
	return pick

static func _lay(g: Dictionary) -> void:
	var was: Dictionary = g.report
	var keys: Array = left(g).map(func(a: Dictionary) -> String: return a.key)
	var new_ones: Array = keys.filter(func(k: String) -> bool: return not was.get("keys", []).has(k))
	var show: bool = g.goal >= 2 and (g.standing.report == "daily" or g.standing.report == "new" and new_ones.size() > 0)
	g.report = {"at": g.time, "since": was.get("at", 0), "keys": keys, "show": show, "news": news(g, was.get("at", 0))}

# --- explained once ---

## id: [title, what it means, where to go]. In the order in which they would matter.
const LESSONS := {
	"karma": ["Cause and effect 因果", "Decisions with a price come to you every few days, and most of them come back. What is still to come stands on your desk. Small matters are settled by whoever they concern. If an attack breaks us, the gate has fallen, and a sect can only bear that so often. Every attack we beat back mends one fall.", ""],
	"streets": ["No room for a road 街巷", "Our houses stand wall to wall, and there is nowhere left to lead a road through. Under Build, on the page of the roads, one tap draws the whole sect along streets. Look at it, change it, and only then let them build. A house with its door on a street has better feng shui.", "roads"],
	"walls": ["Nothing in their way 山门防务", "They walked in from wherever they liked. An outer wall round the houses, with the mountain gate in it, makes them stop and break something first, and our people strike at them all the while. Put a tower where it sees the gate. After every fight the account shows where it was decided.", "bastion"],
	"story": ["Somebody is behind this", "Whoever is working against us has four marks out of eight, and every clue is one of them. Decide what to keep watch over: whatever they try there is caught, and leaves a certain clue. Name them early, and you have the better of them for the rest of the story.", "story"],
	"law": ["Choosing a law", "A disciple who has gathered enough Qi needs a law to go further. Each law follows one element. Pick the one that matches their strongest root: the number beside the element is how well they will do.", "person"],
	"raid": ["Something is coming", "Attackers are a day away. People fight if Guard is switched on in their Work tab, and ward towers shoot by themselves. Anyone below a third of their health falls back.", "people"],
	"world": ["Beyond the pass", "World shows the lands around us and five other sects. Send up to three people to explore, and watch the odds. Gifts and trade make friends, and friends send fighters.", "world"],
	"posts": ["Posts and wages", "Open a post, set the pay, and people decide for themselves whether to take it. Once they sign, they stay for the term. Payday comes every five days, and unpaid people walk.", "posts"],
	"break": ["A breakthrough", "The way to Foundation can fail. Their page lists what helps and what hurts. Insight, a good meditation hall and a Foundation pill count most.", "person"],
	"ring": ["The five elements", "Every blow has an element, from the weapon or the art behind it. Every body has one, from its armour or its law. Water beats fire, fire metal, metal wood, wood earth, earth water. The scouts say what is coming, and Today shows who should meet it.", ""],
	"battle": ["Commanding a battle", "Set a formation, say who stands where, and give orders while they fight. Their captain does the same: a sign over the fight says what they are up to, and each has an answer. They remember how you fight, so change now and then. Or leave it to your steadiest fighter.", "battle"],
	"war": ["Marching on a mountain", "On the World map, choose a sect and prepare a march. Up to six go, and the valley must do without them. Their captain knows how you fight, and which way you came the last time, so do not do the same thing twice. Win, and you name the terms.", "world"],
	"scout": ["They have a plan", "Clever enemies look for a weak spot before they come. The scouts tell us what they were looking at, and we have a day to do something about it.", ""],
	"want": ["Hard times", "Two days' warning, then something runs short for a while. The Market tab buys what we lack, and standing orders can stop us selling it.", "market"],
	"loyal": ["Loyalty", "Everyone keeps their own opinion of you. It falls when they are ignored, unpaid or passed over. Below 28 they start packing, and some go to other sects.", "person"],
	"land": ["Holding land", "A place we hold sends its yield every day. Other sects will want it. When one marches on it we have three days to send defenders.", "world"],
	"fork": ["A fork in the way", "From Foundation on, each person follows a path of their own. They will choose for themselves in three days if you do not advise them.", "person"],
	"feud": ["A feud", "Two people here cannot stand each other. It ends in a reconciliation or a duel, and children remember what was done to their parents.", ""],
	"trib": ["The tribulation", "Nine strikes of lightning. Guard costs Qi and halves a strike. Tempering hurts more and makes the core better. You may call them back while they stand.", "person"],
	"heart": ["Your own heart", "You have met someone. Half a day of your time, once a day, goes to one person. Bonds cool when nobody tends them, and secrets come out.", "me"],
	"heir": ["Who comes after you", "You grow old like everyone else. Name an heir while you are well, and the sect will be yours to go on leading, as them. Without one, people quarrel over the seat.", "me"],
	"siege": ["A siege", "They come in waves and stay between them. Use the pauses: mending pills, sleep, repairs.", ""],
	"sky": ["Those above", "The ones who ascended have not forgotten us. What comes down depends on how they left: help from those who loved this place, trouble from those who did not.", ""],
	"peak": ["A second mountain", "We are enough people to found a daughter house on land we hold. It lives by its own head, sends its yield home, and can grow away from us if nobody writes.", "peak"],
	"relic": ["Something there is only one of", "A trail has two or three stops, and the last one is guarded. Send your best to it before the trail goes cold, or another sect will. The World map rings the next stop in red.", "treasures"],
	"dead": ["Those who died", "Everyone we lose has a tablet. In an ancestral hall you can lay something before it once a day. Dead who are at peace steady the living, speak in dreams, and are born again sooner.", "souls"],
	"reborn": ["Born again", "Someone we lost has been born again, as somebody else's child. Every sign names a few places, and the right one is always among them. Send someone there before the child is grown. Later, bit by bit, they may remember.", "souls"],
	"jar": ["A soul in a jar", "Strong souls do not go when the body does. Feed it spirit stones, let it teach, or grow it a body of lotus root. If you forget it, it may help itself to somebody else's.", "souls"],
	"husk": ["The wrong soul", "A stray soul has taken one of us, and is pretending. Whoever it is stands in every sign. A friend can test them, and the soul mirror is never wrong. You have about two weeks before the real one is gone.", "souls"],
	"air": ["Heat and cold 寒暑", "Every room has its own warmth. Walls keep the weather out, a forge or a kitchen warms the rooms beside it, and stoves burn a little timber on cold nights. People far outside what they can stand work slower and fall ill. Robes help, and so does cultivation.", ""],
	"year": ["The year 四时", "Five seasons of five days. Each has its festival, and some have dangers. The desk says what is coming. Before winter, fill the woodpile.", ""],
	"plan": ["What they want for themselves", "People set their hearts on things and work towards them for days, and what happens to them changes what they do next. Open someone and look under Life.", "person"],
	"furnace": ["Working the fire", "In Stores, under Pills, you can work the furnace by hand. Keep the heat where the work wants it, and open the lid when it is ripe. Two rare herbs together may become a pill nobody has written down.", "stores"],
	"beasts": ["Spirit beasts 灵兽", "A beast grows by what it eats, and trusts whoever spends time with it. Build a beast garden for them. When it trusts someone enough, the two can be bound by blood, and it will fight beside them. Half grown, it changes form, and you choose which way.", "beasts"],
	"flags": ["Formations 阵法", "Plant three or more flags near each other and they join into a formation. Their elements decide what it does, and how evenly they stand decides how well. Lit, it burns spirit stones. Captains look for the weak flag, and remember where it stood.", "flags"],
	"dark": ["The demonic way 魔道", "Someone here is walking it in secret. Every sign names a few people, and the one who does it is always among them, so look for the name they share. You can have someone watched for a night, ask the friend who knows them best, or say it to their face. If you are wrong, they will not forget it.", "whispers"],
	"fallen": ["Living with it 默许", "Whoever walks the demonic way gathers Qi faster and hits harder, and sinks a little deeper every day. Comfort and Still heart pills hold them back. At 100 it is no longer them. You can judge them at any time from their page or from Whispers.", "whispers"],
	"realm": ["A secret realm 秘境", "On the World map, choose the place that glows and send up to four. Inside you lead them from chamber to chamber, and time stands still at home. Every step costs air, the way out does too, and another sect is after the same heart. Two floors lie below. Whoever is left behind walks out of the next gate.", "world"],
	"marks": ["Marks in a law", "Each stage gives a mark to set in the law's tree. One branch is for fighting, the other for the quiet life, and a crown waits above them. Whoever is not told for three days chooses by themselves. Torn pages from ruins and shrines make lost laws whole again.", "person"],
	"flesh": ["Body cultivation 体修", "There is a second way up, for strong bones and thin roots. Switch it on under Qi. Training, sparring and blows taken temper the body, and each time it is ripe a medicine bath lifts one part of it. Qi comes more slowly beside it.", "person"],
	"core": ["Nine grades of core 金丹九品", "In late Foundation the grade of the golden core is still open. Take in one essence of each element, a day apart, and close the door for a week of stillness. Pick the season and the hour of their law. The page shows what each thing adds.", "core"],
	"talisman": ["Drawing talismans 符箓", "Stores has a desk where you draw them yourself with a finger. Keep to the figure, stroke by stroke and without long pauses. Good ones can be thrown in a battle, three at most, or burnt in quiet times.", "talismans"],
	"refine": ["Waking a treasure 炼宝", "Anything can become a magic treasure: a blade, a beast's core, a frying pan. Someone at Foundation feeds it for some days, and three times you choose a rune for it. It grows with whoever carries it, and fights by itself.", "refine"],
	"spell": ["Spells 神通", "From Qi Refining on, people learn spells: one at first, four in the end. They spend force, which comes back with sleep and meditation. Open someone's Qi tab, choose a spell and tap the valley where it should fall. In battle the world waits while you aim.", "person"],
	"might": ["A great power 大神通", "One of us carries a power that stories are told about. It gathers for some days and is spent in one breath. Some are for a battle, some for quiet days. It can be forced before it has gathered, but then it may turn on whoever calls it.", "mights"],
	"beyond": ["Above the Golden Core 金丹之上", "Every realm opens something new, and it is used where it happens: on the map, in a fight, or from somebody's Qi page. Each storm on the way has a face of its own, and the altar says which. Somebody who has come further can stand beside it. Old ancestors of other houses will hear of it.", "world"],
	"host": ["An army 宗门大战", "On the World map, choose a sect and raise an army instead of a small party. It camps below their mountain for days: look around, take the road and the spring they live on, then storm the wall. A team that climbs the cliff can open the gate from within.", "world"],
	"below": ["A siege of our own 兵临城下", "They camp below our gate for a week and storm it more than once. The page about it says what can be done at night. If they get in twice, they name the terms.", "campaign"],
	"peers": ["Somebody remembers us 江湖", "People of other houses remember what happened between us. They grow, and come back with a sword, a letter, a warning or one bag. When one of them lies in the grass, you decide what becomes of them, and every answer comes back in its own time.", "peers"],
	"captive": ["Taken alive 囚徒", "Some raiders are still breathing when it is over. Ask them what they know, feed them, win them over, or trade them back to their sect. A holding cell keeps three, and keeps them in.", "cell"],
	"faith": ["Incense 香火", "Take a village under our wing from the World map, and it comes to believe in us. Choose who receives the incense: they gather Qi faster the more is burnt. But people pray for things, and stop believing when nobody answers.", "faith"],
	"quest": ["An undertaking 宏愿", "Say aloud what the sect will do in the next ten days. There are always three to choose from, each with its own reward. Falling short costs nothing but a long face or two.", "desk"],
	"roam": ["Out of the gate 云游", "You can walk the world yourself. Choose up to four people, somebody to keep the seal, food and a few stones, and go from place to place on foot. Tap the ground to walk, and tap a seal to see what is there. What nobody has seen yet, sharp ears find.", "roam"],
	"town": ["A town 坊市", "Shops buy and sell from what you carry. Keepers remember: an errand done or a round of drinks brings prices down, and haggling too hard puts them up. The inn knows what is going on, and every few days there is an auction.", ""],
	"raise": ["A higher grade 灵阶", "Buildings can now be raised. Tap one that serves you well and see what the next grade gives it. It stays in use while the builders work. A building in the wrong place can also be moved, at no cost but time.", "build"],
	"great": ["The great hall 宗门大殿", "Every sect needs a heart. Build a great hall: you hold court in it, guests are received in it, and other buildings can only be raised as high as it stands. There is only ever one, so give it a good place.", "build"],
	"court": ["Holding court 朝会", "Every three days you can call everyone at home into the great hall: to talk about the Dao, praise somebody, settle a quarrel or give the sect a rule. Raiders in a siege will make straight for this hall, so do not leave it alone.", "court"],
	"aegis": ["The mountain guarding formation 护山大阵", "Lay its heart beneath the great hall, then place pillars around the sect. It covers what they enclose. When it is up, raiders have to wear it out or bring down a pillar before they can come in. But hiding under it until they leave is not a victory.", "aegis"],
	"charts": ["Formation charts 阵图", "There are many mountain guarding formations, and this world holds only some of them. Sellers, friends and long study give the simple ones. The great ones lie in secret realms, on other sects' mountains, or in the thunder itself. You may keep one of three, and each wants its own materials.", "charts"],
	"justice": ["The discipline hall 执法堂", "Sooner or later somebody takes what is not theirs. Here they are accused, looked into and judged. The one people point at is not always the one who did it, so wait until you are sure. An arbiter finds things out by themselves.", "justice"],
	"outer": ["The outer court 外院", "Mortals live here who farm, haul and cook for us. Say how many do what, pay them, and give them somebody who listens. Content hands get more done, and unhappy ones stop. Keep an eye on them: some are more than they seem.", "outer"],
	"signs": ["The twelve signs 十二生肖", "Everyone is born under a sign, and each gives a little of its nature. Some signs get on, and people like that become friends sooner and fight better side by side. When somebody's own year comes round, they are in danger, and closer to understanding. Twelve jades lie somewhere in the world, one for each sign.", "signs"],
	"four": ["The four guardians 四象", "Now and then a guardian looks in, each only in its own season, and sets a trial. Its seal is a gift for the whole mountain, guards one side of the great formation, and lets you call it once in a great battle.", "signs"],
	"anchors": ["Specialty rooms 五行秘室", "Two things full of one element, and one of the element that feeds it, turn a room into a specialty room. It takes the element and works much better. Set down in a room as they are, they do half as much. The six legendary anchors do it in full, and give the whole mountain something. Five rooms of five elements close a circle.", "anchors"],
	"teach": ["The teaching hall 传功堂", "One speaks here and many listen: about the Way, a form or a craft. What each of them hears depends on how quick they are, on their roots, on whether they slept, and on what they think of the speaker. It can be left to run by itself every other day.", "teach"],
	"clans": ["Families 家族", "The first child of two people begins a family. What sleeps in its blood grows stronger when like marries like. Say how a child should spend its days, and who should teach it. Under Families you can also introduce two people to each other. A family has wishes, and an opinion of the others.", "clans"],
	"dao": ["Wealth into the Dao 以财入道", "A workshop can put Qi into its work: tea that clears the mind, incense for a breakthrough, robes for a tribulation. But heaven keeps accounts too. Virtue helps at every breakthrough, and hunger and broken oaths weigh on it. Whoever trades for long gathers red dust, unless trade becomes their Way.", "wares"],
	"bank": ["Stones and oaths 灵石庄", "The great houses lend, sell shares in their spirit veins, and give escort talismans to caravans. Build a spirit vault, and people leave their stones with us for a note with our qi in it. Those stones are not ours. Now and then the spirit tide goes out, and everybody wants them back at once.", "bank"],
	"wares": ["A hundred crafts 百工", "A workshop makes one thing: tea, wine, silk, paper, incense, ironware or porcelain. Give the same people the same bench, and they become masters. Good pieces make our seal known, and a known seal sells for more. Poor pieces under the seal do the opposite.", "wares"],
	"trade": ["Roads of silver 商路", "Every town makes some things and lacks others, and its prices follow its stores. Send a caravan round with a purse: it buys where things are cheap and sells where they are dear. Word from a town grows old. Where they know us well, we can open a house of our own.", "trade"],
	"hearth": ["Everybody has a life 众生", "The people who buy in our street come from real villages. They have families and good years and bad ones, and they remember how they were treated here. Tap one in the street to see who they are. A town that is well fed grows and sends more people. Where the road is quiet, a new village may settle.", "hearth"],
	"foot": ["The town below 山下镇", "People have settled at the foot of the mountain. They build their houses themselves. They want a well first, and later a clinic, a school, a watch and a temple. They pay rent, bring up what they make and help us build. Raiders reach them before they reach us, and it is for you to say who stands where on that day.", "below"],
	"mart": ["Market street 坊市", "People from outside ask for a plot in the market street. Let them in: they pay rent, and each kind of shop is good for something. Which shops stand side by side matters. Name somebody to keep the peace, ask in the tea house what will be dear, and buy it before it is.", "mart"],
	"lines": ["Teacher and pupil 师承", "Every teacher has a manner, and leaves it on those they teach. Half of it reaches the pupils of their pupils. Those who come from one founder are a line, and a line led by an elder may ask for a peak of its own. Lines quarrel. Whether there is peace between them is up to you.", "lines"],
	"heaven": ["The will of heaven 天道", "Every sect is watched over by a heaven, chosen on the day it is founded. A great danger is always announced days ahead, so leave no wounded lying about when the birds fall silent. A golden core opens the first of nine heavens to the next sect you found.", ""],
	"oath": ["The way of a sect 道统", "What we do again and again becomes what we are. Three beliefs are laid out, and one can be sworn. Each changes a rule, wants a certain building, and brings some people closer. Live by it and it grows strong. Forget it and it fades. Not everyone will like it.", "oath"],
	"stars": ["The star terrace 观星台", "Signs come over the valley one after another now, good and bad. By night whoever keeps the terrace makes out the next one, and each can be wrestled with once: pushed aside, held back, called down. It takes somebody at Foundation, and when it fails it costs years.", "stars"],
	"gate_up": ["The gate of heaven 通天门", "Somebody here is past the golden core, and at night there is a door over the star terrace. Behind it lies a second world of drifting islands, with people who rose before us, sky jade, and stairs that somebody keeps. What is won there works at home for good.", "gate_up"],
	"concord": ["The wide world 天下大势", "The world has noticed us. Three great veins are worth more than any field, small sects look for a lord, and the throne wants its tax. Every thirty days all sects sit down and vote. Three condemnations end a sect, and leading them all three times is a victory without a sword.", "concord"],
	"guest": ["The guest court 迎客院", "Envoys stay here, warm their sect to us and vote as friends. A hostage keeps their whole sect quiet. And now and then a guest counts the steps to the store room.", "guest"],
	"bazaar": ["The disciples' market 弟子坊市", "On payday evenings people sell each other pills, old gear and things nobody can name. You may buy there too, take a share, or forbid it. Gear and medicine now find those who need them without you.", "life"],
	"circles": ["Circles 小团体", "People who like each other band together. A circle works well, lends money and covers for its own. A large one wants to be heard: grant it, talk to them, or say no and live with that.", "circles"],
	"heads": ["Those who lead 堂主", "Every hall can be told what matters and given a purse. Whoever leads it does it in their own manner, and elders have wishes of their own.", "heads"],
	"dawn": ["Sudden revelation 顿悟", "Now and then the world opens for someone, in the middle of anything. You choose what to guard: a rise in cultivation, a gift for life, or a blessing. Insight and strong feelings bring it closer.", ""],
}

static func _due(g: Dictionary, id: String) -> bool:
	match id:
		"story": return Story.open(g) and g.story.chapter >= 1 and not g.story.clues.is_empty() and not g.story.known
		"streets": return g.rooms.size() >= 12 and Streets.problem(g) == "" and Streets.tight(g).size() >= 8
		"law": return g.disciples.any(func(d: Dictionary) -> bool: return not d.law and d.qi >= 40)
		"walls": return g.goal >= 3 and g.raids >= 2 and not g.raid_warned and Bastion.ring_problem(g) == "" and not Bastion.holds(g)
		"karma": return Karma.on(g) and g.karma.n >= 1
		"raid": return g.raid_warned
		"world": return Region.open(g)
		"posts": return Halls.open(g)
		"break": return g.disciples.any(func(d: Dictionary) -> bool: return Cultivation.can_break(d))
		"ring": return g.raid_warned and g.lessons.has("raid") and Elements.raid(g) != ""
		"battle": return g.raid_warned and g.raid_kind != "beast" and g.lessons.has("raid")
		"war": return not g.feud.is_empty() or g.goal >= 9 and g.time > 25 * Data.DAY and g.lessons.has("battle")
		"scout": return g.plan != "" and g.raid_warned
		"want": return not g.want.is_empty()
		"loyal": return g.goal >= 4 and g.disciples.any(func(d: Dictionary) -> bool: return d.loyal < 40)
		"land": return Region.held(g).size() > 0
		"fork": return g.disciples.any(func(d: Dictionary) -> bool: return d.stage >= 4 and not d.path)
		"feud": return g.disciples.any(func(d: Dictionary) -> bool: return d.feud >= 0)
		"trib": return g.disciples.any(func(d: Dictionary) -> bool: return d.stage >= 6 and Cultivation.is_full(d))
		"heart": return not g.me.hearts.is_empty()
		"heir": return Heir.old(g)
		"siege": return g.raid_warned and g.raid_kind == "siege"
		"sky": return not g.sky.is_empty()
		"peak": return Peak.problem(g) == ""
		"relic": return not Relics.with(g, "rumour").is_empty()
		"anchors": return g.anchors.found > 0 or not g.anchors.offer.is_empty()
		"teach": return Lineage.grade(g) > 0
		"lines": return not g.lineage.lines.is_empty()
		"clans": return Clan.on(g)
		"mart": return Mart.open(g)
		"hearth": return Hearth.open(g)
		"foot": return Below.stands(g)
		"trade": return Trade.open(g) and g.goal >= 5
		"wares": return Halls.has_room(g, Wares.ROOM)
		"bank": return Bank.open(g) and g.goal >= 6
		"dao": return Reckon.open(g) and Halls.has_room(g, Wares.ROOM)
		"heaven": return g.heaven.told >= 0
		"dawn": return g.dawns > 0
		"oath": return not g.oath.offer.is_empty() or not g.oath.held.is_empty()
		"concord": return Concord.open(g) and not g.event
		"stars": return Stars.grade(g) > 0 and g.stars.list.any(func(x: Dictionary) -> bool: return x.known)
		"gate_up": return Stars.grade(g) > 0 and not Upper.able(g).is_empty() and not Roam.on(g)
		"guest": return Envoys.grade(g) > 0
		"signs": return g.time > 9 * Data.DAY and not Zodiac.bare(g).is_empty() or not g.zodiac.seen.is_empty()
		"four": return g.event.get("id", "") == "four" or not g.four.seals.is_empty() or Four.vowed(g)
		"roam": return g.time > 7 * Data.DAY and not Roam.on(g) and Roam.problem(g, [g.disciples[0].id] if g.disciples else []) == ""
		"town": return Roam.walking(g) and Roam.biome(g) == "town"
		"raise": return g.goal >= Works.GOAL[2]
		"outer": return Outer.open(g)
		"great": return g.goal >= 5 and Court.hall(g).is_empty()
		"court": return Court.grade(g) > 0
		"aegis": return Aegis.open(g)
		"charts": return Aegis.open(g) and (g.aegis.laid or g.charts.offers or not g.charts.ware.is_empty())
		"justice": return Justice.open(g)
		"bazaar": return Bazaar.open(g) and Bazaar.on(g)
		"circles": return not g.life.circles.is_empty()
		"heads": return Halls.open(g) and Person.folk(g).size() >= 12 and Halls.HALLS.keys().any(func(k: String) -> bool: return not Elders.leader(g, k).is_empty())
		"spell": return Person.folk(g).any(func(d: Dictionary) -> bool: return Spells.can_learn(d))
		"might": return not Might.holders(g).is_empty()
		"beyond": return Beyond.top(g) >= 8
		"host": return Campaign.open(g) and g.lessons.has("war") and not g.feud.is_empty()
		"below": return Campaign.theirs(g)
		"peers": return g.has("peers") and not g.peers.list.is_empty()
		"captive": return not g.cell.is_empty()
		"faith": return Faith.open(g) and g.region.sites.any(func(s: Dictionary) -> bool: return s.kind == "village" and s.visits > 0)
		"quest": return not g.quest.offers.is_empty()
		"marks": return g.lessons.has("law") and g.disciples.any(func(d: Dictionary) -> bool: return Laws.points(d) > 0)
		"flesh": return g.goal >= 7 and g.rooms.any(func(r: Dictionary) -> bool: return r.type == "yard" and r.done) and g.disciples.any(func(d: Dictionary) -> bool: return Flesh.suits(d))
		"core": return g.disciples.any(func(d: Dictionary) -> bool: return Golden.near(d))
		"talisman": return Talisman.open(g) and g.time > 6 * Data.DAY
		"refine": return Fabao.open(g) and Halls.has_room(g, "forge")
		"realm": return Realm.open(g)
		"dark": return Demonic.astir(g)
		"fallen": return not Demonic.walkers(g).is_empty()
		"beasts": return not Beasts.all(g).is_empty() and g.goal >= 9 or not g.eggs.is_empty()
		"flags": return Flags.open(g) and g.lessons.has("battle")
		"dead": return not Souls.here(g).is_empty() and Goals.unlocked(g, "ancestral")
		"reborn": return not Souls.sought(g).is_empty()
		"jar": return not g.jars.is_empty()
		"husk": return Husk.astir(g)
		"air": return g.goal >= 4 and g.disciples.any(func(d: Dictionary) -> bool: return absf(Climate.strain(d)) > 4)
		"year": return g.year.seen != ""
		"plan": return g.disciples.any(func(d: Dictionary) -> bool: return not d.plan.is_empty())
		"furnace": return g.simples.values().any(func(n: int) -> bool: return n > 0) and Halls.has_room(g, "alchemy")
	return false

## The next thing worth explaining, or "". One at a time, and never two within six hours.
## Only what cannot wait is explained unasked. The rest lies on the desk until somebody wants to read it.
const URGENT := ["karma", "law", "raid", "world", "posts", "break", "battle", "war", "want", "loyal", "trib", "siege", "below", "story", "heart", "heir", "core", "dark", "husk"]

static func lesson(g: Dictionary) -> String:
	if not g.standing.teach or g.time - g.lessons.get("at", -9999) < (12 if Events.young(g) and not g.raid_warned else 6) * Data.HOUR: return ""
	for id: String in URGENT: if not g.lessons.has(id) and _due(g, id): return id
	return ""

## What lies on the desk to be read: things that have turned up and that nobody has asked about yet.
static func unread(g: Dictionary) -> Array:
	return g.lessons.get("quiet", []).filter(func(id: String) -> bool: return not g.lessons.has(id)) if g.standing.teach else []

static func _lay_out(g: Dictionary) -> void:
	if not g.standing.teach: return
	var quiet: Array = unread(g)
	g.lessons.quiet = quiet
	# One thing at a time: the next page is laid out some hours after the last.
	if g.time < g.lessons.get("laid", -9999) + 6 * Data.HOUR: return
	for id: String in LESSONS:
		if id in URGENT or g.lessons.has(id) or id in quiet or not _due(g, id): continue
		quiet.append(id)
		g.lessons.laid = g.time
		return

static func learned(g: Dictionary, id: String) -> void:
	g.lessons[id] = true
	g.lessons.at = g.time

## A sect saved before lessons existed already knows what it has lived with.
static func catch_up(g: Dictionary) -> void:
	for id: String in ["law", "raid", "world", "posts", "break", "loyal", "land", "fork", "feud", "trib", "heart", "siege"]:
		if g.goal >= 12 or _due(g, id): g.lessons[id] = true
