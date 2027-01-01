class_name Bygone
## Another life 来生: a sect founded in the world an earlier one left behind, some hundred years later.
##
## `will(g)` gathers what a sect leaves: its name and banner, its master, its best weapon, and the people who were dear to them.
## Cycle keeps the last few. In the new world that is
##   the old sect itself, one of the great sects if it was still standing, or else its ruins,
##   a tomb with three things in it, one for each visit,
##   the old faces, born again one after another (Souls does the searching and the remembering),
##   and a fate for this life (LIVES), which changes how it has to be played.
## Whoever can show three signs of who they once were decides what becomes of the old house.
##
## g.bygone = {rng, will, years, site, sect ("" when it fell), dug [THINGS], visits, key, signs [SIGNS], wait [{at, t}], souls [tablet ids], life, done}
## Its chances are its own. A game without a past has no g.bygone, and nothing here does anything.

const KEEP := 6  ## how many sects the book remembers
const SOULS := 4
const NEED := 3  ## signs before the old house believes it
const RISK := [0, 30, 55]  ## percent, by how often the tomb was opened
const KEY := 20  ## what knowing the way takes off that
const MOST := 12  ## people, when a handful was the promise
const DREAM := 2.5  ## days before the first dream. It also waits until the mist has left the pass
const THINGS := {
	"blade": {"name": "The blade", "han": "剑", "el": "metal"},
	"seal": {"name": "The seal", "han": "印", "el": "earth"},
	"book": {"name": "The book", "han": "书", "el": "wood"},
}
const SIGNS := {
	"blade": {"name": "Your old blade", "how": "Bring it home from the tomb"},
	"seal": {"name": "Your old seal", "how": "Bring it home from the tomb"},
	"book": {"name": "Your own handwriting", "how": "Bring the book home from the tomb"},
	"face": {"name": "Somebody who remembers you", "how": "An old face remembers everything"},
	"self": {"name": "Your own memory", "how": "It comes back slowly, and faster with every old thing you find"},
}
## do: numbers are read through Fate.sum, like a fate card.
const LIVES := {
	"few": {"name": "A Handful", "han": "知己", "glyph": "寡", "el": "water", "text": "Never more than 12 people. They learn 40% faster, hit 30% harder and work 40% faster", "do": {"qi": 40, "hit": 30, "work": 40}},
	"many": {"name": "Ten Thousand Lamps", "han": "万家", "glyph": "众", "el": "wood", "text": "Three more people on the first day, and twice as many at the spring gate. Everybody learns 20% slower", "do": {"qi": -20, "work": 10}},
	"war": {"name": "Fed by War", "han": "战养", "glyph": "战", "el": "fire", "text": "Attacks come far sooner. Every one beaten back brings spirit stones and insight. Whatever we sell brings 40% less", "do": {"coin": -40, "hit": 10}},
	"glass": {"name": "Glass and Thunder", "han": "琉璃", "glyph": "雷", "el": "metal", "text": "We hit 60% harder, and are hit 40% harder", "do": {"hit": 60, "take": -40}},
	"abacus": {"name": "The Abacus", "han": "算盘", "glyph": "商", "el": "earth", "text": "Whatever we sell brings 50% more. We hit 20% softer, and breakthroughs are 8% less likely", "do": {"coin": 50, "hit": -20, "break": -8}},
	"against": {"name": "Against Heaven", "han": "逆天", "glyph": "逆", "el": "fire", "text": "Everybody learns 50% faster. Breakthroughs are 12% less likely, and heaven strikes harder at whoever rises", "do": {"qi": 50, "break": -12, "ward": -20}},
	"bare": {"name": "Empty Hands", "han": "清修", "glyph": "空", "el": "water", "text": "Whatever we sell brings 70% less. Inner demons fade by themselves, and everybody learns 25% faster", "do": {"coin": -70, "demon": -5, "qi": 25}},
	"lone": {"name": "The Lonely Peak", "han": "独尊", "glyph": "孤", "el": "metal", "text": "You learn twice as fast and hit 80% harder. Everybody else learns 20% slower and hits 15% softer", "do": {}},
	"debt": {"name": "Unfinished Business", "han": "宿缘", "glyph": "缘", "el": "earth", "text": "Twice as many old faces, and they remember sooner. So do your old enemies, and they are stronger now", "do": {}},
}

# --- what a sect leaves ---

## Old enough to be remembered.
static func ready(g: Dictionary) -> bool:
	return g.has("me") and (g.lost or g.won or g.goal >= 8 or g.get("story", {}).get("ending", "") != "")

static func id_of(g: Dictionary) -> String: return "%d:%s" % [int(g.seed), g.sect]

static func will(g: Dictionary) -> Dictionary:
	var ending: String = g.get("story", {}).get("ending", "")
	var me := Myself.of(g)
	var friend := ""
	var foe := ""
	for id: String in g.sects:
		if id == Demonic.SECT: continue
		if g.sects[id].rel >= 30 and (not friend or g.sects[id].rel > g.sects[friend].rel): friend = id
		if g.sects[id].rel <= -25 and (not foe or g.sects[id].rel < g.sects[foe].rel): foe = id
	return {
		"id": id_of(g), "sect": g.sect, "master": g.me.name, "look": g.me.look, "days": int(g.time / Data.DAY) + 1, "stood": not g.lost and ending != "fall",
		"side": -1 if g.get("creed", "") == "demonic" or g.virtue < -25 else (1 if g.virtue >= 0 else 0), "el": Admission.best_root(me if me else {"roots": g.me.roots}),
		"might": clampf(50.0 + g.goal * 2.0 + g.fame * 0.1, 50, 95), "friend": [friend, Sects.ALL[friend].name] if friend else [], "foe": [foe, Sects.ALL[foe].name] if foe else [],
		"blade": _blade(g), "me": _trim(me) if me else {}, "souls": _dear(g, me),
	}

## What has to be known of somebody to recognise them again.
static func _trim(d: Dictionary) -> Dictionary:
	var out := {}
	for k: String in ["id", "name", "look", "roots", "flair", "six", "stage", "law", "skills", "traits", "bonds"]: if d.has(k): out[k] = d[k].duplicate(true) if d[k] is Dictionary or d[k] is Array else d[k]
	return out

## Those the master was closest to, and those who got furthest. The dead count as well.
static func _dear(g: Dictionary, me: Dictionary) -> Array:
	var all: Array = Person.folk(g).filter(func(d: Dictionary) -> bool: return not Myself.is_me(d) and Lives.age(g, d) >= 16)
	for t: Dictionary in g.get("tablets", []): if t.state == "rest" and t.person.has("six") and t.person.has("skills"): all.append(t.person)
	var v := {}
	for d: Dictionary in all:
		v[d.id] = maxf(me.get("bonds", {}).get(d.id, 0.0), d.get("bonds", {}).get(me.get("id", -1), 0.0)) + d.stage * 9.0 + (40.0 if d.get("spouse", false) else 0.0) + (25.0 if d.get("mine", false) else 0.0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return v[a.id] > v[b.id] if v[a.id] != v[b.id] else a.id < b.id)
	return all.slice(0, SOULS * 2).map(func(d: Dictionary) -> Dictionary:
		var out := _trim(d)
		out.dear = maxf(me.get("bonds", {}).get(d.id, 0.0), d.get("bonds", {}).get(me.get("id", -1), 0.0))
		return out)

static func _blade(g: Dictionary) -> Dictionary:
	var best := {}
	var most := -1.0
	var all: Array = g.vault.duplicate()
	for d: Dictionary in Person.everyone(g): all.append_array(Items.all_of(d))
	for it: Dictionary in all:
		if it.slot != "weapon" or it.get("unique", ""): continue
		var v: float = it.tier * 10.0 + it.grade * 2.0 + it.get("bound", {}).get("lv", 0) * 6.0 + (15.0 if it.has("famed") else 0.0)
		if v > most:
			most = v
			best = it
	if best.is_empty(): return {}
	var it := best.duplicate(true)
	if it.has("bound"):
		var by := Person.any(g, it.bound.who)
		it.past = {"name": Lives.short(by) if by else g.me.name, "lv": it.bound.lv, "moves": it.bound.moves.duplicate(), "of": []}
	elif it.has("past"): it.past.of = []
	for k: String in ["bound", "held", "grief", "chose", "kept"]: it.erase(k)
	it.merge({"loan": false, "hidden": false}, true)
	return it

# --- the first day of another life ---

## Three fates to choose from.
static func deal() -> Array:
	var all: Array = LIVES.keys()
	all.shuffle()
	return all.slice(0, 3)

static func begin(g: Dictionary, w: Dictionary, life := "") -> void:
	if w.is_empty(): return
	var b := {"rng": (int(g.seed) * 6151 + 2957) & 0xffffffff, "will": w.duplicate(true), "years": 0, "site": -1, "sect": "", "dug": [], "visits": 0, "key": false, "signs": [], "wait": [], "souls": [], "life": life if LIVES.has(life) else "", "done": ""}
	g.bygone = b
	b.years = Rng.i(b, 12, 40) * 10
	if w.stood: _house(g, b)
	_tomb(g, b)
	_faces(g, b)
	_self(g, b)
	for x: Array in [["friend", 25.0, "Their oldest book speaks well of %s"], ["foe", -25.0, "Their oldest book has a page about %s, and it is not a kind one"]]:
		var o: Array = w[x[0]]
		if o and g.sects.has(o[0]) and o[0] != b.sect and Sects.ALL[o[0]].name == o[1]: Sects.change(g, o[0], x[1] * (1.6 if life == "debt" and x[0] == "foe" else 1.0), x[2] % w.sect)
	if w.blade.has("famed") and w.blade.famed not in g.arms.famed: g.arms.famed.append(w.blade.famed)
	match life:
		"many":
			for i in 3: Admission.join(g, Admission.applicant(g))
			g.stock.rice += 24
		"debt":
			for id: String in g.sects: if g.sects[id].rel < 0: g.sects[id].power += 20
			if Story.open(g): g.story.foe_might += 15

## The old sect sits on one of the great peaks now.
static func _house(g: Dictionary, b: Dictionary) -> void:
	var w: Dictionary = b.will
	var all: Array = g.sects.keys().filter(func(id: String) -> bool: return id != Demonic.SECT and id not in [w.friend.front() if w.friend else "", w.foe.front() if w.foe else ""])
	var same: Array = all.filter(func(id: String) -> bool: return Sects.ALL[id].side == w.side)
	var id: String = Rng.pick(b, same if same else all)
	var st: Dictionary = g.sects[id]
	var heir: String = w.souls[0].name.get_slice(" ", 0) if w.souls else Rng.pick(b, Data.NAME_A)
	Peers.scattered(g, id, "")
	for k: String in ["chief", "folk", "built"]: st.erase(k)
	st.now = {"name": w.sect, "side": w.side, "base": 0, "start": 0, "el": w.el, "leader": "%s %s" % [heir, Rng.pick(b, Data.NAME_B)], "look": w.souls[0].look if w.souls else Rng.i(b, 0, 9999), "fighter": w.sect + " sword",
		"desc": "They have a picture of their founder in the hall. It does not look like you at all.", "form": Rng.pick(b, ["sword", "crane", "tortoise"])}
	st.merge({"gen": st.get("gen", 0) + 1, "rel": 0.0, "power": w.might, "notes": [], "grudge": 0.0, "ties": {}}, true)
	for s: Dictionary in g.region.sites: if s.sect == id: s.name = w.sect
	b.sect = id
	Sects.wake(g)

static func _tomb(g: Dictionary, b: Dictionary) -> void:
	var w: Dictionary = b.will
	var dice := Nine._dice(g, "bygone")
	var s := Nine._add(g, {"kind": "ruin", "name": ("Tomb of %s" % w.master) if b.sect else "Ruins of %s" % w.sect, "sect": ""}, Region.HOME + Vector2.from_angle(dice.randf() * TAU) * dice.randf_range(46, 78), dice)
	s.danger = mini(s.danger, 16)
	b.site = s.id

## Everybody who was dear gets a tablet, and waits to be born.
static func _faces(g: Dictionary, b: Dictionary) -> void:
	var day := 5.0
	var ids := {}
	var all: Array = b.will.souls.slice(0, SOULS * (2 if b.life == "debt" else 1))
	for p: Dictionary in all: ids[p.id] = g.next_id + ids.size()
	g.next_id += ids.size()
	for p: Dictionary in all:
		var d := p.duplicate(true)
		d.bonds = {}
		for o: int in p.get("bonds", {}): if ids.has(o): d.bonds[ids[o]] = p.bonds[o]
		d.id = ids[p.id]
		var t := Souls._tablet(g, d.id, d.name, {"look": d.look, "law": d.law, "stage": d.stage, "mood": 60, "scars": [], "focus": "balanced"}, "", 0)
		t.merge({"person": d, "state": "waits", "peace": 45.0, "before": true}, true)
		b.souls.append(d.id)
		b.wait.append({"at": int(g.time + day * Data.DAY), "t": t})
		day += Rng.between(b, 4, 8) * (0.5 if b.life == "debt" else 1.0)

## You have been here before, too.
static func _self(g: Dictionary, b: Dictionary) -> void:
	var d := Myself.of(g)
	var p: Dictionary = b.will.me
	if d.is_empty() or p.is_empty(): return
	p = p.duplicate(true)
	p.bonds = {}
	p.id = g.next_id
	g.next_id += 1
	var t := Souls._tablet(g, p.id, p.name, {"look": p.look, "law": p.law, "stage": p.stage, "mood": 60, "scars": [], "focus": "balanced"}, "Master of the house", 0)
	t.merge({"person": p, "state": "home", "life": {"who": d.id}, "before": true}, true)
	g.tablets.append(t)
	d.past = {"id": p.id, "name": p.name, "stage": p.stage, "wake": 0.0, "step": 0, "raised": false}

# --- as days go by ---

static func on(g: Dictionary) -> bool: return g.has("bygone")
static func life(g: Dictionary) -> String: return g.bygone.life if g.has("bygone") else ""

static func sum(g: Dictionary, what: String) -> float:
	var k := life(g)
	return LIVES[k].do.get(what, 0.0) if k else 0.0

## Percent of Qi for one person.
static func qi(g: Dictionary, d: Dictionary) -> int:
	return 0 if life(g) != "lone" else (100 if Myself.is_me(d) else -20)

static func hit(g: Dictionary, d: Dictionary) -> float:
	return 1.0 if life(g) != "lone" else (1.8 if Myself.is_me(d) else 0.85)

static func beds(g: Dictionary, n: int) -> int: return mini(n, MOST) if life(g) == "few" else n
static func crowd(g: Dictionary) -> int: return 2 if life(g) == "many" else 1
static func gap(g: Dictionary) -> float: return 0.55 if life(g) == "war" else 1.0
## How quickly old lives come back to somebody. A master remembers mostly by what is found.
static func stirs(g: Dictionary, d: Dictionary) -> float: return 0.35 if on(g) and Myself.is_me(d) else (2.0 if life(g) == "debt" else 1.0)

static func held(g: Dictionary) -> void:
	if life(g) != "war": return
	var n := 4 + mini(14, int(g.raids))
	Market.earn(g, "Gifts", n)
	for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 4)
	Sim.say(g, "War feeds us: %d spirit stones, and everybody has learned something." % n, "good")

static func daily(g: Dictionary) -> void:
	if not on(g): return
	var b: Dictionary = g.bygone
	if b.wait and g.time >= b.wait[0].at and g.tablets.filter(func(t: Dictionary) -> bool: return t.state == "born").size() < (4 if b.life == "debt" else 2): _born(g, b.wait.pop_front().t)
	for d: Dictionary in Person.everyone(g):
		if d.get("past", {}).get("step", 0) < 4: continue
		if Myself.is_me(d): sign_(g, "self")
		elif d.past.id in b.souls: sign_(g, "face")
	if _busy(g): return
	if not b.has("dreamt") and g.time >= DREAM * Data.DAY and Region.open(g):
		b.dreamt = true
		g.event = {"id": "bygone", "tale": "dream", "face": {"look": b.will.look, "law": b.will.me.get("law", ""), "stage": maxi(5, b.will.me.get("stage", 5)), "mood": 60, "scars": [], "focus": "balanced"}}
	elif b.signs.size() >= NEED and not b.done and not b.has("asked"):
		b.asked = true
		g.event = {"id": "bygone", "tale": "house"}
		if b.sect: g.event.sect = b.sect

static func _busy(g: Dictionary) -> bool:
	return g.event or g.trib or g.bout or g.enemies or g.raiding or g.lost or War.on(g) or Roam.here(g)

static func _born(g: Dictionary, t: Dictionary) -> void:
	g.tablets.append(t)
	var all := Souls.places(g)
	var near: Array = all.filter(func(s: Dictionary) -> bool: return s.kind == "village")
	var b: Dictionary = g.bygone
	var s: Dictionary = Rng.pick(b, near if near and Rng.chance(b, 0.7) else all)
	var c := Person.create(g, Vector2(World.center(g)))
	Souls._carry(g, t, c)
	c.look = t.person.look
	c.erase("made")
	# They have been growing up somewhere all this while.
	t.state = "born"
	t.life = {"site": s.id, "sect": s.sect, "since": g.time - Rng.i(b, 6, 9) * Data.DAY, "next": g.time + 2 * Data.DAY, "signs": [], "tried": [], "child": c, "promise": false}
	Souls.sign_of(g, t)

static func sign_(g: Dictionary, k: String) -> void:
	var b: Dictionary = g.bygone
	if k in b.signs: return
	b.signs.append(k)
	Sim.say(g, "%s. That is %d of %d signs of who you were." % [SIGNS[k].name, mini(NEED, b.signs.size()), NEED] if b.signs.size() <= NEED else "%s. Nobody could doubt it now." % SIGNS[k].name, "good")

# --- the tomb ---

static func here(g: Dictionary, site: int) -> bool: return on(g) and g.bygone.site == site and left(g).size() > 0 and not g.bygone.done

static func left(g: Dictionary) -> Array: return THINGS.keys().filter(func(k: String) -> bool: return k not in g.bygone.dug)

static func risk(g: Dictionary) -> int:
	var b: Dictionary = g.bygone
	return maxi(0, RISK[mini(b.visits, RISK.size() - 1)] - (KEY if b.key else 0))

static func arrive(g: Dictionary, t: Dictionary, s: Dictionary) -> bool:
	if not here(g, s.id) or t.own or g.event: return false
	g.event = {"id": "bygone", "tale": "tomb", "trip": t.id, "who": t.party[0].id}
	return true

static func thing_text(g: Dictionary, k: String) -> String:
	var it: Dictionary = g.bygone.will.blade
	match k:
		"blade": return "%s, as you left it" % it.name if it else "A good sword, and it knows your hand"
		"seal": return "Fame +10, 30 spirit stones, and a seal nobody else can use"
	return "3 torn pages of lost laws, and insight +12 for everyone at home"

static func _take(g: Dictionary, t: Dictionary, k: String) -> void:
	var b: Dictionary = g.bygone
	var d: Dictionary = t.party[0]
	var chance := risk(g)
	b.visits += 1
	b.dug.append(k)
	if Rng.chance(b, chance / 100.0):
		for o: Dictionary in t.party: o.hp = maxf(4, o.hp * 0.5)
		Person.feel(g, d, "The ceiling came down", -8, 4)
		Sim.say(g, "%s had a hand on it when the ceiling came down. They got out. %s did not." % [d.name, THINGS[k].name], "bad", d.id)
		return
	match k:
		"blade":
			var it: Dictionary = b.will.blade.duplicate(true)
			if it: it.id = g.next_id
			else: it = Items.make(g, "weapon", "sword", 3, "", 2, b.will.el)
			if it.id == g.next_id: g.next_id += 1
			t.finds.append([d.id, it])
		"seal":
			g.fame += 10
			Market.earn(g, "Gifts", 30)
		"book":
			Laws.page(g, 3)
			for o: Dictionary in g.disciples: o.insight = minf(100, o.insight + 12)
	var me := Myself.of(g)
	if me.has("past") and me.past.step < 4: Souls.stir(g, me, 25)
	Sim.say(g, "%s carried it up into the light: %s." % [d.name, THINGS[k].name], "good", d.id)
	sign_(g, k)

# --- what the player is asked ---

static func view(g: Dictionary) -> Dictionary:
	var b: Dictionary = g.bygone
	var w: Dictionary = b.will
	match g.event.tale:
		"dream":
			var out := [["How you fought", "Your fighting skill +8, and you begin to remember"], ["Their faces", "You know at once where to look for the first of them"], ["Where the key is", "The tomb is %d%% less likely to fall in" % KEY]]
			return {"title": "You have been here before", "text": "You dreamed of %s, and of somebody called %s. You woke with their handwriting. That was %d years ago, and a wood carrier says there is a door in the hill with that name over it.\n\nIt is fading already. What do you hold on to?" % [w.sect, w.master, b.years],
				"options": out.map(func(x: Array) -> Array: return x + [true])}
		"tomb":
			var n := risk(g)
			var out: Array = left(g).map(func(k: String) -> Array: return [THINGS[k].name, thing_text(g, k), true])
			out.append(["Leave it closed", "It has waited this long", true])
			return {"title": "Your name over the door", "text": ("There is time to carry out one thing. The roof is holding for now." if n == 0 else "There is time to carry out one thing. Every opening has shaken the roof: %d%% that it comes down, and what you reach for is lost." % n), "options": out}
		"house":
			if b.sect: return {"title": "They take off their shoes at your gate", "text": "The elders of %s have walked here. They have seen the signs, and they have compared the handwriting. The oldest of them asks whether you have come to take the house back." % w.sect,
				"options": [["Take your seat", "%s swears itself to you, and 4 of its best come to live here" % w.sect, true], ["Let them keep it", "Virtue +10, a friendship for good, and 3 torn pages of lost laws", true], ["Say that they have forgotten everything", "Fame +25. 2 of them stay with you, and the rest will not forgive it", true]]}
			return {"title": "Somebody should decide", "text": "The signs are all here now, on one table. What is left of %s is a field of stones with good foundations, and people have begun to ask whose it is." % w.sect,
				"options": [["Raise the old banner", "The ruins are ours to hold. Fame +25, and 2 families who never left send a child each", true], ["Let it rest", "Virtue +10, insight +15 for everyone, and your inner demon falls silent", true], ["Carry the stones home", "180 stone, 120 wood and 40 spirit stones", true]]}
	return {"title": "", "text": "", "options": [["Continue", "", true]]}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	var b: Dictionary = g.bygone
	var w: Dictionary = b.will
	g.event = {}
	var me := Myself.of(g)
	match e.tale:
		"dream":
			Region.site(g, b.site).known = true
			match i:
				0: if me:
					me.skills.combat += 8
					if me.has("past"): Souls.stir(g, me, 30)
				1: if b.wait: _born(g, b.wait.pop_front().t)
				2: b.key = true
			Sim.say(g, "There is a door in a hill, and we know the way: %s." % Region.site(g, b.site).name, "good")
		"tomb":
			var t := Region.trip(g, e.trip)
			var all := left(g)
			if t and i < all.size(): _take(g, t, all[i])
		"house":
			b.done = [["seat", "friend", "foe"], ["banner", "rest", "stones"]][0 if b.sect else 1][i]
			match b.done:
				"seat":
					Sects.change(g, b.sect, 100, "Their founder has come back")
					g.sects[b.sect].ally = true
					_come(g, 4, 3)
				"friend":
					Sects.change(g, b.sect, 70, "Their founder asked for nothing")
					g.virtue = minf(100, g.virtue + 10)
					Laws.page(g, 3)
				"foe":
					Sects.change(g, b.sect, -70, "You told them what they had become")
					g.fame += 25
					_come(g, 2, 4)
				"banner":
					Region.site(g, b.site).owner = "us"
					g.fame += 25
					_come(g, 2, 2)
				"rest":
					g.virtue = minf(100, g.virtue + 10)
					for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + 15)
					if me: me.demon = 0.0
				"stones":
					for r: Array in [["stone", 180], ["wood", 120]]: g.stock[r[0]] += r[1]
					Market.earn(g, "Gifts", 40)
			Sim.say(g, {"seat": "%s has its founder back. They had kept your cup.", "friend": "%s goes home with your blessing, and a lighter step.", "foe": "%s went home without a word, and not all of it.", "banner": "The banner of %s is flying again.", "rest": "We closed the door in the hill. %s can sleep now.", "stones": "%s will hold up our roof from now on."}[b.done] % w.sect, "good" if b.done != "foe" else "bad")

static func _come(g: Dictionary, n: int, stage: int) -> void:
	for i in n:
		if Admission.free_beds(g) < 1:
			Market.earn(g, "Gifts", 15)
			continue
		var d := Admission.applicant(g)
		Admission.season(d, stage)
		Admission.join(g, d)
		d.loyal = 80.0

## Names a player gave, which are left as they are in Chinese.
static func names(g: Dictionary) -> Array: return [g.bygone.will.sect, g.bygone.will.master] if on(g) else []
