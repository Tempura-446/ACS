class_name Elements
## The five elements in a fight. Wood splits earth, earth dams water, water drowns fire, fire melts metal, metal cuts wood.
## A blow has the element of the weapon or the art behind it. A body has the element of its armour, or of the law it follows.

const STRONG := 1.3  ## a blow of the element that beats the other
const WEAK := 0.8  ## a blow of the element that is beaten
const HAN := {"wood": "木", "fire": "火", "earth": "土", "metal": "金", "water": "水"}
const WHY := {"wood": "Wood splits earth", "earth": "Earth dams water", "water": "Water drowns fire", "fire": "Fire melts metal", "metal": "Metal cuts wood"}
const BEASTS := {"Ash wolf": "fire", "Stone boar": "earth", "Mist lynx": "wood"}
const LAIRS := {"Ash Wolf Hollow": "fire", "Boarback Ridge": "earth", "The Lynx Stair": "wood"}

static func beats(a: String, b: String) -> bool:
	return a != "" and Data.CONTROLS.get(a, "") == b

static func edge(blow: String, body: String) -> float:
	return STRONG if beats(blow, body) else (WEAK if beats(body, blow) else 1.0)

## The element that beats this one.
static func answer(el: String) -> String:
	for e: String in Data.ELS: if beats(e, el): return e
	return ""

static func own(d: Dictionary) -> String:
	return Data.LAWS[d.law].el if d.get("law", "") else ""

static func strikes(d: Dictionary) -> String:
	var el := Items.element(d.gear.weapon) if d.get("gear", {}).has("weapon") else ""
	return el if el in Data.ELS else own(d)

static func guards(d: Dictionary) -> String:
	var el := Items.element(d.gear.armor) if d.get("gear", {}).has("armor") else ""
	return el if el in Data.ELS else own(d)

## How someone stands against an element, blow for blow: +0.5 at best, -0.5 at worst, 0 when nothing beats anything.
static func standing(d: Dictionary, el: String) -> float:
	return edge(strikes(d), el) - edge(el, guards(d))

## What that is worth to a party in percent.
static func odds(party: Array, el: String, most := 20) -> int:
	if el == "" or party.is_empty(): return 0
	return roundi(party.reduce(func(v: float, d: Dictionary) -> float: return v + standing(d, el), 0.0) / party.size() * most * 2)

## The element of whoever comes next, or "" when nobody can say yet.
static func raid(g: Dictionary) -> String:
	if g.raid_kind == "beast": return BEASTS.get(g.raid_beast, "")
	return Sects.ALL[g.raid_sect].el if g.raid_sect else ""

## What a party would face at a place.
static func site(s: Dictionary, aim := "journey") -> String:
	if aim == "hold" and s.threat: return Sects.ALL[s.threat.sect].el
	if aim == "seize" and s.owner not in ["", "us"]: return Sects.ALL[s.owner].el
	return Sects.ALL[s.sect].el if s.sect else LAIRS.get(s.name, "")

## "They are fire 火. Water beats it; metal loses to it."
static func text(el: String) -> String:
	return "They are %s %s. %s beats it, and %s loses to it." % [Data.EL_NAME[el].to_lower(), HAN[el], Data.EL_NAME[answer(el)], Data.EL_NAME[Data.CONTROLS[el]].to_lower()]

static func person_text(d: Dictionary) -> String:
	var a := strikes(d)
	var b := guards(d)
	if a == "" and b == "": return "Strikes and guards with no element yet"
	return "Strikes with %s, guards with %s" % [Data.EL_NAME[a].to_lower() + " " + HAN[a] if a else "no element", Data.EL_NAME[b].to_lower() + " " + HAN[b] if b else "no element"]
