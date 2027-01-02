class_name Ladder
## Two pages that lay out the ranks of the world: the realms people climb, and the tiers things are made in.

static func realms(h: Hud, d: Dictionary) -> void:
	var v := h._modal("The long road up", "%s stands at %s %s." % [Lives.short(d), Cultivation.title(d), Cultivation.han(d)], true)
	var at := Person.realm(d)
	for i in range(Data.REALMS.size() - 1, -1, -1):
		var r: Array = Data.REALMS[i]
		var ink: Color = Look.GOLD if i == at else (Look.TEXT if i < at else Look.MUTED)
		var years: String = "%d years" % Data.LIFESPAN[i] if Data.LIFESPAN[i] < 99999 else "no end"
		var lines := [h.row([h.lab("%s %s" % [r[0], r[1]], 18, ink, true), h.lab(years, 16, ink, false, false)])]
		if i <= at + 1: lines.append(h.lab(r[2], 16, Look.MUTED))
		for k: String in Beyond.LIST: if Data.STAGES[Beyond.LIST[k].stage].realm == i: lines.append(h.lab("%s %s" % [Zh.of(Beyond.LIST[k].name), Beyond.LIST[k].han] if not Zh.on else Beyond.LIST[k].han, 17, Look.EL[Beyond.LIST[k].el].lightened(0.15), true))
		v.add_child(h.col(lines, 0))
	v.add_child(h.lab("The years are how long most people live there. From the Golden Core on, heaven tests every step.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

static func things(h: Hud) -> void:
	var v := h._modal("How things are ranked", "", true)
	for part: Array in [["Gear and treasures", Data.GEAR_TIERS], ["Heart methods and forms", Data.ART_TIERS], ["Pills", Data.PILL_TIERS], ["Spirit beasts", Data.BEAST_TIERS]]:
		v.add_child(h.section(part[0]))
		var all := []
		for i in (4 if part[0] == "Pills" else 5): all.append(h.lab("%s %s" % [part[1][i][0], part[1][i][1]], 17, Look.TIER[i], true, false))
		v.add_child(h.flow(all))
	v.add_child(h.section("Above all tiers"))
	v.add_child(h.flow([h.lab("Legendary treasure 传世灵宝", 17, Look.LEGEND, true, false), h.lab("Mythical treasure 先天至宝", 17, Look.MYTH, true, false)]))
	v.add_child(h.lab("There is only one of each. A legendary treasure does something nothing else can. A mythical one changes a whole mountain, and decides for itself who may hold it.", 16, Look.MUTED))
	v.add_child(h.section("Grades"))
	v.add_child(h.lab("Gear and arts also have a grade inside their tier: low 下品, middle 中品, high 上品, peerless 极品. A peerless piece is about a third stronger than a low one, but a higher tier always beats a lower one.", 17))
	v.add_child(h.lab("Skilled hands and costly work make better grades. Beasts rise an order in the Beast garden.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))

## Which element beats which. el marks one of them.
static func ring(h: Hud, el := "") -> void:
	var v := h._modal("The five elements 五行", "", true)
	v.add_child(ElementRing.make(el))
	for e: String in Data.ELS:
		var on: bool = el == "" or el == e or Data.CONTROLS[e] == el
		v.add_child(h.lab(Elements.WHY[e] + ".", 17, Look.EL[e] if on else Look.MUTED, on))
	v.add_child(h.lab("A blow of the stronger element does 30% more. A blow of the weaker one does 20% less.", 16))
	v.add_child(h.lab("Weapons and arts decide the blow. Armour decides the body. Without them, a person has the element of their law. Ward towers strike with the element they are built of.", 16, Look.MUTED))
	v.add_child(h.btn("Close", h.close_modal))
