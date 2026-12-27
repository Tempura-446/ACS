class_name Captain
## The mind of an enemy captain: a very small neural network that learned to command by fighting (tests/train.gd).
## It sees what a captain on the field could see, and what their sect remembers of how we give orders. Nothing else.

const OUR := ["free", "hold", "charge", "captain", "back", "protect"]
const THEIR := ["lure", "brace", "screen", "press", "hunt"]
## The textbook reply to each of our orders. Every captain has read it; the network knows when not to follow it.
const BOOK := {"hold": "lure", "charge": "brace", "captain": "screen", "back": "press", "free": "hunt", "protect": "lure"}
static var trust := 1.4  ## in the book
const IN := 16
const HID := 10
const SIZE := (IN + 1) * HID + (HID + 1) * 5

## What each sect leans towards, whatever the situation. It keeps them from fighting alike.
const TEMPER := {"iron": {"press": 0.5}, "reed": {"lure": 0.5}, "cinder": {"hunt": 0.5}, "moss": {"brace": 0.5}, "kite": {"lure": 0.3, "hunt": 0.3}, "veil": {"hunt": 0.4, "lure": 0.2}, "crane": {"brace": 0.3, "lure": 0.2}, "ink": {"lure": 0.5}, "silk": {"lure": 0.4, "hunt": 0.2}, "night": {"press": 0.3, "hunt": 0.3}, "scale": {"brace": 0.4, "press": 0.2}, "maw": {"press": 0.6}}

## How they expect us to act next: what we do now, mixed with what we did after it in raids they have seen.
static func expect(g: Dictionary) -> Array:
	var now: String = g.battle.order
	var out := OUR.map(func(k: String) -> float: return 1.0 if k == now else 0.0)
	var ways: Dictionary = g.sects.get(g.raid_sect, {}).get("ways", {}).get(now, {})
	var all := 0.0
	for k: String in ways: all += ways[k]
	if all < 2: return out
	var trust := minf(0.6, all * 0.06)
	for i in OUR.size(): out[i] = out[i] * (1 - trust) + ways.get(OUR[i], 0.0) / all * trust
	return out

static func sees(g: Dictionary, head: Dictionary, ours: Array) -> Array:
	var n: int = g.enemies.size()
	var us := ours.size()
	var theirs: float = g.enemies.reduce(func(v: float, e: Dictionary) -> float: return v + e.hp, 0.0) / maxf(1, g.battle.strength)
	var health: float = ours.reduce(func(v: float, d: Dictionary) -> float: return v + d.hp / Person.max_hp(d), 0.0) / maxi(1, us)
	var low: float = ours.reduce(func(v: float, d: Dictionary) -> float: return minf(v, d.hp / Person.max_hp(d)), 1.0)
	var near: int = ours.filter(func(d: Dictionary) -> bool: return d.pos.distance_to(head.pos) < 3).size()
	var edge: float = ours.reduce(func(v: float, d: Dictionary) -> float: return v + Elements.standing(d, head.get("el", "")), 0.0) / maxi(1, us)
	return expect(g) + [theirs, health, low, head.hp / head.max_hp, minf(1, near / 4.0), clampf((n - us) / 4.0, -1, 1), 1.0 if g.battle.now.get("us", "") else 0.0, 1.0 if g.battle.now.get("them", "") else 0.0, edge, minf(1, (g.time - g.battle.start) / 240.0)]

static func scores(x: Array, w: PackedFloat32Array) -> Array:
	var mid := []
	var at := 0
	for i in HID:
		var v := w[at + IN]
		for k in IN: v += w[at + k] * x[k]
		at += IN + 1
		mid.append(tanh(v))
	var out := []
	for i in 5:
		var v := w[at + HID]
		for k in HID: v += w[at + k] * mid[k]
		at += HID + 1
		out.append(v)
	return out

## An order. On Gentle they often waver; on Merciless they nearly always trust their judgement, but never wholly.
static func choose(g: Dictionary, head: Dictionary, ours: Array) -> String:
	if g.battle.get("rule", false): return BOOK[g.battle.order]
	var w: PackedFloat32Array = g.battle.get("mind", CaptainMind.W)
	var x := sees(g, head, ours)
	var s := scores(x, w)
	for k in OUR.size(): s[THEIR.find(BOOK[OUR[k]])] += x[k] * trust
	var lean: Dictionary = TEMPER.get(g.raid_sect, {})
	var heat: float = [3.0, 0.7, 0.2][g.hard]
	var p := []
	var sum := 0.0
	for i in 5:
		s[i] += lean.get(THEIR[i], 0.0) * 0.4
	var top: float = s.max()
	for i in 5:
		p.append(exp((s[i] - top) / heat))
		sum += p[i]
	var roll := Rng.between(g, 0, sum)
	for i in 5:
		roll -= p[i]
		if roll <= 0: return THEIR[i]
	return THEIR[0]

## Word gets home of how we gave our orders: what followed what, from one sign of the captain's to the next, staying as we were included.
static func watch(g: Dictionary) -> void:
	var was: String = g.battle.foe.get("saw", "")
	var now: String = g.battle.order
	g.battle.foe.saw = now
	if was == "" or not g.sects.has(g.raid_sect): return
	var st: Dictionary = g.sects[g.raid_sect]
	if not st.has("ways"): st.ways = {}
	if not st.ways.has(was): st.ways[was] = {}
	for k: String in st.ways[was]: st.ways[was][k] *= 0.94
	st.ways[was][now] = st.ways[was].get(now, 0.0) + 1.0
