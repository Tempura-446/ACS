class_name Skies
## The sky over the whole region 风云. Rain, snow, fog and storms drift across the map, and slow whoever is under them.
## Nothing is stored: the date and the seed settle all of it. Over our own valley it always agrees with `Sim.weather`.

const KINDS := {
	"rain": {"name": "Rain", "text": "The road is mud, and takes a little longer.", "slow": 0.2},
	"storm": {"name": "Thunderstorm", "text": "Nobody sensible is moving. The road takes much longer.", "slow": 0.5},
	"snow": {"name": "Snow", "text": "The path has to be found again at every step. The road takes much longer.", "slow": 0.45},
	"fog": {"name": "Fog", "text": "Easy to get lost in, and a good place to wait for somebody.", "slow": 0.15},
}
const OVER := {"Spring": ["rain", "fog", "rain", "fog"], "Summer": ["storm", "rain", "storm", "fog"], "Late summer": ["fog", "storm", "rain", "rain"], "Autumn": ["fog", "rain", "fog", "storm"], "Winter": ["snow", "snow", "snow", "fog"]}
const NEAR := 0.2  ## how much of a front must have gathered before anybody under it notices

static var _key := []
static var _now := []

## What hangs over the region now: [{"kind", "at", "size", "heavy": 0 to 1 as it gathers and thins out}].
static func fronts(g: Dictionary) -> Array:
	var wet: int = g.get("year", {}).get("rain", -1)
	var key := [int(g.seed), int(g.time), wet > g.time]
	if key == _key: return _now
	var day := int(g.time / Data.DAY)
	var part := fposmod(g.time / float(Data.DAY), 1.0)
	var luck := RandomNumberGenerator.new()
	luck.seed = hash("%d sky %d" % [int(g.seed), day])
	var season: String = Cultivation.season(g)[0]
	var wind := Vector2.from_angle(luck.randf_range(-0.6, 0.6) + {"Spring": 0.0, "Summer": -1.2, "Late summer": -0.6, "Autumn": 2.6, "Winter": 1.7}[season])
	var heavy := clampf(minf(part, 1.0 - part) * 7.0, 0.0, 1.0)
	var out := []
	var home := Sim.valley_sky(g)
	if home != "clear": out.append({"kind": home, "at": Region.HOME + wind * (part - 0.5) * 70, "size": 78.0, "heavy": maxf(0.35, heavy)})
	for i in luck.randi_range(9, 12):
		var size := luck.randf_range(44, 66)
		var at := Vector2(luck.randf_range(30, RegionMap.SIZE.x - 30), luck.randf_range(30, RegionMap.SIZE.y - 30))
		var kind: String = OVER[season][luck.randi() % 4]
		var off := at - Region.HOME
		# It never strays over the valley: whoever looks up at home sees the sky the map shows.
		if off.length() < size + 52: at = Region.HOME + (off.normalized() if off.length() > 1 else Vector2.RIGHT) * (size + 52)
		out.append({"kind": kind, "at": at + wind * (part - 0.5) * 80, "size": size, "heavy": heavy})
	_key = key
	_now = out
	return out

## What is over one spot on the map: "" for an open sky.
static func at(g: Dictionary, p: Vector2) -> String:
	var got := ""
	for f: Dictionary in fronts(g):
		if f.heavy < NEAR or f.at.distance_to(p) > f.size: continue
		if got == "" or KINDS[f.kind].slow > KINDS[got].slow: got = f.kind
	return got

## The part of an hour that is lost to the weather there.
static func slow(g: Dictionary, p: Vector2) -> float:
	var k := at(g, p)
	return KINDS[k].slow if k else 0.0

## The same in the three words the valley knows: "clear", "rain" or "snow".
static func plain(g: Dictionary, p: Vector2) -> String:
	return {"rain": "rain", "storm": "rain", "snow": "snow"}.get(at(g, p), "clear")
