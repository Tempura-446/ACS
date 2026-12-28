class_name Four
## The four guardians 四象: the Azure Dragon of the east and of spring, the Vermilion Bird of the south and of summer, the White
## Tiger of the west and of autumn, the Black Tortoise of the north and of winter. They are nobody's pets. Now and then one
## looks in, only in its own season, and sets a trial of its own. Whoever passes keeps its seal: a gift all year, a guarded
## side of the great formation, and one call in a great battle. Where all four seals lie, the Qilin 麒麟 comes to the middle.
##
## g.four: rng (its own), seals {id: when}, vow {until} while the dragon's promise runs, called (the battle in which one came
## last), calls (how many came in it), qilin.

const LIST := {
	"dragon": {"name": "Azure Dragon", "han": "青龙", "char": "青", "el": "wood", "season": "Spring", "side": Vector2(1, 0), "where": "East 东",
		"gift": "Everything planted grows a quarter faster, and wounds close half as fast again",
		"call": "Everyone on the mountain gets back half of their health, and those who are down stand up"},
	"bird": {"name": "Vermilion Bird", "han": "朱雀", "char": "朱", "el": "fire", "season": "Summer", "side": Vector2(0, 1), "where": "South 南",
		"gift": "Pills succeed 12% more often. Once a year it gives a life back",
		"call": "Fire falls on all of them, for a fifth of their health"},
	"tiger": {"name": "White Tiger", "han": "白虎", "char": "白", "el": "metal", "season": "Autumn", "side": Vector2(-1, 0), "where": "West 西",
		"gift": "At home everyone hits 10% harder",
		"call": "It goes for their strongest, and takes half of what is left of them"},
	"tortoise": {"name": "Black Tortoise", "han": "玄武", "char": "玄", "el": "water", "season": "Winter", "side": Vector2(0, -1), "where": "North 北",
		"gift": "At home everyone takes 8% less damage, and the great formation wears a quarter slower",
		"call": "None of them can move for a while, and the great formation fills by a third"},
}
const GOAL := 6
const ODDS := 7  ## percent on each day of its season
const VOW := 3  ## days
const FAITHLESS := 40.0  ## loyalty below which somebody may break a promise that was made for them

static func setup(g: Dictionary) -> void:
	g.four = {"rng": hash(int(g.seed) * 53 + 4444) & 0xffffffff, "seals": {}, "vow": {}, "called": -1, "calls": 0, "qilin": false, "used": -99999}

static func has(g: Dictionary, k: String) -> bool: return g.four.seals.has(k)

## Whether its gift works here: only at home.
static func on(g: Dictionary, k: String) -> bool: return has(g, k) and not War.on(g) and not Roam.here(g)

static func all(g: Dictionary) -> bool: return g.four.seals.size() == LIST.size()

static func of_season(g: Dictionary) -> String:
	var s: String = Cultivation.season(g)[0]
	for k: String in LIST: if LIST[k].season == s: return k
	return ""

# --- they come ---

static func hourly(g: Dictionary) -> void:
	var f: Dictionary = g.four
	if f.vow and g.time >= f.vow.until:
		f.vow = {}
		_seal(g, "dragon", "Three days, and not one tree fell. In the morning there is dew on every leaf, and a scale on the altar stone.")
	if int(Brain.hour(g)) != 9: return
	if f.vow: _tempt(g)
	var k := of_season(g)
	if g.goal < GOAL or k == "" or has(g, k) or f.vow or g.raid_warned or Saga._busy(g) or Roam.on(g) or War.on(g): return
	if Rng.chance(f, ODDS / 100.0): come(g, k)

static func come(g: Dictionary, k: String) -> void:
	var e := {"id": "four", "k": k, "who": _fit(g, k).get("id", -1), "step": 0}
	if k == "tortoise": e.need = Rng.i(g.four, 2, 4)
	g.event = e

## Whoever suits its trial best.
static func _fit(g: Dictionary, k: String) -> Dictionary:
	var up: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and Lives.age(g, d) >= 14)
	if up.is_empty(): return {}
	var by := {"bird": func(d: Dictionary) -> float: return fire_odds(d), "tortoise": func(d: Dictionary) -> float: return d.hp / Person.max_hp(d) + Person.armor(d)}.get(k, func(d: Dictionary) -> float: return Person.might(d)) as Callable
	return up.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if by.call(b) > by.call(a) else a)

static func fire_odds(d: Dictionary) -> int:
	return clampi(roundi(35 + Stats.edge(d, "will") * 4 + (15 if d.law and Data.LAWS[d.law].el == "fire" else 0) - d.demon * 0.3), 10, 80)

static func duel_odds(g: Dictionary, d: Dictionary) -> int:
	var need: float = (16.0 + g.time / Data.DAY * 0.32) * [0.85, 1.0, 1.15][g.hard]
	return clampi(roundi(50 + (Person.might(d) / need - 1.0) * 55), 8, 88)

## The best thing in the stores that may be given away.
static func dear(g: Dictionary) -> Dictionary:
	var out := {}
	for it: Dictionary in g.vault:
		if it.slot in ["manual", "beast"] or it.get("unique", "") or Zodiac.is_jade(it) or it.get("hidden", false): continue
		if out.is_empty() or Items.rank(it) > Items.rank(out): out = it
	return out

static func gift_odds(it: Dictionary) -> int: return clampi(20 + Items.rank(it) * 5, 0, 95)

const SITS := ["The snow is up to their knees. It has not moved.", "Ice has closed over their sleeves. Somewhere under the shell something turns over.", "They can no longer feel their hands. One of its eyes is open.", "It is breathing in time with them."]

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.k == "qilin": return {"title": "The Qilin 麒麟", "text": "It walks through the yard at first light and does not bend the grass. Four seals are lying on the altar, and it lies down between them, as if that place had been kept for it.",
		"options": [["Kneel, all of us", "Everyone's insight +30", true], ["Ask it for peace", "Every sect's relations +15, and the next raid comes six days later", true], ["Ask for nothing", "Everyone's loyalty +12, fame +20", true]]}
	var d := Person.find(g, e.who)
	var n: String = Lives.short(d) if d else "nobody"
	var x: Dictionary = LIST[e.k]
	var title := "The %s %s" % [x.name, x.han]
	match e.k:
		"dragon": return {"title": title, "text": "The clouds over the east ridge have a spine. It looks at our wood pile for a long time, and then at the stumps.",
			"options": [["Promise it: no tree falls here for %d days" % VOW, _vow_text(g), true], ["Ask it for rain", "Rice terraces and herb gardens ripen at once. It moves on", true], ["Bow, and let it pass", "Everyone's insight +4", true]]}
		"bird":
			var it := dear(g)
			return {"title": title, "text": "Every fire on the mountain has burned upright since dawn. It sits in the largest one and waits to be given something we would rather keep.",
				"options": [["Give it %s" % it.name if it else "We have nothing worth giving", "%d%%: it is content. The gift burns either way. The finer it is, the better" % gift_odds(it) if it else "The armoury is empty", not it.is_empty()],
					["%s walks into the fire" % n, "%d%%: it is content. Otherwise they are badly burned" % (fire_odds(d) if d else 0), not d.is_empty()], ["Keep what is ours", "It moves on", true]]}
		"tiger": return {"title": title, "text": "It is lying across the path to the gate, washing one paw. It has let nobody through since noon, and it keeps looking at %s." % n,
			"options": [["%s goes out alone" % n, "%d%%: it lets itself be beaten. Otherwise a bad wound" % (duel_odds(g, d) if d else 0), not d.is_empty()], ["Wait until it is bored", "Everyone's mood -3. It moves on", true], ["Leave it a side of meat", "Lose 6 rice, everyone's mood +4. It moves on", g.stock.rice >= 6]]}
	return {"title": title, "text": ("There is a hill in the snow that was not there yesterday. It has a face, and the face is asleep. %s sits down in front of it." % n) if e.step == 0 else SITS[mini(e.step, SITS.size()) - 1],
		"options": [["Stay sitting", "It costs a quarter of their health, and nobody knows how long it will take", not d.is_empty()], ["Get up and go in", "Insight +%d for %s. It moves on" % [4 + e.step * 5, n], true]]}

static func _vow_text(g: Dictionary) -> String:
	var bad := _faithless(g).size()
	return "Nobody cuts timber until then" + ("" if bad == 0 else ". One of us is unhappy enough to break it" if bad == 1 else ". %d of us are unhappy enough to break it" % bad)

static func _faithless(g: Dictionary) -> Array: return g.disciples.filter(func(d: Dictionary) -> bool: return d.loyal < FAITHLESS and not d.downed)

## While the promise runs, whoever does not care for this sect may not care for its word either.
static func _tempt(g: Dictionary) -> void:
	for d: Dictionary in _faithless(g):
		if not Rng.chance(g.four, 0.12): continue
		g.four.vow = {}
		g.stock.wood += 4
		Sim.say(g, "%s cut down a tree in the night. The clouds have gone from the east ridge." % d.name, "bad", d.id)
		return

static func vowed(g: Dictionary) -> bool: return not g.four.vow.is_empty()

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	var d := Person.find(g, e.get("who", -1))
	match e.k:
		"qilin": _qilin(g, i)
		"dragon":
			if i == 0:
				g.four.vow = {"until": g.time + VOW * Data.DAY}
				Sim.say(g, "We have given our word: no tree falls here for %d days." % VOW, "info")
			elif i == 1:
				for r: Dictionary in g.rooms: if r.done and r.growth >= 0: r.growth = 1.0
				Sim.say(g, "It rains out of a clear sky, and everything we planted is ripe.", "good")
			else: for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + 4)
		"bird":
			if i == 2: return
			var won := false
			if i == 0:
				var it := dear(g)
				won = Rng.chance(g.four, gift_odds(it) / 100.0)
				g.vault.erase(it)
			else:
				won = Rng.chance(g.four, fire_odds(d) / 100.0)
				if not won: _wound(d, 0.12)
			if won: _seal(g, "bird", "The fire went out, and in the ash lay a feather that is still warm.")
			else: Sim.say(g, "It looked at what it was given, and was gone between two sparks.", "bad")
		"tiger":
			if i == 1:
				for o: Dictionary in g.disciples: Person.feel(g, o, "A whole day behind a tiger", -3, 1)
			if i == 2:
				g.stock.rice -= 6
				for o: Dictionary in g.disciples: Person.feel(g, o, "We fed a tiger", 4, 2)
			if i: return
			if Rng.chance(g.four, duel_odds(g, d) / 100.0):
				d.hp = maxf(3, d.hp * 0.6)
				Mind.remember(g, d, "pride", "I stood in front of the White Tiger, and it was the one to look away", 10)
				_seal(g, "tiger", "%s came back with torn sleeves and a claw as long as a hand." % d.name)
			else:
				_wound(d, 0.08)
				Sim.say(g, "%s was carried in. It did not even stand up." % d.name, "bad", d.id)
		"tortoise": _sit(g, e, d, i)

static func _wound(d: Dictionary, left: float) -> void: d.hp = maxf(2, minf(d.hp, Person.max_hp(d) * left))

static func _sit(g: Dictionary, e: Dictionary, d: Dictionary, i: int) -> void:
	if i == 1:
		if d: d.insight = minf(100, d.insight + 4 + e.step * 5)
		return
	d.hp -= Person.max_hp(d) * 0.25
	e.step += 1
	if d.hp <= Person.max_hp(d) * 0.05:
		_wound(d, 0.05)
		Sim.say(g, "%s was dug out of the snow asleep. The hill is gone." % d.name, "bad", d.id)
	elif e.step >= e.need:
		Mind.remember(g, d, "pride", "I sat in the snow until the mountain opened its eyes", 10)
		_seal(g, "tortoise", "It opened both eyes, looked at %s, and nodded. There is a black shell on the altar stone." % Lives.short(d))
	else: g.event = e

static func _seal(g: Dictionary, k: String, how: String) -> void:
	g.four.seals[k] = g.time
	g.fame += 10
	Sim.say(g, "%s We keep the seal of the %s %s." % [how, LIST[k].name, LIST[k].han], "good")
	for d: Dictionary in g.disciples: Person.feel(g, d, "A guardian looks after us", 8, 5)
	g.fx.append({"kind": "ascend", "pos": Aegis.heart(g)})
	if all(g) and not g.four.qilin:
		g.four.qilin = true
		g.event = {"id": "four", "k": "qilin"}

static func _qilin(g: Dictionary, i: int) -> void:
	match i:
		0: for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 30)
		1:
			for id: String in g.sects: Sects.change(g, id, 15, "The Qilin came to us")
			g.next_raid += 6 * Data.DAY
		2:
			g.fame += 20
			for d: Dictionary in g.disciples: Lives.loyalty(g, d, 12, "The master asked the Qilin for nothing")
	Sim.say(g, "The Qilin has lain down in the middle of the mountain. It means to stay.", "good")

# --- what the seals do ---

## Once a year the bird gives a life back.
static func saves(g: Dictionary, d: Dictionary) -> bool:
	if not on(g, "bird") or g.time - g.four.used < Admission.YEAR * Data.DAY: return false
	g.four.used = g.time
	Sim.say(g, "%s should be dead. There is ash on their robe, and under it not a scratch." % d.name, "good", d.id)
	return true

## Which guardian's side of the mountain a place lies on.
static func side(from: Vector2, heart: Vector2) -> String:
	var way := from - heart
	var out := ""
	var top := -1e9
	for k: String in LIST:
		var v: float = way.dot(LIST[k].side)
		if v > top:
			top = v
			out = k
	return out

## How much of a blow against the great formation from that side gets through to it.
static func guard(g: Dictionary, from: Vector2) -> float:
	return (0.75 if has(g, "tortoise") else 1.0) * (0.65 if has(g, side(from, Aegis.heart(g))) else 1.0)

# --- the call ---

static func most(g: Dictionary) -> int: return 2 if g.four.qilin else 1

static func left(g: Dictionary) -> int: return most(g) - (g.four.calls if g.four.called == int(g.battle.get("start", -2)) else 0)

static func call_problem(g: Dictionary, k: String) -> String:
	if not has(g, k): return "We do not have its seal"
	if War.on(g) or Roam.here(g): return "It does not leave the mountain"
	if not Battle.on(g) or g.enemies.is_empty(): return "Only in battle"
	if left(g) <= 0: return "It has come once already"
	return ""

static func call_down(g: Dictionary, k: String) -> bool:
	if call_problem(g, k): return false
	var f: Dictionary = g.four
	if f.called != int(g.battle.start):
		f.called = int(g.battle.start)
		f.calls = 0
	f.calls += 1
	var mid: Vector2 = g.enemies.reduce(func(v: Vector2, e: Dictionary) -> Vector2: return v + e.pos, Vector2.ZERO) / g.enemies.size()
	g.fx.append({"kind": "four", "k": k, "pos": Aegis.heart(g) if k in ["dragon", "tortoise"] else mid})
	Sim.say(g, "The %s comes down over the mountain. %s." % [LIST[k].name, LIST[k].call], "good")
	Battle._mark(g, "The %s came" % LIST[k].name)
	g.battle.came.append({"do": {"dragon": "mend", "bird": "fire", "tiger": "bite", "tortoise": "wall"}[k], "p": 1.0, "name": LIST[k].name})
	match k:
		"dragon":
			for d: Dictionary in g.disciples:
				d.downed = false
				d.hp = minf(Person.max_hp(d), d.hp + Person.max_hp(d) * 0.5)
		"bird": for e: Dictionary in g.enemies.duplicate(): if g.enemies.has(e): Combat._hit_enemy(g, e, e.max_hp * 0.2 / Battle.PACE, {})
		"tiger":
			var top: Dictionary = g.enemies.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if b.hp > a.hp else a)
			Combat._hit_enemy(g, top, top.hp * 0.5 / Battle.PACE, {})
		"tortoise":
			for e: Dictionary in g.enemies: e.still = g.time + 45
			if g.has("aegis") and g.aegis.up: g.aegis.power = minf(1.0, g.aegis.power + 0.33)
	return true

## When the master leaves it to them: only once it is going badly, and then whichever helps most.
static func lead(g: Dictionary, ours: Array) -> void:
	if ours.is_empty() or g.four.seals.is_empty() or left(g) <= 0: return
	var well: float = ours.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / ours.size()
	if well > 0.6: return
	for k: String in ["dragon", "bird", "tiger", "tortoise"] if g.enemies.size() > 3 else ["tiger", "dragon", "tortoise", "bird"]:
		if call_problem(g, k) == "":
			call_down(g, k)
			return
