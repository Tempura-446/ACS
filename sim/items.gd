class_name Items
## Things people can own: weapons, armour, treasures, spirit beasts and manuals.
## The sect's own things lie in g.vault. Whatever someone finds, buys or is given is theirs, in d.gear (worn) or d.bag.

static func make(g: Dictionary, slot: String, kind: String, tier: int, maker := "", grade := -1, el := "") -> Dictionary:
	var def: Dictionary = Data.GEAR[slot][kind]
	if slot == "charm": tier = maxi(2, tier)
	tier = clampi(tier, 0, 4)
	var it := {"id": g.next_id, "slot": slot, "kind": kind, "tier": tier, "grade": 1 if slot == "beast" else (grade if grade >= 0 else roll_grade(g)), "maker": maker, "loan": false, "hidden": false}
	g.next_id += 1
	match slot:
		"charm": it.name = def.name
		"beast": it.name = "%s the %s" % [Rng.pick(g, Data.BEAST_NAMES), def.name]
		_:
			if tier == 0: el = ""
			elif el == "": el = Rng.pick(g, Data.ELS)
			it.name = "%s %s" % [Rng.pick(g, Data.words_for(slot)[el]) if el else "Plain", def.name]
	it.el = Data.KIND_EL.get(kind, el)
	return Beasts.fill(g, it) if slot == "beast" else it

# --- elements ---

## What something is made of: one of the five, "any", or nothing for plain mortal goods.
static func element(it: Dictionary) -> String:
	if it.get("unique", ""): return Data.POWER_EL.get(it.power, "")
	if it.has("el"): return it.el
	if Data.KIND_EL.has(it.kind): return Data.KIND_EL[it.kind]
	# Made before things had elements: the name knows.
	if it.slot in ["weapon"] + Arms.BODY: for e: String in Data.words_for(it.slot): for w: String in Data.words_for(it.slot)[e]: if it.name.begins_with(w + " "): return e
	return ""

## How much more it gives to someone whose root in its element is strong: nothing up to 30, half as much again at 100. Never less than its worth.
static func fit(d: Dictionary, el: String) -> float:
	if el == "" or not d.has("roots"): return 1.0
	var root: float = d.roots.values().max() if el == "any" else d.roots[el]
	return 1.0 + clampf((root - 30) / 140.0, 0, 0.5)

static func element_text(el: String) -> String:
	return "" if el == "" else ("Any element" if el == "any" else Data.EL_NAME[el])

## "Suits Qingshi, 36% stronger", or nothing.
static func fit_text(d: Dictionary, el: String) -> String:
	var n := roundi((fit(d, el) - 1) * 100)
	return "Suits %s, %d%% stronger" % [Lives.short(d), n] if n > 0 else ""

## Where it stands for one person. A strong element is worth up to three grades.
static func rank_for(d: Dictionary, it: Dictionary) -> float:
	return rank(it) + (8.0 if Zodiac.suits(it, d) else (fit(d, element(it)) - 1) * 6) + Arms.plus(d, it)

static func manual(g: Dictionary, art: int) -> Dictionary:
	var a: Dictionary = g.arts[art]
	g.next_id += 1
	return {"id": g.next_id - 1, "slot": "manual", "kind": a.type, "art": art, "tier": a.tier, "grade": a.get("grade", 1), "name": a.name, "maker": a.author, "loan": false, "hidden": false}

static func stats(it: Dictionary, d := {}) -> Dictionary:
	var out := {}
	if it.is_empty() or it.slot == "manual": return out
	if Zodiac.is_jade(it): return Zodiac.stats(it, d)
	if Essence.is_one(it): return Essence.stats(it, d)
	if Fabao.is_one(it):
		var own := Fabao.stats(it, d)
		for k: String in own: out[k] = own[k] * (fit(d, it.el) if Data.STAT.has(k) else 1.0)
		return out
	var def: Dictionary = Data.GREAT[it.kind] if it.slot == "beast" and Data.GREAT.has(it.kind) else Data.GEAR[it.slot][it.kind]
	for k: String in Data.STAT:
		if def.has(k): out[k] = def[k] * mult(it) * fit(d, element(it))
	if it.slot == "beast":
		var more := Beasts.extra(it)
		for k: String in more: out[k] = out.get(k, 0.0) + more[k] * mult(it) * fit(d, element(it))
	var core := Furnace.core_stats(it)
	for k: String in core: out[k] = out.get(k, 0.0) + core[k] * fit(d, element(it))
	var hone := Arms.edge(it, d)
	if hone != 1.0: for k: String in out: out[k] *= hone
	var written := Arms.extra(it, d)
	for k: String in written: out[k] = out.get(k, 0.0) + written[k]
	return out

static func describe(g: Dictionary, it: Dictionary, d := {}) -> String:
	if it.slot == "manual": return Arts.describe(g.arts[it.art], d)
	if Zodiac.is_jade(it): return stat_text(stats(it, d)) + (". Twice as strong, for someone born under it" if d and Zodiac.suits(it, d) else ". Twice as strong on a %s" % Zodiac.SIGNS[it.jade].name)
	if it.has("legend"): return stat_text(stats(it, d)) + ". Set in a room: " + Essence.LEGENDS[it.legend].more
	if Fabao.is_one(it): return Laws.text(stats(it, d)) + ". " + Fabao.text(it, d)
	return stat_text(stats(it, d)) + (". " + Relics.power_text(it) if it.get("unique", "") else "")

static func stat_text(st: Dictionary) -> String:
	var out := []
	for k: String in st:
		if not Data.STAT.has(k):
			var deed := Laws.text({k: st[k]})
			if deed: out.append(deed)
			continue
		var v: float = st[k]
		var n := roundi(v * (1 if k in ["qi", "mood"] else 100))
		if n: out.append(Data.STAT[k] % n)
	return ". ".join(out)

static func grade(it: Dictionary) -> int:
	return it.get("grade", 1)

## Where something stands among all others: its tier first, then its grade.
static func rank(it: Dictionary) -> int:
	if it.get("unique", ""): return 28 if it.get("myth", false) else 24
	if it.has("legend"): return 24
	return it.tier * 4 + grade(it)

static func mult(it: Dictionary) -> float:
	if it.get("unique", ""): return Data.TIER_MULT[it.tier] * 1.45
	return Data.TIER_MULT[it.tier] * Data.GRADE_MULT[grade(it)]

## Low and middle grades are common. skill (0 to 20) is the hand of whoever made it.
static func roll_grade(g: Dictionary, skill := 6.0) -> int:
	var v := Rng.between(g, 0, 100) + skill * 1.5 - 9
	return 0 if v < 32 else (1 if v < 72 else (2 if v < 94 else 3))

## Its place on the ladder in words: "high grade spirit artifact", "Profound tier, low grade", "third order".
static func tier_text(it: Dictionary) -> String:
	if it.get("unique", ""): return "mythical treasure" if it.myth else ("legendary beast, " + Relics.stage_text(it) if it.slot == "beast" else "legendary treasure")
	if it.has("legend"): return "legendary anchor"
	if it.has("essence"): return "material for rooms"
	if it.get("slot", "") == "beast": return Data.BEAST_TIERS[it.tier][0].to_lower()
	if is_art(it): return "%s tier, %s grade" % [Data.ART_TIERS[it.tier][0], Data.GRADES[grade(it)][0]]
	return "%s grade %s" % [Data.GRADES[grade(it)][0], Data.GEAR_TIERS[it.tier][0].to_lower()]

## The same as a stamp: 上品灵器, 玄阶下品, 三阶.
static func stamp(it: Dictionary) -> String:
	if it.get("unique", ""): return "先天至宝" if it.myth else ("神兽" if it.slot == "beast" else "传世灵宝")
	if it.has("legend"): return "传世镇物"
	if it.has("essence"): return Essence.TIERS[it.tier][1]
	if it.get("slot", "") == "beast": return Data.BEAST_TIERS[it.tier][1]
	if is_art(it): return Data.ART_TIERS[it.tier][1] + Data.GRADES[grade(it)][1]
	return Data.GRADES[grade(it)][1] + Data.GEAR_TIERS[it.tier][1]

static func is_art(it: Dictionary) -> bool:
	return it.get("slot", "manual") == "manual"

static func full_tier(it: Dictionary) -> String:
	return "%s %s" % [cap(tier_text(it)), stamp(it)]

static func cap(s: String) -> String:
	return s[0].to_upper() + s.substr(1)

static func value(it: Dictionary) -> int:
	if Zodiac.is_jade(it): return 120
	if Essence.is_one(it): return Essence.value(it)
	if it.get("unique", ""): return 900 if it.myth else 260
	return maxi(1, roundi(Data.TIER_VALUE[it.tier] * Data.GRADE_MULT[grade(it)] * (1.0 + it.get("words", []).size() * 0.12 + it.get("forged", 0) * 0.08 + (1.0 if it.get("famed", "") else 0.0)) * (1.2 + it.fab.lv * 0.1 if Fabao.is_one(it) else 1.0)))

## Something a place might hold. Harder places hold better things.
static func find(g: Dictionary, s: Dictionary) -> Dictionary:
	var luck: float = s.danger / 32.0 + Rng.between(g, -0.9, 0.9) + (0.7 if s.kind == "rift" else 0.0)
	var tier := clampi(floori(luck), 0, 4)
	var slot: String = Rng.pick(g, {"ruin": ["manual", "manual", "charm", "weapon"], "lair": ["beast", "beast", "armor", "weapon"], "vale": ["beast", "manual", "charm"], "vein": ["weapon", "armor", "charm"],
		"village": ["weapon", "armor", "manual"], "shrine": ["manual", "charm"], "rift": ["charm", "manual", "weapon", "armor", "beast"], "seat": ["manual", "weapon"]}[s.kind])
	if slot == "manual": return manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", Rng.pick(g, Data.ELS), tier, ""))
	var it := Arms.roll(g, slot, tier)
	# Every third treasure is a thing full of one element instead. Its chances are its own, so nothing else changes with it.
	return Essence.make(g, Rng.pick(g.anchors, Data.ELS), tier) if slot == "charm" and g.has("anchors") and g.goal >= Essence.OPEN and Rng.chance(g.anchors, 0.35) else it

static func all_of(d: Dictionary) -> Array:
	return d.gear.values() + d.bag

# --- wearing ---

static func better(d: Dictionary, it: Dictionary) -> bool:
	return it.slot != "manual" and it.get("bound", {}).get("who", d.id) == d.id and (not d.gear.has(it.slot) or rank_for(d, d.gear[it.slot]) < rank_for(d, it))

static func wear(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if it.slot == "manual": return
	d.bag.erase(it)
	if d.gear.has(it.slot): _put_away(g, d, d.gear[it.slot])
	d.gear[it.slot] = it
	Arts.tally(g, d)

static func _put_away(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if it.slot == "beast" and Beasts.common(it): Beasts.join(g, it)
	elif it.loan:
		it.loan = false
		g.vault.append(it)
	else: d.bag.append(it)

static func take_off(g: Dictionary, d: Dictionary, slot: String) -> void:
	if not d.gear.has(slot): return
	var it: Dictionary = d.gear[slot]
	d.gear.erase(slot)
	_put_away(g, d, it)
	Arts.tally(g, d)

## Puts something in a person's hands: worn or read if it is an improvement, otherwise kept in their bag.
static func receive(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if it.slot == "manual":
		d.bag.append(it)
		Arts.learn(g, d, it.art)
	elif better(d, it): wear(g, d, it)
	else: d.bag.append(it)

## From the sect's stores to a person, for good. A gift is remembered.
static func give(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if not g.vault.has(it): return
	g.vault.erase(it)
	receive(g, d, it)
	Lives.loyalty(g, d, 4 + it.tier * 3, "The master gave me %s" % it.name)
	Lives.kept(g, d, "gift")

## People without a blade or a robe may borrow a spare one from the stores.
static func borrow(g: Dictionary, d: Dictionary) -> void:
	if not g.rules.borrow: return
	for slot: String in ["weapon"] + Arms.BODY:
		var best := {}
		for it: Dictionary in g.vault:
			if it.slot == slot and not it.get("unique", "") and not it.has("kin") and better(d, it) and (best.is_empty() or rank_for(d, it) > rank_for(d, best)): best = it
		# Leave the finest pieces for the master to hand out.
		if best.is_empty() or best.tier > d.rank + 1: continue
		g.vault.erase(best)
		best.loan = true
		wear(g, d, best)

# --- everyone at once ---

## What each kind of dressing looks for.
const AIMS := {"battle": {"attack": 1.0, "armor": 1.6, "health": 0.7}, "quiet": {"qi": 0.01, "insight": 0.5, "mood": 0.006}}

static func worth(d: Dictionary, it: Dictionary, aim: String) -> float:
	var st := stats(it, d)
	return AIMS[aim].keys().reduce(func(v: float, k: String) -> float: return v + st.get(k, 0.0) * AIMS[aim][k], 0.0)

## Takes back whatever is lent, and lends the stores out again to the people it does most for. With no aim it only
## collects. Nobody's own things are touched, and the things there is only one of stay where they are.
## Returns how many pieces were lent.
static func outfit(g: Dictionary, aim := "") -> int:
	for d: Dictionary in g.disciples:
		for slot: String in Arms.WORN:
			if not d.gear.get(slot, {}).get("loan", false): continue
			take_off(g, d, slot)
			for it: Dictionary in d.bag.duplicate(): if it.slot == slot and not it.has("price") and not it.get("hidden", false) and better(d, it): wear(g, d, it)
	if not aim: return 0
	var n := 0
	var spare: Array = g.vault.filter(func(it: Dictionary) -> bool: return it.slot in Arms.WORN and not it.get("unique", "") and not it.has("kin") and not Essence.is_one(it))
	while spare:
		var most := 0.001
		var who := {}
		var what := {}
		for d: Dictionary in g.disciples:
			for it: Dictionary in spare:
				if d.gear.get(it.slot, {}).get("unique", ""): continue
				var gain := worth(d, it, aim) - (worth(d, d.gear[it.slot], aim) if d.gear.has(it.slot) else 0.0)
				if gain > most:
					most = gain
					who = d
					what = it
		if who.is_empty(): break
		spare.erase(what)
		if who.gear.get(what.slot, {}).get("loan", false): spare.append(who.gear[what.slot])
		g.vault.erase(what)
		what.loan = true
		wear(g, who, what)
		n += 1
	return n

# --- who keeps what ---

## Someone comes home with something nobody told them to hand over. What they do with it is up to them.
static func decide(g: Dictionary, d: Dictionary, it: Dictionary, own := false) -> void:
	var first: String = d.name.get_slice(" ", 1)
	var what := "%s (%s)" % [it.name, tier_text(it)]
	if it.get("unique", ""):
		Relics.brought(g, d, it, own)
		return
	var useful: bool = better(d, it) or (it.slot == "manual" and Arts.wants(g, d, it.art))
	var share: float = d.loyal / 100.0 + Mind.temper(d).social * 0.3 - 0.15
	if useful:
		receive(g, d, it)
		if it.slot == "manual":
			if share > 0.55:
				Arts.shelve(g, it.art)
				Sim.say(g, "%s brought back a manual, %s, and copied it for our shelves." % [first, what], "good", d.id)
			else: Sim.say(g, "%s came home with a manual and is reading it alone." % first, "info", d.id)
		else: Sim.say(g, "%s came home with %s, and means to keep it." % [first, what], "good", d.id)
		return
	var friend := {}
	for o: Dictionary in g.disciples:
		if o.id == d.id or it.slot == "manual" or not better(o, it): continue
		if (o.id in [d.partner, d.student] or Mind.feeling(g, d, o) > 45) and (friend.is_empty() or Mind.feeling(g, d, o) > Mind.feeling(g, d, friend)): friend = o
	if friend:
		receive(g, friend, it)
		Person.change_bond(g, d, friend, 10)
		Mind.remember(g, friend, "gift", "%s brought me %s" % [first, it.name], 8, d.id)
		Sim.say(g, "%s brought %s home for %s." % [first, what, friend.name.get_slice(" ", 1)], "good", d.id)
	elif share > 0.62:
		_offer(g, it)
		Sim.say(g, "%s laid %s on the sect's table and asked for nothing." % [first, what], "good", d.id)
		Lives.loyalty(g, d, 1, "")
	elif share > 0.3:
		d.bag.append(it)
		it.price = value(it)
		Sim.say(g, "%s has %s and would sell it to the sect for %d spirit stones." % [first, what, it.price], "info", d.id)
	elif Relics.home(g, "bone").is_empty():
		d.bag.append(it)
		it.hidden = true
		Sim.say(g, "%s came home with something wrapped in cloth, and changed the subject." % first, "info", d.id)
	else:
		d.bag.append(it)
		Sim.say(g, "%s began to wrap %s in a cloth, caught sight of the mirror, and thought better of it." % [first, what], "info", d.id)

static func _offer(g: Dictionary, it: Dictionary) -> void:
	it.hidden = false
	it.erase("price")
	if it.slot == "manual": Arts.shelve(g, it.art)
	elif it.slot == "beast" and not it.get("unique", ""): Beasts.join(g, it)
	else: g.vault.append(it)

## Itemised chance that someone hands over something of theirs when asked.
static func ask_odds(g: Dictionary, d: Dictionary, it: Dictionary) -> Dictionary:
	var why := [["It is mine", -25], ["Loyalty %d" % d.loyal, roundi(d.loyal * 0.9)], ["Its worth", -4 * it.tier * it.tier]]
	if d.gear.get(it.slot, {}) == it: why.append(["They use it every day", -18])
	if it.get("unique", ""): why.append(["There is only one", -20])
	if it.has("kin"): why.append(["It has always been in the family", -45])
	if Fabao.is_one(it) and it.fab.natal == d.id: why.append(["It is bound to their life", -60])
	if d.traits.has("warm"): why.append(["Warm", 10])
	if d.traits.has("proud"): why.append(["Proud", -10])
	return {"chance": Mind.total(why, 2, 97), "why": why.filter(func(w: Array) -> bool: return w[1] != 0)}

static func ask(g: Dictionary, d: Dictionary, it: Dictionary) -> bool:
	if it.slot == "manual" and g.shelf.has(it.art): return true
	var yes := Rng.chance(g, ask_odds(g, d, it).chance / 100.0)
	if yes:
		_drop(g, d, it)
		_offer(g, it)
		Lives.loyalty(g, d, -2 - it.tier, "The master asked for %s" % it.name)
	else: Lives.loyalty(g, d, -4, "The master wanted what was mine")
	return yes

static func buy(g: Dictionary, d: Dictionary, it: Dictionary) -> bool:
	var price: int = it.get("price", ceili(value(it) * 1.5))
	if g.stock.spirit < price: return false
	g.stock.spirit -= price
	d.purse += price
	_drop(g, d, it)
	_offer(g, it)
	return true

static func _drop(g: Dictionary, d: Dictionary, it: Dictionary) -> void:
	if d.gear.get(it.slot, {}) == it: d.gear.erase(it.slot)
	d.bag.erase(it)
	# What they already read stays in their head, so nobody loses an art by lending the book.
	Arts.tally(g, d)

## Sells something from the stores to a passing buyer.
## What a passing dealer gives for a piece today.
static func sale(g: Dictionary, it: Dictionary) -> int:
	return maxi(1, roundi(Market.gear_price(g, it) * 0.55 * Mart.gear(g)))

static func sell(g: Dictionary, it: Dictionary) -> void:
	if not g.vault.has(it): return
	g.vault.erase(it)
	Market.earn(g, "Gear sold", sale(g, it))
	Clan.sold(g, it)
	if it.get("unique", ""):
		var rich: String = g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].wealth >= g.sects[b].wealth else b)
		Relics.goes(g, it.unique, rich, "Sold to the %s by the master of %s" % [Sects.ALL[rich].name, g.sect])
		Sim.say(g, "The %s bought %s before the ink was dry." % [Sects.ALL[rich].name, it.name], "info")

## Someone is gone. Loans go back; the rest passes to those they loved, or to the sect.
static func inherit(g: Dictionary, d: Dictionary, died: bool) -> void:
	Pact.parted(g, d, died)
	var heir := {}
	if died:
		for id: int in [d.partner, d.student]:
			if heir.is_empty(): heir = Person.any(g, id)
		for o: Dictionary in Person.everyone(g):
			if heir.is_empty() and d.id in o.parents: heir = o
		if heir.is_empty():
			for o: Dictionary in Person.everyone(g):
				if o.id != d.id and d.bonds.get(o.id, 0.0) >= 40 and (heir.is_empty() or d.bonds[o.id] > d.bonds.get(heir.id, 0.0)): heir = o
	var passed := []
	for it: Dictionary in all_of(d):
		if Relics.parted(g, d, it, died): continue
		if died and it.slot == "beast" and Beasts.orphan(g, d, it): continue
		if it.loan or it.get("unique", "") and not died or (died and heir.is_empty()):
			it.loan = false
			_offer(g, it)
		elif died:
			receive(g, heir, it)
			passed.append(it.name)
			if it.get("unique", ""): Relics.note(g, it.unique, "Left to %s by %s" % [heir.name, d.name])
	if died and heir.is_empty(): g.stock.spirit += int(d.purse)
	elif died: heir.purse += d.purse
	d.gear = {}
	d.bag = []
	if passed: Sim.say(g, "%s left %s to %s." % [d.name.get_slice(" ", 1), ", ".join(passed), heir.name.get_slice(" ", 1)], "info", heir.id)

# --- making ---

## The next piece to make: a slot kept below its target whose materials are in stock.
static func next_craft(g: Dictionary) -> String:
	for slot: String in Data.CRAFT: if wanted(g, slot): return slot
	return ""

## Whether a new piece is called for: the racks are short, or an outsider's order is not yet met.
static func wanted(g: Dictionary, slot: String) -> bool:
	if slot == "weapon" and Smithy.next(g): return true
	return _short(g, slot)

static func _short(g: Dictionary, slot: String) -> bool:
	if not Sim.can_afford(g, craft_cost(g, slot)): return false
	if g.smith[slot] > g.vault.filter(func(it: Dictionary) -> bool: return Arms.family(it.slot) == slot).size(): return true
	return g.market.orders.any(func(o: Dictionary) -> bool: return o.taken and o.kind == "gear" and o.what == slot and not Market.order_ready(g, o))

static func craft_cost(g: Dictionary, slot: String) -> Dictionary:
	var cost: Dictionary = Data.CRAFT[slot].cost.duplicate()
	var fine: int = Data.FINE[g.smith.fine][1]
	if fine: cost.spirit = fine
	return cost

## Chance in percent of each tier, for this maker and this care.
static func craft_odds(d: Dictionary, fine: int) -> Array:
	var mid: float = d.skills.craft * 0.13 + fine * 0.95 + d.stage * 0.08 + (0.6 if d.path == "cauldron" else 0.0) + (0.9 if d.traits.has("makerhand") else 0.0) + Halls.grade(d, "anvil") * 0.2 - 0.35
	var out := []
	var sum := 0.0
	for t in 5:
		var w := exp(-pow(t - mid, 2) * 1.6)
		out.append(w)
		sum += w
	return out.map(func(w: float) -> int: return roundi(w / sum * 100))

static func craft(g: Dictionary, d: Dictionary, slot: String) -> Dictionary:
	# What the smith was asked for goes first, then spares and orders, and then whoever stands there with empty hands.
	var job := Board.find(g, d.mission)
	if slot == "weapon" and not (job and job.kind == "craft" and job.what == slot) and not _short(g, slot):
		var who := Smithy.next(g)
		return Smithy.arm(g, d, who) if who else {}
	var cost := craft_cost(g, slot)
	if not Sim.can_afford(g, cost): return {}
	Sim.pay(g, cost)
	var roll := Rng.between(g, 0, 100)
	var tier := 0
	var odds := craft_odds(d, g.smith.fine)
	for t in 5:
		roll -= odds[t]
		if roll <= 0:
			tier = t
			break
	var great := Relics.forge(g, d, slot, tier)
	if great:
		Person.learn(d, "craft", 1.0)
		g.crafted += 1
		return great
	var iron := Ling.spend(g, "tools")
	if iron and Rng.chance(g, iron / 100.0): tier = mini(4, tier + 1)
	var place := Arms.next_place(g, slot)
	var it := Arms.finish(g, make(g, place, Rng.pick(g, Data.GEAR[place].keys()), tier, d.name, roll_grade(g, d.skills.craft + g.smith.fine * 3), Admission.best_root(d) if Rng.chance(g, 0.6) else ""), d)
	Person.learn(d, "craft", 1.0)
	Titles.did(d, "forge")
	g.crafted += 1
	Sim.say(g, "%s finished %s, a %s." % [d.name, it.name, tier_text(it)], "good" if tier >= 2 else "info", d.id)
	if tier >= 3:
		g.fame += tier
		Mind.remember(g, d, "pride", "I made %s with these hands" % it.name, 8)
	return it
