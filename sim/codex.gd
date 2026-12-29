class_name Codex
## The handbook 万法阁: every page is made from the same tables the rules use, so it cannot say anything that is not so.
## An entry: {id, name, han, text: [lines], secret}. Secret ones stay closed until they have been met, in any game.

## Shelves in the order they stand: id: [name, what is on it].
const SHELVES := {
	"ways": ["How things work", "Everything the desk has ever explained, and what it has not come to yet"],
	"realms": ["Cultivation 境界", "The steps of the way, and the grades of a golden core"],
	"people": ["People 人物", "Gifts of birth, wounds that stay, paths and titles"],
	"skills": ["Body and craft 根骨技艺", "What the six attributes and every skill are good for"],
	"laws": ["Laws and spells 功法神通", "What each law gives, and every spell"],
	"houses": ["Buildings 营造", "What stands on a mountain, and what it does"],
	"battle": ["Battle 战阵", "Formations of people and of flags, and which beats which"],
	"furnace": ["Pills and herbs 丹药", "Known pills, rare herbs, flames of heaven and earth"],
	"things": ["Treasures 宝物", "Gear, runes, talismans, and the things there is only one of"],
	"beasts": ["Spirit beasts 灵兽", "What they can become"],
	"charts": ["Great formations 大阵", "The mountain guarding formations of this world"],
	"signs": ["Signs and guardians 四象生肖", "The twelve signs people are born under, and the four who watch the four sides"],
	"oath": ["Beliefs 道统", "What a sect can swear to, which beliefs carry each other, and what a sect can be founded as"],
	"anchors": ["Rooms and elements 五行秘室", "Specialty rooms, what they are built with, and the six legendary anchors"],
	"lines": ["Teacher and pupil 师承", "The manners a teacher leaves on a pupil, and what a peak can be good at"],
	"wide": ["The wide world 天下大势", "Great veins, small sects, what an assembly decides, and who sits on the throne"],
	"heaven": ["The will of heaven 天道", "The three who may watch over a sect, and the nine heavens"],
	"world": ["The world 天下", "The sects, the festivals of the year and hard times"],
}

static var _all := {}

const KIND := {"point": "A point. It beats wings, and breaks on a shell.", "wing": "Wings. They beat a shell, and a point goes through them.",
	"shell": "A shell. It beats a point, and wings close around it.", "wheel": "A wheel. Nothing beats it, and it beats nobody."}

static func shelf(id: String) -> Array:
	if not _all.has(id): _all[id] = _fill(id)
	return _all[id]

static func closed(e: Dictionary) -> bool: return e.secret and not Ledger.met(e.id)

static func find(id: String) -> Dictionary:
	for s: String in SHELVES: for e: Dictionary in shelf(s): if e.id == id: return e
	return {}

static func _e(id: String, name: String, text: Array, han := "", secret := false) -> Dictionary:
	return {"id": id, "name": name, "han": han, "text": text.filter(func(x: String) -> bool: return x != ""), "secret": secret}

static func _stop(s: String) -> String: return s if s == "" or s[-1] in ".!?" else s + "."

static func _fill(id: String) -> Array:
	var out := []
	match id:
		"ways": for k: String in Steward.LESSONS: out.append(_e("way:" + k, Steward.LESSONS[k][0], [Steward.LESSONS[k][1]]))
		"realms":
			for r: Array in Data.REALMS: out.append(_e("realm:" + r[0], r[0], [r[2]], r[1]))
			for k: String in Data.CORES: out.append(_e("core:" + k, "%s golden core" % k, [Data.CORES[k][0][0].to_upper() + Data.CORES[k][0].substr(1) + "."], Data.CORES[k][1]))
		"people":
			for k: String in Data.TRAITS: out.append(_e("trait:" + k, Data.TRAITS[k][0], [Data.TRAITS[k][1]], "", Data.TRAITS.keys().find(k) >= Data.BORN))
			for k: String in Data.SCARS: out.append(_e("scar:" + k, Data.SCARS[k][0], [_stop(Data.SCARS[k][1])]))
			for k: String in Data.PATHS: out.append(_e("path:" + k, Data.PATHS[k].name, [Data.PATHS[k].desc]))
			for k: String in Titles.LIST: out.append(_e("title:" + k, Titles.LIST[k].name, [Titles.need_text(k), Items.stat_text(Titles.LIST[k].plus)], Titles.LIST[k].han))
		"skills":
			for k: String in Stats.SIX: out.append(_e("six:" + k, Stats.SIX[k].name, [Stats.SIX[k].text], Stats.SIX[k].han))
			for k: String in Stats.SKILLS: out.append(_e("skill:" + k, Stats.SKILLS[k].name, [Stats.SKILLS[k].text], Stats.SKILLS[k].han))
		"laws":
			for k: String in Data.LAWS: out.append(_e("law:" + k, Data.LAWS[k].name, [Data.EL_NAME[Data.LAWS[k].el], Data.LAWS[k].desc], "", Data.LAWS[k].has("lost")))
			for k: String in Spells.KINDS: out.append(_e("spell:" + k, Spells.KINDS[k].name, [Data.EL_NAME[Spells.KINDS[k].el], _stop(Spells.KINDS[k].does % int(Spells.KINDS[k].by) if "%d" in Spells.KINDS[k].does else Spells.KINDS[k].does)], Spells.KINDS[k].han))
			for k: String in Spells.TURNS: for x: Array in Spells.TURNS[k]: out.append(_e("turn:" + k + str(Spells.TURNS[k].find(x)), x[0], [Spells.KINDS[k].name, x[2] + "."], x[1]))
			for k: String in Might.LIST: out.append(_e("might:" + k, Might.LIST[k].name, [Data.EL_NAME[Might.LIST[k].el], _stop(Might.LIST[k].does % Might.LIST[k].by if "%d" in Might.LIST[k].does else Might.LIST[k].does)], Might.LIST[k].han, true))
		"houses":
			for k: String in Data.ROOMS: out.append(_e("room:" + k, Data.ROOMS[k].name, [Data.ROOMS[k].desc]))
			for k: String in Data.WONDERS: out.append(_e("wonder:" + k, Data.WONDERS[k].name, [_stop(Data.WONDERS[k].desc)]))
			for k: String in Giants.LIST: out.append(_e("giant:" + k, Giants.LIST[k].name, [Giants.LIST[k].text], Giants.LIST[k].han))
		"battle":
			for k: String in Battle.FORMS: out.append(_e("form:" + k, Battle.FORMS[k].name, [Battle.FORMS[k].text] + [Battle.FORMS[k].from, KIND[Battle.FORMS[k].way]], Battle.FORMS[k].han))
			for k: String in Grand.KINDS: out.append(_e("grand:" + k, Grand.KINDS[k].name, [Grand.KINDS[k].text], Grand.KINDS[k].han, true))
			for k: String in Flags.PATTERNS: out.append(_e("flag:" + k, Flags.PATTERNS[k].name, [Flags.PATTERNS[k].text, _flags(Flags.PATTERNS[k].get("need", {}))], Flags.PATTERNS[k].han))
			for el: String in Data.ELS: out.append(_e("el:" + el, Data.EL_NAME[el], [Elements.WHY[el] + ".", "Feeds %s." % Data.EL_NAME[Data.GENERATES[el]].to_lower()], Elements.HAN[el]))
		"furnace":
			for k: String in Data.PILLS: out.append(_e("pill:" + k, Data.PILLS[k].name, [Data.PILLS[k].desc]))
			for k: String in Furnace.SIMPLES: out.append(_e("herb:" + k, Furnace.SIMPLES[k].name, [Data.EL_NAME[Furnace.SIMPLES[k].el], Furnace.SIMPLES[k].text], Furnace.SIMPLES[k].han))
			for k: String in Furnace.ELIXIRS: out.append(_e("elixir:" + k, Furnace.ELIXIRS[k].name, [_stop(Furnace.does(k, "wood", 1))], Furnace.ELIXIRS[k].han, true))
			for k: String in Furnace.FLAMES: out.append(_e("flame:" + k, Furnace.FLAMES[k].name, [Data.EL_NAME.get(Furnace.FLAMES[k].get("el", ""), ""), _stop(Furnace.FLAMES[k].does)], Furnace.FLAMES[k].han))
		"things":
			for k: String in Talisman.KINDS: out.append(_e("talisman:" + k, Talisman.KINDS[k].name, [_stop(Talisman.KINDS[k].does % int(Talisman.KINDS[k].by) if "%d" in Talisman.KINDS[k].does else Talisman.KINDS[k].does)]))
			for k: String in Fabao.RUNES: out.append(_e("rune:" + k, "%s rune" % Fabao.RUNES[k][0], [_stop(Fabao.rune_text(k))]))
			for k: String in Relics.LEGEND: out.append(_e("relic:" + k, Relics.LEGEND[k].name, [Relics.LEGEND[k].story, Relics.LEGEND[k].past, _stop(Relics.POWER.get(Relics.LEGEND[k].power, ""))], Relics.LEGEND[k].han, true))
			for k: String in Relics.MYTH: out.append(_e("relic:" + k, Relics.MYTH[k].name, [Relics.MYTH[k].story, Relics.MYTH[k].past, _stop(Relics.POWER.get(Relics.MYTH[k].power, ""))], Relics.MYTH[k].han, true))
		"beasts": for k: String in Beasts.FORMS: out.append(_e("beast:" + k, Beasts.FORMS[k].name, [Beasts.FORMS[k].text, Items.stat_text(Beasts.FORMS[k].get("plus", {}))], Beasts.FORMS[k].han, true))
		"charts": for k: String in Charts.KINDS: out.append(_e("chart:" + k, Charts.KINDS[k].name, [Data.EL_NAME[Charts.KINDS[k].el], Charts.KINDS[k].text], Charts.KINDS[k].han, k != "plain"))
		"signs":
			for k: String in Zodiac.ORDER: out.append(_e("sign:" + k, "The %s" % Zodiac.SIGNS[k].name, [Zodiac.SIGNS[k].text, Zodiac.gift_text(k) + "."], Zodiac.SIGNS[k].han))
			for k: String in Four.LIST: out.append(_e("four:" + k, Four.LIST[k].name, [Four.LIST[k].gift + ".", Four.LIST[k].call + "."], Four.LIST[k].han))
			for k: String in Wardens.LIST: out.append(_e("warden:" + k, Wardens.LIST[k].name, [Wardens.LIST[k].text, Wardens.gift_text(k) + "."], Wardens.LIST[k].han, true))
		"anchors":
			for k: String in Essence.LEGENDS: out.append(_e("anchor:" + k, Essence.LEGENDS[k].name, [Essence.LEGENDS[k].text, Essence.LEGENDS[k].more + "."], Essence.LEGENDS[k].han))
			for k: String in Data.ELS: out.append(_e("essence:" + k, Essence.KINDS[k].name, [Essence.KINDS[k].text, "Worn: %s." % Items.stat_text(Essence.stats({"essence": k, "tier": 2, "el": k}, {})).to_lower()], Essence.KINDS[k].han))
			for k: String in Refit.LIST: out.append(_e("refit:" + k, Refit.LIST[k].name, [Refit.LIST[k].text, "Built out of %s." % Data.a_room(Refit.LIST[k].type)] + Refit.gives(k, {"tier": 2, "fine": false}).map(func(t: String) -> String: return t + "."), Refit.LIST[k].han))
			out.append(_e("anchor:tiers", "Their ranks", [", ".join(Essence.TIERS.map(func(t: Array) -> String: return t[0])) + "."], "五阶"))
		"lines":
			for k: String in Lineage.MANNERS: out.append(_e("manner:" + k, Lineage.MANNERS[k].name, [Items.stat_text(Lineage.MANNERS[k].plus) + "."], Lineage.MANNERS[k].han))
			for k: String in Lineage.BENTS: out.append(_e("bent:" + k, "A peak of %s" % Lineage.BENTS[k].name.to_lower(), [Lineage.BENTS[k].text + "."], Lineage.BENTS[k].han + "峰"))
		"oath":
			for k: String in Tenets.LIST: out.append(_e("tenet:" + k, Tenets.LIST[k].name, [Tenets.LIST[k].rule + ".", "It grows: %s." % Tenets.LIST[k].keep.to_lower()] + (["It suffers: %s." % Tenets.LIST[k].breaks_text.to_lower()] if Tenets.LIST[k].breaks_text else []), Tenets.LIST[k].han))
			for a: Dictionary in Tenets.ACCORDS: out.append(_e("accord:" + a.han, a.name, ["%s and %s." % [Tenets.LIST[a.of[0]].name, Tenets.LIST[a.of[1]].name], Items.stat_text(a.plus) + "."], a.han))
			for k: String in Tenets.KINDS: if k != "plain": out.append(_e("kind:" + k, Tenets.KINDS[k].name, [Tenets.KINDS[k].text + "."], Tenets.KINDS[k].han))
		"wide":
			for k: String in Concord.VEINS: out.append(_e("dvein:" + k, Concord.VEINS[k][1], ["Whoever holds it gathers Qi 5% faster, and 12% with a law of this element."], Concord.VEINS[k][0]))
			for k: String in Concord.SMALL: out.append(_e("small:" + k, Concord.SMALL[k].name, [Concord.SMALL[k].text + ".", "Tribute: %s." % Sim.cost_text(Concord.SMALL[k].gives)], Concord.SMALL[k].han))
			for k: String in ["truce", "roads", "blame", "pardon"]: out.append(_e("motion:" + k, Concord.MOTIONS[k][0], [Concord.MOTIONS[k][2] + "."]))
			for k: String in Throne.TEMPERS: out.append(_e("throne:" + k, Throne.TEMPERS[k].name, [Throne.TEMPERS[k].text + "."]))
		"heaven":
			for k: String in Heaven.WAYS: out.append(_e("heaven:" + k, Heaven.WAYS[k].name, [Heaven.WAYS[k].text], Heaven.WAYS[k].han))
			for i in Heaven.NINE.size(): out.append(_e("heaven:%d" % (i + 1), "Heaven %d" % (i + 1), [Heaven.NINE[i][0] + "."], Heaven.NINE[i][1]))
			for k: String in Stars.SIGNS: out.append(_e("omen:" + k, Stars.SIGNS[k].name, [Stars.SIGNS[k].text + "."], Stars.SIGNS[k].han))
			for k: String in Upper.AIRS: out.append(_e("air:" + k, Upper.AIRS[k].name, [Upper.AIRS[k].text + "."], Upper.AIRS[k].han))
			for k: String in Upper.GIFTS: out.append(_e("gift:" + k, Upper.GIFTS[k].name, [Upper.GIFTS[k].text + "."], Upper.GIFTS[k].han))
		"world":
			for k: String in Sects.ALL: out.append(_e("sect:" + k, Sects.ALL[k].name, [Data.EL_NAME[Sects.ALL[k].el], Sects.ALL[k].desc]))
			for k: String in Year.LIST: out.append(_e("year:" + k, Year.LIST[k].name, [_stop(Year.LIST[k].soon)], Year.LIST[k].han))
			for k: String in Hardship.LIST: out.append(_e("want:" + k, Hardship.LIST[k].name, [_stop(Hardship.LIST[k].text), _stop(Hardship.LIST[k].ready) if not "%" in Hardship.LIST[k].ready else ""]))
	return out

static func _flags(need: Dictionary) -> String:
	return "" if need.is_empty() else "Needs %s." % ", ".join(need.keys().map(func(k: String) -> String: return "%d %s" % [need[k], (Data.EL_NAME[k] as String).to_lower() if Data.EL_NAME.has(k) else k]))

## The secret things that are in this sect now.
static func around(g: Dictionary) -> Array:
	var out := {}
	for d: Dictionary in g.disciples:
		for t: String in d.traits: if Data.TRAITS.keys().find(t) >= Data.BORN: out["trait:" + t] = true
		if d.law and Data.LAWS[d.law].has("lost"): out["law:" + d.law] = true
	for how: String in ["ours", "rumour"]: for k: String in Relics.with(g, how): out["relic:" + k] = true
	for b: Dictionary in Beasts.all(g): if b.get("form", ""): out["beast:" + b.form] = true
	for c: Dictionary in g.charts.known: out["chart:" + c.kind] = true
	for e: Dictionary in g.elixirs: if e.has("kind"): out["elixir:" + e.kind] = true
	for k: String in g.wardens.kept: out["warden:" + k] = true
	if g.wardens.guest: out["warden:" + g.wardens.guest.k] = true
	if g.has("might"): for d: Dictionary in Might.holders(g): out["might:" + d.might.k] = true
	if g.has("might") and g.might.foe: out["might:" + g.might.foe.k] = true
	if g.grand.kind: out["grand:" + g.grand.kind] = true
	return out.keys()

# --- a word on a page ---

static var _names: Array = []  ## [what it looks like, entry], the longest first
static var _tongue := ""

## Whatever the handbook knows about a piece of text: the entries named in it, the longest names first, four at most.
static func named(text: String, zh := false) -> Array:
	if _names.is_empty() or _tongue != str(zh):
		_tongue = str(zh)
		_names = []
		for s: String in SHELVES:
			if s == "ways": continue
			for e: Dictionary in shelf(s):
				var shown: Array = [Zh.of(e.name), e.han] if zh else [e.name]
				for n: String in shown: if n.length() >= (2 if zh else 4): _names.append([n, e])
		_names.sort_custom(func(a: Array, b: Array) -> bool: return a[0].length() > b[0].length())
	var out := []
	for x: Array in _names:
		if not text.contains(x[0]): continue
		text = text.replace(x[0], "\n")
		if not closed(x[1]) and not out.has(x[1]): out.append(x[1])
		if out.size() == 4: break
	return out
