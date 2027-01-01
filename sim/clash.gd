class_name Clash
## Weapon against weapon 兵器相克, and the one great move of every family 绝技.
##
## Eighteen kinds are six families. Two rings of three: long weapons keep blades away, blades are too quick for heavy ones, heavy
## ones break long ones; soft ones turn arrows, arrows silence musicians, and music unravels what is soft.
##
## In a commanded battle every blow brings the family closer to its move; all of its people make it together. They do the same.
## Theirs is announced, and the family that beats it can break it. g.battle.clash = {us {family: 0..1}, them {..}, coming {fam, at}, broke}

const FAM := {
	"edge": {"name": "Blades", "han": "锋", "kinds": ["sword", "saber", "twins"], "el": "metal", "beats": "heavy", "why": "Too quick for anything heavy",
		"move": "A Thousand Leaves", "mhan": "千叶", "does": "Each of them cuts three times, before the first cut is felt"},
	"long": {"name": "Long arms", "han": "长", "kinds": ["spear", "halberd", "staff"], "el": "wood", "beats": "edge", "why": "No blade gets past the point",
		"move": "Forest of Spears", "mhan": "枪林", "does": "Everybody close to them is struck and thrown back"},
	"heavy": {"name": "Heavy arms", "han": "重", "kinds": ["great", "axe", "hammer"], "el": "earth", "beats": "long", "why": "Breaks the shaft, and then the arm",
		"move": "The Mountain Falls", "mhan": "崩山", "does": "The ground gives way: whoever stands there is hurt and stunned"},
	"far": {"name": "Flying arms", "han": "飞", "kinds": ["bow", "darts", "flying"], "el": "fire", "beats": "sound", "why": "Arrives before the second note",
		"move": "Rain of a Hundred Arrows", "mhan": "箭雨", "does": "All of it comes down where they stand closest together"},
	"soft": {"name": "Soft arms", "han": "柔", "kinds": ["whip", "fan", "parasol", "pen"], "el": "water", "beats": "far", "why": "Turns aside whatever flies",
		"move": "Silk Around the Wrist", "mhan": "缠丝", "does": "The nearest of them cannot move a hand for a while"},
	"sound": {"name": "Music", "han": "音", "kinds": ["flute", "zither"], "el": "water", "beats": "soft", "why": "Loosens what only holds by yielding",
		"move": "The Long Song", "mhan": "长歌", "does": "Our own find their breath again, and theirs lose the beat"},
}
const GAIN := 1.2
const LOSS := 0.86
const BLOWS := 8.0  ## how many each of them has to land before the family is ready
const THEIRS := 13.0
const CROWD := 3  ## they need this many of a kind for a move of their own
const WARNING := 26  ## steps between the sign and the blow

static var _fam := {}

static func fam(kind: String) -> String:
	if _fam.is_empty(): for f: String in FAM: for k: String in FAM[f].kinds: _fam[k] = f
	return _fam.get(kind, "edge" if kind == "knife" else "")

static func beats(a: String, b: String) -> bool: return a != "" and FAM[a].beats == b

static func answer(f: String) -> String:
	for k: String in FAM: if FAM[k].beats == f: return k
	return ""

## The family a sect is known for, or "".
static func carried(g: Dictionary, sect: String) -> String:
	if not Sects.ALL.has(sect): return ""
	return fam(Combat.ARMS.get(Sects.ALL[sect].get("fighter", ""), "sword"))

## What one kind is worth against another.
static func edge(mine: String, theirs: String) -> float:
	var a := fam(mine)
	var b := fam(theirs)
	return GAIN if beats(a, b) else (LOSS if beats(b, a) else 1.0)

# --- the moves ---

static func begin(g: Dictionary) -> void: g.battle.clash = {"us": {}, "them": {}, "coming": {}, "broke": 0}

static func state(g: Dictionary) -> Dictionary:
	if not g.battle.has("clash"): begin(g)
	return g.battle.clash

## Those of one family who stand in the fight.
static func hands(g: Dictionary, side: String, f: String) -> Array:
	if side == "them": return g.enemies.filter(func(e: Dictionary) -> bool: return fam(Combat.arm(e)) == f)
	return g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight" and fam(Combat.arm(d)) == f)

## Somebody has landed a blow.
static func blow(g: Dictionary, x: Dictionary) -> void:
	if not Battle.on(g): return
	var side := "us" if x.has("skills") else "them"
	var f := fam(Combat.arm(x))
	if not f: return
	var s: Dictionary = state(g)[side]
	s[f] = minf(1.0, s.get(f, 0.0) + 1.0 / ((BLOWS if side == "us" else THEIRS) * maxi(1 if side == "us" else CROWD, hands(g, side, f).size())))
	if side == "us" and s[f] >= 1.0 and not g.arms.get("moves", false):
		g.arms.moves = true
		Sim.say(g, "A weapon seal is full. Touch it, and everybody who carries that weapon strikes together.", "good")

static func ready(g: Dictionary, f: String) -> bool: return Battle.on(g) and state(g).us.get(f, 0.0) >= 1.0 and not hands(g, "us", f).is_empty()

## The families of ours on the field, the ones that are furthest first.
static func ours(g: Dictionary) -> Array:
	return FAM.keys().filter(func(f: String) -> bool: return not hands(g, "us", f).is_empty())

static func cast(g: Dictionary, f: String) -> bool:
	if not ready(g, f): return false
	var s := state(g)
	s.us[f] = 0.0
	var who := hands(g, "us", f)
	Battle._mark(g, FAM[f].move)
	# The right answer at the right moment.
	if s.coming and beats(f, s.coming.fam):
		var them := hands(g, "them", s.coming.fam)
		for e: Dictionary in them: e.cool = maxi(0, e.cool) + 30
		Sim.say(g, "%s breaks %s before it has begun." % [FAM[f].move, FAM[s.coming.fam].move], "good", who[0].id)
		for e: Dictionary in them: g.fx.append({"pos": e.pos, "text": "broken", "kind": "hit"})
		s.coming = {}
		s.broke += 1
	else: Sim.say(g, "%s: %s." % [Region.names(who.slice(0, 3)), FAM[f].move], "good", who[0].id)
	_make(g, f, who, g.enemies.duplicate(), true)
	for d: Dictionary in who:
		Arms.practise(d, 0.6)
		Pact.live(g, d, "slain", 0.5)
	return true

static func tick(g: Dictionary) -> void:
	var s := state(g)
	if s.coming:
		var who := hands(g, "them", s.coming.fam)
		if who.size() < 2: s.coming = {}
		elif g.time >= s.coming.at:
			var f: String = s.coming.fam
			s.coming = {}
			Sim.say(g, "%s of theirs comes down on us." % FAM[f].move, "bad")
			_make(g, f, who, g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") in ["fight", "flee"]), false)
	else:
		for f: String in s.them:
			if s.them[f] < 1.0: continue
			s.them[f] = 0.0
			if hands(g, "them", f).size() < CROWD: continue
			s.coming = {"fam": f, "at": int(g.time) + WARNING}
			Sim.say(g, "They draw together for %s. %s could break it." % [FAM[f].move, FAM[answer(f)].name], "bad")
			break
	if g.battle.auto and int(g.time) % 10 == 0: lead(g)

## When nobody gives the word, they keep an answer for a while, and otherwise use what they have.
static func lead(g: Dictionary) -> void:
	var s := state(g)
	for f: String in s.us:
		if not ready(g, f): continue
		if s.coming and not beats(f, s.coming.fam): continue
		if f == "sound" and not s.coming and not g.disciples.any(func(d: Dictionary) -> bool: return not d.downed and d.hp < Person.max_hp(d) * 0.75): continue
		cast(g, f)
		return

static func _make(g: Dictionary, f: String, who: Array, them: Array, us: bool) -> void:
	var el: String = FAM[f].el
	var mid := Battle._middle(who)
	g.fx.append({"pos": mid, "kind": "art", "text": FAM[f].move, "el": el, "power": {"edge": "sweep", "long": "sweep", "heavy": "roar", "far": "sweep", "soft": "roar", "sound": "mend"}[f]})
	var force := func(x: Dictionary) -> float: return Person.attack(x) * (1.12 if Pact.of(x) else 1.0) if us else x.atk * 0.75
	var hit := func(x: Dictionary, y: Dictionary, v: float) -> void:
		if us:
			if g.enemies.has(y): Combat._hit_enemy(g, y, v, x, Elements.strikes(x))
		elif not y.downed: Combat._hurt(g, y, v, x.get("el", ""), x)
	var near := func(x: Dictionary, r: float) -> Array:
		var all: Array = them.filter(func(y: Dictionary) -> bool: return y.pos.distance_to(x.pos) < r and (not us or g.enemies.has(y)))
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(x.pos) < b.pos.distance_squared_to(x.pos))
		return all
	match f:
		"edge":
			for x: Dictionary in who:
				var y: Array = near.call(x, 4.0)
				for i in 3: if y:
					Combat._swing(g, x, y[i % y.size()].pos, el, 1.3)
					hit.call(x, y[i % y.size()], force.call(x) * 0.8)
		"long":
			var done := {}
			for x: Dictionary in who: for y: Dictionary in near.call(x, 3.6):
				if done.has(y.id): continue
				done[y.id] = true
				Combat._swing(g, x, y.pos, el, 1.3)
				var to: Vector2 = y.pos + (y.pos - x.pos).normalized() * 1.8
				if World.reachable(g, roundi(to.x), roundi(to.y)) and (not Bastion.holds(g) or Bastion.inside(g, to) == Bastion.inside(g, y.pos)): y.pos = to
				y.cool = maxi(0, y.cool) + 12
				hit.call(x, y, force.call(x) * 1.5)
		"heavy":
			for x: Dictionary in who:
				var y: Array = near.call(x, 3.2)
				if y: Combat._swing(g, x, y[0].pos, el, 1.6)
				for z: Dictionary in y.slice(0, 4):
					z.cool = maxi(0, z.cool) + 10
					hit.call(x, z, force.call(x) * 0.8)
		"far":
			var spot := Vector2.ZERO
			var most := 0
			for y: Dictionary in them:
				var n: int = them.filter(func(z: Dictionary) -> bool: return z.pos.distance_to(y.pos) < 2.6).size()
				if n > most:
					most = n
					spot = y.pos
			var under: Array = them.filter(func(y: Dictionary) -> bool: return y.pos.distance_to(spot) < 2.6)
			for x: Dictionary in who: for i in 3: if under:
				var y: Dictionary = under[(i + who.find(x)) % under.size()]
				Combat._swing(g, x, y.pos, el, 1.2)
				hit.call(x, y, force.call(x) * 0.75)
		"soft":
			var held := {}
			for x: Dictionary in who:
				var n := 0
				for y: Dictionary in near.call(x, 5.0):
					if held.has(y.id) or n >= 2: continue
					held[y.id] = true
					n += 1
					Combat._swing(g, x, y.pos, el)
					y.cool = maxi(0, y.cool) + 26
					if us: y.still = maxi(y.get("still", 0), int(g.time) + 20)
					hit.call(x, y, force.call(x) * 0.5)
		"sound":
			var own: Array = g.disciples.filter(func(d: Dictionary) -> bool: return not d.downed and d.task.get("kind", "") == "fight") if us else g.enemies
			for o: Dictionary in own:
				var top: float = Person.max_hp(o) if us else o.max_hp
				o.hp = minf(top, o.hp + top * minf(0.3, 0.1 + 0.03 * who.size()))
				if us: g.fx.append({"pos": o.pos, "kind": "art", "text": "+", "el": "wood", "power": "mend"})
			for y: Dictionary in them: y.cool = maxi(0, y.cool) + 7
