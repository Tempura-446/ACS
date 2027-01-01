class_name TreasurePage
extends RefCounted
## Treasures of the world: which are ours, who has the others, and what is only a rumour.

var h: Hud
var g: Dictionary:
	get: return h.g
var words := {}  ## the last thing each spirit said

func show() -> void:
	h.close_modal()
	h._open_sheet("treasures", "Treasures of the world", func() -> String:
		return str([g.treasures.list.keys().map(func(id: String) -> Array:
			var e := Relics.entry(g, id)
			return [e.at, e.step, e.sect, e.who, int(e.get("spirit", {}).get("trust", 0) / 5)]), int(g.time / 240)]), _body)

func _body() -> void:
	h.hint("treasures", "There is only one of each. Rumours lead to some, rivals keep others, and a master smith may make one once in a lifetime. Each does something nothing else can.")
	var ours := Relics.with(g, "ours")
	ours.sort_custom(func(a: String, b: String) -> bool: return Relics.is_myth(a) and not Relics.is_myth(b))
	h.body.add_child(h.section("Ours"))
	if ours.is_empty(): h.body.add_child(h.lab("None yet. The world is patient about these things.", 16, Look.MUTED))
	for id: String in ours: h.body.add_child(card(id))
	var talk := Relics.with(g, "rumour")
	if talk or Hunt.now(g): h.body.add_child(h.section("Rumours"))
	h.seek.card(h.body)
	for id: String in talk: h.body.add_child(card(id))
	h.body.add_child(h.section("In other hands"))
	for id: String in Relics.with(g, "sect") + Relics.with(g, "prize"): h.body.add_child(card(id))
	var lost := Relics.with(g, "lost") + Relics.with(g, "gone").filter(func(id: String) -> bool: return Relics.entry(g, id).log.size() > 0)
	if lost: h.body.add_child(h.section("Lost"))
	for id: String in lost: h.body.add_child(card(id))
	var hidden: Array = Relics.with(g, "unheard").filter(func(id: String) -> bool: return not Relics.is_myth(id))
	if hidden: h.body.add_child(h.lab("There are %d more that nobody has spoken of in our lifetime." % hidden.size() + (" Old books hint at older things still, 先天至宝, for a sect that lasts long enough." if g.treasures.myths == 0 else ""), 16, Look.MUTED))

func ink(id: String) -> Color:
	return Look.MYTH if Relics.is_myth(id) else Look.LEGEND

func where(id: String) -> String:
	var e := Relics.entry(g, id)
	match e.at:
		"ours":
			var f := Relics.find(g, id)
			if f.is_empty(): return "Nobody can find it"
			match f.where:
				"worn": return "With %s" % f.who.name
				"bag": return "%s keeps it" % f.who.name
				"road": return "On the road home"
				"raid": return "In an enemy's hands, still in the valley"
			return "In our stores"
		"sect": return "Held by the %s" % Sects.ALL[e.sect].name
		"prize": return "Prize of the next Contest of Five Peaks"
		"rumour": return "The trail leads to %s, stop %d of %d. Warm for %d days" % [Region.site(g, Relics.next_stop(e)).name, e.step + 1, e.trail.size(), maxi(0, ceili((e.until - g.time) / float(Data.DAY)))]
		"lost": return "Somewhere out there"
	return "Gone from the world"

func card(id: String) -> Control:
	var d := Relics.def(g, id)
	var e := Relics.entry(g, id)
	var known: bool = e.at not in ["lost", "gone"]
	return h._card(h.row([RelicArt.make(g, id, 64, not known), h.col([h.row([h.lab(d.name, 18, ink(id), true), h.lab(d.han, 17, ink(id), true, false)]), h.lab(where(id) + ".", 16, Look.MUTED)], 0)], 10), func() -> void: open(id))

## Everything about one of them.
func open(id: String) -> void:
	var d := Relics.def(g, id)
	var e := Relics.entry(g, id)
	var v := h._modal("%s %s" % [d.name, d.han], d.story, true)
	var art := RelicArt.make(g, id, 168, e.at in ["lost", "gone"])
	v.add_child(art)
	v.move_child(art, 1)
	v.add_child(h.lab(Relics.POWER[d.power] + ".", 18, ink(id), true))
	var f := Relics.find(g, id) if e.at == "ours" else {}
	if f: v.add_child(h.lab("%s. %s." % [Items.cap(Items.tier_text(f.item)), Items.stat_text(Items.stats(f.item)) + (". " + Items.element_text(Items.element(f.item)) if Items.element(f.item) else "")], 16, Look.MUTED))
	v.add_child(h.lab(where(id) + ".", 17))
	if e.has("spirit") and e.at == "ours": _spirit(v, id, d, e)
	match e.at:
		"rumour":
			v.add_child(h.lab("“%s”" % Relics.clue(g, id), 16, Look.MUTED))
			v.add_child(h.btn("Show it on the map", func() -> void:
				h.close_modal()
				h._site = Relics.next_stop(e)
				h.show_world(), true))
		"sect":
			var no := Relics.buy_problem(g, id)
			var buy := h.btn("Buy it for %d spirit stones" % Relics.ASK if not no else "To buy it: %s" % (no[0].to_lower() + no.substr(1)), func() -> void:
				if Relics.buy(g, id):
					h.main.sfx.play("rise")
					h.main.save()
					open(id))
			buy.disabled = no != ""
			v.add_child(buy)
			var hold := Relics.dare_problem(g, id)
			var dare := h.btn("%s challenges them for it, %d%%" % [Lives.short(Steward.champion(g)), Relics.dare_odds(g, id)] if not hold else hold, func() -> void:
				h.main.sfx.play("rise" if Relics.dare(g, id) else "bad")
				h.main.save()
				open(id))
			dare.disabled = hold != ""
			v.add_child(dare)
			v.add_child(h.lab("If we lose, it costs up to 15 spirit stones and a bad wound. Win or lose, they will remember. They may also bring it here themselves, on a raid.", 16, Look.MUTED))
		"ours":
			if f and f.where == "vault": v.add_child(h.btn("Open the armoury", func() -> void:
				h.close_modal()
				h.stores.show("Armoury"), true))
			elif f and f.where == "worn": v.add_child(h.btn("Visit %s" % Lives.short(f.who), func() -> void:
				h.close_modal()
				h.open_disciple(f.who.id), true))
	v.add_child(h.section("Its story"))
	if d.past: v.add_child(h.lab(d.past, 16, Look.MUTED))
	if e.kills: v.add_child(h.lab("%d attackers have fallen to it." % e.kills if e.kills > 1 else "One attacker has fallen to it.", 16))
	for l: Array in e.log: v.add_child(h.lab("Day %d. %s." % [int(l[0] / Data.DAY) + 1, l[1]], 16))
	v.add_child(h.btn("Close", h.close_modal))

func _spirit(v: VBoxContainer, id: String, d: Dictionary, e: Dictionary) -> void:
	var sp: Dictionary = e.spirit
	var who := Person.any(g, sp.who)
	v.add_child(h.section("%s, the spirit inside 器灵" % d.spirit))
	v.add_child(h.lab(("It has chosen %s, and is %s." % [who.name, Relics.trust_text(sp.trust)] if who else "It has not chosen anyone yet.") + ("" if Relics.on(g, id) else " Its power sleeps."), 16))
	v.add_child(h.bar(func() -> float: return sp.trust / 100.0, Look.MYTH, 10))
	v.add_child(h.lab("It loves %s. A happy, faithful keeper earns its trust; an unhappy one loses it." % d.loves, 16, Look.MUTED))
	if words.has(id): v.add_child(h.lab("“%s”" % words[id], 18, Look.TEXT))
	var f := Relics.find(g, id)
	if who and g.disciples.has(who) and f and (f.where != "worn" or f.who.id != who.id) and f.where != "raid" and f.where != "road": v.add_child(h.btn("Put it into %s's hands" % Lives.short(who), func() -> void:
		Relics.hand(g, id, who)
		h.main.sfx.play("rise")
		open(id), true))
	var ask := h.btn("Sit down and talk with it" if Relics.can_speak(g, id) else "It has said enough for today", func() -> void:
		words[id] = Relics.speak(g, id)
		h.main.sfx.play("good")
		open(id))
	ask.disabled = not Relics.can_speak(g, id)
	v.add_child(ask)
	var no := Relics.offer_problem(g, id)
	var gift := h.btn("Bring an offering, %s" % Sim.cost_text(Relics.GIFT) if not no else no, func() -> void:
		Relics.offer(g, id)
		h.main.sfx.play("good")
		open(id))
	gift.disabled = no != ""
	v.add_child(gift)
