class_name Board
## Missions. Anyone may pin one up, with a reward from their own purse; the master may also ask one person directly.
## Nobody has to say yes: every answer comes from itemised reasons the player can read.

const BOSS := -1  ## `by` when the master posted it
const LASTS := 6  ## days a paper stays up
## verb: which deed counts. ask: what the poster must fill in. risk: whether it can hurt.
const KINDS := {
	"gather": {"name": "Gather", "verb": "gather", "ask": "res", "n": 20, "step": 5, "text": "Gather %d %s"},
	"brew": {"name": "Refine", "verb": "brew", "ask": "pill", "n": 1, "step": 1, "text": "Refine %d %s"},
	"craft": {"name": "Forge", "verb": "craft", "ask": "slot", "n": 1, "step": 1, "text": "Make %d %s"},
	"watch": {"name": "Stand watch", "verb": "watch", "ask": "", "n": 8, "step": 4, "text": "Stand watch for %d hours"},
	"train": {"name": "Train", "verb": "train", "ask": "", "n": 6, "step": 2, "text": "Train for %d hours"},
	"study": {"name": "Study", "verb": "study", "ask": "", "n": 6, "step": 2, "text": "Study for %d hours"},
	"meditate": {"name": "Meditate", "verb": "meditate", "ask": "", "n": 8, "step": 4, "text": "Meditate for %d hours"},
	"rest": {"name": "Take a rest", "verb": "visit", "ask": "", "n": 1, "step": 1, "text": "Take the day slowly"},
	"teach": {"name": "Teach", "verb": "teach", "ask": "person", "n": 1, "step": 1, "text": "Give %d lessons to %s"},
	"company": {"name": "Keep company", "verb": "chat", "ask": "person", "n": 1, "step": 1, "text": "Sit %d times with %s"},
	"spar": {"name": "Spar", "verb": "spar", "ask": "person", "n": 1, "step": 1, "text": "Spar %d times with %s"},
	"peace": {"name": "Make peace", "verb": "chat", "ask": "person", "n": 1, "step": 1, "text": "Make peace with %s"},
	"journey": {"name": "Journey", "verb": "journey", "ask": "site", "n": 1, "step": 1, "risk": true, "text": "Go to %s and come back with a story"},
	"hold": {"name": "Hold our land", "verb": "hold", "ask": "site", "n": 1, "step": 1, "risk": true, "text": "Hold %s against the %s"},
	"rescue": {"name": "Rescue", "verb": "rescue", "ask": "site", "n": 1, "step": 1, "risk": true, "text": "Bring %s home from %s"},
}

static func find(g: Dictionary, id: int) -> Dictionary:
	for m: Dictionary in g.board:
		if m.id == id: return m
	return {}

static func make(g: Dictionary, by: int, kind: String, what: Variant, n: int, pay: int, note := "") -> Dictionary:
	g.next_id += 1
	return {"id": g.next_id - 1, "by": by, "kind": kind, "what": what, "n": maxi(1, n), "have": 0.0, "pay": pay, "item": {}, "note": note, "taken": -1, "order": false, "official": by == BOSS, "until": g.time + maxi(LASTS, days(kind, what, n)) * Data.DAY}

## Roughly how many days one person needs for this, with everything else they do. Crystals are few and far apart.
static func days(kind: String, what: Variant, n: int) -> int:
	return 4 if kind != "gather" else maxi(4, ceili(n / {"spirit": 0.7, "ore": 0.7, "herbs": 2.0}.get(what, 3.0)))

static func text(g: Dictionary, m: Dictionary) -> String:
	var t: String = KINDS[m.kind].text
	match KINDS[m.kind].ask:
		"res": return t % [m.n, Data.RES_NAME[m.what].to_lower()]
		"pill": return t % [m.n, Data.PILLS[m.what].name.to_lower()]
		"slot": return t % [m.n, "weapon" if m.what == "weapon" else "set of armour"]
		"person":
			var who: String = Lives.short(Person.any(g, m.what)) if Person.any(g, m.what) else "someone gone"
			return t % who if m.kind == "peace" else (t % [m.n, who] if m.n > 1 else {"teach": "Give %s a lesson", "company": "Sit a while with %s", "spar": "Spar with %s"}[m.kind] % who)
		"site":
			var s := Region.site(g, m.what)
			if m.kind == "hold": return t % [s.name, Sects.ALL[s.threat.sect].name] if s.threat else "Hold %s against all comers" % s.name
			if m.kind == "rescue": return t % [m.note, s.name]
			return t % (s.name if s.known else "a place lost in mist")
	return t % m.n if "%d" in t else t

static func poster(g: Dictionary, m: Dictionary) -> String:
	if m.by == BOSS: return "The master"
	return Person.any(g, m.by).get("name", "Someone gone")

static func pay_text(m: Dictionary) -> String:
	var out := []
	if m.pay: out.append("%d spirit stone%s" % [m.pay, "" if m.pay == 1 else "s"])
	if m.item: out.append(m.item.name)
	return " and ".join(out) if out else "Thanks"

## Puts a paper up. The reward is set aside at once, so nobody can promise what they do not have.
static func post(g: Dictionary, m: Dictionary) -> bool:
	if m.official:
		if g.stock.spirit < m.pay: return false
		if m.pay: Market.spend(g, "Mission rewards", m.pay)
	else:
		var p := Person.find(g, m.by)
		if p.is_empty() or p.purse < m.pay: return false
		p.purse -= m.pay
	if m.item: g.vault.erase(m.item)
	g.board.append(m)
	return true

static func _refund(g: Dictionary, m: Dictionary) -> void:
	var p := Person.any(g, m.by)
	if m.official or p.is_empty(): Market.spend(g, "Mission rewards", -m.pay)
	else: p.purse += m.pay
	if m.item: g.vault.append(m.item)

static func remove(g: Dictionary, m: Dictionary) -> void:
	if not g.board.has(m): return
	g.board.erase(m)
	_refund(g, m)
	var d := Person.any(g, m.taken)
	if d and d.mission == m.id: d.mission = -1

# --- yes or no ---

## Every reason for and against, in the disciple's own words.
static func reasons(g: Dictionary, d: Dictionary, m: Dictionary, ordered: bool) -> Array:
	var why := []
	var t := Mind.temper(d)
	var k: String = m.kind
	why.append(["You are the master", 62] if ordered else ["It is there to be done", 34])
	if m.official: why.append(["I trust you" if d.loyal >= 50 else "Why should I, for this sect?", roundi((d.loyal - 50) * 0.7)])
	else:
		var by := Person.find(g, m.by)
		if by:
			var f := Mind.feeling(g, d, by)
			why.append([("I would do it for %s anyway" if f > 0 else "It is for %s, of all people") % Lives.short(by), clampi(roundi(f * 0.5), -50, 34)])
	var worth: float = m.pay + (Data.TIER_VALUE[m.item.tier] if m.item else 0)
	if worth: why.append(["The pay is good" if worth >= 4 else "It pays something", mini(34, roundi(worth * 4.5 * (1.3 - t.social * 0.5)))])
	if d.mission >= 0 and d.mission != m.id: why.append(["I have taken another paper already", -34])
	if d.hp < Person.max_hp(d) * 0.6: why.append(["I am still hurt", -32 if KINDS[k].has("risk") else -12])
	if d.rest < 30 or d.food < 25: why.append(["I am worn out", -14])
	if d.mood < 35: why.append(["My heart is not in it", -14])
	if d.refused >= 1 and ordered: why.append(["You have already asked me today", -10 * d.refused])
	if d.traits.has("diligent"): why.append(["I like to keep busy", 10])
	if d.rank >= 2 and k in ["gather", "watch"]: why.append(["This is beneath my rank", -22 if d.traits.has("proud") else -10])
	if d.wish and not d.wish.done and Mind._wished(d, KINDS[k].verb, m.what if KINDS[k].ask == "person" else -1): why.append(["I wanted to do it today anyway", 25])
	if not d.ambition_done and Mind.AMBITION_JOB[d.ambition] == KINDS[k].verb: why.append(["It is what I came here for", 14])
	var mine: Array = Halls.HALLS[d.hall].verbs if d.hall else []
	var verb: String = {"brew": "alchemy", "craft": "forge"}.get(k, KINDS[k].verb)
	if verb in mine: why.append(["It is my hall's kind of work", 14])
	elif d.hall and Halls.HALLS.values().any(func(h: Dictionary) -> bool: return verb in h.verbs): why.append(["There is a hall for that, and it is not mine", -6])
	if d.job: why.append(["I have a post to keep", -20 if KINDS[k].has("risk") else -8])
	match k:
		"brew": why.append(["I know the furnace" if d.skills.alchemy >= 4 else "I burn soup", 14 if d.skills.alchemy >= 4 else -12])
		"craft": why.append(["I know the hammer" if d.skills.craft >= 4 else "I have never held a hammer", 14 if d.skills.craft >= 4 else -8])
		"watch": if t.brave < 0.35: why.append(["The nights are very dark", -14])
		"rest": why.append(["A day of rest?", 40])
		"meditate": if Cultivation.is_full(d) or not Cultivation.grows(g, d): why.append(["I am already full of Qi", -60])
		"teach", "spar", "company", "peace":
			var o := Person.find(g, m.what)
			if o:
				var f := Mind.feeling(g, d, o)
				if k == "peace": why.append(["Not until they bow first", clampi(roundi(f * 0.4), -45, 0)])
				elif m.what != m.by: why.append(["I am fond of %s" % Lives.short(o) if f > 0 else "I can hardly look at %s" % Lives.short(o), clampi(roundi(f * 0.4), -45, 20)])
				if k == "teach" and o.stage >= d.stage: why.append(["What could I teach them?", -50])
	if KINDS[k].has("risk"):
		var s := Region.site(g, m.what)
		var odds := Region.odds(g, [d], s, KINDS[k].verb)
		why.append(["I like my chances" if odds >= 60 else "That place would eat me", clampi(roundi((odds - 60) * 0.6), -45, 14)])
		if t.brave > 0.62: why.append(["I am not afraid of a road", 14])
		elif t.brave < 0.35: why.append(["Must it be so far away?", -16])
		if t.curious > 0.62: why.append(["I want to see it", 14])
		if d.partner >= 0: why.append(["Someone is waiting for me at home", -8])
		if k == "rescue" and m.has("who"):
			var o := Person.any(g, m.who)
			if o: why.append(["%s would come for me" % Lives.short(o), clampi(roundi(Mind.feeling(g, d, o) * 0.6), -40, 60)])
	return why.filter(func(w: Array) -> bool: return w[1] != 0)

static func odds(g: Dictionary, d: Dictionary, m: Dictionary, ordered := false, extra := 0) -> int:
	return Mind.total(reasons(g, d, m, ordered), 3, 97, extra)

## Why this person cannot do it at all, or "".
static func problem(g: Dictionary, d: Dictionary, m: Dictionary) -> String:
	if d.downed: return "They cannot stand"
	if m.by == d.id: return "They posted it themselves"
	var spec: Dictionary = KINDS[m.kind]
	if spec.ask == "person" and (m.what == d.id or Person.find(g, m.what).is_empty()): return "Not with themselves" if m.what == d.id else "They are not here"
	var need: String = {"brew": "alchemy", "craft": "", "study": "library", "train": "yard"}.get(m.kind, "")
	if m.kind == "craft": need = Data.CRAFT[m.what].room
	if need and not g.rooms.any(func(r: Dictionary) -> bool: return r.type == need and r.done): return "Needs %s" % Data.a_room(need)
	if m.kind == "study" and d.insight >= 100: return "There is nothing left to read"
	if spec.has("risk"): return Region.problem(g, [d.id], Region.site(g, m.what), spec.verb)
	return ""

static func _because(s: String) -> String:
	return "" if not s else " " + s + ("" if s[-1] in ["?", "!", "."] else ".")

## The master asks one person. Returns {yes, line, why}.
static func order(g: Dictionary, d: Dictionary, m: Dictionary, insist := false) -> Dictionary:
	var why := reasons(g, d, m, true)
	if insist:
		why.append(["You are not asking any more", 30])
		Lives.loyalty(g, d, -7, "The master would not hear no")
	var yes := Rng.chance(g, Mind.total(why, 3, 97) / 100.0)
	why.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	if yes:
		if d.mission >= 0: _let_go(g, d)
		m.order = true
		_take(g, d, m)
		var good: Array = why.filter(func(w: Array) -> bool: return w[1] > 0 and w[0] != "You are the master")
		return {"yes": true, "line": Rng.pick(g, ["Yes, master.", "It will be done.", "I am already walking."]) + _because(good[0][0] if good else ""), "why": why}
	d.refused += 1
	var bad: Array = why.filter(func(w: Array) -> bool: return w[1] < 0)
	return {"yes": false, "line": Rng.pick(g, ["No, master.", "Ask someone else.", "Forgive me. Not this."]) + _because(bad[-1][0] if bad else "Not today"), "why": why}

static func _take(g: Dictionary, d: Dictionary, m: Dictionary) -> void:
	m.taken = d.id
	m.until = maxi(m.until, g.time + days(m.kind, m.what, m.n) * Data.DAY)
	d.mission = m.id
	d.task = {}

static func _let_go(g: Dictionary, d: Dictionary) -> void:
	var old := find(g, d.mission)
	d.mission = -1
	if old:
		old.taken = -1
		if old.order: remove(g, old)

## The paper someone standing at the board would take, if any.
static func choose(g: Dictionary, d: Dictionary) -> void:
	if Myself.is_me(d): return
	var best := {}
	var top := 44
	for m: Dictionary in g.board:
		if m.taken >= 0 or m.order or problem(g, d, m): continue
		var o := odds(g, d, m)
		if o > top and task(g, d, m):
			top = o
			best = m
	if best.is_empty() or not Rng.chance(g, top / 100.0): return
	_take(g, d, best)
	Sim.say(g, "%s took a paper from the board: %s." % [d.name, text(g, best).to_lower()], "info", d.id)

# --- doing it ---

## What to do next for a mission, in the same shape as Brain's options. {} when it cannot be done right now.
static func task(g: Dictionary, d: Dictionary, m: Dictionary) -> Dictionary:
	var out := {}
	match m.kind:
		"gather":
			if m.what == "herbs": out = {"kind": "forage", "pos": _wild(g, d), "left": 40, "extra": {}}
			else:
				var vowed := Four.vowed(g)
				var near := Crowd.nearest(g, d.pos, m.what, func(n: Dictionary) -> bool: return not (vowed and n.kind == "tree"))
				# Only what lies very far off, or comes along with something else, needs the whole valley searched.
				for n: Dictionary in (g.nodes if near.is_empty() else []):
					var def: Dictionary = Data.NODES[n.kind]
					if n.regrow > g.time or not (def.res == m.what or def.has(m.what)) or n.kind == "tree" and vowed: continue
					if near.is_empty() or d.pos.distance_squared_to(Vector2(n.x, n.y)) < d.pos.distance_squared_to(Vector2(near.x, near.y)): near = n
				if near: out = {"kind": "gather", "pos": Vector2i(near.x, near.y), "left": Data.NODES[near.kind].work, "extra": {"node": near.id}}
		"brew":
			var r := Brain._open(g, "alchemy", d)
			if r and Sim.can_afford(g, Data.PILLS[m.what].cost): out = {"kind": "alchemy", "pos": Brain._spot(g, r[0]), "left": Data.PILLS[m.what].work, "extra": {"room": r[0].id, "pill": m.what}}
		"craft":
			var r := Brain._open(g, Data.CRAFT[m.what].room, d)
			if r and Sim.can_afford(g, Items.craft_cost(g, m.what)): out = {"kind": "forge", "pos": Brain._spot(g, r[0]), "left": Data.CRAFT[m.what].work, "extra": {"room": r[0].id, "slot": m.what}}
		"watch":
			var a := float((int(m.id) * 97 + int(g.time / 200) * 131) % 360)
			var p := World.center(g) + Vector2i((Vector2.from_angle(deg_to_rad(a)) * 9).round())
			out = {"kind": "watch", "pos": p if World.reachable(g, p.x, p.y) else World.center(g), "left": Data.HOUR * 2, "extra": {}}
		"train", "study":
			var r := Brain._open(g, "yard" if m.kind == "train" else "library", d)
			if r: out = {"kind": m.kind, "pos": Brain._spot(g, r[0]), "left": Data.HOUR * 2, "extra": {"room": r[0].id}}
		"meditate":
			for o: Dictionary in Brain._practice(g, d, true): if o.kind == "meditate": out = o
		"rest":
			if g.wonders: out = {"kind": "visit", "pos": Vector2i(g.wonders[0].x, g.wonders[0].y + 1), "left": 60, "extra": {"wonder": g.wonders[0].kind}}
		"teach", "company", "spar", "peace":
			var o := Person.find(g, m.what)
			if o and Mind.reachable(o): out = {"kind": KINDS[m.kind].verb, "pos": Vector2i(o.pos.round()), "left": 36, "extra": {"with": o.id, "tries": 0, "peace": m.kind == "peace"}}
		"journey", "hold", "rescue":
			if problem(g, d, m) == "": out = {"kind": "depart", "pos": World.center(g) + Vector2i(0, 6), "left": 4, "extra": {"site": m.what, "aim": KINDS[m.kind].verb, "mission": m.id}}
	if out:
		out.prio = 8.0 if m.order else 5.5
		out.note = "I gave my word"
		out.extra.for_mission = m.id
	return out

## Two people with long days hardly ever finish at the same hour, so whoever gave their word goes over
## as soon as both are up and about, and leaves other work for later.
static func meet(g: Dictionary) -> void:
	if g.enemies or g.raiding: return
	for m: Dictionary in g.board:
		if m.taken < 0 or KINDS[m.kind].ask != "person": continue
		var d := Person.find(g, m.taken)
		if d.is_empty() or d.task.has("for_mission") or not Mind.reachable(d) or problem(g, d, m): continue
		var t := task(g, d, m)
		if t: Brain._start(g, d, t.kind, t.pos, t.left, t.extra)

static func _wild(g: Dictionary, d: Dictionary) -> Vector2i:
	for _i in 30:
		var p := Vector2i((d.pos + Vector2.from_angle(Rng.between(g, 0, TAU)) * Rng.between(g, 5, 13)).round())
		if World.reachable(g, p.x, p.y) and not World.room_at(g, p): return p
	return World.center(g)

## Someone did something. If it is what their paper asks for, it counts.
static func did(g: Dictionary, d: Dictionary, verb: String, what: Variant = "", n := 1.0) -> void:
	var m := find(g, d.mission)
	if m.is_empty() or KINDS[m.kind].verb != verb: return
	if KINDS[m.kind].ask and typeof(m.what) == typeof(what) and m.what != what or KINDS[m.kind].ask and typeof(m.what) != typeof(what): return
	m.have += n
	if m.have >= m.n - 0.01: finish(g, d, m)

static func finish(g: Dictionary, d: Dictionary, m: Dictionary) -> void:
	g.board.erase(m)
	d.mission = -1
	g.tasks_done += 1
	d.purse += m.pay
	if m.item: Items.receive(g, d, m.item)
	Person.feel(g, d, "A task well done", 6, 1.5)
	Sim.say(g, "%s has finished: %s. Reward: %s." % [d.name, text(g, m).to_lower(), pay_text(m).to_lower()], "good", d.id)
	if m.official: Lives.loyalty(g, d, 3 + (2 if m.pay or m.item else 0), "I did what was asked, and it was noticed")
	var by := Person.find(g, m.by)
	if by and by.id != d.id:
		Person.change_bond(g, d, by, 9)
		Mind.remember(g, by, "kind", "%s answered my paper on the board" % Lives.short(d), 5, d.id)
		if m.kind == "brew" and m.what == "heal" and g.pills.heal > 0:
			g.pills.heal -= 1
			by.hp = minf(Person.max_hp(by), by.hp + 60)

# --- who posts what ---

static func daily(g: Dictionary) -> void:
	for m: Dictionary in g.board.duplicate():
		var gone: bool = KINDS[m.kind].ask == "person" and Person.any(g, m.what).is_empty() or m.by >= 0 and Person.any(g, m.by).is_empty()
		if m.kind == "hold" and not Region.site(g, m.what).threat: gone = true
		var d := Person.any(g, m.taken)
		if m.taken >= 0 and d.is_empty(): m.taken = -1
		if g.time < m.until and not gone: continue
		if d and Person.find(g, d.id).is_empty(): continue
		if d and not gone:
			Sim.say(g, "%s ran out of days for a task: %s." % [d.name, text(g, m).to_lower()], "bad", d.id)
			if m.official: Lives.loyalty(g, d, -2, "I let the master down")
		remove(g, m)
	if g.goal < 4: return
	for d: Dictionary in Person.folk(g):
		if g.board.size() >= 9: return
		if g.board.any(func(m: Dictionary) -> bool: return m.by == d.id): continue
		var m := _elder_wants(g, d) if d.rank >= 2 and g.rules.elders and Rng.chance(g, 0.4) else {}
		if m.is_empty() and Rng.chance(g, 0.22): m = _wants(g, d)
		if m and post(g, m): Sim.say(g, "%s pinned a paper to the board: %s. %s." % [d.name, text(g, m).to_lower(), pay_text(m)], "info", d.id)

## High ranks look after the sect, and may spend a little of its money on it.
static func _elder_wants(g: Dictionary, d: Dictionary) -> Dictionary:
	var pay: int = mini(3, int(g.stock.spirit / 10))
	var m := {}
	for res: String in ["wood", "stone", "herbs"]:
		if m.is_empty() and g.stock[res] < 15: m = make(g, d.id, "gather", res, 15, pay, "The stores are low")
	if m.is_empty() and Rng.chance(g, 0.4): m = make(g, d.id, "watch", "", 8, pay, "I do not like the look of the pass")
	if m.is_empty():
		var weak: Array = Person.folk(g).filter(func(o: Dictionary) -> bool: return o.id != d.id and o.stage + 2 <= d.stage)
		if weak: m = make(g, d.id, "teach", Rng.pick(g, weak).id, 1, pay, "They have promise. Someone should tell them how to use it")
	if m: m.official = true
	return m

## Ordinary wants of ordinary people, paid from their own purse.
static func _wants(g: Dictionary, d: Dictionary) -> Dictionary:
	var pay := mini(int(d.purse), 1 + int(d.purse / 4))
	var t := Mind.temper(d)
	var has := func(type: String) -> bool: return g.rooms.any(func(r: Dictionary) -> bool: return r.type == type and r.done)
	var picks := []
	if has.call("alchemy") and d.hp < Person.max_hp(d) * 0.7: picks.append(["brew", "heal", 1, "It only hurts when I breathe"])
	if has.call("forge") and not d.gear.has("weapon"): picks.append(["craft", "weapon", 1, "I am tired of hitting things with a broom"])
	if has.call("loom") and not d.gear.has("armor"): picks.append(["craft", "armor", 1, "My robe has more wind in it than cloth"])
	if d.mood < 45 or t.social > 0.65: picks.append(["company", d.id, 1, "Bring tea. Or do not talk. Either is fine"])
	if t.brave > 0.55 and g.goal >= 6: picks.append(["spar", d.id, 1, "I will go easy. I will not go easy"])
	if d.stage < 4 and Person.folk(g).any(func(o: Dictionary) -> bool: return o.stage > d.stage + 1): picks.append(["teach", d.id, 1, "I have been stuck on the same breath for a week"])
	if t.curious > 0.5 and Region.open(g):
		var far: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return not s.known and Region.hours(s) < 26)
		if far: picks.append(["journey", Rng.pick(g, far).id, 1, "There is a light out there at night. Somebody go and look"])
	if d.traits.has("gluttonous") or d.ambition == "alchemist": picks.append(["gather", "herbs", 4, "For a recipe. Do not ask"])
	if picks.is_empty(): return {}
	var p: Array = Rng.pick(g, picks)
	return make(g, d.id, p[0], p[1], p[2], pay, p[3])
