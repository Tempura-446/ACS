class_name Fate
## Fate cards 天命: at the end of every chapter of the long scroll three are laid out, and one is kept for the rest of the
## game. Some carry a price. One in six is a great fate 大天命 and does half as much again.

const BRIGHT := 0.17
const SCALED := ["qi", "take", "hit", "break", "ward", "coin", "larder", "work", "find"]

static func held(g: Dictionary) -> Array:
	return g.story.get("fates", []) if g.has("story") else []

## All that our cards add up to in one thing.
static func sum(g: Dictionary, what: String) -> float:
	var v := 0.0
	for c: Dictionary in held(g): v += worth(c, what)
	return v + Stars.sum(g, what) + Depths.sum(g, what) + Bygone.sum(g, what)

static func has(g: Dictionary, what: String) -> bool:
	return held(g).any(func(c: Dictionary) -> bool: return Scroll.FATES[c.id].do.has(what))

static func worth(c: Dictionary, what: String) -> float:
	var v: float = Scroll.FATES[c.id].do.get(what, 0.0)
	return roundf(v * 1.5) if c.get("great", false) and what in SCALED else v

static func text(c: Dictionary) -> String:
	var f: Dictionary = Scroll.FATES[c.id]
	if not f.text.contains("%d"): return f.text
	var n := int(worth(c, f.do.keys()[0]))
	return f.text % n

static func name(c: Dictionary) -> String: return Scroll.FATES[c.id].name + (", a great fate" if c.get("great", false) else "")

## Three different cards nobody holds yet. Never three with a price.
static func deal(g: Dictionary) -> Array:
	var free: Array = Scroll.FATES.keys().filter(func(k: String) -> bool:
		var f: Dictionary = Scroll.FATES[k]
		if f.lock and not g.story.open.has(f.lock): return false
		if k == "book" and g.story.known: return false
		return not held(g).any(func(c: Dictionary) -> bool: return c.id == k) and not g.story.get("passed", []).has(k))
	var out := []
	var most := (5 if g.story.start == "five" else 3) + Heaven.cards(g)
	while out.size() < most and free:
		var k: String = Rng.pick(g, free)
		free.erase(k)
		if Scroll.FATES[k].price and out.filter(func(c: Dictionary) -> bool: return Scroll.FATES[c.id].price > 0).size() >= most - 2: continue
		out.append({"id": k, "great": bool(Scroll.FATES[k].bright) and Rng.chance(g, BRIGHT + Heaven.bright(g))})
	return out

static func take(g: Dictionary, c: Dictionary) -> void:
	var s: Dictionary = g.story
	var do: Dictionary = Scroll.FATES[c.id].do
	s.fates.append(c)
	Sim.say(g, "A fate is chosen: %s." % name(c), "good")
	if do.has("stones"): Market.earn(g, "Gifts", do.stones)
	if do.has("book"): Story.unmask(g, false)
	for k: String in ["seal", "heart"]: s[k] += do.get(k, 0)
	s.foe_might = minf(100, s.foe_might + do.get("foe", 0))
	if do.has("guest"):
		var d := Admission.applicant(g)
		Admission.season(d, clampi(Story.usual_stage(g) + 1, 1, 6))
		Admission.join(g, d)

static func daily(g: Dictionary) -> void:
	if held(g).is_empty(): return
	var n := int(sum(g, "larder"))
	if n:
		g.stock.rice += n
		g.stock.herbs += 2
	var owed := mini(int(sum(g, "debt")), int(g.stock.spirit))
	if owed > 0: Market.spend(g, "Debts", owed)
	var least := sum(g, "loyal")
	if least: for d: Dictionary in Person.everyone(g): d.loyal = maxf(d.loyal, least)

## Once an hour for one person: what the cards do to an inner demon.
static func demon(g: Dictionary, d: Dictionary) -> void:
	d.demon = minf(100.0, d.demon + sum(g, "demon") / 24.0)
	if has(g, "still"): d.demon = minf(d.demon, 50.0)

## Somebody is about to die, and the ashes remember them. Once in every chapter.
static func spares(g: Dictionary, d: Dictionary) -> bool:
	if not has(g, "ashes") or g.story.spared == g.story.chapter: return false
	g.story.spared = g.story.chapter
	Sim.say(g, "%s should have died there. The ashes would not have it." % d.name, "good", d.id)
	return true
