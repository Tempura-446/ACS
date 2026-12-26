class_name Hardship
## Bad seasons. Each is announced two days ahead, lasts about a week, and can be prepared for.

const LIST := {
	"drought": {"name": "Drought", "air": 4.0, "sign": "The stream is a thread, and the frogs have stopped", "text": "Rice grows at a third of its pace", "ready": "Buy rice, cook ahead, and stop selling it", "field": 0.34, "good": "rice", "price": 1.7, "when": ["Spring", "Summer", "Late summer"]},
	"blight": {"name": "Blight", "sign": "Grey spots on the undersides of the leaves", "text": "Herb gardens grow at a third of their pace", "ready": "Refine what you need now, and keep herbs back", "garden": 0.34, "good": "herbs", "price": 1.7, "when": ["Spring", "Summer", "Late summer", "Autumn"]},
	"frost": {"name": "Hard frost", "air": -8.0, "sign": "Birds are leaving that never leave", "text": "Stoves burn timber every night. Without it people freeze", "ready": "Stack timber: about %d for the whole of it", "good": "wood", "price": 1.5, "when": ["Autumn", "Winter"]},
	"thin": {"name": "Thin veins", "sign": "The crystals have gone dull overnight", "text": "Qi gathers 25% slower and crystals yield half", "ready": "Set spirit stones aside for payday", "qi": -25, "vein": 0.5, "when": ["Spring", "Summer", "Late summer", "Autumn", "Winter"]},
	"fever": {"name": "Valley fever", "sign": "Two villages have hung red cloth on their doors", "text": "Every night some of us fall ill. A mending pill cures one person", "ready": "Keep mending pills ready", "good": "pills", "price": 1.6, "when": ["Late summer", "Autumn", "Winter"]},
}
const DAYS := [5, 6, 8]
const GAP := [[24, 34], [15, 22], [7, 11]]  ## days from the end of one to the signs of the next
const ROOM := 70  ## how much rice and how many herbs keep without a treasury when times are merciless

static func active(g: Dictionary) -> bool:
	return not g.want.is_empty() and g.time >= g.want.from

static func mod(g: Dictionary, key: String, normal: float) -> float:
	return LIST[g.want.id].get(key, normal) if active(g) else normal

## Timber the stoves will eat in one night.
static func fuel(g: Dictionary) -> int:
	return ceili(g.disciples.size() * [0.7, 1.0, 1.6][g.hard])

static func ready_text(g: Dictionary) -> String:
	var t: String = LIST[g.want.id].ready
	return t % (fuel(g) * DAYS[g.hard]) if t.contains("%d") else t

static func text(g: Dictionary) -> String:
	if g.want.is_empty(): return ""
	var def: Dictionary = LIST[g.want.id]
	if active(g): return "%s, %d days left. %s." % [def.name, ceili((g.want.until - g.time) / float(Data.DAY)), def.text]
	return "%s in %d days. %s." % [def.name, ceili((g.want.from - g.time) / float(Data.DAY)), ready_text(g)]

static func daily(g: Dictionary) -> void:
	_spoil(g)
	if g.want:
		if not g.want.get("begun", false) and active(g):
			g.want.begun = true
			Sim.say(g, "%s. %s." % [LIST[g.want.id].name, LIST[g.want.id].text], "bad")
		if g.time >= g.want.until:
			Sim.say(g, "The %s is over." % LIST[g.want.id].name.to_lower(), "good")
			g.want = {}
			g.next_want = g.time + Rng.i(g, GAP[g.hard][0], GAP[g.hard][1]) * Data.DAY
			return
		if active(g): _bite(g)
		return
	if g.goal < 5 or g.time < g.next_want: return
	var now: String = Cultivation.season(g)[0]
	var pool: Array = LIST.keys().filter(func(id: String) -> bool: return now in LIST[id].when and id != g.last_want)
	var id: String = Rng.pick(g, pool)
	g.last_want = id
	g.want = {"id": id, "from": g.time + 2 * Data.DAY, "until": g.time + (2 + DAYS[g.hard]) * Data.DAY}
	Sim.say(g, "%s. The old hands expect %s in two days. %s." % [LIST[id].sign, LIST[id].name.to_lower(), ready_text(g)], "bad")

static func _bite(g: Dictionary) -> void:
	if g.want.id == "frost":
		var need := fuel(g)
		var have := mini(need, int(g.stock.wood))
		g.stock.wood -= have
		if have == need: return
		var cold: Array = g.disciples.duplicate()
		cold.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp < b.hp)
		cold = cold.slice(0, ceili(cold.size() * (1.0 - have / float(need))))
		for d: Dictionary in cold:
			Person.feel(g, d, "A night without fire", -12, 1.5)
			d.hp = maxf(8, d.hp - Person.max_hp(d) * 0.18)
			d.rest = maxf(0, d.rest - 25)
		Sim.say(g, "The timber ran out before morning. %s froze through the night." % Region.names(cold.slice(0, 3)), "bad")
	elif g.want.id == "fever":
		var ill := []
		for d: Dictionary in g.disciples:
			if not Rng.chance(g, [0.12, 0.2, 0.32][g.hard] * (0.5 if d.traits.has("hardy") else 1.0)): continue
			if g.pills.heal > 0:
				Furnace.swallow(g, d, "heal")
				continue
			d.hp = maxf(6, d.hp - Person.max_hp(d) * 0.42)
			d.rest = maxf(0, d.rest - 35)
			Person.feel(g, d, "Feverish", -8, 2)
			ill.append(d)
		if ill: Sim.say(g, "%s went down with the fever in the night, and there were no mending pills left." % Region.names(ill.slice(0, 3)), "bad")

## Merciless stores leak: what is piled up without a treasury goes bad.
static func _spoil(g: Dictionary) -> void:
	if g.hard < 2: return
	var most := ROOM * (3 if Halls.has_room(g, "treasury") else 1)
	var lost := {}
	for res: String in ["rice", "herbs"]:
		var n := int((g.stock[res] - most) * 0.15)
		if n < 1: continue
		g.stock[res] -= n
		lost[res] = n
	if lost and int(g.time / Data.DAY) % 5 == 0: Sim.say(g, "Mice and damp took %s. %s" % [Sim.cost_text(lost), "Sell some of it." if Halls.has_room(g, "treasury") else "A treasury would keep three times as much."], "info")
