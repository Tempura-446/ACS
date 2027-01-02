class_name Bot
extends RefCounted
## Plays the whole game the way a sensible newcomer would, on several seeds, to check balance.

const PLAN := ["dorm", "field", "kitchen", "hall", "dorm", "garden", "alchemy", "tower", "yard", "infirmary", "field", "forge", "great", "teach", "market", "library", "treasury", "outer", "hall", "dorm", "loom", "tower", "den", "cellar", "law", "cell", "ancestral", "guest", "frost", "kiln", "altar", "stage", "stars", "field", "dorm"]

func run(t: Object, seeds: Array) -> void:
	Zh.on = OS.has_environment("ZH")
	for s: int in seeds:
		var g := Sim.new_game(s * 1001, "Bot", int(OS.get_environment("HARD")) if OS.has_environment("HARD") else 1)
		Tenets.begin(g, OS.get_environment("KIND") if OS.has_environment("KIND") else "plain")
		if not OS.has_environment("NOSTORY"): Story.begin(g, "plain", ["fight"], {"master": "Old Master", "look": 9}, Scroll.FOES.keys()[s % 7])
		Heaven.begin(g, {"step": int(OS.get_environment("STEP")), "way": OS.get_environment("WAY")})
		Karma.begin(g)
		if not OS.has_environment("ASKALL"): Tray.begin(g)
		if not OS.has_environment("NOCRISIS"):
			First.begin(g)
			Crisis.begin(g)
		Hearth.begin(g)
		# PAST=will file, LIFE=fate: founds the sect in the world another one left behind.
		if OS.has_environment("PAST"): Bygone.begin(g, str_to_var(FileAccess.get_file_as_string(OS.get_environment("PAST"))), OS.get_environment("LIFE"))
		# FROM=save: goes on with a game that was put away, for as many days as DAYS says.
		if OS.has_environment("FROM"):
			g = SaveGame.load_game(OS.get_environment("FROM"))
			Sim.upgrade(g)
			for i in s: Rng.f(g)
		var start := Time.get_ticks_msec()
		var marks := {}
		var built := 0
		var seen := 0
		var struck := [0, 0]
		var still := 0  ## steps in a row in which no time went by
		var last_time := -1
		var asking := false
		var asks_ := {}  ## ASKS=1: how often each kind of question stopped the game
		var weeks := {}
		var tally := {"struck down": 0, "killed defending": 0, "wrecked": 0, "got away": 0, "alarm": 0, "lays siege": 0, "Nobody told them": 0, "never came home": 0, "died in their sleep": 0, "in the night for": 0, "took a paper": 0, "has taken": 0, "War:": 0, "is no more": 0, "is master of": 0, "led them": 0, "walking in front": 0, "come home.": 0, "cut the knot": 0, "stands at": 0, "The old hands": 0, "has fallen": 0, "trapped": 0, "chosen": 0, "It is a feud": 0, "killed on their": 0, "march on the": 0, "is open.": 0, "held their mountain": 0, "holds ": 0, "pays for the war": 0, "bows.": 0, "has declared war": 0, "as a student": 0, "has written": 0}
		var most: int = int(OS.get_environment("ENDLESS")) if OS.has_environment("ENDLESS") else (int(OS.get_environment("DAYS")) if OS.has_environment("DAYS") else 260)
		if OS.has_environment("FROM"): most += int(g.time / Data.DAY)
		if OS.has_environment("ENDLESS"): Endless.begin(g)
		var on := OS.has_environment("ENDLESS") or OS.has_environment("FROM")
		while g.time < most * Data.DAY and (on or not g.won or Story.open(g)) and not g.lost:
			Sim.step(g)
			still = still + 1 if g.time == last_time else 0
			if OS.has_environment("ASKS"):
				if g.event and not asking:
					var key: String = g.event.id + (":" + str(g.event.get("tale", g.event.get("mode", g.event.get("k", g.event.get("beat", g.event.get("what", "")))))) if not Tales.LIST.has(g.event.id) else ":" + str(Tales.LIST[g.event.id].at))
					if g.event.get("read", false): key = "read"
					asks_[key] = asks_.get(key, 0) + 1
					var week := int(g.time / Data.DAY / 7)
					if key != "read": weeks[week] = weeks.get(week, 0) + 1
				asking = not g.event.is_empty()
			last_time = g.time
			if still > 3000:
				print("STUCK seed %d at day %.2f: event %s trib %s bout %s" % [s, g.time / float(Data.DAY), g.event, g.trib, g.bout])
				t.ok(false, "the bot does not get stuck")
				break
			for x: Dictionary in g.fx: if x.kind == "joint": struck[int(x.foe)] += 1
			# A burden is carried for a while, in the hope that what we do anyway ends it. Then it is paid for.
			if Burden.on(g) and g.time - g.burden.now.since > 5 * Data.DAY: Burden.pay(g)
			if g.deeds.luck: Deeds.take(g, int(g.time / Data.DAY) % 3)
			# Over breakfast the letters are read, one after another.
			if g.tray.list and not g.event and int(g.time) % Data.DAY >= 8 * Data.HOUR and int(g.time) % Data.DAY < 10 * Data.HOUR and not g.trib and not g.bout and not g.enemies and Tray.open(g, g.tray.list[0]): g.event.read = true
			if g.log_n > seen: for l: Dictionary in g.log.filter(func(x: Dictionary) -> bool: return x.n > seen):
				for k: String in tally: if l.text.contains(k): tally[k] += 1
			if Zh.on: _read(g, seen)
			seen = g.log_n
			g.fx.clear()
			if g.event.get("id", "") == "fair":
				var ways: Array = Events.view(g).options
				var way: int = int(g.time / Data.DAY) % ways.size()
				Events.choose(g, way if ways[way][2] else ways.size() - 1)
			elif g.event.get("id", "") == "realm": Events.choose(g, Realm.sensible(g))
			elif g.event.get("id", "") == "roam": Events.choose(g, Roam.sensible(g))
			elif g.event.get("id", "") == "upper": Events.choose(g, Upper.sensible(g))
			elif g.event.get("id", "") == "town": Events.choose(g, Town.sensible(g))
			elif g.event.get("id", "") == "concord": Events.choose(g, _vote(g))
			elif g.event.get("id", "") == "peer":
				var may: Array = range(Events.view(g).options.size()).filter(func(i: int) -> bool: return Events.view(g).options[i][2])
				Events.choose(g, may[int(g.time / Data.HOUR) % may.size()])
			elif g.event.get("id", "") == "work": Events.choose(g, Furnace.sensible(g))
			elif g.event.get("id", "") in ["first", "crisis"]:
				# Another answer in every game, so that every way is lived with.
				var ways_: Array = Events.view(g).options
				var pick: int = (s + g.karma.n) % ways_.size()
				if g.event.id == "crisis": print("  d%.0f crisis %s, answer %d, %d people" % [g.time / float(Data.DAY), g.event.m, pick, Person.everyone(g).size()])
				Events.choose(g, pick if ways_[pick][2] else ways_.size() - 1)
				if g.event.get("id", "") in ["first", "crisis"]: Events.choose(g, 0)
			elif g.event.get("id", "") == "hearth":
				var may_: Array = range(Events.view(g).options.size()).filter(func(i: int) -> bool: return Events.view(g).options[i][2])
				var one: int = 0 if g.event.m == "cart" else may_[(s + int(g.time / Data.DAY)) % may_.size()]
				print("  d%.0f village %s: %s" % [g.time / float(Data.DAY), g.event.m, Events.view(g).options[one][0]])
				Events.choose(g, one)
			elif g.event.get("id", "") == "story": _page(g)
			elif g.event.get("id", "") == "war": Events.choose(g, int(g.time / Data.DAY) % (3 if g.event.tale == "foot" else Events.view(g).options.size()))
			elif g.event.get("tale", "") == "book" and OS.has_environment("CREED"): Events.choose(g, 1)
			elif Tales.LIST.has(g.event.get("id", "")): Events.choose(g, weigh(g))
			elif g.event:
				var open_: Array = range(Events.view(g).options.size()).filter(func(i: int) -> bool: return Events.view(g).options[i][2])
				Events.choose(g, open_[0] if open_ and (open_[0] == 0 or not open_.has(Events.view(g).options.size() - 1)) else Events.view(g).options.size() - 1)
			# The quiet great powers are called down when there is something for them to do.
			if int(g.time) % Data.DAY == 14 * Data.HOUR: for d: Dictionary in Might.holders(g):
				if Might.LIST[d.might.k].war or d.might.charge < Might.FULL or Might.problem(g, d): continue
				var there := Might.dead(g)
				var aim := {"id": there[0].id} if there else {}
				if d.might.k == "mountain": for r: int in 40: if not aim:
					var c := World.center(g) + Vector2i(r, -r)
					if Might.cliffs(g, d, c): aim = {"pos": Vector2(c)}
				Might.cast(g, d, aim)
			if g.won and not marks.has("won"): marks.won = snappedf(g.time / float(Data.DAY), 0.1)
			# An hour with whoever is closest, and with somebody new, as a player who likes people would.
			if int(g.time) % Data.DAY == 10 * Data.HOUR and not g.event:
				var near: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return g.disciples.has(d) and Cast.has_past(d) and not Cast.of(g, d).end)
				near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Cast.trust(g, a) > Cast.trust(g, b))
				if near: for k: String in [Cast.of(g, near[0]).love, "walk"]: if Cast.spend(g, k, near[0]): break
			if g.gate and int(g.time) % 40 == 0:
				var line: Array = g.gate.people.duplicate()
				line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Admission.worth(a) > Admission.worth(b))
				if line: Admission.admit(g, line[0].id)
			if int(g.time) % (Data.DAY / 2) == 0: for h: Dictionary in g.me.hearts.duplicate(): for a: String in ["propose", "court", "gift", "walk"]: if Master.problem(g, h, a) == "": Master.act(g, h, a)
			if g.fair.kind and not g.fair.party and g.disciples.size() > 4 and Fairs.problem(g, g.fair.kind, g.fair.host) == "": g.fair.party = g.disciples.slice(1, 3).map(func(d: Dictionary) -> int: return d.id)
			if not marks.has(g.goal): marks[g.goal] = snappedf(g.time / float(Data.DAY), 0.1)
			if OS.has_environment("CROWD") and int(g.time) % 37 == 0:
				for d: Dictionary in g.disciples:
					_seen += 1
					var hour := Brain.hour(g)
					if hour >= 6 and hour < 22:
						var k: String = d.task.get("kind", "idle") + ("+" if not d.task.get("path", []).is_empty() else "")
						_spent[k] = _spent.get(k, 0) + 1
					if not d.task.get("path", []).is_empty(): _walked += 1
			if OS.has_environment("CROWD") and int(g.time) % (Data.DAY * 10) == 0:
				var all := Person.everyone(g)
				print("   walking %d%%, hungry %d, tired %d, hurt %d, furthest room %d" % [_walked * 100 / maxi(1, _seen), all.filter(func(d: Dictionary) -> bool: return d.food < 10).size(), all.filter(func(d: Dictionary) -> bool: return d.rest < 5).size(), all.filter(func(d: Dictionary) -> bool: return d.hp < Person.max_hp(d) * 0.6).size(), g.rooms.reduce(func(v: float, r: Dictionary) -> float: return maxf(v, Vector2(r.x, r.y).distance_to(Vector2(World.center(g)))), 0.0)])
				print("   unfinished %s, halls %s" % [g.rooms.filter(func(r: Dictionary) -> bool: return not r.done).map(func(r: Dictionary) -> String: return "%s %.2f" % [r.type, r.progress]), Halls.HALLS.keys().map(func(h: String) -> String: return "%s %d/%d" % [h, Halls.members(g, h).size(), Elders.plan(g, h).values().reduce(func(v: int, a: Array) -> int: return v + a.size(), 0)])])
				var kinds: Array = _spent.keys()
				kinds.sort_custom(func(a: String, b: String) -> bool: return _spent[a] > _spent[b])
				var sum: int = maxi(1, _spent.values().reduce(func(a: int, b: int) -> int: return a + b, 0))
				print("   hours: ", ", ".join(kinds.slice(0, 16).map(func(k: String) -> String: return "%s %d%%" % [k, _spent[k] * 100 / sum])))
				_spent = {}
				_walked = 0
				_seen = 0
				if g.burden.past: print("   burdens ", g.burden.past, " now ", g.burden.now.get("k", ""))
				print("day %d: %d people of %d beds, goal %d, mood %.0f, fame %d, fallen %d, rice %d meals %d wood %d stone %d spirit %d herbs %d, rooms %d, %.1f s" % [g.time / Data.DAY, all.size(), Events.beds(g), g.goal,
					all.reduce(func(v: float, d: Dictionary) -> float: return v + d.mood, 0.0) / maxi(1, all.size()), g.fame, g.fallen.size(), g.stock.rice, g.stock.meals, g.stock.wood, g.stock.stone, g.stock.spirit, g.stock.herbs, g.rooms.size(), (Time.get_ticks_msec() - start) / 1000.0])
			if OS.has_environment("LOG") and int(g.time) % (Data.DAY * 3) == 0: print("  rooms %s" % [g.rooms.map(func(r: Dictionary) -> String: return "%s@%d,%d%s%s" % [r.type, r.x, r.y, " " + r.mat, "" if r.done else " %.2f" % r.progress])]); print("d%d built=%d %s nodes=%d jobs=%s" % [g.time / Data.DAY, built, g.stock, g.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "crystal" and n.regrow <= g.time).size(), g.disciples.map(func(d: Dictionary) -> String: return "%s/%d/%s" % [Brain.describe(d), d.mood, d.focus])])
			if Roam.walking(g) and not g.event: Roam.wander(g)
			if int(g.time) % 40 == 0 and not Roam.here(g): built = _manage(g, built)
			if OS.has_environment("SHAPE") and int(g.time) % (Data.HOUR * 3) == 0 and not Roam.here(g) and not War.on(g): _shape(g)
			if int(g.time) % Data.DAY == 0: _suspect(g)
			if g.trib: _tribulation(g)
			while g.bout:
				Cup.act(g, "art" if g.bout.art and Cup.best_art(g) else "press")
				Cup.close(g)
		if OS.has_environment("ASKS"): print("DEEDS %d %s\n   days %s" % [g.deeds.done, g.deeds.boons, g.deeds.book.map(func(x: Array) -> String: return "%d:%s%d" % [x[2], x[0], x[1]])])
		if OS.has_environment("ASKS"): print("ASKS %s\nWEEKS %s" % [asks_, weeks])
		if OS.has_environment("LOG"):
			for l: Dictionary in g.log: print("  d%.1f %s" % [l.t / float(Data.DAY), l.text])
		var stages: Array = g.disciples.map(func(d: Dictionary) -> int: return d.stage)
		print("seed %d won=%s lost=%s day=%.0f goals=%s stages=%s fallen=%d raids=%d scars=%d trips=%d told=%d %s sects=%s stock=%s pills=%s  %dms" % [s, g.won, g.lost, g.time / float(Data.DAY), marks, stages, g.fallen.size(), g.raids, g.disciples.reduce(func(a: int, d: Dictionary) -> int: return a + d.scars.size(), 0), g.region.done, g.told.size(), _life(g), g.sects.values().map(func(s: Dictionary) -> int: return int(s.rel)), g.stock, g.pills, Time.get_ticks_msec() - start])
		for k: String in money: money[k] = snappedf(money[k], 0.1)
		print("  money %s wealth %s late %d halls %s" % [money, g.sects.values().map(func(x: Dictionary) -> int: return x.wealth), g.late, g.halls.values().map(func(x: Dictionary) -> int: return x.done)])
		money = {}
		print("  %s" % tally)
		if g.story.on:
			print("  scroll foe %s ending %s day %.0f chapter %d known %s late %s tried %s clues %d heart %d seal %d might %.0f fates %s acts %s beaten %d scenes %s" % [g.story.foe, g.story.ending, g.story.get("ended", 0) / float(Data.DAY), g.story.chapter, g.story.known, g.story.late, g.story.tried, g.story.clues.size(), g.story.heart, g.story.seal, g.story.foe_might, g.story.fates.map(func(c: Dictionary) -> String: return c.id), g.story.acts.map(func(a: Dictionary) -> String: return a.kind + ("*" if a.foiled else "")), g.story.beaten, g.story.seen])
		var ids: Array = g.told.keys()
		ids.sort_custom(func(a: String, b: String) -> bool: return g.told[a] > g.told[b])
		print("  tales %d, %d kinds: %s" % [g.told.values().reduce(func(a: int, b: int) -> int: return a + b, 0), ids.size(), ", ".join(ids.map(func(k: String) -> String: return "%s %d" % [k, g.told[k]]))])
		print("  pasts told %s, ended %s, lives %d" % [g.cast.told.keys(), Person.everyone(g).map(func(d: Dictionary) -> String: return d.get("inner", {}).get("end", "")).filter(func(x: String) -> bool: return x != ""), g.cast.book.size()])
		print("  fairs %d fame %d name %d hearts %s kids %d mine %d risen %d decree %s cup %s people %d power %s" % [g.fairs, g.fame, Fairs.name_of(g), g.me.hearts.map(func(h: Dictionary) -> Array: return [h.state, int(h.bond)]), g.children.size(), g.disciples.filter(func(d: Dictionary) -> bool: return d.get("mine", false)).size(), g.risen, g.decree, g.cup, g.disciples.size(), g.sects.values().map(func(x: Dictionary) -> int: return x.power)])
		print("  worked: recipes %d pills %d cores %s star %d flames %d marked %d sick %d simples %d" % [g.book.size(), g.elixirs.size(), g.cores, g.star, g.flames.size(), g.struck, g.disciples.filter(func(d: Dictionary) -> bool: return d.get("toxin", 0.0) > 65).size(), g.simples.values().reduce(func(a: int, b: int) -> int: return a + b, 0)])
		print("  charts found %d now %s known %s scraps %d jade %d sand %d tries %s missing %s" % [g.charts.found, g.charts.now, g.charts.known.map(func(c: Dictionary) -> String: return "%s%d%s" % [c.kind, Charts.tier(c), "*" if c.drawn else ""]), g.charts.scraps, g.charts.jade, g.charts.sand, g.charts.tries, g.charts.known.filter(func(c: Dictionary) -> bool: return not c.drawn).map(func(c: Dictionary) -> String: return "%s[%s]" % [Charts.lay_problem(g, c), ",".join(Charts.wants(g, c).filter(func(x: Array) -> bool: return x[1] > x[2]).map(func(x: Array) -> String: return x[0]))])])
		print("  aegis held %d pillars %d power %.2f cases %d order %d past %s" % [g.aegis.held, g.aegis.pillars.size(), g.aegis.power, g.justice.n, g.justice.order, g.justice.past.map(func(p: Dictionary) -> String: return p.kind + ":" + p.how + ("!" if p.wrong else ""))])
		print("  beasts %s eggs %d changed %d walked %d flags %d down %d lit %s met %d" % [Beasts.all(g).map(func(b: Dictionary) -> String: return "%s%d%s%s" % [b.kind, b.tier, "/" + b.form if b.form else "", "*" if b.pact else ""]), g.eggs.size(), g.changed, g.walked, g.flags.size(), Flags.broken(g).size(), Flags.figures(g).map(func(x: Dictionary) -> Array: return [x.kind, snappedf(x.power, 0.01), g.sects.keys().map(func(id: String) -> float: return snappedf(Flags.known(g, id), 0.1))]), g.met.size()])
		print("  deep cores %s marks %s body %s laws %d pages %d charms %d treasures %s" % [g.disciples.filter(func(d: Dictionary) -> bool: return d.core != "").map(func(d: Dictionary) -> int: return Golden.number(d.core)), g.disciples.map(func(d: Dictionary) -> int: return d.tree.size()), g.disciples.map(func(d: Dictionary) -> int: return Flesh.ranks(d)), g.laws.size(), g.pages, g.fu.good, g.disciples.filter(func(d: Dictionary) -> bool: return not Fabao.of(d).is_empty()).map(func(d: Dictionary) -> int: return Fabao.of(d).fab.lv)])
		print("  dark judged %d fallen %d book %s creed %s walkers %s veil %s" % [g.dark.judged, g.dark.fallen, g.dark.book, g.creed, Demonic.walkers(g).map(func(d: Dictionary) -> int: return d.fell.depth), g.sects.get("veil", {}).get("rel", "-")])
		print("  after tablets %s reborn %d whole %d jars %d bodies %d husks %d freed %d taken %d folk %d peace %.2f" % [g.tablets.map(func(x: Dictionary) -> String: return x.state), g.reborn, g.whole, g.jars.size(), g.husk.bodies, g.husk.n, g.husk.freed, g.husk.taken, g.folk, Souls.steady(g)])
		var folk := Person.everyone(g)
		print("  new year %s ill %s plans done %d now %s learnt %d scares %d" % [g.year.seen.right(60), folk.filter(func(d: Dictionary) -> bool: return not d.ill.is_empty()).size(), folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.plans_done, 0), folk.map(func(d: Dictionary) -> String: return d.plan.get("kind", "-")), folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.learnt.size(), 0), folk.reduce(func(v: int, d: Dictionary) -> int: return v + d.scare.size(), 0)])
		print("  new casts %d spells %s cell %s in %d faith %s quests %d/%d joint %d/%d" % [g.casts, g.disciples.map(func(d: Dictionary) -> int: return d.spells.size()), g.held, g.cell.size(), [Faith.villages(g).map(func(x: Dictionary) -> int: return int(x.faith)), g.faith.answered, g.faith.missed, g.faith.miracles], g.quest.done, g.quest.missed, struck[0], struck[1]])
		print("  new roads met %d, tides due day %d, hurt %d" % [g.afoot.met, int(g.afoot.tide / Data.DAY), g.region.sites.filter(func(x: Dictionary) -> bool: return x.has("hurt")).size()])
		print("  new walks %d towns %d hermits %s hands %d mood %d made %s raised %d places %d" % [g.walks, g.towns.size(), g.hermits.map(func(h: Dictionary) -> int: return h.trust), g.outer.n, g.outer.mood, g.outer.made, g.outer.raised, g.lands.size()])
		print("  realms %d deepest %s treasures %s freed %d seeds %d walked %d" % [g.realms, g.depths.best, g.depths.keeps, g.depths.freed, g.seeds, g.disciples.reduce(func(n: int, d: Dictionary) -> int: return n + d.get("deeds", {}).get("realm", 0), 0)])
		print("  taught lessons %d lines %s deep %d rifts %s people %d of %d" % [g.lecture.held, Lineage.alive(g).map(func(l: Dictionary) -> String: return "%s:%d%s h%d" % [l.word, Lineage.members(g, l.id).size(), "/" + l.peak.bent + str(int(l.peak.content)) if l.peak else "", l.honour]), folk.reduce(func(n: int, d: Dictionary) -> int: return maxi(n, d.gen), 0), g.lineage.rift.values().map(func(v: float) -> int: return int(v)), folk.filter(func(d: Dictionary) -> bool: return d.master != -1).size(), folk.size()])
		print("  anchors found %d, rebuilt %s, set %s, goods %d, ring %d" % [g.anchors.found, g.rooms.filter(func(r: Dictionary) -> bool: return r.has("spec")).map(func(r: Dictionary) -> String: return "%s%d" % [r.spec.key, r.spec.tier]), g.rooms.filter(func(r: Dictionary) -> bool: return r.has("anchor")).map(func(r: Dictionary) -> String: return "%s:%s" % [r.type, r.anchor.legend]), Essence.goods(g).size(), g.anchors.ring])
		print("  oath %s held %s kept %d broken %d duels %d bowed %d beasts %d folk %d" % [g.oath.kind, g.oath.held.map(func(t: Dictionary) -> String: return "%s:%d%s" % [t.id, int(t.zeal), "*" if Tenets.seated(g, t.id) else ""]), g.oath.kept, g.oath.broken, g.oath.duels, g.oath.bowed, g.den.size(), g.disciples.filter(func(d: Dictionary) -> bool: return Spirits.folk(d) != "").size()])
		print("  sky seen %d moved %d failed %d; upper visits %d jade %d heaven %d gifts %s throne %s stayed %d folk %s" % [g.stars.seen, g.stars.turned, g.stars.failed, g.upper.visits, g.upper.jade, g.upper.heaven, g.upper.gifts.keys(), g.upper.throne, g.upper.stayed, g.upper.folk.map(func(f: Dictionary) -> int: return int(f.trust))])
		print("  wide chair %d votes %d marks %d blame %d veins %s small %d league %s throne %s %d mandate %d falls %d hosted %d caught %d" % [g.concord.chairs, g.concord.votes, g.concord.marks, g.concord.blame, g.concord.veins.keys().map(func(id: int) -> String: return "%s:%.1f" % [Region.site(g, id).owner, Concord.part(g, id)]), Concord.serving(g).size(), Concord.league_of(g, "us").get("of", []), g.throne.temper, g.throne.favour, g.throne.mandate, g.throne.falls, g.envoys.hosted, g.envoys.caught])
		print("  mights most %d %s casts %d joins %d turns %d" % [Might.most(g), Might.holders(g).map(func(d: Dictionary) -> String: return "%s:st%d:n%d:day%d:%d%%" % [d.might.k, d.stage, d.might.n, int(d.might.at / Data.DAY) + 1, int(d.might.charge)]), g.might.casts, Person.everyone(g).reduce(func(n: int, d: Dictionary) -> int: return n + d.get("joins", 0), 0), Person.everyone(g).reduce(func(n: int, d: Dictionary) -> int: return n + d.turns.size(), 0)])
		if Below.on(g): print("  town %s: state %d, %d houses %s, glad %.0f, needs %s, rent %.1f against %.1f, dead %d, chance %d, room %d, gate %s, goal %d, wars %d, known %d" % [g.below.name, g.below.state, Below.homes(g).size(), Below.homes(g).map(func(x: Dictionary) -> String: return "ash" if x.ash else str(x.tier)), Below.glad(g), g.below.need.values(), Below.rent(g), Below.upkeep(g), g.below.dead.size(), Below.chance(g), Below.room_left(g), not Roads.of(g).get("gate", {}).is_empty(), g.goal, g.wars.size(), g.folks.homes.filter(func(o: Dictionary) -> bool: return Hearth.town(g, o).known and o.regard >= 0).size()])
		print("  dawns %d gifts %s treasures %s" % [g.dawns, g.disciples.map(func(d: Dictionary) -> Array: return d.traits.filter(func(x: String) -> bool: return x in Data.TRAITS.keys().slice(Data.BORN))).filter(func(a: Array) -> bool: return a.size() > 0), g.treasures.list.keys().filter(func(id: String) -> bool: return g.treasures.list[id].at != "unheard").map(func(id: String) -> String: return "%s:%s%s" % [id, g.treasures.list[id].at, " " + str(g.treasures.list[id].log.map(func(l: Array) -> String: return "d%d %s" % [l[0] / Data.DAY, l[1]])) if OS.has_environment("LORE") else ""])])
		if Bygone.on(g): print("  life %s: %s signs %s dug %s done %s faces %s reborn %d" % [g.bygone.life, "stood" if g.bygone.will.stood else "fell", g.bygone.signs, g.bygone.dug, g.bygone.done, g.tablets.filter(func(t: Dictionary) -> bool: return t.has("before")).map(func(t: Dictionary) -> String: return t.state), g.reborn])
		print("  form %s now %s; %s" % [g.stature.book, Stature.next_text(g), Stature.asks(g).map(func(a: Dictionary) -> String: return "%s %d/%d%s" % [a.k, a.have, a.n, "*" if a.met else ""])])
		if OS.has_environment("KEEP"): SaveGame.store(g, OS.get_environment("KEEP"))
		if on:
			t.ok(not g.lost, "seed %d lasts" % s)
			continue
		t.ok(g.won, "seed %d reaches Golden Core" % s)
		if g.story.on: t.ok(g.story.ending != "", "seed %d comes to the end of the scroll" % s)
		for d: Dictionary in g.disciples:
			t.ok(is_finite(d.hp) and is_finite(d.mood) and is_finite(d.qi), "numbers stay finite")
		for res: String in g.stock: t.ok(g.stock[res] >= 0, "stock %s not negative" % res)

## Hands for the outer court, and a walk in the world every fifteen days.
## The town gets a well before anything else, and a house in it only when we can spare the beams.
func _town(g: Dictionary) -> void:
	if not Below.here(g): return
	for k: String in BelowLore.NEEDS:
		if Below.enough(g, k) == 1 or Below.need_problem(g, k): continue
		var cost := Below.need_cost(g, k)
		if cost.keys().all(func(res: String) -> bool: return g.stock[res] >= cost[res] * (1.0 if k == "well" else 2.0)): Below.provide(g, k)
		return
	if Below.room_left(g) < 2 and g.below.fields.size() < Below.FIELDS:
		var s := Below.suggest(g)
		if s.has_area(): Below.mark(g, s)

func _walk(g: Dictionary) -> void:
	_town(g)
	if Outer.open(g):
		if g.stock.spirit > 12: Outer.call_for(g)
		if g.outer.head < 0 and g.disciples: g.outer.head = g.disciples.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Outer.gift(a) > Outer.gift(b) else b).id
	for m: Dictionary in Afoot.all_seen(g) if not OS.has_environment("ALONE") else []:
		var who: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "").slice(0, 2)
		var how: String = Afoot.ways(g, m)[0]
		if g.disciples.size() < 6 or who.size() < 2 or g.next_raid - g.time < 1.5 * Data.DAY or Afoot.odds(g, who, m, how) < 60 or Afoot.danger(g, m, how) == 0: continue
		if Afoot.send(g, who.map(func(d: Dictionary) -> int: return d.id), m.id, how): break
	for s: Dictionary in g.region.sites: if s.owner == "us" and Afoot.hurt(g, s) and g.stock.rice > 60: Afoot.aid(g, s)
	if OS.has_environment("STAY") or Roam.on(g) or g.goal < 5 or g.disciples.size() < 5 or g.next_raid - g.time < 5 * Data.DAY or g.time < g.get("bot_walk", 0): return
	var them: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "").slice(0, mini(3, g.disciples.size() - 3))
	var to: Array = Lands.roads(g, -1).filter(func(id: int) -> bool: return id >= 0)
	if them.is_empty() or g.stock.rice < 40: return
	if Roam.set_out(g, them.map(func(d: Dictionary) -> int: return d.id), to[int(g.time / Data.DAY) % to.size()], 4, mini(10, int(g.stock.spirit / 3))): g.bot_walk = g.time + 15 * Data.DAY

## Marks, bodies, cores, talismans and treasures, as someone would who looks in now and then.
func _deep(g: Dictionary) -> void:
	for d: Dictionary in g.disciples:
		var k := Laws.fancy(d) if d.law else ""
		if k: Laws.set_mark(g, d, k)
		if Flesh.suits(d) and not d.flesh.on and g.goal >= 7: Flesh.turn(d, true)
		if Flesh.ripe(d) and g.stock.herbs > 20:
			var p := Flesh.fancy(g, d)
			if p: Flesh.temper(g, d, p)
		if Golden.near(d):
			for el: String in Data.ELS: if Golden.take(g, d, el): break
			if d.qi > Cultivation.need(d) * 0.7 and not d.prep.shut and g.next_raid - g.time > Data.DAY: Golden.shut(d, true)
			if Trib.ready(g, d): d.waits = d.get("waits", 0) + 1
	if Laws.lost(g) and g.pages >= Laws.PAGES: Laws.restore(g, Laws.lost(g)[0])
	if Talisman.open(g):
		for k: String in Talisman.known(g):
			if Talisman.count(g, k) < 3 and Talisman.problem(g, k) == "" and g.stock.spirit > 15: Talisman.draw(g, k, Talisman.KINDS[k].strokes.map(func(s: Array) -> PackedVector2Array: return _hand(Talisman.line(s))))
			if Talisman.KINDS[k].use == "sect" and Talisman.use_problem(g, k) == "": Talisman.use(g, k)
		for d: Dictionary in g.disciples: if d.demon > 50 and Talisman.use_problem(g, "calm", d.id) == "": Talisman.use(g, "calm", d.id)
	if g.refine:
		if g.refine.offer: Fabao.choose(g, g.refine.offer[0])
	elif Fabao.open(g) and g.stock.spirit > 25:
		var all := Fabao.things(g)
		if all and Fabao.makers(g) and g.vault.filter(func(it: Dictionary) -> bool: return Fabao.is_one(it)).size() < 2: Fabao.begin(g, all[g.time % all.size()].key, Fabao.makers(g)[0].id)
	for d: Dictionary in g.disciples:
		var it := Fabao.of(d)
		if it and it.fab.offer: Fabao.etch(g, d, it, it.fab.offer[0])

## The dead, the reborn, and whoever is wearing the wrong face.
func _after(g: Dictionary) -> void:
	if g.stock.herbs > 25: Souls.offer_all(g)
	for t: Dictionary in Souls.sought(g):
		if t.life.promise or t.life.site in t.life.tried or t.life.signs.size() < 2 or g.region.trips.any(func(x: Dictionary) -> bool: return x.aim == "seek"): continue
		for d: Dictionary in g.disciples:
			if d.job.is_empty() and Region.send(g, [d.id], Souls.left(g, t)[0].id, "seek"): break
	for j: Dictionary in g.jars.duplicate():
		if g.stock.herbs > 45 and g.stock.spirit > 30: Husk.grow_body(g, j.id)
		elif j.power < 40 and g.stock.spirit > 12: Husk.feed(g, j.id)
	if Husk.astir(g):
		var names := Husk.suspects(g)
		if g.husk.sure >= 0: Husk.confront(g, g.husk.sure)
		elif names.size() == 1: Husk.confront(g, names[0].id)
		elif names and Person.find(g, names[0].id):
			Husk.ask(g, names[0].id)
			if g.husk.clues.size() > 1 and g.stock.spirit > 15: Husk.mirror(g, names[0].id)
	for d: Dictionary in Husk.guests(g): if not d.seized.allowed and g.time - d.seized.tried >= Data.DAY: Husk.confront(g, d.id)

## A finger that trembles a little.
func _hand(l: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in l.size(): out.append(l[i] + Vector2(sin(i * 1.7), cos(i * 2.3)) * 0.02)
	return out

## Swears to whatever is most like us, and builds what it asks for.
func _oath(g: Dictionary) -> void:
	if g.oath.offer and Tenets.room(g):
		var done := Tenets.deeds(g)
		for o: Array in g.oath.offer.duplicate().filter(func(x: Array) -> bool: return Tenets.swear_problem(g, x[0]) == ""):
			if g.oath.offer.all(func(x: Array) -> bool: return Tenets.lean(g, x[0], done)[0] <= Tenets.lean(g, o[0], done)[0]):
				Tenets.swear(g, o[0])
				return
	for t: Dictionary in g.oath.held:
		var type: String = Tenets.LIST[t.id].seat
		if not Tenets.seated(g, t.id) and g.goal >= 3 and Goals.unlocked(g, type) and not g.rooms.any(func(r: Dictionary) -> bool: return not r.done or r.type == type):
			var spot := _best(g, type)
			if spot: Sim.build(g, type, spot.mat, spot.x, spot.y)

## Makes friends of small sects, asks for half of what others hold, and keeps an eye on the last date.
func _wide(g: Dictionary) -> void:
	if not Concord.open(g): return
	if g.concord.doom and Concord.kneel(g): return
	if g.goal >= 10 and not g.rooms.any(func(r: Dictionary) -> bool: return r.type == "altar"): return  # the altar comes first
	for k: String in Concord.SMALL:
		if Concord.take(g, k): return
		if g.concord.small[k].lord == "" and g.stock.spirit > 25 and Concord.serving(g).size() < Concord.most(g) and Concord.gift(g, k): return
	for id: int in g.concord.veins: if g.stock.spirit > 40 and Concord.part(g, id) == 0 and Concord.share_odds(g, id) > 40: Concord.ask_share(g, id)
	if not Concord.found(g): for l: Dictionary in g.concord.leagues: if Concord.join(g, l): return

## Reads what each side costs and what it brings, and looks into the stores before it answers.
static func weigh(g: Dictionary) -> int:
	var all := Tales.options(g.event)
	var v := Tales.view(g)
	var best: int = v.options.size() - 1
	var top := -INF
	for i: int in v.options.size():
		if not v.options[i][2] or i >= all.size(): continue
		var o: Dictionary = all[i]
		var worth := _worth(g, o)
		if o.has("chance"):
			var p := Tales.percent(g, g.event, o) / 100.0
			worth += p * _worth(g, o.win) + (1 - p) * _worth(g, o.fail)
		if worth > top:
			top = worth
			best = i
	return best

static func _worth(g: Dictionary, o: Dictionary) -> float:
	var v := 0.0
	var k := Karma.scale(g)
	var folk: int = Person.everyone(g).size()
	for res: String in o.get("gain", {}):
		var n: float = o.gain[res]
		v += n / k * {"spirit": 1.6, "herbs": 1.0, "rice": 0.9, "meals": 1.1, "wood": 0.35, "stone": 0.4}.get(res, 0.7)
		if n < 0 and res in ["rice", "meals"] and g.stock.rice + g.stock.meals + n < folk * 2: v -= 25
	for y: Array in o.get("yoke", []): v += (y[1] - 1) * {"raid": -45.0, "qi": 30.0, "work": 28.0, "grow": 16.0}[y[0]] * minf(1.5, y[2] / 7.0)
	for x: Array in [["recruit", 26], ["gone", -30], ["betray", -40], ["depart", -16], ["wreck", -20], ["raid", -20], ["storm", -10], ["item", 9], ["leap", 14], ["then", -3]]: if o.has(x[0]): v += x[1]
	v += o.get("loyal", 0) + o.get("loyal1", 0) * 0.25 + o.get("mood", ["", 0])[1] * 0.6 + o.get("mine", ["", 0])[1] * 0.2 + o.get("virtue", 0) * 0.3 + o.get("fame", 0) * 0.8
	v += o.get("insight", 0) + o.get("learn", 0) * 0.3 + o.get("qi", 0) * 0.3 + o.get("delay", 0) * 2 + o.get("rel", 0) * 0.3
	v -= o.get("hurt", 0) * (0.3 if g.raid_warned else 0.15) + o.get("demon", 0) * 0.2 + (12 if o.has("scar") else 0)
	return v

## Votes for what helps us, and stands up when it can.
func _vote(g: Dictionary) -> int:
	var e: Dictionary = g.event
	var n: int = Concord.view(g).options.size()
	if e.what == "doom": return 0 if g.stock.spirit >= Concord.ransom(g) else 1
	if e.what != "meet":
		var want := int(g.time / Data.HOUR) % n
		return want if Concord.view(g).options[want][2] else n - 1
	if e.step == "end": return 0
	if e.step == "side":
		var m: Dictionary = e.list[e.at]
		if m.k == "chair" and m.a != "us": return 1 if Concord.stand_problem(g) == "" else 0
		return 1 if m.k == "blame" or m.k == "vein" and Region.site(g, m.vein).owner == "us" else 0
	var c := Concord.count(g)
	if (c[0] > c[1]) == (e.side > 0): return n - 1
	return 0 if Concord.view(g).options[0][2] else n - 1

## Pushes bad signs away, calls good ones down, and goes through the gate with the strongest.
func _sky(g: Dictionary) -> void:
	for x: Dictionary in g.stars.list.duplicate():
		if g.stock.spirit < 30 or Stars.problem(g, x): continue
		var ways := Stars.ways(x)
		var way: String = ways[int(g.time / Data.DAY) % ways.size()]
		if Stars.odds(g, way) > 45: Stars.turn(g, x.id, way)
	if g.next_raid - g.time < 5 * Data.DAY or g.disciples.size() < 6: return
	var them := Upper.able(g)
	them.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	Upper.set_out(g, them.slice(0, 4).map(func(d: Dictionary) -> int: return d.id), 5, mini(10, int(g.stock.spirit / 4)))

func _manage(g: Dictionary, built: int) -> int:
	_sky(g)
	_oath(g)
	_wide(g)
	if built < PLAN.size() and not g.rooms.any(func(r: Dictionary) -> bool: return not r.done):
		var type: String = PLAN[built]
		if type == "great" and Court.hall(g): return built + 1  # a sect has only one, and a belief may have asked for it sooner
		if type == "altar": g.targets.spirit = 30
		var spot := _best(g, type) if Goals.unlocked(g, type) else {}
		if spot and Sim.build(g, type, spot.mat, spot.x, spot.y): built += 1
	# A growing sect needs beds, rice and pots, in that order.
	if g.goal >= 5 and not OS.has_environment("SMALL") and g.rooms.filter(func(r: Dictionary) -> bool: return not r.done).size() < 2 and not g.rooms.any(func(r: Dictionary) -> bool: return not r.done and r.type in ["field", "kitchen", "long", "hall", "dorm"]):
		var folk: int = Person.everyone(g).size()
		var count := func(t: String) -> int: return g.rooms.filter(func(r: Dictionary) -> bool: return r.type == t).size()
		var need := ""
		if count.call("field") * 8 < folk: need = "field"
		elif count.call("kitchen") * 18 < folk: need = "kitchen"
		elif Admission.free_beds(g) < 4: need = "long"
		elif (count.call("hall") + count.call("frost") + count.call("kiln")) * 12 < folk: need = "hall"
		if need:
			var spot := _best(g, need)
			if spot: Sim.build(g, need, spot.mat, spot.x, spot.y)
			elif need == "long" and Admission.free_beds(g) < 2:
				spot = _best(g, "dorm")
				if spot: Sim.build(g, "dorm", spot.mat, spot.x, spot.y)
	if not OS.has_environment("PLAIN") and not g.rooms.any(Works.wanted):
		var line: Array = g.rooms.filter(func(r: Dictionary) -> bool: return r.type == "great") + g.rooms.filter(func(r: Dictionary) -> bool: return r.type != "great")
		for r: Dictionary in line:
			if Works.problem(g, r) == "" and g.stock.spirit > Works.cost(r, Works.grade(r) + 1).spirit + 25 and Works.begin(g, r.id): break
	# A court now and then, round what stands or on open ground, and whatever belongs there moves in.
	if g.goal > 8 and g.time % (3 * Data.DAY) < Data.HOUR * 4 and g.courts.size() < 4 and not OS.has_environment("PLAIN"):
		var kind: String = Precinct.KINDS.keys()[(g.courts.size() * 2 + int(g.seed)) % 6]
		var s := Precinct.propose(g, kind)
		if not s.has_area(): s = Precinct.site(g)
		if s.has_area() and Sim.can_afford(g, Precinct.cost(g, s)) and g.stock.stone > 80:
			var c := Precinct.make(g, kind, s)
			if c: c.moving = true
	for c: Dictionary in g.courts:
		if not Precinct.closed(g, c): Precinct.mend(g, c)
		if g.stock.spirit > 60 and g.stock.stone > 150 and g.stock.wood > 100: Precinct.rise(g, c)
	if Lineage.grade(g) and not g.lecture.auto: g.lecture.merge({"auto": true, "topic": "art"}, true)
	if g.anchors.offer and g.stock.spirit > g.anchors.offer.price * 2: Essence.buy(g)
	for it: Dictionary in g.vault.duplicate():
		if not it.has("legend"): continue
		var spots: Array = g.rooms.filter(func(r: Dictionary) -> bool: return not r.has("anchor") and Essence.problem(g, r, it) == "")
		if spots: Essence.place(g, spots.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if Essence.would(g, b, it) > Essence.would(g, a, it) else a), it.id)
	for el: String in Data.ELS: if g.cores.get(el, 0) >= 5: Essence.press(g, el)
	for it: Dictionary in Essence.goods(g):
		if Essence.same(g, it).size() > 5: Essence.fuse(g, it.id)
		elif Essence.goods(g, it.essence).size() > 2 and Essence.goods(g, Data.GENERATES[it.essence]).size() == 0 and g.stock.spirit > 30: Essence.turn(g, it.id)
	for r: Dictionary in g.rooms:
		for k: String in Refit.LIST:
			var t := Refit.reach(g, k)
			if Refit.LIST[k].type == r.type and t >= 0 and (not r.has("spec") or r.spec.key == k) and g.stock.spirit > Refit.fee(k, t) + 20: Refit.begin(g, r.id, k, t)
	for l: Dictionary in Lineage.peaks(g): if l.peak.wish: Lineage.grant(g, l)
	for d: Dictionary in g.disciples:
		if d.stage > 3 or not Lineage.may_ask(g, d): continue
		var o := Lineage.fitting(g, d)
		if o: Lineage.ask(g, o.id, d)
	if Court.problem(g) == "":
		var bad := Court.quarrels(g)
		if not g.court.rule: Court.begin(g, "rule", -1, -1, "table")
		elif bad: Court.begin(g, "settle", bad[0][0].id, bad[0][1].id)
		else: Court.begin(g, "talk")
	g.orders.merge({"qi": 2, "heal": 2, "foundation": 1 if g.goal >= 7 else 0, "thunder": 1 if g.goal >= 10 else 0, "calm": 1 if g.goal >= 9 else 0}, true)
	g.smith.fine = 1 if g.stock.spirit > 30 else 0
	if Cup.open(g) and g.cup.who < 0 and g.disciples:
		var top: Dictionary = g.disciples.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Person.might(a) > Person.might(b) else b)
		g.cup.who = top.id
	for d: Dictionary in g.disciples.duplicate(): if Endless.may_ascend(d) and g.disciples.size() > 3: Endless.ascend(g, d)
	for d: Dictionary in g.disciples:
		if OS.has_environment("NEGLECT"): break
		if Lives.may_rise(g, d): Lives.promote(g, d)
		if Lives.can_say(g, d, "praise") and d.loyal < 60: Lives.tell(g, d, "praise")
	for it: Dictionary in g.vault.duplicate():
		if Essence.is_one(it): continue
		for d: Dictionary in g.disciples:
			if Items.better(d, it):
				Items.give(g, d, it)
				break
	_dark(g)
	_deep(g)
	_after(g)
	_wild(g)
	_powers(g)
	_economy(g)
	_house(g)
	_walk(g)
	if g.goal >= 12 and g.board.size() < 3 and g.stock.spirit > 15: Board.post(g, Board.make(g, Board.BOSS, "gather", "stone", 10, 2))
	for s: Dictionary in g.region.sites:
		if s.threat and s.owner == "us":
			var best: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "")
			best.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
			if g.disciples.size() > 3: Region.send(g, best.slice(0, 2).map(func(d: Dictionary) -> int: return d.id), s.id, "hold")
		if g.goal >= 9 and not Region.claim_problem(g, s): Region.claim(g, s)
	var star := {}
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		if star.is_empty() or d.stage * 10000 + d.qi > star.stage * 10000 + star.qi: star = d
	for i in g.disciples.size():
		var d: Dictionary = g.disciples[i]
		var want: String = "cultivate" if d == star and g.goal >= 4 else (["labor", "alchemy", "guard", "balanced"][(i - int(i > g.disciples.find(star))) % 4] if g.goal >= 4 else "balanced")
		if d.focus != want: Person.set_focus(d, want)
		if not d.law:
			var best := "greenwood"
			for l: String in Data.LAWS:
				if not Data.LAWS[l].has("lost") and d.roots[Data.LAWS[l].el] > d.roots[Data.LAWS[best].el]: best = l
			Cultivation.choose_law(g, d, best)
		if Cultivation.can_break(d) and Cultivation.odds(g, d, g.pills.foundation > 0).chance >= 60: Cultivation.attempt(g, d, true)
		if Trib.ready(g, d) and d.hp >= Person.max_hp(d) * 0.95 and (d.stage != 6 or Golden.number(Golden.forecast(g, d, true)[0]) <= 5 or d.get("waits", 0) > 40):
			Trib.start(g, d, true)
			break
	var hosts: Array = Sects.ALL.keys()
	for id: String in hosts:
		for what: String in ["ally", "pact"]: Sects.act(g, id, what)
	if g.stock.spirit > 40: Sects.act(g, "reed", "gift")
	_host(g)
	_wage(g)
	_fires(g)
	if Furnace.lit(g): return built
	if Realm.open(g) and g.disciples.size() >= 4 and g.next_raid - g.time > 1.2 * Data.DAY:
		var best: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "")
		best.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
		Realm.send(g, best.slice(0, mini(4, g.disciples.size() - 2)).map(func(d: Dictionary) -> int: return d.id))
	if Region.open(g) and g.region.trips.is_empty() and g.disciples.size() >= 4 and g.next_raid - g.time > 2 * Data.DAY:
		var fit: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d != star and Region.can_go(d) == "").slice(0, 2)
		var goal := {}
		for s: Dictionary in g.region.sites:
			if fit and Region.problem(g, fit.map(func(d: Dictionary) -> int: return d.id), s) == "" and (goal.is_empty() or Region.odds(g, fit, s) > Region.odds(g, fit, goal)): goal = s
		for id: String in Relics.with(g, "rumour"):
			var stop := Region.site(g, Relics.next_stop(Relics.entry(g, id)))
			if fit and Region.problem(g, fit.map(func(d: Dictionary) -> int: return d.id), stop) == "" and Region.odds(g, fit, stop) >= 45: goal = stop
		var ids := fit.map(func(d: Dictionary) -> int: return d.id)
		for a: Dictionary in g.region.nine.affairs:
			var spot := Region.site(g, a.site)
			if fit and g.time + Region.hours(spot) * Data.HOUR < a.until and Region.problem(g, ids, spot, "affair") == "" and Region.odds(g, fit, spot, "affair") >= 55:
				Region.send(g, ids, spot.id, "affair")
				goal = {}
				break
		if Bygone.on(g) and Region.site(g, g.bygone.site).known and Bygone.here(g, g.bygone.site) and fit and Region.odds(g, fit, Region.site(g, g.bygone.site)) >= 50: goal = Region.site(g, g.bygone.site)
		if goal: Region.send(g, fit.map(func(d: Dictionary) -> int: return d.id), goal.id)
	return built

## Watches whoever the signs point at, asks around by day, and accuses once there is only one name left.
func _dark(g: Dictionary) -> void:
	if OS.has_environment("CREED") and g.creed == "" and Demonic.creed_problem(g) == "": Demonic.turn(g)
	if g.creed: for d: Dictionary in g.disciples.duplicate(): if Demonic.teach_problem(g, d) == "": Demonic.show_way(g, d)
	if not Demonic.astir(g): return
	var names := Demonic.suspects(g)
	if g.dark.sure >= 0: Demonic.confront(g, g.dark.sure)
	elif names.size() == 1: Demonic.confront(g, names[0].id)
	elif names and Person.find(g, names[0].id):
		Demonic.ask(g, names[0].id)
		var by := Demonic.watcher(g, names[0].id)
		if by and g.dark.watch.is_empty(): Demonic.watch(g, names[0].id, by.id)

## An army once a sect is large enough, and the week below somebody's wall, on either side of it.
func _host(g: Dictionary) -> void:
	var c := Campaign.now(g)
	if Campaign.theirs(g): for k: String in Campaign.RAID: Campaign.answer(g, k)
	if Campaign.camped(g) and not War.on(g) and c.teams:
		if Campaign.hungry(g) < 2: Campaign.act(g, "food")
		var who: Array = Campaign.trip(g).party
		var well: float = who.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / maxf(1, who.size())
		if well > 0.7 and c.seen.size() > 1 and not c.busy: Campaign.act(g, "storm" if int(g.time / Data.DAY) % 2 else "dark")
		for k: String in ["scout", "spring", "road", "tower"]: Campaign.act(g, k, c.teams[int(g.time) / 40 % c.teams.size()].id)
	if c or g.disciples.size() < 24 or g.raid_warned or g.next_raid - g.time < 3 * Data.DAY or OS.has_environment("PEACE"): return
	for id: String in g.sects:
		if War.cause(g, id) == "" and War.foe(g) != id or Campaign.barred(g, id): continue
		Campaign.levy(g, g.disciples.size() / 2)
		if Campaign.balance(g, War.party(g, Campaign.going(g)), {"foe": id}) > 0.7 and Campaign.march(g, id): return

## War when there is a reason for it and it looks winnable, never the day before a raid.
func _wage(g: Dictionary) -> void:
	for id: String in g.sects:
		if War.captives(g, id) and g.stock.spirit > War.ransom(g, War.captives(g, id)) + 10: War.buy_back(g, id)
	if g.goal < 9 or g.disciples.size() < 7 or g.next_raid - g.time < 2.5 * Data.DAY or OS.has_environment("PEACE"): return
	var best: Array = g.disciples.filter(func(d: Dictionary) -> bool: return Region.can_go(d) == "" and d.stage < 6)
	best.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Person.might(a) > Person.might(b))
	best = best.slice(0, 5)
	for id: String in g.sects:
		if War.cause(g, id) == "" and War.foe(g) != id or best.size() < 4 or War.balance(g, best, id) < 0.85: continue
		if War.march(g, best.map(func(d: Dictionary) -> int: return d.id), id): return

## An heir in good time, and a daughter house once there are people to spare.
func _house(g: Dictionary) -> void:
	if g.me.heir < 0 and Heir.years_left(g) <= 6: for d: Dictionary in Heir.candidates(g): if Heir.problem(g, d) == "" and g.me.heir < 0: Heir.ask(g, d)
	if Heir.sky_problem(g) == "" and Heir.years_left(g) < 10: Heir.succeed(g, "sky")
	if Peak.problem(g) == "" and g.disciples.size() >= 10:
		var go: Array = Peak.heads(g).slice(0, 1) + g.disciples.filter(func(d: Dictionary) -> bool: return d.rank < 2 and Peak.may_go(d)).slice(0, 2)
		Peak.found(g, Peak.sites(g)[0].id, go.map(func(d: Dictionary) -> int: return d.id), Peak.LEANS.keys()[int(g.time) / 7 % 4])
	if g.peak: for a: String in ["letter", "cart"]: if g.peak.bond < 75 and int(g.time / Data.DAY) % 3 == 0: Peak.act(g, a)

## Posts for about half the sect, paid what people ask, as long as the chest can bear it.
func _economy(g: Dictionary) -> void:
	if OS.has_environment("NOHALLS"): g.standing.halls = false
	if not Halls.open(g) or OS.has_environment("NOWAGES"): return
	var room: int = g.disciples.size() / 2 + 1
	for j: String in ["farmer", "alchemist", "guard", "gatherer", "smith", "trader", "nightwatch", "healer", "chronicler", "cook", "musician", "diviner", "storyteller", "charmwright", "arbiter", "tutor", "beastkeeper", "mapmaker", "arraymaster", "teamaster", "matchmaker", "spy", "scribe"]:
		var want: bool = Halls.has_room(g, Halls.JOBS[j].room) and room > 0 and g.stock.spirit * 1.2 > Halls.bill(g)
		if want: room -= 1
		g.posts[j].seats = 1 if want else 0
		g.posts[j].pay = roundi(Halls.JOBS[j].pay * Market.living(g)) + 1
	for d: Dictionary in g.disciples:
		if d.job.get("ask", 0): Halls.answer_raise(g, d, d.job.ask <= Halls.JOBS[d.job.id].pay + 4)
	for h: String in g.halls:
		if g.halls[h].head >= 0: continue
		for d: Dictionary in Halls.members(g, h): if Halls.head_problem(g, h, d) == "": Halls.set_head(g, h, d)
	for o: Dictionary in g.market.orders.duplicate():
		if not o.taken: Market.accept(g, o)
		else: Market.deliver(g, o)
	for k: String in ["wood", "stone"]: g.market.deal[k] = {"sell": 90, "buy": 20}
	g.market.deal.rice.sell = 80
	g.market.deal.herbs.sell = 60
	for k: String in g.market.last: money[k] = money.get(k, 0.0) + (g.market.last[k] if g.time % (5 * Data.DAY) < 40 else 0.0)

var money := {}

func _life(g: Dictionary) -> String:
	var all := Person.everyone(g)
	return "n=%d arts=%d written=%d made=%d tasks=%d land=%d cup=%s fame=%d kids=%d wed=%d loyal=%s purse=%s ranks=%s paths=%s demon=%s hard=%d" % [all.size(), g.arts.size(), g.written, g.crafted, g.tasks_done, Region.held(g).size(), [g.cup.won, g.cup.titles], g.fame, g.children.size(), all.filter(func(d: Dictionary) -> bool: return d.partner >= 0).size(),
		all.map(func(d: Dictionary) -> int: return d.loyal), all.map(func(d: Dictionary) -> int: return d.purse), all.map(func(d: Dictionary) -> int: return d.rank), all.map(func(d: Dictionary) -> String: return d.path), all.map(func(d: Dictionary) -> int: return d.demon), g.hard]

var _walked := 0
var _seen := 0
var _spent := {}  ## what the waking hours go into; + is the way there

## Somebody who reads the list of the next form and plans the grounds by it.
func _shape(g: Dictionary) -> void:
	if g.goal < 2 or g.enemies: return
	if not Layout.on(g): Layout.choose(g, OS.get_environment("SHAPE"))
	var spare := func(cost: Dictionary, keep := 40) -> bool: return cost.keys().all(func(k: String) -> bool: return g.stock.get(k, 0) >= cost[k] + keep)
	if OS.has_environment("BARE"): return
	for a: Dictionary in Stature.asks(g):
		if a.met or not Stature.can(g, a.k): continue
		match a.k:
			"gate": if spare.call(Roads.gate_cost(g)): Roads.raise(g)
			"doors":
				var way: Array[Vector2i] = []
				way.assign(Roads.main_way(g).filter(func(p: Vector2i) -> bool: return not g.floors.has(p)))
				if way and spare.call(Sim.plan_cost("gravel", way.size()), 30): Sim.paint(g, "gravel", way)
				for x: Dictionary in Roads.loose(g): Roads.join(g, x, 30)
			"order", "square":
				for part: String in ["ways", "dress", "wall"]: if spare.call(Layout.cost(g, part), 30): Layout.lay(g, part)
				if g.goal >= 6 and spare.call({"wood": 0, "stone": 0}, 60): g.layout.moving = true
				if a.k == "square" and Layout.missing(g, "ways").is_empty(): _square(g, a.n)
			"wall": if spare.call(Bastion.ring_cost(g, Bastion.gaps(g).size())) and not g.rooms.any(func(x: Dictionary) -> bool: return not x.done): Bastion.enclose(g)
			"watch", "work", "great":
				var what: Array = ["tower"] if a.k == "watch" else (["great"] if a.k == "great" else Marvels.LIST.keys().filter(func(t: String) -> bool: return Marvels.of(g, t).is_empty()))
				if what and not g.rooms.any(func(x: Dictionary) -> bool: return not x.done) and Goals.unlocked(g, what[0]):
					var spot := _best(g, what[0], 18)
					if spot: Sim.build(g, spot.type, spot.mat, spot.x, spot.y)

## A paved square on open ground, as near as there is room for one.
func _square(g: Dictionary, n: int) -> void:
	var c := World.center(g)
	var best := Vector2i(-1, -1)
	for y in range(c.y - 26, c.y + 26 - n): for x in range(c.x - 26, c.x + 26 - n):
		var p := Vector2i(x, y)
		if best.x >= 0 and (p - c).length_squared() >= (best - c).length_squared(): continue
		var good := true
		for j in n: for i in n: if good and (not g.floors.has(p + Vector2i(i, j)) and not Sim._paintable(g, "slate", p + Vector2i(i, j))): good = false
		if good: best = p
	if best.x < 0: return
	var tiles: Array[Vector2i] = []
	for j in n: for i in n: if not g.floors.has(best + Vector2i(i, j)): tiles.append(best + Vector2i(i, j))
	Sim.paint(g, "slate", tiles)

func _best(g: Dictionary, type: String, wide := 10) -> Dictionary:
	if OS.has_environment("SHAPE") and Layout.on(g):
		var q := Layout.spot(g, type)
		if q.x >= 0: for mat: String in ["brick", "timber"]: if Data.MATS.has(mat) and Sim.can_afford(g, Sim.room_cost(type, mat)): return {"type": type, "mat": mat, "x": q.x, "y": q.y}
	var best := {}
	var top := -999.0
	var c := World.center(g)
	var free := []  # the ground is the same for every material
	if Data.MATS.keys().any(func(mat: String) -> bool: return Sim.can_afford(g, Sim.room_cost(type, mat))):
		for y in range(c.y - wide, c.y + wide): for x in range(c.x - wide, c.x + wide): if not World.place_problem(g, type, x, y): free.append(Vector2i(x, y))
	for mat: String in Data.MATS:
		if not Sim.can_afford(g, Sim.room_cost(type, mat)): continue
		for p: Vector2i in free:
			var spot := {"type": type, "mat": mat, "x": p.x, "y": p.y}
			var s: float = FengShui.score(g, spot).score - Vector2(p.x - c.x, p.y - c.y).length() * 2
			if s > top:
				top = s
				best = spot
	if not best and wide < 26 and Sim.can_afford(g, Sim.room_cost(type, "timber")):
		print("  no ground for %s within %d on day %.0f" % [type, wide, g.time / float(Data.DAY)])
		return _best(g, type, wide + 8)
	return best

func _tribulation(g: Dictionary) -> void:
	while g.trib and not g.trib.result:
		Trib.strike(g, "guard" if g.trib.wave >= 4 else "endure")
	if g.trib.result == "dead": print("  a tribulation death")
	Trib.close(g)

## Puts everything a player could be reading into Chinese. What stays English ends up in Zh.missed.
func _read(g: Dictionary, seen: int) -> void:
	for l: Dictionary in g.log: if l.n > seen: Zh.of(l.text)
	for f: Dictionary in g.fx: if f.has("text"): Zh.of(f.text)
	for x: Variant in g.get("said", []): if x is Dictionary: Zh.of(str(x.get("text", "")))
	if g.event:
		var v := Events.view(g)
		Zh.of(v.title)
		Zh.of(v.text)
		for o: Array in v.options:
			Zh.of(o[0])
			Zh.of(o[1])
	if int(g.time) % 60 == 0:
		Zh.of(Goals.next(g).get("text", ""))
		for c: Dictionary in g.dark.clues + g.husk.clues: Zh.of(c.text)
		for a: Dictionary in Steward.asks(g): for k: String in a: if a[k] is String and k not in ["key", "goto"]: Zh.of(a[k])
	if int(g.time) % 60 == 0: for d: Dictionary in g.disciples:
		Zh.of(d.name)
		Zh.of(Brain.describe(d))
		for m: Dictionary in d.mem: Zh.of(m.text)

## Works the fires the way a player might: new pairs first, cores into blades, and pills to whoever had least.
static func _fires(g: Dictionary) -> void:
	if g.event or g.enemies: return
	if g.peddler and g.stock.spirit > 40: Furnace.buy(g)
	for e: Dictionary in g.elixirs.duplicate():
		var line: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.get("toxin", 0.0) < 30)
		if line: Furnace.give(g, line.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if Furnace.resist(a, e.kind) <= Furnace.resist(b, e.kind) else b), e)
	var hands := Furnace.masters(g)
	if hands.is_empty(): return
	var have: Array = Furnace.SIMPLES.keys().filter(func(k: String) -> bool: return g.simples.get(k, 0) > 0)
	if have.size() >= 2 and g.stock.herbs > 14 and Furnace.light(g, {"kind": "try", "what": "", "mix": have.slice(0, 2), "who": hands[0].id}): return
	for el: String in Data.ELS:
		if g.cores.get(el, 0) and g.stock.spirit > 20 and Furnace.light(g, {"kind": "gear", "what": "weapon", "shape": "sword", "mix": [], "core": el, "star": mini(3, g.star), "who": Furnace.masters(g, true)[0].id}): return

## Beasts and formations, the way someone who reads the pages would see to them.
func _wild(g: Dictionary) -> void:
	for x: Dictionary in g.eggs: if Person.find(g, x.who).is_empty(): x.who = g.disciples[0].id
	for b: Dictionary in Beasts.all(g):
		if Beasts.awaits(b): Beasts.change(g, b, Beasts.roads(b)[b.id % 2])
		if b.tier < 4 and g.stock.herbs > 25 and b.diet == "rice": b.diet = "herbs"
		for e: String in Data.ELS: if g.cores.get(e, 0) > 1 and Beasts.core_worth(b, e)[1] > 0: Beasts.feed_core(g, b, e)
		var d := Beasts.owner(g, b)
		if d.is_empty(): for o: Dictionary in g.disciples: if Beasts.entrust(g, b, o): break
		if Beasts.pact_problem(g, b) == "": Beasts.bind(g, b)
	if not OS.has_environment("NOAEGIS"): _aegis(g)
	_cases(g)
	if not Flags.open(g) or War.on(g) or g.met.is_empty() or g.enemies: return
	if Flags.broken(g): Flags.mend(g)
	var els: Array = [["metal", "fire", "metal"], ["water", "wood", "water"], ["earth", "metal", "earth"]][g.seed % 3]
	if g.flags.size() < 5 and g.stock.stone >= 6 and g.stock.spirit >= 6:
		var i: int = g.flags.size()
		var at := Vector2i((Vector2(g.met[0].x, g.met[0].y) + Vector2.from_angle(i * TAU / 5) * 5).round()) if i == 0 else Vector2i((g.flags[0].mid + Vector2.from_angle(i * TAU / 5) * 5).round())
		for r in 3: for y in range(-r, r + 1): for x in range(-r, r + 1):
			var p := at + Vector2i(x, y)
			if g.flags.size() > i or Flags.problem(g, p): continue
			if Sim.paint(g, "flag_" + els[i % 3], [p]): g.flags[-1].mid = Vector2(g.met[0].x, g.met[0].y) if i == 0 else g.flags[0].mid

## Spells, prayers, prisoners and undertakings.
func _powers(g: Dictionary) -> void:
	Steward.settle_simple(g)
	if g.quest.offers: Quest.swear(g, 0)
	if g.enemies or War.on(g): return
	for s: Dictionary in g.region.sites:
		if s.kind == "village" and Faith.problem(g, s) == "" and g.stock.rice > 40: Faith.shelter(g, s)
	if g.disciples and g.faith.who < 0 and Faith.villages(g): Faith.choose(g, g.disciples.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.stage >= b.stage else b).id)
	for p: Dictionary in g.faith.prayers.duplicate():
		for how: String in ["spell", "dream", "give"]: if Faith.answer(g, p.id, how): break
	for k: String in ["call", "harvest"]: Faith.miracle(g, k)
	for p: Dictionary in g.cell.duplicate():
		if Captives.left(g, p).size() > 2 and Captives.ask(g, p): continue
		if p.trust > 60 and Captives.win(g, p): continue
		if Captives.feed(g, p): continue
		if g.time - p.since > 8 * Data.DAY and not Captives.hand_back(g, p, "sell"): Captives.let_go(g, p)

## Heart, five pillars, and somebody underneath once there are people to spare.
func _aegis(g: Dictionary) -> void:
	if not Aegis.open(g) or not Aegis.home(g) or g.enemies: return
	if not g.aegis.laid:
		if g.stock.spirit > 30 and g.stock.stone > 40: Aegis.lay(g)
		return
	while Aegis.mend(g): pass
	if not OS.has_environment("NOCHARTS"): _charts(g)
	var i: int = g.aegis.pillars.size()
	if i < 5 and g.stock.spirit > 12 and g.stock.stone > 12:
		var want := Aegis.heart(g) + Vector2.from_angle(i * TAU / 5) * 10.5
		var best := Vector2i(-99, -99)
		for y in range(-5, 6): for x in range(-5, 6):
			var p := Vector2i(want.round()) + Vector2i(x, y)
			if Vector2(p).distance_to(want) < Vector2(best).distance_to(want) and Aegis.problem(g, p) == "": best = p
		if best.x >= 0: Sim.paint(g, "pillar", [best] as Array[Vector2i])

## Waits until a case is clear, and then takes a sentence that fits.
func _cases(g: Dictionary) -> void:
	for c: Dictionary in g.justice.cases.duplicate():
		Justice.hear(g, c)
		if c not in g.justice.cases: continue
		if c.sure <= 25: Justice.judge(g, c, "clear")
		elif c.sure >= 75 or g.time - c.at > 5 * Data.DAY: Justice.judge(g, c, {"rule": "scold", "brawl": "copy", "theft": "wall", "leak": "wall"}.get(c.kind, "scold"))

func _charts(g: Dictionary) -> void:
	var c: Dictionary = g.charts
	for o: Dictionary in c.offers.duplicate():
		var best := 0
		for i in o.picks.size(): if Charts.strength(o.picks[i]) > Charts.strength(o.picks[best]): best = i
		Charts.take(g, o.id, best)
	if c.ware and g.stock.spirit > c.ware.price + 40: Charts.buy(g)
	Charts.piece(g)
	if g.peddler and g.stock.spirit > g.peddler.price + 25 and c.known.any(func(x: Dictionary) -> bool: return not x.drawn and x.bill.herbs.get(g.peddler.what, 0) > g.simples.get(g.peddler.what, 0)): Furnace.buy(g)
	for s: String in g.sects: if g.stock.spirit > 60: Charts.ask(g, s)
	var top := {}
	for x: Dictionary in c.known: if Charts.lay_problem(g, x) == "" and Charts.odds(g, x) >= 45 and Charts.strength(x) > Charts.strength(Charts.now(g)) + 0.05 and (top.is_empty() or Charts.strength(x) > Charts.strength(top)): top = x
	if top and g.stock.spirit > top.bill.res.spirit + 10: Charts.lay(g, top.kind)

## Turns a page: a different way each time, a name as soon as only one is left, and at the end whatever is open.
func _page(g: Dictionary) -> void:
	var opts: Array = Events.view(g).options
	var open_: Array = range(opts.size()).filter(func(i: int) -> bool: return opts[i][2])
	if g.event.beat == "last":
		var want: Array = [[0], [1, 2, 0], [2, 1, 0], [0]][int(g.seed) % 4]
		for i: int in want: if i in open_: return Events.choose(g, i)
	if g.event.beat == "fate": return Events.choose(g, int(g.time) % (opts.size() - 1))
	Events.choose(g, open_[int(g.time / 7) % open_.size()])

func _suspect(g: Dictionary) -> void:
	if not Story.open(g) or g.story.chapter < 1: return
	var guess := Story.hunch(g)
	Story.watch(g, guess.keys().reduce(func(a: String, b: String) -> String: return a if guess[a] >= guess[b] else b))
	if Story.left(g).size() == 1 and Story.name_problem(g) == "" and g.event.is_empty(): Story.accuse(g, Story.left(g)[0])
