class_name Concord
## The wide world 天下大势: the great veins that everybody wants, leagues of several sects, small sects that serve somebody,
## and the assembly of all sects, where things are settled by votes, favours and duels. The mortal court is in Throne, and who
## stays at our guest court in Envoys; what all three of them ask the master waits in one line here.
## Everything is in `g.concord`, with dice of its own.

const OPEN := 6  ## the goal from which the world takes notice of us
const MEET_GOAL := 9
const EVERY := 30  ## days between two assemblies
const NOTICE := 5
const SHUT := 12  ## days left to a sect that has been condemned three times
const CROWN := 3  ## terms as head of all sects that make an ending
const SHARE_COST := 8
const DUES := 4
const GIFT := {"spirit": 4}

const VEINS := {
	"wood": ["青龙脉", "The Green Vein"], "fire": ["赤炎脉", "The Red Vein"], "earth": ["地母脉", "The Mother Vein"], "metal": ["白金脉", "The White Vein"], "water": ["玄水脉", "The Black Vein"],
}
const LEAGUES := [["The League of Blue Banners", "青旗盟"], ["The Nine Bridges League", "九桥盟"], ["The League of the Long River", "长河盟"], ["The Lantern League", "明灯盟"]]
## Small sects: a dozen people, one skill and a good view. gives: what they send every five days.
const SMALL := {
	"bell": {"name": "Broken Bell Temple", "han": "破钟寺", "el": "metal", "gives": {"ore": 3}, "text": "Eleven monks and a bell with a crack in it. They dig their own ore, and ring for lunch"},
	"moth": {"name": "Moth Lamp Cottage", "han": "飞蛾庐", "el": "fire", "gives": {"spirit": 2}, "text": "They sell lamps to people who are afraid of the dark, and are afraid of it too"},
	"willow": {"name": "Willow Ferry House", "han": "柳渡门", "el": "water", "gives": {"rice": 9}, "text": "Ferrymen who took up the sword when a customer would not pay"},
	"gourd": {"name": "Three Gourd Hut", "han": "三葫堂", "el": "wood", "gives": {"herbs": 5}, "text": "A physician, two pupils, and a gourd that nobody is allowed to open"},
	"brick": {"name": "Hall of Honest Bricks", "han": "实砖堂", "el": "earth", "gives": {"stone": 9}, "text": "Masons who found the Way halfway up a wall. They have built half of everybody's gates"},
	"crow": {"name": "Crow Market", "han": "鸦市", "el": "fire", "gives": {"spirit": 2}, "text": "They buy what fell off a cart, and know which cart it was"},
	"needle": {"name": "House of Quiet Needles", "han": "静针楼", "el": "metal", "gives": {"hide": 4}, "text": "Seamstresses by day. At night they mend quarrels, one side at a time"},
	"fox": {"name": "Fox Tail Lodge", "han": "狐尾寨", "el": "wood", "gives": {"hide": 5}, "text": "Hunters with a very old agreement with the foxes. Neither side will say what is in it"},
}
## What troubles a small sect. Every option has a price or a chance, and the last can always be taken.
const TROUBLES := [
	{"text": "Raiders have camped below their steps and are asking about dinner.", "options": [["Send %s to talk to them, with a sword", {"skill": "combat", "do": {"trust": 18, "fame": 3}, "bad": {"trust": 3, "hurt": 0.35}}], ["Pay the raiders to be hungry elsewhere", {"cost": {"spirit": 5}, "do": {"trust": 10}}], ["Write them a brave letter", {"do": {"trust": -14}}]]},
	{"text": "Their roof has come down in the night. Nobody was hurt except the roof.", "options": [["Send timber and stone", {"cost": {"wood": 12, "stone": 10}, "do": {"trust": 15}}], ["Let %s show them how it is done", {"skill": "build", "do": {"trust": 13}, "bad": {"trust": 2}}], ["Tell them the stars are beautiful", {"do": {"trust": -12}}]]},
	{"text": "Half of them are in bed with a cough that glows a little.", "options": [["Send herbs", {"cost": {"herbs": 7}, "do": {"trust": 15, "virtue": 2}}], ["Send %s to their bedsides", {"skill": "heal", "do": {"trust": 17, "virtue": 2}, "bad": {"trust": 4, "hurt": 0.2}}], ["Ask them not to visit", {"do": {"trust": -13}}]]},
	{"text": "Two elders both say that they are the master now. Both have a hat.", "options": [["Let %s hear them both", {"skill": "talk", "do": {"trust": 15}, "bad": {"trust": -5}}], ["Send a third hat, better than the others", {"cost": {"spirit": 3}, "do": {"trust": 8}}], ["It is their hat", {"do": {"trust": -9}}]]},
	{"text": "They cannot pay their tribute this season, and have written nine pages about it.", "options": [["Let them off, and send rice", {"cost": {"rice": 12}, "do": {"trust": 17, "virtue": 2}}], ["Let them off", {"do": {"trust": 6}}], ["Send somebody to count their spoons", {"do": {"trust": -16, "stones": 3}}]]},
]
## What an assembly can be asked. side: how the upright and the crooked take to it.
const MOTIONS := {
	"truce": ["No sect strikes first for fifteen days", 1, "Nobody raids us, and we march on nobody"],
	"vein": ["%s goes to the %s", 0, "Whoever holds it now has to leave"],
	"ourvein": ["%s goes to us", 0, "It is ours from the same evening, and nobody has to bleed for it"],
	"peace": ["The %s and the %s put down their swords", 1, "Their war ends today"],
	"roads": ["Every sect pays for the roads", 0, "Everyone pays 6 spirit stones. For twenty days trade brings a tenth more"],
	"censure": ["The %s has shamed the Way", 0, "They lose strength and wealth"],
	"blame": ["We have shamed the Way", 0, "One more condemnation against us. Three of them, and the sect is dissolved"],
	"pardon": ["Our condemnation is lifted", 0, "One condemnation less"],
}

static func setup(g: Dictionary) -> void:
	var c := {"rng": hash(int(g.seed) * 71 + 2727) & 0xffffffff, "veins": {}, "leagues": [], "small": {}, "next": 0, "chair": "", "chairs": 0, "crowned": false, "truce": 0, "roads": 0,
		"blame": 0.0, "marks": 0, "doom": 0, "stood": 0, "sealed": false, "ask": [], "want": 0, "votes": 0, "last": [], "call": 0}
	g.concord = c
	var free: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "vein" and not s.has("sort"))
	var vales: Array = g.region.sites.filter(func(s: Dictionary) -> bool: return s.kind == "vale" and not s.has("sort"))
	if vales: free.append(Rng.pick(c, vales))
	var els: Array = Data.ELS.duplicate()
	for s: Dictionary in free:
		var el: String = Rng.pick(c, els)
		els.erase(el)
		c.veins[s.id] = {"el": el, "share": ""}
	var lone := 0
	for k: String in SMALL:
		var lord: String = "" if lone < 2 or Rng.chance(c, 0.2) else Rng.pick(c, g.sects.keys())
		if lord == "": lone += 1
		c.small[k] = {"lord": lord, "trust": 50.0, "warm": Rng.between(c, 5, 25), "gift": -99999, "ask": 0}

static func open(g: Dictionary) -> bool: return g.has("concord") and g.goal >= OPEN

static func the(g: Dictionary, id: String) -> String: return "our own sect" if id == "us" else "the " + Sects.ALL[id].name

# --- great veins 灵脉 ---

static func vein_name(g: Dictionary, id: int) -> String: return VEINS[g.concord.veins[id].el][1]

## What part of a vein comes to us: 1.0 when it is ours alone, a half when it is shared either way.
static func part(g: Dictionary, id: int) -> float:
	var v: Dictionary = g.concord.veins[id]
	var s := Region.site(g, id)
	if s.owner == "us": return 0.5 if v.share else 1.0
	return 0.5 if v.share == "us" and s.owner else 0.0

static func ours(g: Dictionary) -> Array: return g.concord.veins.keys().filter(func(id: int) -> bool: return part(g, id) > 0)

## What the veins give to one person: more for those whose element runs in them.
static func sums(g: Dictionary, d: Dictionary) -> Dictionary:
	if not g.has("concord"): return {}
	var v := 0.0
	for id: int in g.concord.veins: v += part(g, id) * (0.12 if Elements.own(d) == g.concord.veins[id].el else 0.05)
	return {"qi": v * 100, "insight": v} if v > 0 else {}

static func share_problem(g: Dictionary, id: int) -> String:
	var s := Region.site(g, id)
	if not open(g): return "The world has not noticed us yet"
	if s.owner in ["", "us"]: return "Nobody to ask"
	if g.concord.veins[id].share == "us": return "Half of it comes to us already"
	if g.time < g.concord.veins[id].get("asked", 0): return "They want some days to forget the last time we asked"
	if g.stock.spirit < SHARE_COST: return "Needs %s" % Sim.cost_text({"spirit": SHARE_COST})
	return ""

static func share_odds(g: Dictionary, id: int) -> int:
	var s := Region.site(g, id)
	return clampi(int(30 + g.sects[s.owner].rel * 0.8 + (20 if sworn(g, s.owner) else 0)), 5, 95) if s.owner not in ["", "us"] else 0

static func ask_share(g: Dictionary, id: int) -> bool:
	if share_problem(g, id): return false
	var s := Region.site(g, id)
	g.stock.spirit -= SHARE_COST
	g.concord.veins[id].asked = g.time + 6 * Data.DAY
	if Rng.f(g.concord) * 100 < share_odds(g, id):
		g.concord.veins[id].merge({"share": "us", "held": s.owner}, true)
		Sim.say(g, "The %s will share it with us: %s." % [Sects.ALL[s.owner].name, vein_name(g, id)], "good")
		settle(g)
		return true
	Sim.say(g, "The %s kept our spirit stones, and the vein." % Sects.ALL[s.owner].name, "bad")
	return false

static func _give(g: Dictionary, id: int, to: String) -> void:
	var s := Region.site(g, id)
	s.owner = to
	s.known = true
	s.threat = {}
	g.concord.veins[id].merge({"share": "", "held": to}, true)
	settle(g)

static func _veins(g: Dictionary) -> void:
	var c: Dictionary = g.concord
	for id: int in c.veins:
		var v: Dictionary = c.veins[id]
		var s := Region.site(g, id)
		# A share is agreed with whoever held it, and lasts as long as they do.
		if v.get("held", s.owner) != s.owner: v.share = ""
		v.held = s.owner
		if part(g, id) > 0: Market.earn(g, "Veins", 2.0 * part(g, id))
		if s.owner == "us":
			if v.share: Sects.change(g, v.share, 0.4, "We share a vein")
		elif s.owner:
			g.sects[s.owner].power += 0.2
			g.sects[s.owner].wealth = minf(150, g.sects[s.owner].wealth + 0.6)
		elif Rng.chance(c, 0.06):
			var keen: Array = g.sects.keys().filter(func(x: String) -> bool: return Region.held(g, x).size() < 2)
			if keen:
				s.owner = Rng.pick(c, keen)
				if s.known: Sim.say(g, "The %s has raised its banner over %s." % [Sects.ALL[s.owner].name, s.name], "info")
	if g.time < c.want: return
	c.want = g.time + Rng.i(c, 10, 16) * Data.DAY
	var alone: Array = c.veins.keys().filter(func(id: int) -> bool: return part(g, id) == 1.0)
	var near: Array = g.sects.keys().filter(func(x: String) -> bool: return War.foe(g) != x and not War.bowed(g, x))
	if alone and near: _ask(g, {"what": "vein", "vein": Rng.pick(c, alone), "sect": Rng.pick(c, near), "who": _best(g, "combat").get("id", -1)})

# --- leagues 联盟 ---

static func league_of(g: Dictionary, who: String) -> Dictionary:
	for l: Dictionary in g.get("concord", {}).get("leagues", []): if who in l.of: return l
	return {}

## Do we sit in one league with them?
static func sworn(g: Dictionary, id: String) -> bool:
	var l := league_of(g, "us")
	return not l.is_empty() and id in l.of

## Sends fighters when we are attacked: only the head of our league, or its oldest member when the head is us.
static func helps(g: Dictionary, id: String) -> bool:
	var l := league_of(g, "us")
	if l.is_empty() or not id in l.of: return false
	return id == (l.head if l.head != "us" else l.of.filter(func(x: String) -> bool: return x != "us")[0])

static func join_problem(g: Dictionary, l: Dictionary) -> String:
	if g.goal < MEET_GOAL: return "Not before this: %s" % Goals.LIST[MEET_GOAL - 1][0]
	if league_of(g, "us"): return "We sit in a league already"
	if l.of.any(func(x: String) -> bool: return War.foe(g) == x): return "We are at war with one of them"
	if g.sects[l.head].rel < 20: return "Needs relations of 20 with the %s" % Sects.ALL[l.head].name
	return ""

static func join(g: Dictionary, l: Dictionary) -> bool:
	if join_problem(g, l): return false
	l.of.append("us")
	l.due = g.time + 10 * Data.DAY
	Sim.say(g, "We have taken a seat in a league: %s." % l.name, "good")
	return true

static func found_with(g: Dictionary) -> Array:
	return g.sects.keys().filter(func(x: String) -> bool: return g.sects[x].rel >= 40 and league_of(g, x).is_empty() and War.foe(g) != x)

static func found_problem(g: Dictionary) -> String:
	if g.goal < MEET_GOAL: return "Not before this: %s" % Goals.LIST[MEET_GOAL - 1][0]
	if league_of(g, "us"): return "We sit in a league already"
	if g.fame < 25: return "Needs 25 fame"
	if found_with(g).size() < 2: return "Needs two sects without a league, with relations of 40"
	return ""

static func found(g: Dictionary) -> bool:
	if found_problem(g): return false
	var l := _league(g, "us", found_with(g))
	g.fame += 5
	Sim.say(g, "A league has been founded in our great hall, and we are its head: %s." % l.name, "good")
	return true

static func leave(g: Dictionary, why := "We left the league") -> void:
	var l := league_of(g, "us")
	if l.is_empty(): return
	l.of.erase("us")
	for x: String in l.of: Sects.change(g, x, -8, why)
	if l.head == "us": g.concord.leagues.erase(l)
	Sim.say(g, "%s. The seat was given to somebody else before it was cold." % why, "bad")

static func _league(g: Dictionary, head: String, them: Array) -> Dictionary:
	var used: Array = g.concord.leagues.map(func(l: Dictionary) -> String: return l.name)
	var n: Array = Rng.pick(g.concord, LEAGUES.filter(func(x: Array) -> bool: return x[0] not in used))
	var l := {"name": n[0], "han": n[1], "head": head, "of": [head] + them, "due": g.time + 10 * Data.DAY}
	g.concord.leagues.append(l)
	return l

static func _leagues(g: Dictionary) -> void:
	var c: Dictionary = g.concord
	for l: Dictionary in c.leagues.duplicate():
		for x: String in l.of.duplicate():
			if x in ["us", l.head]: continue
			if l.head != "us" and Sects.tie(g, x, l.head) < -20 or l.head == "us" and g.sects[x].rel < 15: l.of.erase(x)
		if l.of.size() < 2 or l.head != "us" and l.of.size() < 3 and "us" in l.of and g.sects[l.head].rel < 0:
			c.leagues.erase(l)
			Sim.say(g, "A league has come apart: %s." % l.name, "info")
			continue
		for x: String in l.of:
			if x != l.head and x != "us" and l.head != "us" and Rng.chance(c, 0.1): Sects._tie(g, x, l.head, 3)
		if "us" in l.of:
			for x: String in l.of: if x != "us": g.sects[x].rel = minf(100, g.sects[x].rel + 0.15)
			if g.time >= l.due:
				l.due = g.time + 10 * Data.DAY
				if l.head == "us": Market.earn(g, "League", 2.0 * (l.of.size() - 1))
				elif g.stock.spirit >= DUES:
					g.stock.spirit -= DUES
					Sim.say(g, "Our dues to the league: %d spirit stones." % DUES, "info")
				else:
					for x: String in l.of: if x != "us": Sects.change(g, x, -4, "We did not pay our dues")
		elif Rng.chance(c, 0.05):
			var keen: Array = g.sects.keys().filter(func(x: String) -> bool: return league_of(g, x).is_empty() and l.head != "us" and Sects.tie(g, x, l.head) >= 25)
			if keen: l.of.append(Rng.pick(c, keen))
	if c.leagues.size() < 2 and Rng.chance(c, 0.06):
		var free: Array = g.sects.keys().filter(func(x: String) -> bool: return league_of(g, x).is_empty())
		for a: String in free:
			var near: Array = free.filter(func(b: String) -> bool: return b != a and Sects.tie(g, a, b) >= 20)
			if near.is_empty(): continue
			var l := _league(g, a, [near[0]])
			Sim.say(g, "The %s and the %s have founded a league: %s." % [Sects.ALL[a].name, Sects.ALL[near[0]].name, l.name], "info")
			break
	var mine := league_of(g, "us")
	if mine and g.time >= c.call:
		c.call = g.time + Rng.i(c, 12, 18) * Data.DAY
		for x: String in mine.of:
			var w: Dictionary = Sects.at_war(g, x) if x != "us" else {}
			if not w or Sects.other(w, x) in mine.of: continue
			return _ask(g, {"what": "call", "sect": x, "foe": Sects.other(w, x), "who": _best(g, "combat").get("id", -1)})

# --- small sects 附庸 ---

static func serving(g: Dictionary, who := "us") -> Array: return g.concord.small.keys().filter(func(k: String) -> bool: return g.concord.small[k].lord == who)

static func most(g: Dictionary) -> int: return clampi(1 + int(g.fame / 25), 1, 4)

static func gift_problem(g: Dictionary, k: String) -> String:
	if not open(g): return "The world has not noticed us yet"
	if g.time - g.concord.small[k].gift < 3 * Data.DAY: return "They are still thanking us for the last one"
	if not Sim.can_afford(g, GIFT): return "Needs %s" % Sim.cost_text(GIFT)
	return ""

static func gift(g: Dictionary, k: String) -> bool:
	if gift_problem(g, k): return false
	var s: Dictionary = g.concord.small[k]
	Sim.pay(g, GIFT)
	s.gift = g.time
	if s.lord == "us": s.trust = minf(100, s.trust + 12)
	else: s.warm = minf(100, s.warm + 15 + minf(8, g.fame * 0.08))
	return true

static func needs(g: Dictionary, k: String) -> int: return 50 if g.concord.small[k].lord == "" else 85

static func take_problem(g: Dictionary, k: String) -> String:
	var s: Dictionary = g.concord.small[k]
	if s.lord == "us": return "They serve us already"
	if serving(g).size() >= most(g): return "Our name carries no more than %d. More fame would" % most(g)
	if s.warm < needs(g, k): return "They want to know us better first: %d of %d" % [int(s.warm), needs(g, k)]
	return ""

static func take(g: Dictionary, k: String) -> bool:
	if take_problem(g, k): return false
	var s: Dictionary = g.concord.small[k]
	var was: String = s.lord
	s.merge({"lord": "us", "trust": 55.0, "ask": g.time + Rng.i(g.concord, 6, 10) * Data.DAY, "pay": g.time + 5 * Data.DAY}, true)
	Sim.say(g, "The %s has put itself under our protection." % SMALL[k].name, "good")
	if g.sects.has(was):
		Sects.change(g, was, -18, "We took a small sect from them")
		blame(g, 8, "We took a small sect from its lord")
	return true

static func release(g: Dictionary, k: String) -> void:
	g.concord.small[k].merge({"lord": "", "warm": 40.0}, true)
	Sim.say(g, "The %s serves nobody now." % SMALL[k].name, "info")

static func _small(g: Dictionary) -> void:
	var c: Dictionary = g.concord
	for k: String in c.small:
		var s: Dictionary = c.small[k]
		if s.lord != "us":
			s.warm = move_toward(s.warm, 15, 0.4)
			if s.lord == "" and Rng.chance(c, 0.012): s.lord = Rng.pick(c, g.sects.keys())
			elif s.lord and Rng.chance(c, 0.004): s.lord = ""
			continue
		s.trust = move_toward(s.trust, 45, 0.5)
		if g.time >= s.get("pay", 0):
			s.pay = g.time + 5 * Data.DAY
			var got := tribute(g, k)
			for res: String in got:
				if res == "spirit": Market.earn(g, "Small sects", got[res])
				else: g.stock[res] += got[res]
			Sim.say(g, "Tribute from the %s: %s." % [SMALL[k].name, Sim.cost_text(got)], "good")
		if s.trust <= 15:
			var to: String = Rng.pick(c, g.sects.keys())
			s.merge({"lord": to, "warm": 5.0}, true)
			Sim.say(g, "The %s has found itself a better lord: the %s." % [SMALL[k].name, Sects.ALL[to].name], "bad")
		elif g.time >= s.ask:
			s.ask = g.time + Rng.i(c, 12, 18) * Data.DAY
			var n := Rng.i(c, 0, TROUBLES.size() - 1)
			_ask(g, {"what": "small", "small": k, "n": n, "who": _best(g, _skill(TROUBLES[n])).get("id", -1)})

static func tribute(g: Dictionary, k: String) -> Dictionary:
	var out := {}
	for res: String in SMALL[k].gives: out[res] = maxi(1, roundi(SMALL[k].gives[res] * (0.5 + g.concord.small[k].trust / 100.0)))
	return out

# --- what is said about us ---

## The world keeps count of what we do to others. It is read out at the assembly.
static func blame(g: Dictionary, v: float, why: String) -> void:
	if not g.has("concord") or not open(g): return
	g.concord.blame = clampf(g.concord.blame + v, 0, 100)
	g.concord.last = ([[why, roundi(v)]] + g.concord.last).slice(0, 4)

static func blame_text(g: Dictionary) -> String:
	var v: float = g.concord.blame
	return "Nobody has a word to say against us" if v < 10 else ("Some shake their heads over us" if v < 30 else ("They mean to speak about us at the assembly" if v < 60 else "They will not let us leave the assembly unpunished"))

## Does this sect keep its swords at home, because of an assembly or because of who sleeps in our house?
static func still(g: Dictionary, id: String) -> bool:
	return g.has("concord") and (g.concord.truce > g.time or Envoys.hostage(g, id))

static func condemn(g: Dictionary, why: String) -> void:
	var c: Dictionary = g.concord
	c.marks = mini(3, c.marks + 1)
	c.blame *= 0.4
	g.fame = maxi(0, g.fame - 5)
	Sim.say(g, "We stand condemned before the world, %d of 3: %s." % [c.marks, why], "bad")
	if c.marks < 3 or c.doom: return
	c.doom = g.time + SHUT * Data.DAY
	c.stood = g.raids
	_ask(g, {"what": "doom"}, true)

static func forgive(g: Dictionary, why: String) -> void:
	var c: Dictionary = g.concord
	c.marks = maxi(0, c.marks - 1)
	c.doom = 0
	Sim.say(g, "One condemnation less, %d of 3: %s." % [c.marks, why], "good")

static func ransom(g: Dictionary) -> int: return 40 + int(g.time / Data.DAY * 0.3)

static func kneel(g: Dictionary) -> bool:
	if not g.concord.doom or g.stock.spirit < ransom(g): return false
	g.stock.spirit -= ransom(g)
	g.fame = maxi(0, g.fame - 10)
	forgive(g, "we knelt and paid")
	return true

static func days(g: Dictionary, at: float) -> int: return maxi(0, ceili((at - g.time) / float(Data.DAY)))

static func _doom(g: Dictionary) -> void:
	var c: Dictionary = g.concord
	if not c.doom: return
	if g.raids > c.stood: return forgive(g, "they came to seal the mountain, and went home again")
	if not g.raiding and g.next_raid > g.time + 4 * Data.DAY:
		g.next_raid = g.time + 4 * Data.DAY
		g.raid_warned = false
	if g.time < c.doom or g.raiding or g.enemies: return
	c.sealed = true
	Sim.say(g, "The seals of all sects hang on our gate. Everyone was given until noon.", "bad")
	for d: Dictionary in Person.everyone(g).duplicate(): Person.remove(g, d, false)
	g.lost = true

# --- the assembly 万宗大会 ---

static func met_open(g: Dictionary) -> bool: return open(g) and g.goal >= MEET_GOAL

## How many voices somebody has there.
static func voices(g: Dictionary, who: String) -> int:
	return 1 + serving(g, who).size() / 2 + int(g.concord.chair == who) + (int(g.fame >= 50) if who == "us" else int(g.sects[who].power >= 110))

static func _motions(g: Dictionary) -> Array:
	var c: Dictionary = g.concord
	var out := []
	if c.blame + (15 if g.creed else 0) >= 30: out.append({"k": "blame"})
	elif c.marks: out.append({"k": "pardon"})
	var pool := []
	pool.append({"k": "truce"})
	pool.append({"k": "roads"})
	for w: Dictionary in g.wars: pool.append({"k": "peace", "a": w.a, "b": w.b})
	for id: int in c.veins:
		var s := Region.site(g, id)
		if s.owner != "us": pool.append({"k": "ourvein", "vein": id})
		var keen: Array = g.sects.keys().filter(func(x: String) -> bool: return x != s.owner and Region.held(g, x).size() < 2)
		if keen: pool.append({"k": "vein", "vein": id, "a": Rng.pick(c, keen)})
	pool.append({"k": "censure", "a": g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].power >= g.sects[b].power else b)})
	while out.size() < 3 and pool:
		var m: Dictionary = pool[Rng.i(c, 0, pool.size() - 1)]
		pool.erase(m)
		if not out.any(func(x: Dictionary) -> bool: return x.k == m.k or x.has("vein") and m.has("vein")): out.append(m)
	return out

static func motion_text(g: Dictionary, m: Dictionary) -> String:
	match m.k:
		"vein": return MOTIONS.vein[0] % [vein_name(g, m.vein), Sects.ALL[m.a].name]
		"ourvein": return MOTIONS.ourvein[0] % vein_name(g, m.vein)
		"peace": return MOTIONS.peace[0] % [Sects.ALL[m.a].name, Sects.ALL[m.b].name]
		"censure": return MOTIONS.censure[0] % Sects.ALL[m.a].name
		"chair": return "%s leads all sects until the next assembly" % (g.sect if m.a == "us" else "The " + Sects.ALL[m.a].name)
	return MOTIONS[m.k][0]

## How a sect feels about it before anybody has spoken to them: above 0 for it.
static func lean(g: Dictionary, id: String, m: Dictionary) -> float:
	var side: int = Sects.ALL[id].side
	var like: float = g.sects[id].rel / 30.0 + (1.5 if sworn(g, id) or g.sects[id].ally else 0.0) + (4.0 if War.bowed(g, id) else 0.0) + (1.0 if Envoys.staying(g, id) else 0.0)
	var v := 0.0
	match m.k:
		"truce": v = 1.4 * side + (0.6 if g.sects[id].power < 70 else -0.6)
		"roads": v = (g.sects[id].wealth - 55) / 20.0
		"peace": v = 3.0 if id in [m.a, m.b] and g.sects[id].power < 60 else (-1.0 if id in [m.a, m.b] else 0.8 + 0.5 * side)
		"vein", "ourvein":
			var from: String = Region.site(g, m.vein).owner
			v = -5.0 if from == id else (5.0 if m.get("a", "us") == id else 0.0)
			if absf(v) < 1: v = (like if m.k == "ourvein" else Sects.tie(g, id, m.a) / 25.0) - (Sects.tie(g, id, from) / 30.0 if from not in ["", "us"] else (like if from == "us" else 0.0)) - (0.8 if from else 0.0)
		"censure": v = -6.0 if m.a == id else -Sects.tie(g, id, m.a) / 20.0 + (0.4 if g.sects[m.a].power > g.sects[id].power * 1.2 else -0.6)
		"blame": v = g.concord.blame / 25.0 - like
		"pardon": v = like + 0.4 - g.concord.blame / 40.0
		"chair": v = 5.0 if m.a == id else ((like + minf(1.5, g.fame / 60.0) - 0.9 - g.concord.chairs * 0.7 - g.concord.blame / 40.0 - (1.2 if side == 1 and g.creed else 0.0)) if m.a == "us" else Sects.tie(g, id, m.a) / 25.0 + 0.3 - like * 0.3)
	return v

static func begin(g: Dictionary) -> void:
	var c: Dictionary = g.concord
	c.next = g.time + EVERY * Data.DAY
	var list := _motions(g)
	var top: String = g.sects.keys().reduce(func(a: String, b: String) -> String: return a if g.sects[a].power + voices(g, a) * 10 >= g.sects[b].power + voices(g, b) * 10 else b)
	list.append({"k": "chair", "a": top})
	g.event = {"id": "concord", "what": "meet", "list": list, "at": 0, "step": "side", "side": 0, "lean": {}, "said": "", "favour": false, "duel": false}
	_table(g)

## Everyone takes their seat for the motion at hand, and each has slept differently.
static func _table(g: Dictionary) -> void:
	var e: Dictionary = g.event
	e.merge({"step": "side", "side": 0, "favour": false, "duel": false}, true)
	e.lean = {}
	for id: String in g.sects: e.lean[id] = lean(g, id, e.list[e.at]) + Rng.between(g.concord, -0.9, 0.9)

static func count(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	var yes := 0
	var no := 0
	for id: String in e.lean:
		if e.lean[id] > 0: yes += voices(g, id)
		else: no += voices(g, id)
	if e.side > 0: yes += voices(g, "us")
	elif e.side < 0: no += voices(g, "us")
	return [yes, no]

static func stand_problem(g: Dictionary) -> String:
	if g.fame < 30: return "Needs 30 fame"
	if g.concord.marks: return "Not while we stand condemned"
	return ""

## Whoever is on the other side and easiest to turn.
static func _nearest(g: Dictionary, far := false) -> String:
	var e: Dictionary = g.event
	var them: Array = e.lean.keys().filter(func(id: String) -> bool: return (e.lean[id] > 0) != (e.side > 0) and absf(e.lean[id]) < 4.5)
	if them.is_empty(): return ""
	them.sort_custom(func(a: String, b: String) -> bool: return absf(e.lean[a]) < absf(e.lean[b]))
	return them[-1 if far else 0]

static func favour_cost(g: Dictionary, id: String) -> int: return 5 + int(absf(g.event.lean[id]) * 3) + int(g.time / Data.DAY / 25)

static func champion(g: Dictionary, id: String) -> float: return 14 + g.sects[id].power * 0.32

static func duel_odds(g: Dictionary, d: Dictionary, id: String) -> int:
	return clampi(roundi(50 + (Person.might(d) / champion(g, id) - 1) * 50) + Elements.odds([d], Sects.ALL[id].el, 10), 5, 95) if d else 0

static func _settle_vote(g: Dictionary) -> void:
	var e: Dictionary = g.event
	var m: Dictionary = e.list[e.at]
	var n := count(g)
	var won: bool = n[0] > n[1]
	g.concord.votes += int(e.side != 0)
	for id: String in e.lean:
		if m.k in ["vein", "censure"] and id == m.a and e.side: Sects.change(g, id, (8 if e.side > 0 else -8) * (1 if m.k == "vein" else -1), "Our vote at the assembly")
	if won: _pass(g, m)
	e.said = "%s: %d for it, %d against. %s." % [motion_text(g, m), n[0], n[1], "It is settled so" if won else "It is put away again"]
	Sim.say(g, "At the assembly: " + e.said, "info")
	e.at += 1
	if e.at < e.list.size(): _table(g)
	else: e.step = "end"

static func _pass(g: Dictionary, m: Dictionary) -> void:
	var c: Dictionary = g.concord
	match m.k:
		"truce":
			c.truce = g.time + 15 * Data.DAY
			if g.raid_kind in ["rival", "siege"] and not g.raiding:
				g.raid_kind = "beast"
				g.raid_sect = ""
		"roads":
			g.stock.spirit = maxi(0, g.stock.spirit - 6)
			for id: String in g.sects: g.sects[id].wealth = maxf(0, g.sects[id].wealth - 8)
			c.roads = g.time + 20 * Data.DAY
		"peace":
			g.wars = g.wars.filter(func(w: Dictionary) -> bool: return not (w.a == m.a and w.b == m.b))
			Sects._tie(g, m.a, m.b, 30)
		"vein": _give(g, m.vein, m.a)
		"ourvein": _give(g, m.vein, "us")
		"censure":
			g.sects[m.a].power = maxf(25, g.sects[m.a].power - 12)
			g.sects[m.a].wealth = maxf(0, g.sects[m.a].wealth - 20)
		"blame": condemn(g, "the assembly has spoken")
		"pardon": forgive(g, "the assembly has spoken")
		"chair":
			c.chair = m.a
			if m.a != "us": return
			c.chairs += 1
			g.fame += 10
			Sim.say(g, "We lead all sects 万宗盟主, for the %s." % ["first time", "second time", "third time"][mini(2, c.chairs - 1)], "good")
			if c.chairs >= CROWN and not c.crowned:
				c.crowned = true
				c.crown = "new"

# --- days and hours ---

static func daily(g: Dictionary) -> void:
	if not g.has("concord") or not open(g): return
	var c: Dictionary = g.concord
	c.blame = maxf(0, c.blame - 0.5)
	_veins(g)
	_leagues(g)
	_small(g)
	_doom(g)
	if g.lost: return
	if c.chair == "us":
		Market.earn(g, "Seat of all sects", 3.0)
		for id: String in g.sects: g.sects[id].rel = minf(100, g.sects[id].rel + 0.1)
	if met_open(g) and not c.next: c.next = g.time + (NOTICE + 2) * Data.DAY
	if c.next and days(g, c.next) == NOTICE and c.get("told", 0) != c.next:
		c.told = c.next
		Sim.say(g, "The assembly of all sects 万宗大会 sits in %d days." % NOTICE, "info")
	Throne.daily(g)
	Envoys.daily(g)
	Sim.each(g, g.disciples, func(some: Array) -> void: Arts.tally_all(g, some))

static func settle(g: Dictionary) -> void:
	Arts.tally_all(g, g.disciples)

static func sells(g: Dictionary) -> float:
	return (1.1 if g.has("concord") and g.concord.roads > g.time else 1.0) * Throne.sells(g)

static func _ask(g: Dictionary, e: Dictionary, now := false) -> void:
	e.id = "concord"
	if now: g.concord.ask.push_front(e)
	elif g.concord.ask.size() < 3: g.concord.ask.append(e)

## One thing at a time, by daylight, and never while something is on fire.
static func hourly(g: Dictionary) -> void:
	if not g.has("concord") or g.lost or g.event or g.trib or g.bout or g.enemies or g.raid_warned or War.on(g) or Roam.here(g) or g.disciples.is_empty(): return
	var h := int(Brain.hour(g))
	if h < 8 or h > 18: return
	var c: Dictionary = g.concord
	if c.next and g.time >= c.next: return begin(g)
	if c.get("wait", 0) > g.time and not c.ask.any(func(x: Dictionary) -> bool: return x.what == "doom"): return
	while c.ask:
		var e: Dictionary = c.ask.pop_front()
		if not _stands(g, e): continue
		if e.has("who") and Person.find(g, e.who).is_empty(): e.who = _best(g, "combat").get("id", -1)
		c.wait = g.time + int(1.5 * Data.DAY)
		g.event = e
		return

## Things change while a matter waits its turn.
static func _stands(g: Dictionary, e: Dictionary) -> bool:
	match e.what:
		"vein": return part(g, e.vein) == 1.0 and Region.site(g, e.vein).owner == "us"
		"small": return g.concord.small[e.small].lord == "us"
		"call": return sworn(g, e.sect) and not Sects.at_war(g, e.sect).is_empty()
		"doom": return g.concord.doom > 0
		"spy", "stay": return Envoys.find(g, e.guest) != {}
	return true

## A sect has fallen, and another sits on its peak.
static func fell(g: Dictionary, id: String) -> void:
	if not g.has("concord"): return
	var c: Dictionary = g.concord
	for l: Dictionary in c.leagues.duplicate():
		l.of.erase(id)
		if l.head == id or l.of.size() < 2: c.leagues.erase(l)
	for k: String in c.small: if c.small[k].lord == id: c.small[k].lord = ""
	for v: Dictionary in c.veins.values(): if v.share == id: v.share = ""
	if c.chair == id: c.chair = ""
	c.ask = c.ask.filter(func(e: Dictionary) -> bool: return id not in [e.get("sect", ""), e.get("foe", "")])
	Envoys.gone(g, id)

# --- questions ---

static func _best(g: Dictionary, skill: String) -> Dictionary: return Tenets._best(g, skill)

static func _skill(t: Dictionary) -> String:
	for x: Array in t.options: if x[1].has("skill"): return x[1].skill
	return "talk"

static func text_of(what: Dictionary, ctx: Dictionary = {}) -> String:
	var out := []
	for x: String in what:
		var v: float = what[x]
		var n := "%+d" % int(v)
		match x:
			"stones": out.append("%s spirit stones" % n)
			"hurt": out.append("they come home hurt")
			"hands": out.append("%d new hands" % int(v))
			"fame", "virtue", "insight", "trust": out.append("%s %s" % [x, n])
			"favour": out.append("favour of the throne %s" % n)
			"mandate": out.append("mandate of heaven %s" % n)
			"blame": out.append("what is said against us %s" % n)
			"mood": out.append("everyone's mood %s" % n)
			"rel": out.append("relations %s" % n)
			"power": out.append("their strength %s" % n)
			_: out.append("%s %s" % [n, Data.RES_NAME[x].to_lower()])
	return Items.cap(", ".join(out))

static func apply(g: Dictionary, what: Dictionary) -> void:
	var e: Dictionary = g.event
	for x: String in what:
		var v: float = what[x]
		match x:
			"stones": g.stock.spirit = maxi(0, g.stock.spirit + int(v))
			"hurt":
				var d := Person.find(g, e.get("who", -1))
				if d: d.hp = maxf(1, d.hp - Person.max_hp(d) * v)
			"hands": Outer.join(g, int(v))
			"fame": g.fame = maxi(0, g.fame + int(v))
			"virtue": g.virtue = clampf(g.virtue + v, -100, 100)
			"insight": for d: Dictionary in g.disciples: d.insight = minf(100, d.insight + v)
			"mood": for d: Dictionary in g.disciples: Person.feel(g, d, "News from the wide world", int(v), 3)
			"trust": g.concord.small[e.small].trust = clampf(g.concord.small[e.small].trust + v, 0, 100)
			"favour": Throne.please(g, v)
			"mandate": g.throne.mandate = clampf(g.throne.mandate + v, 0, 100)
			"blame": blame(g, v, "We turned our back on the throne")
			"rel": Sects.change(g, e.sect, v, "How we answered them")
			"power": g.sects[e.sect].power = maxf(22, g.sects[e.sect].power + v)
			_: g.stock[x] = maxi(0, g.stock[x] + int(v))

static func odds(d: Dictionary, skill: String) -> int: return Tenets.trial_odds(d, skill)

## Every option of a plain question: [what we say, {cost, skill or odds, do, bad, then}].
static func plain(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	match e.what:
		"small": return TROUBLES[e.n].options
		"vein": return [["Share it with them", {"do": {"rel": 14}, "then": "share"}], ["Let %s settle it on the bridge", {"odds": duel_odds(g, Person.find(g, e.who), e.sect), "do": {"fame": 5, "rel": -3}, "bad": {"hurt": 0.35, "rel": 5}, "lose": "share"}],
			["Give them a warm coat for the way home", {"do": {"rel": -9}, "then": "march"}]]
		"call": return [["Send %s", {"skill": "combat", "do": {"rel": 14, "fame": 3}, "bad": {"rel": 8, "hurt": 0.4}}], ["Send spirit stones", {"cost": {"spirit": 8}, "do": {"rel": 9}}], ["Send good wishes", {"do": {"rel": -10}}]]
		"spy", "stay": return Envoys.plain(g)
	return Throne.plain(g)

static func title_of(g: Dictionary) -> Array:
	var e: Dictionary = g.event
	match e.what:
		"small": return [SMALL[e.small].name, "%s. Now a letter from them has come. %s" % [SMALL[e.small].text, TROUBLES[e.n].text]]
		"vein": return ["%s %s" % [vein_name(g, e.vein), VEINS[g.concord.veins[e.vein].el][0]], "An elder of the %s has come about %s. It runs under their fields too, they say, and the fields are thirsty." % [Sects.ALL[e.sect].name, Region.site(g, e.vein).name]]
		"call": return [league_of(g, "us").name, "The %s is at war with the %s, and reminds everyone at the table what a league is for." % [Sects.ALL[e.sect].name, Sects.ALL[e.foe].name]]
		"spy", "stay": return Envoys.title_of(g)
	return Throne.title_of(g)

static func view(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	if e.what == "meet": return _meeting(g)
	if e.what == "doom":
		var n := ransom(g)
		return {"title": "Condemned before the world", "text": "Three times the world has spoken against us. In %d days all sects together will hang their seals on our gate, and nobody who lives here now will live here then." % days(g, g.concord.doom), "options": [
			["Kneel, and pay %d spirit stones" % n, "One condemnation less, fame -10", g.stock.spirit >= n], ["Shut the gate, and let them come", "They attack within four days. If we beat them back, one condemnation less", true]]}
	var head := title_of(g)
	var d := Person.find(g, e.get("who", -1))
	var opts := []
	for o: Array in plain(g):
		var x: Dictionary = o[1]
		var say: String = o[0] % Lives.short(d) if o[0].contains("%s") and d else o[0]
		var can: bool = Sim.can_afford(g, x.get("cost", {}))
		if x.has("skill") or x.has("odds"):
			can = can and not d.is_empty()
			opts.append([say if d else "Send somebody", "%d%%: %s. Otherwise: %s" % [x.odds if x.has("odds") else odds(d, x.skill), text_of(x.do), text_of(x.bad)], can, "Nobody here can do it"])
		else: opts.append([say, ("%s. " % Sim.cost_text(x.cost) if x.has("cost") else "") + text_of(x.do), can])
	return {"title": head[0], "text": head[1], "options": opts}

static func _side_text(e: Dictionary, g: Dictionary) -> String:
	var yes: Array = e.lean.keys().filter(func(id: String) -> bool: return e.lean[id] > 0).map(func(id: String) -> String: return Sects.ALL[id].name)
	var no: Array = e.lean.keys().filter(func(id: String) -> bool: return e.lean[id] <= 0).map(func(id: String) -> String: return Sects.ALL[id].name)
	return "For it: %s.\nAgainst it: %s." % [", ".join(yes) if yes else "Nobody", ", ".join(no) if no else "Nobody"]

static func _meeting(g: Dictionary) -> Dictionary:
	var e: Dictionary = g.event
	var name := "The assembly of all sects 万宗大会"
	if e.step == "end": return {"title": name, "text": "%s\n\nThe tea is cold, and the mountain paths fill up with people who are all in the right." % e.said, "options": [["Ride home", "The next assembly is in %d days" % days(g, g.concord.next), true]]}
	var m: Dictionary = e.list[e.at]
	var n := count(g)
	var text := ("%s\n\n" % e.said if e.said else "") + "Matter %d of %d: %s.\n%s\nAs it stands: %d for it, %d against." % [e.at + 1, e.list.size(), motion_text(g, m), _side_text(e, g), n[0], n[1]]
	if e.step == "side":
		if m.k == "chair" and m.a != "us":
			var no := stand_problem(g)
			return {"title": name, "text": text, "options": [["Vote for the %s" % Sects.ALL[m.a].name, "Relations +10", true], ["Stand up ourselves", "Everyone votes on us instead. Whoever leads all sects has one voice more, 3 spirit stones a day, and 10 fame", no == "", no], ["Say nothing", "Nobody minds, and nobody notices", true]]}
		var does: String = MOTIONS[m.k][2] if MOTIONS.has(m.k) else "One voice more, 3 spirit stones a day, 10 fame"
		return {"title": name, "text": text, "options": [["Speak for it", does, true], ["Speak against it", "It is put away if more are against it", true], ["Say nothing", "The others settle it among themselves", true]]}
	var out := []
	var near := _nearest(g)
	var far := _nearest(g, true)
	if near and not e.favour:
		var price := favour_cost(g, near)
		out.append(["A quiet word with the %s, and %d spirit stones" % [Sects.ALL[near].name, price], "They change their mind", g.stock.spirit >= price])
	if far and not e.duel:
		var d := _best_fighter(g)
		if d: out.append(["Let %s step into the ring against the %s" % [Lives.short(d), Sects.ALL[far].name], "%d%%: they change their mind, fame +3. Otherwise: fame -3, and they come home hurt" % duel_odds(g, d, far), true])
	out.append(["Let the hands be counted", "%d for it, %d against" % n, true])
	return {"title": name, "text": text, "options": out}

static func _best_fighter(g: Dictionary) -> Dictionary:
	return Tenets._able(g).reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if a.is_empty() or Person.might(b) > Person.might(a) else a, {})

static func choose(g: Dictionary, i: int) -> void:
	var e: Dictionary = g.event
	var v := view(g)
	i = clampi(i, 0, v.options.size() - 1)
	if not v.options[i][2]: return
	if e.what == "meet": return _speak(g, i, v)
	if e.what == "doom":
		if i == 0: kneel(g)
		g.event = {}
		return
	var x: Dictionary = plain(g)[i][1]
	Sim.pay(g, x.get("cost", {}))
	var d := Person.find(g, e.get("who", -1))
	var well := true
	if x.has("skill") or x.has("odds"):
		well = Rng.f(g.concord) * 100 < (x.odds if x.has("odds") else odds(d, x.skill))
		if x.has("skill"): d.skills[x.skill] += 0.2
		Sim.say(g, ("%s came back with good news." if well else "%s came back without good news.") % d.name, "good" if well else "bad", d.id)
	apply(g, x.do if well else x.bad)
	var then: String = x.get("then", "") if well else x.get("lose", "")
	if then: _then(g, e, then)
	g.event = {}

static func _then(g: Dictionary, e: Dictionary, then: String) -> void:
	match then:
		"share":
			g.concord.veins[e.vein].merge({"share": e.sect, "held": "us"}, true)
			Sim.say(g, "From today half of it goes to the %s: %s." % [Sects.ALL[e.sect].name, vein_name(g, e.vein)], "info")
		"march":
			var s := Region.site(g, e.vein)
			if s.threat or War.quiet(g, e.sect) or not Rng.chance(g.concord, clampf(0.3 - g.sects[e.sect].rel * 0.008, 0.05, 0.8)): return
			s.threat = {"sect": e.sect, "until": g.time + int(3.5 * Data.DAY)}
			Sim.say(g, "The %s is marching on %s. We have three days to send someone." % [Sects.ALL[e.sect].name, s.name], "bad")
		_:
			if e.what in ["spy", "stay"]: Envoys.then(g, e, then)
			else: Throne.then(g, e, then)

static func _speak(g: Dictionary, i: int, v: Dictionary) -> void:
	var e: Dictionary = g.event
	if e.step == "end":
		g.event = {}
		return
	var m: Dictionary = e.list[e.at]
	if e.step == "side":
		if i == 2: return _settle_vote(g)
		if m.k == "chair" and m.a != "us":
			if i == 0: Sects.change(g, m.a, 10, "We voted for them")
			else:
				m.a = "us"
				_table(g)
			e.side = 1
		else: e.side = 1 if i == 0 else -1
		e.step = "work"
		return
	var last: bool = i == v.options.size() - 1
	if last: return _settle_vote(g)
	if i == 0 and _nearest(g) and not e.favour:
		var id := _nearest(g)
		g.stock.spirit -= favour_cost(g, id)
		e.lean[id] = 0.5 * e.side
		e.favour = true
		return
	var far := _nearest(g, true)
	var d := _best_fighter(g)
	e.duel = true
	if Rng.f(g.concord) * 100 < duel_odds(g, d, far):
		e.lean[far] = 0.5 * e.side
		g.fame += 3
		Sim.say(g, "%s won the word of the %s in the ring." % [d.name, Sects.ALL[far].name], "good", d.id)
	else:
		g.fame = maxi(0, g.fame - 3)
		d.hp = maxf(1, d.hp * 0.65)
		Sim.say(g, "%s was carried out of the ring. The %s was polite about it." % [d.name, Sects.ALL[far].name], "bad", d.id)
