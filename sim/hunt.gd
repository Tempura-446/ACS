class_name Hunt
## Looking for a weapon with a name 访神兵. Now and then somebody has heard where one of the famous ones is: in an old grave, with a
## hermit who wants to see a worthy hand, or at the side of a rival's champion. It decides itself whom it goes with.
## Its chances are its own.
##
## g.seek = {rng, next, now {k, from "tomb" / "keeper" / "rival", site, sect, until, tried [ids]}, cold [k], won}

const DAYS := 24  ## how long a trail stays warm
const TRIES := 3
const TELL := {
	"tomb": ["Grave robbers at %s left everything where it was, and ran. One of them keeps saying the same name.", "It stands upright in the stone, among those it has refused. There is room for more."],
	"keeper": ["A hermit near %s has a weapon and no pupil, and is getting old.", "The hermit does not ask who you are. They throw it to you, and watch how you catch it."],
	"rival": ["A champion of the %s carries it now, and lets everybody see it.", ""],
}

static func fresh(g: Dictionary) -> void:
	if not g.has("seek"): g.seek = {"rng": (int(g.seed) * 7919 + 4407) & 0xffffffff, "next": int(g.time) + 3 * Data.DAY, "now": {}, "cold": [], "won": 0}

static func now(g: Dictionary) -> Dictionary: return g.get("seek", {}).get("now", {})

static func name_of(k: String) -> String: return Arms.FAMED[k][0]

static func clue(g: Dictionary) -> String:
	var n := now(g)
	return TELL[n.from][0] % (Sects.ALL[n.sect].name if n.from == "rival" else Region.site(g, n.site).name)

static func here(g: Dictionary, site: int) -> bool:
	var n := now(g)
	return not n.is_empty() and n.from != "rival" and n.site == site

static func daily(g: Dictionary) -> void:
	fresh(g)
	var s: Dictionary = g.seek
	var n := now(g)
	if n:
		if g.time < n.until or g.region.trips.any(func(t: Dictionary) -> bool: return t.site == n.site and t.stage == "out"): return
		_cools(g)
		return
	if g.time < s.next or g.goal < 7 or not Region.open(g) or g.event or g.raiding: return
	s.next = int(g.time) + Rng.i(s, 9, 15) * Data.DAY
	start(g)

static func unmet(g: Dictionary) -> Array:
	var all: Array = Arms.FAMED.keys().filter(func(k: String) -> bool: return Arms.FAMED[k][2] == "weapon" and k not in g.arms.famed and k not in g.seek.cold)
	# Young sects hear of lesser things.
	var easy: Array = all.filter(func(k: String) -> bool: return Arms.FAMED[k][5] <= (2 if g.goal < 10 else (3 if g.goal < 14 else 4)))
	return easy if easy else all

static func start(g: Dictionary, want := "", from := "") -> bool:
	fresh(g)
	var s: Dictionary = g.seek
	var all := unmet(g)
	if want: all = [want]
	if all.is_empty():
		s.cold = []
		return false
	var foes: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel < 20 and not War.quiet(g, id))
	var places: Array = g.region.sites.filter(func(x: Dictionary) -> bool: return x.kind in ["ruin", "rift", "shrine", "vale", "vein", "lair"] and Relics.here(g, x.id) == "")
	places.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.danger < b.danger)
	if not from: from = "rival" if foes and Rng.chance(s, 0.3) else ("tomb" if Rng.chance(s, 0.55) else "keeper")
	if from == "rival" and foes.is_empty() or places.is_empty(): return false
	var k: String = Rng.pick(s, all)
	s.now = {"k": k, "from": from, "site": -1, "sect": "", "until": int(g.time) + DAYS * Data.DAY, "tried": []}
	if from == "rival": s.now.sect = Rng.pick(s, foes)
	else:
		s.now.site = Rng.pick(s, places.slice(0, maxi(4, places.size() / 2))).id
		Region.site(g, s.now.site).known = true
	if not g.event: g.event = {"id": "seek", "tale": "rumour"}
	Sim.say(g, "Word of %s: %s" % [name_of(k), clue(g)], "good")
	return true

## Nobody came for it in time.
static func _cools(g: Dictionary) -> void:
	var s: Dictionary = g.seek
	var n := now(g)
	var foes: Array = g.sects.keys().filter(func(id: String) -> bool: return g.sects[id].rel < 20 and not War.quiet(g, id))
	if n.from != "rival" and foes and Rng.chance(s, 0.6):
		n.merge({"from": "rival", "site": -1, "sect": Rng.pick(s, foes), "until": int(g.time) + DAYS * Data.DAY}, true)
		Sim.say(g, "The %s were quicker. A champion of theirs carries %s now." % [Sects.ALL[n.sect].name, name_of(n.k)], "bad")
		return
	s.cold.append(n.k)
	s.now = {}
	Sim.say(g, "Nobody speaks of %s any more." % name_of(n.k), "info")

# --- whom it takes ---

## How likely it is to go with this person, in percent.
static func likes(g: Dictionary, d: Dictionary, k := "") -> int:
	if not k: k = now(g).k
	var f: Array = Arms.FAMED[k]
	var v: float = 42.0 + Arms.skill(d, f[3]) * 0.75 + d.stage * 3.0 - f[5] * 13.0
	if Arms.knack(d) == f[3]: v += 14
	if Admission.best_root(d) == f[4]: v += 8
	# Whoever belongs to another blade already is not what it is looking for.
	if Pact.of(d): v -= 40
	return clampi(roundi(v), 4, 95)

static func best(g: Dictionary, n := 4) -> Array:
	var all: Array = g.disciples.filter(func(d: Dictionary) -> bool: return d.id not in now(g).tried)
	var v := {}
	for d: Dictionary in all: v[d.id] = likes(g, d)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return v[a.id] > v[b.id] if v[a.id] != v[b.id] else a.id < b.id)
	return all.slice(0, n)

## A party stands where it is.
static func arrive(g: Dictionary, t: Dictionary, s: Dictionary) -> bool:
	if not here(g, s.id): return false
	var able: Array = t.party.filter(func(d: Dictionary) -> bool: return d.id not in now(g).tried)
	if able.is_empty(): return false
	able.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return likes(g, a) > likes(g, b))
	if t.own or g.event: reach_for(g, t, able[0])
	else: g.event = {"id": "seek", "tale": "there", "trip": t.id, "who": able[0].id}
	return true

static func reach_for(g: Dictionary, t: Dictionary, d: Dictionary) -> bool:
	var s: Dictionary = g.seek
	var n := now(g)
	var k: String = n.k
	var f: Array = Arms.FAMED[k]
	n.tried.append(d.id)
	if Rng.chance(s, likes(g, d) / 100.0):
		var it := piece(g, k)
		it.chose = d.id
		t.finds.append([d.id, it])
		s.now = {}
		s.won += 1
		Mind.remember(g, d, "pride", "%s let me take it" % f[0], 10)
		Person.feel(g, d, "It came with me", 14, 6)
		Sim.say(g, "%s closed a hand around %s, and it came. They are bringing it home." % [d.name, f[0]], "good", d.id)
		return true
	# To be refused is a lesson too.
	d.arms[f[3]] = minf(100, Arms.skill(d, f[3]) + 6)
	d.hp = maxf(4, d.hp * 0.6)
	Person.feel(g, d, "It would not have me", -8, 4)
	if n.tried.size() >= TRIES:
		s.cold.append(k)
		s.now = {}
		Sim.say(g, "%s would not go with %s either. When they looked again it was gone." % [f[0], d.name], "bad", d.id)
	else: Sim.say(g, "%s would not go with %s. Somebody else may try, and they have learned something." % [f[0], d.name], "bad", d.id)
	return false

static func piece(g: Dictionary, k: String) -> Dictionary:
	var f: Array = Arms.FAMED[k]
	return Arms.famous(g, k, Items.make(g, "weapon", f[3], f[5], "", 3, f[4]))

# --- in a rival's hands ---

static func price(g: Dictionary) -> int: return 18 + Arms.FAMED[now(g).k][5] * 22

static func buy_problem(g: Dictionary) -> String:
	var n := now(g)
	if n.is_empty() or n.from != "rival": return "It is not for sale"
	if g.sects[n.sect].rel < 0: return "They would rather break it than sell it to us"
	return "" if g.stock.spirit >= price(g) else "Needs %d spirit stones" % price(g)

static func buy(g: Dictionary) -> bool:
	if buy_problem(g): return false
	var n := now(g)
	Market.spend(g, "Treasures", price(g))
	g.vault.append(piece(g, n.k))
	g.seek.now = {}
	Sim.say(g, "The %s sent %s over, wrapped in yesterday's laundry." % [Sects.ALL[n.sect].name, name_of(n.k)], "good")
	return true

## The champion walks in front when that sect comes, and the weapon is theirs until they fall.
static func arm(g: Dictionary) -> void:
	var n := now(g)
	if n.is_empty() or n.from != "rival" or n.sect != g.raid_sect: return
	for i in g.enemies.size():
		var e: Dictionary = g.enemies[-1 - i]
		if e.has("relic") or e.get("exile", -1) >= 0 or not e.get("human", false): continue
		e.merge({"famed": n.k, "hp": e.hp * 1.4, "atk": e.atk * 1.15}, true)
		e.max_hp = e.hp
		Sim.say(g, "One of them carries %s. Bring them down, and it is ours." % name_of(n.k), "bad")
		return

static func fell(g: Dictionary, e: Dictionary, by: Dictionary) -> void:
	var k: String = e.get("famed", "")
	if not k or now(g).get("k", "") != k: return
	g.vault.append(piece(g, k))
	g.seek.now = {}
	g.seek.won += 1
	Sim.say(g, "%s took %s out of their hand." % [by.name, name_of(k)] if by else "%s lies in the grass, and nobody is left to pick it up but us." % name_of(k), "good", by.get("id", -1))

# --- what the player is asked ---

static func view(g: Dictionary) -> Dictionary:
	var n := now(g)
	if n.is_empty(): return {"title": "Too late", "text": "Somebody was here before us.", "options": [["Go on", "", true]]}
	var f: Array = Arms.FAMED[n.k]
	if g.event.tale == "rumour":
		return {"title": f[0], "text": "%s\n\n%s" % [clue(g), f[7]], "options": [["Remember it", "The trail stays warm for %d days" % DAYS, true]]}
	var t := Region.trip(g, g.event.trip)
	var out := []
	for d: Dictionary in t.get("party", []):
		var no: bool = d.id in n.tried
		out.append(["%s reaches for it" % d.name, "%d%%: it goes with them" % likes(g, d), not no, "It has refused them already"])
	out.append(["Leave it where it is", "We can come back while the trail is warm", true])
	return {"title": f[0], "text": TELL[n.from][1], "options": out}

static func choose(g: Dictionary, i: int) -> void:
	var v := view(g)
	if i < 0 or i >= v.options.size() or not v.options[i][2]: return
	var e: Dictionary = g.event
	g.event = {}
	if e.tale != "there" or now(g).is_empty(): return
	var t := Region.trip(g, e.trip)
	if t and i < t.party.size(): reach_for(g, t, t.party[i])
