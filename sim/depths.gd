class_name Depths
## The depths of a secret realm 秘境深处: floors under the first heart, blessings and curses for the length of one visit, chambers that
## tell a story, doors only some people can open, and what lies at the bottom. sim/realm.gd walks the map and asks here.
##
## g.realm gets `theme`, `floor` (1 to 3), `boons` and `curses` (keys of DepthLore), `pick` (three to choose from), `next` (the mode after
## choosing), `paces` (steps taken), `sure` (this one thing cannot go wrong), `weak` (the next fight), `gives` (gifts left at this heart).
## g.depths: {best {theme: floor}, keeps [theme treasures], freed (people brought out), turn (which story comes next)}.

const FLOORS := 3
const ROWS := 3  ## of chambers before the heart, on the floors below the first
const HARDER := [[1.0, 1.3, 1.6], [1.0, 1.12, 1.27], [1.0, 1.12, 1.27]]  ## what each floor does to everything that fights, by difficulty. Measured
const AIR := 5  ## that comes with every floor below

static func fresh(g: Dictionary) -> void:
	if not g.has("depths"): g.depths = {"best": {}, "keeps": [], "freed": 0, "turn": 0}
	var r: Dictionary = g.realm
	if r.is_empty(): return
	# A gate that was open before 2.6 leads somewhere too.
	if not r.has("theme"): r.theme = DepthLore.THEMES.keys().filter(func(t: String) -> bool: return DepthLore.THEMES[t].not != r.el)[int(r.site) % 5]
	if r.state == "in" and not r.has("floor"): begin(r)

static func begin(r: Dictionary) -> void:
	r.merge({"floor": 1, "boons": [], "curses": [], "pick": [], "next": "path", "paces": 0, "sure": false, "weak": false, "gives": 1}, true)

static func draw(g: Dictionary, el: String) -> String:
	var last: String = g.get("theme_last", "")
	g.theme_last = Rng.pick(g, DepthLore.THEMES.keys().filter(func(t: String) -> bool: return DepthLore.THEMES[t].not != el and t != last))
	return g.theme_last

static func harder(g: Dictionary, n: int) -> float: return HARDER[g.hard][n - 1]

static func floor_of(g: Dictionary) -> int: return g.realm.get("floor", 1)

# --- what we carry ---

## All that blessings and curses add up to in one thing.
static func v(g: Dictionary, what: String) -> int:
	var out := 0
	for k: String in g.realm.get("boons", []): out += DepthLore.BOONS[k].do.get(what, 0)
	for k: String in g.realm.get("curses", []): out += DepthLore.CURSES[k].do.get(what, 0)
	return out

static func thread(g: Dictionary, t: String) -> int:
	return g.realm.get("boons", []).filter(func(k: String) -> bool: return DepthLore.BOONS[k].thread == t).size()

static func full(g: Dictionary, t: String) -> bool: return thread(g, t) >= 3

## Three to choose from. One of them follows a thread we already hold, at most one is a bargain.
static func offer(g: Dictionary, only := "") -> void:
	var r: Dictionary = g.realm
	var left: Array = DepthLore.BOONS.keys().filter(func(k: String) -> bool: return not r.boons.has(k) and (only == "" or DepthLore.BOONS[k].thread == only))
	if left.is_empty(): return
	var out := []
	var held: Array = left.filter(func(k: String) -> bool: return thread(g, DepthLore.BOONS[k].thread) > 0 and not DepthLore.BOONS[k].has("pact"))
	if held: out.append(Rng.pick(g, held))
	while out.size() < 3:
		var pool: Array = left.filter(func(k: String) -> bool: return not out.has(k) and not (DepthLore.BOONS[k].has("pact") and out.any(func(o: String) -> bool: return DepthLore.BOONS[o].has("pact"))))
		if pool.is_empty(): break
		out.append(Rng.pick(g, pool))
	r.pick = out
	r.next = r.mode
	r.mode = "boon"

static func take(g: Dictionary, k: String) -> void:
	var r: Dictionary = g.realm
	var b: Dictionary = DepthLore.BOONS[k]
	r.boons.append(k)
	r.pick = []
	r.mode = r.next
	r.air = maxi(0, r.air + b.do.get("air", 0))
	if b.do.has("now"): _mend(g, b.do.now / 100.0)
	r.said = "We carry this now: %s." % _low(b.name)
	if thread(g, b.thread) == 3: r.said += "\nThree threads of %s pull tight: %s." % [DepthLore.THREADS[b.thread].name.to_lower(), _low(DepthLore.THREADS[b.thread].full)]
	if b.do.has("see"): Realm._look(g)

static func curse(g: Dictionary) -> void:
	var left: Array = DepthLore.CURSES.keys().filter(func(k: String) -> bool: return not g.realm.curses.has(k))
	if left.is_empty(): return
	var k: String = Rng.pick(g, left)
	g.realm.curses.append(k)
	g.realm.said += "\nSomething follows us now: %s." % _low(DepthLore.CURSES[k].name)

static func lift(g: Dictionary) -> void:
	if g.realm.get("curses", []).is_empty(): return
	g.realm.said += "\nSomething let go of us: %s." % _low(DepthLore.CURSES[g.realm.curses.pop_back()].name)

static func _low(s: String) -> String: return s[0].to_lower() + s.substr(1)

static func _mend(g: Dictionary, part: float) -> void:
	for d: Dictionary in Realm.party(g): d.hp = clampf(d.hp + Person.max_hp(d) * part, minf(d.hp, 3.0), Person.max_hp(d))

## Every chance in here goes through this.
static func odds(g: Dictionary, n: int, low := 5, high := 95) -> int: return clampi(n + v(g, "odds"), low, high)

static func chance(g: Dictionary, percent: int) -> bool: return g.realm.get("sure", false) or Rng.chance(g, percent / 100.0)

## A chamber is behind us.
static func cleared(g: Dictionary) -> void:
	var t := Region.trip(g, g.realm.trip)
	if v(g, "heal"): _mend(g, v(g, "heal") / 100.0)
	if v(g, "spirit") > 0: t.loot.spirit = t.loot.get("spirit", 0) + v(g, "spirit")

## Air the next step costs.
static func pace(g: Dictionary) -> int: return 0 if full(g, "breath") and g.realm.paces % 2 else 1

static func step(g: Dictionary) -> void:
	var n := pace(g)
	g.realm.paces = g.realm.get("paces", 0) + 1
	if n: Realm._spend(g, n)
	else: Realm._rival(g)

## How much of their strength is left to those we fight, {hp, atk, start}.
static func soft(g: Dictionary, big: bool) -> Dictionary:
	var hp := (1.0 - v(g, "hp") / 100.0) * (1.0 - v(g, "big") / 100.0 if big else 1.0)
	return {"hp": clampf(hp, 0.35, 2.0), "atk": clampf(1.0 - v(g, "atk") / 100.0, 0.35, 2.0), "start": (0.8 if full(g, "edge") else 1.0) * (0.66 if g.realm.get("weak", false) else 1.0)}

## The same as one number, for a guess at how a fight will go.
static func soft_all(g: Dictionary, big: bool) -> float:
	var s := soft(g, big)
	return sqrt(s.hp * s.start * s.atk)

# --- the floors ---

static func rows(floor_: int) -> int: return Realm.DEPTH if floor_ == 1 else ROWS

static func can_go_down(g: Dictionary) -> bool: return g.realm.get("won", false) and floor_of(g) < FLOORS

## Air is strength for those who have time to breathe it.
static func can_sit(g: Dictionary) -> bool:
	return can_go_down(g) and g.realm.air >= 2 and Realm.party(g).any(func(d: Dictionary) -> bool: return d.hp < Person.max_hp(d) * 0.99)

static func sit(g: Dictionary) -> void:
	g.realm.air -= 2
	_mend(g, 0.22)
	g.realm.said = "They sat with their backs to it. It beats very slowly, and after a while so did they."

static func air_below(g: Dictionary) -> int: return AIR + v(g, "deep") - (1 if g.realm.el == "fire" else 0)

static func down(g: Dictionary) -> void:
	var r: Dictionary = g.realm
	r.floor = floor_of(g) + 1
	r.merge({"rooms": Realm._lay(g, r.el, r.theme, r.floor), "at": -1, "won": false, "mode": "path", "scouted": -9, "air": r.air + air_below(g), "allies": "", "foe": "", "gifts": [], "gives": 1}, true)
	r.said = "Under the heart there is a stair. %s" % ["The light here comes from below.", "Nobody has cut steps this far down. They were worn by one pair of feet."][r.floor - 2]
	# Whoever walked with us goes home with their gift. Others may have found another way in.
	var last: String = r.rival.sect
	var ids: Array = g.sects.keys().filter(func(id: String) -> bool: return id != last and not War.bowed(g, id))
	if ids and Rng.chance(g, 0.6):
		r.rival = Realm._newcomers(g, Rng.pick(g, ids))
		r.steps = 1.0
		Realm._rival(g)
		r.rooms[r.rival.at].seen = true
	else: r.rival = {"sect": last, "at": -1, "state": "none", "might": 1.0}
	Realm._look(g)
	offer(g)

static func reached(g: Dictionary) -> void:
	var best: Dictionary = g.depths.best
	best[g.realm.theme] = maxi(best.get(g.realm.theme, 0), floor_of(g))

# --- the chambers ---

## Puts the special chambers into a floor that has been laid out. Each gets a room of its own.
static func furnish(g: Dictionary, out: Array, theme: String, floor_: int) -> void:
	var last := rows(floor_) - 1
	var wants := [["spring", 1 if floor_ > 1 else 2, last - 1 if floor_ == 1 else last], ["guard", 1 if floor_ == 1 else 0, last], [DepthLore.THEMES[theme].own, 1, last], ["shrine", 0 if floor_ > 1 else 1, last]]
	if floor_ > 1:
		wants.append(["champion", 1, last])
		if not g.realm.get("met_captive", false) and Rng.chance(g, 0.5):
			wants.append(["captive", 1, last])
			g.realm.met_captive = true
	var used := []
	for w: Array in wants:
		var free: Array = range(out.size()).filter(func(i: int) -> bool: return out[i].kind != "heart" and out[i].row >= w[1] and out[i].row <= w[2] and i not in used)
		if free.is_empty(): continue
		# One that is there already will do.
		var there: Array = free.filter(func(i: int) -> bool: return out[i].kind == w[0])
		var i: int = there[0] if there else Rng.pick(g, free)
		out[i].kind = w[0]
		used.append(i)
	# Stories take turns, so that none is told twice before all have been.
	for c: Dictionary in out:
		c.n = g.depths.turn * 5 + Rng.i(g, 0, 1) * 120 if c.kind in ["odd", "riddle"] else Rng.i(g, 0, 239)
		if c.kind in ["odd", "riddle"]: g.depths.turn += 1

static func scene(c: Dictionary) -> Dictionary:
	var all: Array = DepthLore.SCENES.get(c.kind, [])
	return all[int(c.get("n", 0)) % all.size()] if all else {}

static func riddle(c: Dictionary) -> Array: return DepthLore.RIDDLES[int(c.get("n", 0)) % DepthLore.RIDDLES.size()]

## The answers in the order they are shown, as numbers into the riddle. The right one is number 0.
static func answers(c: Dictionary) -> Array:
	var way: Array = [[0, 1, 2], [1, 0, 2], [2, 1, 0], [1, 2, 0], [0, 2, 1], [2, 0, 1]][int(c.get("n", 0)) / 7 % 6]
	return way.filter(func(i: int) -> bool: return i != c.get("not", -1))

## Whoever does best in what a scene asks for, and how good their chances are.
static func _by(g: Dictionary, k: String) -> Dictionary:
	return Realm._best(g, func(d: Dictionary) -> float: return Stats.edge(d, k) if Stats.SIX.has(k) else d.skills[k])

static func scene_odds(g: Dictionary, o: Array) -> int:
	if o[2] == "": return o[3]
	var d := _by(g, o[2])
	return odds(g, o[3] + (Stats.edge(d, o[2]) * 5 if Stats.SIX.has(o[2]) else int(d.skills[o[2]] * 2.5)))

## Who hangs from the broken bridge, and who would go back for them.
static func hanging(g: Dictionary) -> Dictionary:
	var who := Realm.party(g)
	return who[int(Realm.here(g).get("n", 0)) % who.size()]

static func friend_of(d: Dictionary, among: Array) -> Dictionary:
	var out := {}
	for o: Dictionary in among: if o.id != d.id and (out.is_empty() or d.bonds.get(o.id, 0.0) > d.bonds.get(out.id, 0.0)): out = o
	return out

static func pull_odds(g: Dictionary) -> int:
	var d := hanging(g)
	var f := friend_of(d, Realm.party(g))
	if f.is_empty(): return odds(g, 45 + int(d.skills.step * 2.5))
	return odds(g, 42 + int(d.bonds.get(f.id, 0.0) * 0.45) + int(f.skills.step * 2) + (15 if d.partner == f.id else 0))

## The doors that stand open for somebody of this party, here and now: [[number in DOORS, person]].
static func doors(g: Dictionary) -> Array:
	var out := []
	var kind: String = Realm.here(g).get("kind", "")
	for i in DepthLore.DOORS.size():
		var x: Dictionary = DepthLore.DOORS[i]
		if kind not in x.in or x.how == "pass" and g.realm.el == "earth": continue
		for d: Dictionary in Realm.party(g):
			if x.has("might") and (Might.of(d).get("k", "") != x.might or Might.of(d).charge < Might.FULL): continue
			if x.has("past") and (d.get("inner", {}).get("k", "") != x.past or d.inner.n < 1): continue
			if x.has("trait") and not d.traits.has(x.trait): continue
			out.append([i, d])
			break
	return out.slice(0, 2)

static func _door_text(x: Dictionary) -> String:
	return ("It uses up all their force. " if x.has("might") else "") + {"sure": "It cannot go wrong", "weak": "It starts the fight at two thirds of its health", "pass": "It lets us by"}[x.how]

## What can be done in a chamber of the depths, and what somebody of ours can do in any.
static func options(g: Dictionary) -> Array:
	var r: Dictionary = g.realm
	var c := Realm.here(g)
	var out := []
	for x: Array in doors(g):
		if not (r.weak and DepthLore.DOORS[x[0]].how == "weak"): out.append(["door%d" % x[0], DepthLore.DOORS[x[0]].label % Lives.short(x[1]), _door_text(DepthLore.DOORS[x[0]])])
	match c.kind:
		"shrine": out.append(["light", "Take the light of one", "A blessing, one of three"])
		"riddle":
			var q := riddle(c)
			for i: int in answers(c): out.append(["a%d" % i, "\"%s\"" % q[1][i], ""])
			var d := _by(g, "wit")
			if not c.has("not") and r.air > 0: out.append(["think", "Let %s think it over" % Lives.short(d), "1 air. One wrong answer falls away"])
			out.append(["round", "Find another way round", "2 air"])
		"chasm":
			var d := hanging(g)
			var f := friend_of(d, Realm.party(g))
			if f: out.append(["pull", "%s goes back for %s" % [Lives.short(f), Lives.short(d)], "%d%%: both are safe, and will not forget it. Otherwise both lose 30%% health" % pull_odds(g)])
			else: out.append(["pull", "Climb out alone", "%d%%: safe. Otherwise 30%% less health" % pull_odds(g)])
			var t := Region.trip(g, r.trip)
			if t.finds or t.loot.values().any(func(n: int) -> bool: return n > 1): out.append(["cut", "Cut the sack loose", "Nobody is hurt. %s and half of the supplies are gone" % (t.finds[-1][1].name if t.finds else "Nothing else")])
			out.append(["rope", "Knot a rope out of our belts", "2 air. Nobody is hurt"])
		"champion": out.append(["fight", "Return the bow", Realm.forecast(g, "guard") + ". " + Elements.text(c.el) + " Whoever beats it chooses a blessing"])
		_:
			var s := scene(c)
			for i in s.get("opts", []).size():
				var o: Array = s.opts[i]
				if o[4].get("air", 0) < 0 and r.air < -o[4].air: continue
				var by := "" if o[2] == "" else Lives.short(_by(g, o[2]))
				out.append(["s%d" % i, o[0] % by if by else o[0], ("%d%%: " % scene_odds(g, o) if by else "") + (_low(o[1]) if by else o[1])])
	return out

## The words for a chamber of ours, or "" for all others.
static func text(g: Dictionary) -> String:
	var c := Realm.here(g)
	match c.get("kind", ""):
		"riddle": return Realm.KINDS.riddle[1] + "\nIt says: \"%s\"\nRight: insight +10 for everyone and a blessing. Wrong: something follows us" % riddle(c)[0]
		"chasm":
			var d := hanging(g)
			return Realm.KINDS.chasm[1] + "\n%s is hanging on by one hand." % Lives.short(d)
	return scene(c).get("text", "")

## True when it was something of ours, and is done.
static func act(g: Dictionary, k: String) -> bool:
	var r: Dictionary = g.realm
	var c := Realm.here(g)
	if k.begins_with("door"):
		_door(g, int(k.trim_prefix("door")))
		return true
	if c.kind not in ["shrine", "riddle", "chasm", "champion"] and not DepthLore.SCENES.has(c.kind): return false
	var t := Region.trip(g, r.trip)
	if k == "round":
		Realm._spend(g, 2)
		r.said = "There was a way round, long, low and full of spiders."
	elif k == "light":
		Realm._cleared(g)
		r.said = "The other two went out by themselves."
		offer(g)
		return true
	elif k == "think":
		Realm._spend(g, 1)
		c["not"] = 1 + int(c.get("n", 0)) % 2
		r.said = "%s walked up and down in front of it. The stone pretended not to watch." % Lives.short(_by(g, "wit"))
		if Realm.met(g): r.mode = "meet"
		return true
	elif c.kind == "riddle":
		if k == "a0" or r.sure:
			for d: Dictionary in Realm.party(g): d.insight = minf(100, d.insight + 10)
			r.said = "\"Correct,\" said the stone, a little hurt. The door opened."
			Realm._cleared(g)
			offer(g)
			return true
		r.said = "\"No,\" said the stone, and was very pleased. The door opened all the same."
		curse(g)
	elif c.kind == "chasm": _chasm(g, k, t)
	else:
		var s: Array = scene(c).opts[int(k.trim_prefix("s"))]
		var by := {} if s[2] == "" else _by(g, s[2])
		var good := chance(g, scene_odds(g, s))
		r.said = s[5] if good else s[7]
		if by and "%s" in r.said: r.said = r.said % Lives.short(by)
		var gave: String = _apply(g, t, s[4] if good else s[6], by)
		Realm._cleared(g)
		if gave: offer(g, "" if gave == "any" else gave)
		return true
	Realm._cleared(g)
	return true

static func _door(g: Dictionary, i: int) -> void:
	var r: Dictionary = g.realm
	var x: Dictionary = DepthLore.DOORS[i]
	var mine: Array = doors(g).filter(func(o: Array) -> bool: return o[0] == i)
	if mine.is_empty(): return
	var d: Dictionary = mine[0][1]
	if x.has("might"):
		d.might.charge = 0.0
		d.might.n += 1
	Mind.remember(g, d, "pride", "In %s they needed what only I could do" % Realm.name_of(g), 6)
	if x.how == "weak":
		r.weak = true
		r.said = x.say
		Realm._battle(g, "guard")
		return
	if x.how == "pass":
		r.said = x.say
		Realm._cleared(g)
		return
	# The best that can happen in here happens.
	var c := Realm.here(g)
	r.sure = true
	var k: String = {"seal": "seal%d" % d.id, "heap": "all", "garden": "root", "mirror": "look", "ghost": "learn", "riddle": "a0", "chasm": "pull"}.get(c.kind, "")
	if k == "":
		var all: Array = scene(c).opts
		for n in all.size(): if all[n][3] < 100: k = "s%d" % n
	if DepthLore.SCENES.has(c.kind) or c.kind in ["riddle", "chasm"]: act(g, k)
	else: Realm._do(g, k)
	r.sure = false
	r.said = x.say + ("\n" + r.said if r.said else "")

static func _chasm(g: Dictionary, k: String, t: Dictionary) -> void:
	var r: Dictionary = g.realm
	var d := hanging(g)
	var f := friend_of(d, Realm.party(g))
	match k:
		"pull":
			var good := chance(g, pull_odds(g))
			for o: Dictionary in [d, f]: if o and not good: o.hp = maxf(3, o.hp - Person.max_hp(o) * 0.3)
			if f:
				Person.change_bond(g, d, f, 14 if good else 8)
				Mind.remember(g, d, "friend", "%s came back for me on the broken bridge" % Lives.short(f), 9 if good else 6, f.id)
				r.said = ("%s did not ask anybody. One hand, one belt, and both lay on the far side and laughed too loudly." % Lives.short(f)) if good else "%s went back at once. They fell together, not very far, and not very softly." % Lives.short(f)
			else: r.said = "Hand over hand, and not one look down." if good else "The rock came along. It was not very far down."
		"cut":
			for x: String in t.loot: t.loot[x] = t.loot[x] / 2
			var gone: String = t.finds.pop_back()[1].name if t.finds else ""
			r.said = "The sack fell for a long time. They counted, and stopped counting." + ("\n%s was in it." % gone if gone else "")
		"rope":
			Realm._spend(g, 2)
			r.said = "Four belts and a scarf. They had to hold up their trousers for the rest of the way."

## Carries out what a scene says. Returns the thread a blessing is to come from, "any", or "" for none.
static func _apply(g: Dictionary, t: Dictionary, fx: Dictionary, by: Dictionary) -> String:
	var r: Dictionary = g.realm
	var who := Realm.party(g)
	var out := ""
	for k: String in fx:
		var n: Variant = fx[k]
		match k:
			"boon": out = "any"
			"edge": out = "edge"
			"curse": curse(g)
			"lift": lift(g)
			"tax": t.loot.spirit = t.loot.get("spirit", 0) / 2
			"air":
				if n < 0: Realm._spend(g, -n)
				else: r.air += n
			"see": for c: Dictionary in r.rooms: if c.row > Realm.here(g).row and c.row <= Realm.here(g).row + n: c.sign = c.kind
			"heal": _mend(g, n)
			"hurt": for d: Dictionary in who: d.hp = maxf(3, d.hp - Person.max_hp(d) * n)
			"find": r.said += "\nWith us now: %s." % Realm._found(g, t, n)
			"arm":
				var it := Arms.roll(g, "weapon", Realm._tier(g, n), "", 2, r.el)
				t.finds.append([by.id, it])
				r.said += "\nWith us now: %s (%s)." % [it.name, Items.tier_text(it)]
			"manual":
				var it := Items.manual(g, Arts.invent(g, "heart" if Rng.chance(g, 0.4) else "form", r.el, Realm._tier(g, 10.0), ""))
				t.finds.append([by.id if by else who[0].id, it])
				r.said += "\nWith us now: %s." % it.name
			"virtue": g.virtue = clampf(g.virtue + n, -100, 100)
			"train", "train2": for d: Dictionary in who: d.skills[n] = minf(20, d.skills[n] + 2)
			"qi":
				var low := Realm._best(g, func(x: Dictionary) -> float: return -x.stage * 10.0 - x.qi / Cultivation.need(x))
				Cultivation.gain(g, low, Cultivation.need(low) * n)
				r.said += "\n%s ate it." % Lives.short(low)
			"herbs", "spirit": t.loot[k] = t.loot.get(k, 0) + n
			"insight": for d: Dictionary in who: d.insight = minf(100, d.insight + n)
			"demon": for d: Dictionary in ([by] if by else who): d.demon = clampf(d.demon + n, 0, 100)
			"mood": for d: Dictionary in who: Person.feel(g, d, "What we saw in there", n, 4)
			"luck": for d: Dictionary in who: Stats.grow(d, "luck", n)
			"pages": t.pages = t.get("pages", 0) + n
			"bond": for d: Dictionary in who: for o: Dictionary in who: if o.id > d.id: Person.change_bond(g, d, o, n)
			"free": _free(g, t, by if by else who[0])
	return out

## Somebody who has been in here for a hundred years, and is not very much older for it. They walk home with us.
static func _free(g: Dictionary, t: Dictionary, by: Dictionary) -> void:
	var d := Person.create(g, Vector2(World.center(g)))
	for el: String in d.roots: d.roots[el] = clampi(roundi(d.roots[el] * 1.15) + (12 if el == g.realm.el else 0), 3, 99)
	for s: String in d.skills: d.skills[s] = maxf(d.skills[s], Rng.between(g, 1, 5))
	d.skills.lore = Rng.between(g, 9, 14)
	d.skills[Rng.pick(g, Stats.BATTLE)] = Rng.between(g, 8, 13)
	var high: int = Realm.party(g).reduce(func(n: int, x: Dictionary) -> int: return maxi(n, x.stage), 0)
	Admission.season(d, clampi(high - 1, 1, 5))
	Renown.mark(d, "freed", by, Realm.name_of(g))
	Mind.remember(g, d, "home", "A hundred years behind a wall, and then a hand", 9, by.id)
	Mind.remember(g, by, "pride", "%s had been in there for a hundred years, and I got them out" % Lives.short(d), 8, d.id)
	t.saved = t.get("saved", []) + [d]
	g.depths.freed += 1
	g.realm.said += "\n%s will come home with us." % Lives.short(d)

# --- the heart and the way out ---

## What a deeper heart holds besides the gifts of the first.
static func gifts(g: Dictionary) -> Array:
	var out := []
	var n := floor_of(g)
	if n < 2: return out
	if n >= FLOORS and not g.depths.keeps.has(_keep(g)): out.append("keep")
	if legend(g) and Rng.chance(g, 0.25 if n == 2 else 0.6): out.append("legend")
	if Charts.open(g): out.append("chart")
	out.append("egg")
	return out

static func _keep(g: Dictionary) -> String: return DepthLore.THEMES[g.realm.theme].keep

## A thing of legend nobody has heard of yet, or "".
static func legend(g: Dictionary) -> String:
	for id: String in Relics.LEGEND: if Relics.LEGEND[id].slot != "beast" and Relics.entry(g, id).get("at", "") == "unheard": return id
	return ""

static func give(g: Dictionary, k: String, t: Dictionary) -> void:
	var r: Dictionary = g.realm
	match k:
		"keep":
			var id := _keep(g)
			var it: Dictionary = DepthLore.KEEPS[id]
			g.depths.keeps.append(id)
			r.said = "%s was not guarded by anything any more. It had only been waiting to be asked." % it.name
			Sim.say(g, "%s now stands in our hall: %s." % [it.name, _low(it.does)], "good")
		"legend":
			var id := legend(g)
			var d := Realm._best(g, func(x: Dictionary) -> float: return Person.might(x))
			Relics.win(g, id, "Found by %s at %s" % [d.name, Realm.name_of(g)])
			t.finds.append([d.id, Relics.piece(g, id)])
			r.said = "%s. There are songs about it, and the songs are too modest." % Relics.name_of(g, id)
		"chart":
			Charts.find(g, "realm")
			r.said = "The floor of the heart was a chart. They copied it on their knees, line by line."
		"egg":
			t.egg = r.el
			t.old = true
			r.said = "It lay in the warmest place, and something inside it knocked twice."

static func gift_text(g: Dictionary, k: String) -> Array:
	if k == "keep":
		var it: Dictionary = DepthLore.KEEPS[_keep(g)]
		return ["Take %s" % _low(it.name), "%s. It stays with the sect for good" % it.does]
	if k == "legend": return ["Take %s" % (_low(Relics.name_of(g, legend(g))) if Relics.name_of(g, legend(g)).begins_with("The ") else Relics.name_of(g, legend(g))), "A legendary thing nobody outside has ever heard of"]
	return {"chart": ["Copy the great formation", "Formation charts to choose from, or scraps of one"], "egg": ["Take the old egg", "An egg of old blood. What hatches from it is born with a gift"]}[k]

## Somebody is still inside, and their friend knows it. {out: [...], held: [...]}: who goes back, and how it ends.
static func go_back(g: Dictionary, out: Array, held: Array) -> void:
	for d: Dictionary in held.duplicate():
		var near: Array = out.filter(func(o: Dictionary) -> bool: return o.bonds.get(d.id, 0.0) >= 60 or o.partner == d.id or d.id in o.parents or o.id in d.parents)
		if near.is_empty(): continue
		var f := friend_of(d, near)
		var good := Rng.chance(g, odds(g, 45 + int(f.skills.step * 2.5), 10, 85) / 100.0)
		Person.change_bond(g, d, f, 12)
		if good:
			held.erase(d)
			out.append(d)
			Mind.remember(g, d, "friend", "%s came back through a closing gate for me" % Lives.short(f), 10, f.id)
			Sim.say(g, "%s would not leave %s behind, turned round in the gate, and came out again with them." % [f.name, Lives.short(d)], "good", f.id)
		else:
			out.erase(f)
			held.append(f)
			Sim.say(g, "%s would not leave %s behind, and went back in. Then the gate closed." % [f.name, Lives.short(d)], "bad", f.id)

# --- at home ---

## What the things from the bottom add up to. Read through Fate.sum.
static func sum(g: Dictionary, what: String) -> float:
	var out := 0.0
	for k: String in g.get("depths", {}).get("keeps", []): out += DepthLore.KEEPS[k].do.get(what, 0)
	return out

## What a careful leader takes of three, for those who play without looking.
static func sensible_boon(g: Dictionary) -> int:
	var fit: float = Realm._mean(g, func(d: Dictionary) -> float: return d.hp / Person.max_hp(d))
	var best := 0
	var top := -99.0
	for i: int in g.realm.pick.size():
		var b: Dictionary = DepthLore.BOONS[g.realm.pick[i]]
		var x: float = {"edge": 5.0, "breath": 4.0, "shade": 2.5, "luck": 3.0}[b.thread] + thread(g, b.thread) * 1.5 - (2.0 if b.has("pact") else 0.0)
		if b.do.has("now"): x += (1.0 - fit) * 8
		if x > top:
			top = x
			best = i
	return best

## Whether a careful leader would go down now.
static func sensible_down(g: Dictionary) -> bool:
	var fit: float = Realm._mean(g, func(d: Dictionary) -> float: return d.hp / Person.max_hp(d))
	if fit < 0.6 or g.realm.air + air_below(g) < ROWS + 3: return false
	var ours := Region.might(Realm.party(g)) * (0.35 + 0.65 * fit)
	return ours > g.realm.force * 0.85 * harder(g, floor_of(g) + 1) * [0.8, 1.0, 1.06][g.hard] * soft_all(g, true) * 0.95
