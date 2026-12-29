class_name Debts
## What people owe each other 人情债: spirit stones that were lent, and favours that were done. Money is paid back, worked off,
## or ends in a quarrel. A favour is remembered until there is a chance to return it.
## A debt: {id, from, to, owe, due, why, late, work}. A favour: "from:to" to how many.

const DAYS := 6  ## to pay it back
const COURT := 5  ## days late when it becomes a matter for others
const GRIP := 1.5  ## what a day of working for somebody is worth

static func of(g: Dictionary, id: int) -> Array: return g.life.debts.filter(func(x: Dictionary) -> bool: return id in [x.from, x.to])

static func owes(g: Dictionary, id: int) -> float:
	return g.life.debts.reduce(func(v: float, x: Dictionary) -> float: return v + (x.owe if x.from == id else 0.0), 0.0)

static func find(g: Dictionary, id: int) -> Dictionary:
	for x: Dictionary in g.life.debts: if x.id == id: return x
	return {}

static func add(g: Dictionary, from: Dictionary, to: Dictionary, much: float, why: String) -> void:
	for x: Dictionary in g.life.debts:
		if x.from == from.id and x.to == to.id:
			x.owe += much
			return
	g.life.debts.append({"id": Bazaar.number(g), "from": from.id, "to": to.id, "owe": much, "due": g.time + DAYS * Data.DAY, "why": why, "late": 0, "work": false})

# --- favours ---

static func favour(g: Dictionary, from: int, to: int) -> int: return g.life.favours.get("%d:%d" % [from, to], 0)

## `to` has done something for `from`.
static func thank(g: Dictionary, from: int, to: int) -> void:
	# Two who owe each other are even.
	if favour(g, to, from): _less(g, to, from)
	else: g.life.favours["%d:%d" % [from, to]] = mini(3, favour(g, from, to) + 1)

static func _less(g: Dictionary, from: int, to: int) -> void:
	var k := "%d:%d" % [from, to]
	g.life.favours[k] = favour(g, from, to) - 1
	if g.life.favours[k] <= 0: g.life.favours.erase(k)

## `from` returns one, if they owe one.
static func repay(g: Dictionary, from: Dictionary, to: Dictionary) -> void:
	if not favour(g, from.id, to.id): return
	_less(g, from.id, to.id)
	Person.change_bond(g, from, to, 4)
	Mind.remember(g, to, "kind", "%s did not forget what they owed me" % Lives.short(from), 5, from.id)

## Everybody somebody owes a favour, or who owes them one: [[who, how many]], more than nothing when it is owed to them.
static func favours_of(g: Dictionary, id: int) -> Array:
	var out := []
	for k: String in g.life.favours:
		var two := k.split(":")
		var other := int(two[0]) if int(two[1]) == id else (int(two[1]) if int(two[0]) == id else -1)
		var o := Person.any(g, other)
		if o: out.append([o, g.life.favours[k] * (1 if int(two[1]) == id else -1)])
	return out

# --- lending ---

## Whether somebody would lend, and how gladly: 0 means no.
static func gladly(g: Dictionary, o: Dictionary, d: Dictionary, much: float) -> float:
	if o.id == d.id or Myself.is_me(o) or o.purse < much + 2: return 0.0
	var v := Mind.feeling(g, o, d) + favour(g, o.id, d.id) * 35.0 + (20.0 if Circles.same(g, o.id, d.id) else 0.0) + (60.0 if o.partner == d.id else 0.0) + (8.0 if o.traits.has("warm") else 0.0)
	return maxf(0.0, v - 22.0 - owes(g, d.id) * 2.0)

## Asks around for money. Friends lend it as it is; whoever has too much of it lends to anybody, for a third more.
static func borrow(g: Dictionary, d: Dictionary, much: float, why: String, but := -1) -> bool:
	if much <= 0 or owes(g, d.id) > 12: return false
	much = ceilf(much)
	var best := {}
	var top := 0.0
	for o: Dictionary in Person.folk(g):
		if o.id == but: continue
		var v := gladly(g, o, d, much)
		if v > top:
			best = o
			top = v
	var more := 1.0
	if best.is_empty():
		for o: Dictionary in Person.folk(g):
			if o.id in [d.id, but] or o.purse < much + 15 or Mind.temper(o).driven < 0.5 or d.bonds.get(o.id, 0.0) < -20: continue
			if best.is_empty() or o.purse > best.purse: best = o
		more = 1.34
	if best.is_empty(): return false
	best.purse -= much
	d.purse += much
	if more == 1.0:
		repay(g, best, d)
		Person.change_bond(g, best, d, 3)
	add(g, d, best, much * more, why)
	Bazaar.note(g, ("%s lent %s %d spirit stones" % [Lives.short(best), Lives.short(d), int(much)]) if much > 1 else "%s lent %s one spirit stone" % [Lives.short(best), Lives.short(d)])
	return true

static func paid(g: Dictionary, x: Dictionary, how := "") -> void:
	g.life.debts.erase(x)
	var a := Person.any(g, x.from)
	var b := Person.any(g, x.to)
	if a.is_empty() or b.is_empty(): return
	Person.change_bond(g, a, b, 5 if x.late == 0 else 2)
	if how: Sim.say(g, how % [a.name, b.name], "good", a.id)
	elif x.late: Sim.say(g, "%s has paid %s back at last." % [a.name, b.name], "info", a.id)

static func daily(g: Dictionary) -> void:
	for k: String in g.life.favours.keys():
		var two := k.split(":")
		if Person.any(g, int(two[0])).is_empty() or Person.any(g, int(two[1])).is_empty(): g.life.favours.erase(k)
	for x: Dictionary in g.life.debts.duplicate():
		var a := Person.any(g, x.from)
		var b := Person.any(g, x.to)
		if a.is_empty() or b.is_empty():
			# The dead owe nothing. Those who walked away owe it for ever.
			g.life.debts.erase(x)
			if b: Sim.say(g, "Nobody will pay %s back now." % b.name, "info", b.id)
			continue
		if not g.disciples.has(a) or not g.disciples.has(b):
			x.due += Data.DAY  # it waits until they are both home
			continue
		if x.work:
			x.owe -= GRIP
			Person.feel(g, b, "Somebody carries my water", 2, 1)
			if x.owe <= 0: paid(g, x, "%s has worked off what they owed %s.")
			continue
		if a.purse >= x.owe + 1 and (Bazaar.crook(a) < 0.5 or g.time >= x.due):
			a.purse -= x.owe
			b.purse += x.owe
			paid(g, x)
			continue
		if g.time < x.due: continue
		var some := maxf(0, floorf(a.purse * 0.5))
		a.purse -= some
		b.purse += some
		x.owe -= some
		if x.owe < 0.5:
			paid(g, x)
			continue
		x.late += 1
		Person.change_bond(g, a, b, -3)
		var pays := Circles.purse_for(g, a, x.owe)
		if pays:
			b.purse += x.owe
			paid(g, x, "%s owed %s, and their circle put the money together.")
		elif x.late == 2 and b.partner != a.id and Mind.temper(a).driven > 0.4 and Bazaar.crook(a) < 0.3:
			x.work = true
			Sim.say(g, "%s cannot pay %s back, and works it off instead." % [a.name, b.name], "info", a.id)
		elif x.late == COURT:
			Person.change_bond(g, a, b, -15)
			Mind.remember(g, b, "slight", "%s owes me and will not pay" % Lives.short(a), -7, a.id)
			if Justice.open(g) and Justice.bring(g, "debt", a.id, b.id, x.owe): x.case = true
			else: Sim.say(g, "%s and %s are shouting at each other over %d spirit stones." % [a.name, b.name, ceili(x.owe)], "bad", a.id)
		elif x.late > COURT + 6 and not x.get("case", false):
			g.life.debts.erase(x)
			Lives.loyalty(g, b, -5, "Nobody helped me get my money back")
			Sim.say(g, "%s has given up on what %s owes. They will not speak of it, or to each other." % [b.name, a.name], "bad", b.id)

## Those that have come to a quarrel and wait for somebody to say something.
static func sour(g: Dictionary) -> Array: return g.life.debts.filter(func(x: Dictionary) -> bool: return x.late >= COURT and not x.work and not x.get("case", false) and g.disciples.has(Person.any(g, x.from)) and not Person.any(g, x.to).is_empty())

## The master settles it: "pay" from the stores, "work" it off, or "drop" it.
static func settle(g: Dictionary, x: Dictionary, how: String) -> bool:
	var a := Person.any(g, x.from)
	var b := Person.any(g, x.to)
	if a.is_empty() or b.is_empty() or x not in g.life.debts: return false
	match how:
		"pay":
			if g.stock.spirit < ceili(x.owe): return false
			Market.spend(g, "Debts of our people", ceili(x.owe))
			b.purse += x.owe
			Lives.loyalty(g, a, 8, "The master paid what I owed")
			Lives.loyalty(g, b, 2, "The master saw to it that I was paid")
			paid(g, x)
		"work":
			x.work = true
			x.erase("case")
			Lives.loyalty(g, a, -1, "I carry water for what I owe")
			Lives.loyalty(g, b, 2, "The master saw to it that I was paid")
		"drop":
			g.life.debts.erase(x)
			Lives.loyalty(g, a, 3, "The master struck out what I owed")
			Lives.loyalty(g, b, -7, "The master gave away my money")
	return true

## A sentence of the discipline hall also settles the money.
static func judged(g: Dictionary, a: int, b: int, how: String) -> void:
	for x: Dictionary in g.life.debts.duplicate():
		if x.from != a or x.to != b: continue
		x.erase("case")
		if how in ["clear", "mercy"]: g.life.debts.erase(x)
		else: x.work = true

## What was taken is given back: to whoever lost it, or to the stores.
static func give_back(g: Dictionary, d: Dictionary, to: Dictionary, much: float) -> void:
	var got := minf(d.purse, much)
	d.purse -= got
	if to.is_empty(): Market.earn(g, "Given back", got)
	else:
		to.purse += got
		if much - got >= 1: add(g, d, to, much - got, "the money back for a fake")

# --- healing each other ---

const HEALER := 3.0  ## how much of the art it takes to touch somebody else's wounds

## Whoever knows how looks after the wounded without being told.
static func care(g: Dictionary, d: Dictionary, o: Dictionary) -> Dictionary:
	if d.skills.heal < HEALER or o.hp >= Person.max_hp(o) * 0.7 or o.task.get("kind", "") in ["fight", "flee", "depart"] or Crowd.cared(g, o.id, "treat", d.id): return {}
	var f := Mind.feeling(g, d, o)
	if f < -25: return {}
	return {"kind": "treat", "prio": 1.1 + d.skills.heal * 0.06 + clampf(f, 0, 60) * 0.01 + favour(g, d.id, o.id) * 0.5 + (0.6 if Circles.same(g, d.id, o.id) else 0.0), "pos": Vector2i(o.pos.round()), "left": 70, "extra": {"with": o.id, "own": true, "was": o.hp}, "note": "they are hurt, and I know how"}

## Friends pay nothing and remember it. Strangers give a coin.
static func cared(g: Dictionary, d: Dictionary, o: Dictionary, was: float) -> void:
	if o.is_empty() or o.hp < was + 6: return
	Titles.did(d, "treat")
	if favour(g, d.id, o.id): repay(g, d, o)
	elif Mind.feeling(g, d, o) >= 15 or Circles.same(g, d.id, o.id) or o.purse < 2: thank(g, o.id, d.id)
	else:
		o.purse -= 1
		d.purse += 1
	Person.change_bond(g, d, o, 5)
	Mind.remember(g, o, "kind", "%s dressed my wounds" % Lives.short(d), 5, d.id)
