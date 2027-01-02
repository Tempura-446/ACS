class_name Trib
## The heavenly tribulation: nine strikes, one decision before each.

const STRIKES := [14, 16, 18, 24, 26, 28, 36, 40, 46]
const STANCES := {
	"endure": ["Endure", "Take the strike as it comes"],
	"guard": ["Circulate Qi", "Spend 20 Qi to halve the strike"],
	"temper": ["Embrace the lightning", "Later strikes hurt 6% less, finer core"],
	"burn": ["Burn spirit stones", "Every time it takes twice as many"],
}

static func altar(g: Dictionary) -> Dictionary:
	var best := {}
	for r: Dictionary in g.rooms:
		if r.type == "altar" and r.done and (best.is_empty() or FengShui.score(g, r).score > FengShui.score(g, best).score): best = r
	return best

static func ready(g: Dictionary, d: Dictionary) -> bool:
	return d.stage >= 6 and Cultivation.grows(g, d) and Cultivation.is_full(d) and not d.downed and not altar(g).is_empty() and g.trib.is_empty() and g.bout.is_empty() and g.enemies.is_empty()

## Damage reductions in percent, itemised.
static func wards(g: Dictionary, d: Dictionary, pill: bool) -> Array:
	var a := altar(g)
	var out := []
	if a: out.append(["Thunder altar", clampi(10 + int(FengShui.score(g, a).score * 0.3), 0, 30)])
	if a and Works.WARD[Works.grade(a)]: out.append(["%s altar" % Works.NAMES[Works.grade(a)], Works.WARD[Works.grade(a)]])
	if pill: out.append(["Thunder-ward pill", roundi(20 * Furnace.FINER[Furnace.best(g, "thunder")])])
	if d.law == "mountain": out.append(["Still Mountain Canon", 8])
	if d.traits.has("serene"): out.append(["Serene", 5])
	if d.path == "body": out.append(["The Mountain Body", 10])
	if d.gear.has("armor") and d.gear.armor.tier: out.append([d.gear.armor.name, d.gear.armor.tier * 2])
	if roundi(Stats.edge(d, "will") * 0.8): out.append(["Will %d" % Stats.of(d, "will"), roundi(Stats.edge(d, "will") * 0.8)])
	if d.traits.has("skyfriend"): out.append(["Friend of thunder", 20])
	if Relics.has(d, "eel"): out.append(["Lightning knows this skin", 25])
	if d.get("clear_sky", false): out.append(["The sky knows their name", 35])
	if Fate.sum(g, "ward"): out.append(["Our fate", int(Fate.sum(g, "ward"))])
	if Relics.weight(g): out.append(["Heaven counts our treasures", -12 * Relics.weight(g)])
	if Person.sum(d, "trib"): out.append(["Law, body and runes", roundi(Person.sum(d, "trib"))])
	if d.stage > 6 and Golden.number(d.core) in [1, 2, 3]: out.append(["A core of the %s" % Data.CORES[d.core][0], 12 - Golden.number(d.core) * 3])
	if Zodiac.perilous(g, d): out.append(["Their own year 本命年", -10])
	if d.demon >= 30: out.append(["Inner demon", -int(d.demon * 0.15)])
	out.append_array(Beyond.beside(g, d))
	out.append_array(Reckon.wards(g, d))
	return out

static func start(g: Dictionary, d: Dictionary, pill: bool, gold := false) -> void:
	if not ready(g, d): return
	pill = pill and g.pills.thunder > 0
	var ward := 0
	for w: Array in wards(g, d, pill): ward += w[1]
	gold = gold and g.pills.gold > 0 and d.stage == 6
	var base := Golden.points(g, d, gold) if d.stage == 6 else 0
	if pill: Furnace.swallow(g, d, "thunder")
	if gold: Furnace.swallow(g, d, "gold")
	Reckon.begun(g)
	ward = mini(ward, 85)
	d.erase("clear_sky")
	d.task = {}
	var a := altar(g)
	d.pos = Vector2(a.x + 1.5, a.y + 1.5).floor()
	g.trib = {"who": d.id, "hp": d.hp, "max_hp": Person.max_hp(d), "qi": 100, "wave": 0, "temper": 0, "stage": d.stage, "ward": ward, "ready": base, "result": "", "last": "Clouds coil above the altar. The first strike is gathering."}

static func expected(g: Dictionary, t: Dictionary, stance: String) -> Array:
	var face := Beyond.weight(g, t)
	var v: float = face[0] * STRIKES[t.wave] * (1.0 - Beyond.ward(t) / 100.0) * (1.0 - 0.06 * t.temper) * (1.0 + 0.12 * (t.get("stage", 6) - 6))
	if stance == "guard": v *= 0.5
	if stance == "temper": v *= Beyond.temper_hurt(t)
	if stance == "burn": v *= 0.35
	return [roundi(v * (1.0 - face[1])), roundi(v * (1.0 + face[1]))]

## `caught` is how well the master's hand met the bolt, from 0 to 1.
static func strike(g: Dictionary, stance: String, caught := 0.0) -> void:
	var t: Dictionary = g.trib
	if t.is_empty() or t.result or (stance == "guard" and t.qi < Beyond.guard_cost(t)) or (stance == "burn" and not Reckon.can_burn(g, t)): return
	var e := expected(g, t, stance)
	var dmg := roundi(Rng.i(g, e[0], e[1]) * (1.0 - Baton.CATCH * clampf(caught, 0, 1)))
	if stance == "guard": t.qi -= Beyond.guard_cost(t)
	if stance == "burn": Reckon.burn(g, t)
	t.hp -= dmg
	t.wave += 1
	if stance == "temper" and t.hp > 0: t.temper += 1
	t.last = "Strike %d lands for %d." % [t.wave, dmg]
	var d := Person.find(g, t.who)
	if t.wave >= 9 or t.hp <= 0: d.erase("robe")
	if t.hp <= 0 and Relics.saves(g, d):
		t.hp = 1
		t.result = "withdrew"
		t.last = "The strike lands, and finds something else to kill. %s wakes on the grass beside the altar." % d.name
		d.hp = 1.0
		d.qi *= 0.5
	elif t.hp <= 0:
		t.hp = 0
		t.result = "dead"
		t.last = "%s is gone, and the clouds with them." % d.name
		Sim.say(g, "%s perished under the heavenly tribulation." % d.name, "bad")
		Person.remove(g, d, true)
	elif t.wave >= 9:
		t.result = "core"
		Pact.live(g, d, "storm")
		Charts.hook(g, "thunder")
		if d.stage > 6:
			d.stage += 1
			d.qi = 0.0
			d.hp = maxf(t.hp, 1)
			g.fame += 10
			t.last = "The clouds part. %s has reached %s." % [d.name, Data.STAGES[d.stage].name]
			Sim.say(g, "%s survived another tribulation and reached %s." % [d.name, Data.STAGES[d.stage].name], "good", d.id)
			Beyond.opened(g, d)
			return
		d.stage = 7
		Golden.form(g, d, t)
		d.qi = 0.0
		d.hp = maxf(t.hp, 1)
		t.last = "The clouds part. A %s golden core of the %s turns in %s's dantian." % [d.core.to_lower(), Data.CORES[d.core][0], d.name]
		Sim.say(g, "%s survived the tribulation and formed a %s golden core." % [d.name, d.core.to_lower()], "good", d.id)
		g.won = true
		Endless.begin(g)
		for o: Dictionary in g.disciples: Person.feel(g, o, "Our sect has a Golden Core", 15, 10)

static func withdraw(g: Dictionary) -> void:
	var t: Dictionary = g.trib
	if t.is_empty() or t.result: return
	var d := Person.find(g, t.who)
	t.result = "withdrew"
	t.last = "%s steps off the altar alive. Half their Qi is lost." % d.name
	d.hp = maxf(1, t.hp)
	d.qi *= 0.5
	Person.scar(g, d, "meridian")

static func close(g: Dictionary) -> void:
	if g.trib and g.trib.result: g.trib = {}
