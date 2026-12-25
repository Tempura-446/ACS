class_name Portraits
## Curated painterly guofeng (Sword & Fairy) portrait catalog and deterministic look routing.
## Purely UI-side; reads standard face dicts without touching sim/.

const DIR := "res://art/portraits/"

static func _e(id: String, bucket: String, skin: String, hair: String, style: int, soft: bool, beard: bool, ribbon: String, fallback_id := "") -> Dictionary:
	return {
		"id": id,
		"file": DIR + id + ".webp",
		"fallback": DIR + (fallback_id if fallback_id else id) + ".webp",
		"bucket": bucket,
		"skin": Color(skin),
		"hair": Color(hair),
		"style": style,
		"soft": soft,
		"beard": beard,
		"ribbon": Color(ribbon),
	}

## Five bespoke founding rival sect leaders keyed to sim/sects.gd FOUNDING look IDs.
static var FOUNDING_LEADERS: Dictionary = {
	1221: _e("leader_iron", "leader", "e4ba93", "1c1d26", 1, false, false, "8d96a6"),
	1144: _e("leader_reed", "leader", "fae0c8", "181922", 4, true, false, "79b7d6"),
	1326: _e("leader_cinder", "leader", "e2b188", "2b1b18", 1, false, true, "c8422f"),
	1035: _e("leader_moss", "leader", "dda97e", "d8dce0", 1, false, true, "6c8a52"),
	1067: _e("leader_kite", "leader", "fae0c8", "261c1a", 5, true, false, "5cae72"),
}

## Ten Endless-Mode risen sect leaders (2 per element: refined/austere and bold/fierce).
static var RISEN_LEADERS: Dictionary = {
	"wood": [
		_e("leader_00", "leader", "f6d6b8", "181922", 2, false, false, "58a472"),
		_e("leader_01", "leader", "f6d6b8", "2e1d18", 4, true, false, "4a7f52"),
	],
	"fire": [
		_e("leader_02", "leader", "fae0c8", "181922", 4, true, false, "d8412f"),
		_e("leader_03", "leader", "cfa076", "261816", 2, false, false, "c43f2b"),
	],
	"earth": [
		_e("leader_04", "leader", "dfb088", "3a3a40", 1, false, true, "c99a44"),
		_e("leader_05", "leader", "e8bb94", "2e1f18", 4, true, false, "c99448"),
	],
	"metal": [
		_e("leader_06", "leader", "fae4d0", "d6dce4", 2, false, false, "9aa6ba"),
		_e("leader_07", "leader", "f4d6bc", "181922", 0, true, false, "a4b0c4", "leader_01"),
	],
	"water": [
		_e("leader_08", "leader", "f6dec8", "1d2b44", 2, false, false, "69a8d8", "leader_06"),
		_e("leader_09", "leader", "f4d6bc", "182032", 4, true, false, "4f8fd0", "leader_reed"),
	],
}

## 48 disciple & master portraits partitioned into gender-preserving buckets (20 male, 20 female, 8 elder_male).
## Entries whose dedicated .webp is awaiting generation fall back seamlessly to a matching-bucket portrait.
static var CAST: Array[Dictionary] = [
	# 20 masculine disciples (p00..p19)
	_e("p00", "male", "f4d0ae", "1c1a22", 0, false, false, "c84032"),
	_e("p01", "male", "f6d6b8", "181922", 1, false, false, "4f8fd0", "leader_00"),
	_e("p02", "male", "e8be96", "2c1e1a", 2, false, false, "5fae74", "leader_03"),
	_e("p03", "male", "fae2cc", "c9ced8", 2, false, false, "8fa8d4", "leader_06"),
	_e("p04", "male", "e4ba93", "1c1d26", 1, false, false, "8d96a6", "leader_iron"),
	_e("p05", "male", "f4d0ae", "231b26", 0, false, false, "d8412f", "p00"),
	_e("p06", "male", "dfb088", "3a261c", 5, false, false, "c99a44", "leader_00"),
	_e("p07", "male", "f6d6b8", "1d2b40", 1, false, false, "58a472", "leader_06"),
	_e("p08", "male", "cfa076", "1a181e", 0, false, false, "c43f2b", "leader_03"),
	_e("p09", "male", "fae0c8", "181922", 2, false, false, "e9b93f", "p00"),
	_e("p10", "male", "e8be96", "281d1a", 1, false, false, "4f8fd0", "leader_iron"),
	_e("p11", "male", "f4d0ae", "1b1c30", 5, false, false, "5fae74", "leader_00"),
	_e("p12", "male", "dfb088", "462c1e", 0, false, false, "d8412f", "leader_03"),
	_e("p13", "male", "fae4d0", "b9bfd2", 1, false, false, "79b7d6", "leader_06"),
	_e("p14", "male", "e4ba93", "1c1d26", 2, false, false, "c99a44", "p00"),
	_e("p15", "male", "f6d6b8", "261a24", 1, false, false, "c84032", "leader_00"),
	_e("p16", "male", "cfa076", "1b1c24", 5, false, false, "8d96a6", "leader_iron"),
	_e("p17", "male", "f4d0ae", "1d3044", 0, false, false, "58a472", "p00"),
	_e("p18", "male", "e8be96", "33202c", 2, false, false, "e9b93f", "leader_03"),
	_e("p19", "male", "fae0c8", "181922", 1, false, false, "4f8fd0", "leader_06"),
	# 20 feminine disciples (p20..p36 youthful/mature, p37..p39 senior matriarchs)
	_e("p20", "female", "fae0c8", "181922", 4, true, false, "79b7d6", "leader_reed"),
	_e("p21", "female", "fae0c8", "261c1a", 5, true, false, "5cae72", "leader_kite"),
	_e("p22", "female", "f6d6b8", "181922", 3, true, false, "d8412f", "leader_02"),
	_e("p23", "female", "f6d6b8", "2e1d18", 4, true, false, "4a7f52", "leader_01"),
	_e("p24", "female", "e8bb94", "2e1f18", 4, true, false, "c99448", "leader_05"),
	_e("p25", "female", "fae2cc", "1a1c28", 2, true, false, "e889a0", "leader_reed"),
	_e("p26", "female", "f6d6b8", "3a241c", 3, true, false, "e9b93f", "leader_kite"),
	_e("p27", "female", "fae0c8", "181922", 4, true, false, "c84032", "leader_02"),
	_e("p28", "female", "f4d0ae", "241a20", 5, true, false, "58a472", "leader_01"),
	_e("p29", "female", "e8bb94", "1d2838", 2, true, false, "4f8fd0", "leader_05"),
	_e("p30", "female", "fae0c8", "181922", 3, true, false, "e889a0", "leader_kite"),
	_e("p31", "female", "f6d6b8", "2b1c18", 4, true, false, "c99a44", "leader_reed"),
	_e("p32", "female", "fae2cc", "c2c8d6", 2, true, false, "79b7d6", "leader_reed"),
	_e("p33", "female", "f4d0ae", "1c1a24", 5, true, false, "d8412f", "leader_02"),
	_e("p34", "female", "e8bb94", "34211b", 4, true, false, "5cae72", "leader_01"),
	_e("p35", "female", "fae0c8", "1b1c2e", 3, true, false, "4f8fd0", "leader_kite"),
	_e("p36", "female", "f6d6b8", "261a22", 5, true, false, "e889a0", "leader_05"),
	_e("p37", "female", "f0ceb0", "b8beca", 4, true, false, "79b7d6", "leader_05"),
	_e("p38", "female", "ecd0b4", "4a464e", 4, true, false, "c99448", "leader_01"),
	_e("p39", "female", "f2d4b8", "c8cdd6", 2, true, false, "58a472", "leader_reed"),
	# 8 male elders & sages (p40..p47)
	_e("p40", "elder_male", "dda97e", "d8dce0", 1, false, true, "6c8a52", "leader_moss"),
	_e("p41", "elder_male", "dfb088", "3a3a40", 1, false, true, "c99a44", "leader_04"),
	_e("p42", "elder_male", "e2b188", "2b1b18", 1, false, true, "c8422f", "leader_cinder"),
	_e("p43", "elder_male", "dda97e", "cfd4dc", 2, false, true, "79b7d6", "leader_moss"),
	_e("p44", "elder_male", "d6a47c", "423c3a", 5, false, true, "8d96a6", "leader_04"),
	_e("p45", "elder_male", "e2b188", "2c201e", 1, false, true, "c99a44", "leader_cinder"),
	_e("p46", "elder_male", "d8a880", "dce0e4", 2, false, true, "58a472", "leader_moss"),
	_e("p47", "elder_male", "dfb088", "565258", 1, false, true, "c84032", "leader_04"),
]

static var _buckets := {}
static var _all_risen: Array[Dictionary] = []
static var _cache := {}

static var _by_file := {}

static func _ensure() -> void:
	if not _buckets.is_empty():
		return
	_buckets = {"male": [], "female": [], "elder_male": []}
	_by_file = {}
	for e: Dictionary in FOUNDING_LEADERS.values():
		_by_file[e.file] = e
	for el: String in ["wood", "fire", "earth", "metal", "water"]:
		for e: Dictionary in RISEN_LEADERS[el]:
			_all_risen.append(e)
			_by_file[e.file] = e
	for e: Dictionary in CAST:
		(_buckets[e.bucket] as Array).append(e)
		_by_file[e.file] = e

static func resolved_file(entry: Dictionary) -> String:
	var f: String = entry.get("file", "")
	if f != "" and ResourceLoader.exists(f):
		return f
	return entry.get("fallback", DIR + "p00.webp")

## Returns the entry whose pixels are actually displayed (handles temporary fallbacks cleanly).
static func visual_entry(entry: Dictionary) -> Dictionary:
	_ensure()
	var rf := resolved_file(entry)
	if rf != entry.get("file", "") and _by_file.has(rf):
		return _by_file[rf]
	return entry

static func texture(entry: Dictionary) -> Texture2D:
	var path := resolved_file(entry)
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]

## Deterministic portrait selection preserving legacy gender/elder identity and founding leaders.
static func pick(d: Dictionary) -> Dictionary:
	_ensure()
	var l: int = int(d.get("look", 0))
	if FOUNDING_LEADERS.has(l):
		return FOUNDING_LEADERS[l]
	if d.get("leader", false):
		var law: String = str(d.get("law", ""))
		var el: String = Data.LAWS[law].el if Data.LAWS.has(law) else ""
		if RISEN_LEADERS.has(el):
			var pool: Array = RISEN_LEADERS[el]
			return pool[posmod(l, pool.size())]
		return _all_risen[posmod(l, _all_risen.size())]
	var nl: int = posmod(l, 10000)
	var is_soft: bool = (nl / 20) % 6 >= 3
	var is_elder_male: bool = (not is_soft) and ((nl / 11) % 5 == 0)
	var key := "female" if is_soft else ("elder_male" if is_elder_male else "male")
	var bucket: Array = _buckets[key]
	# Mix look deterministically so consecutive looks spread evenly across the bucket.
	var idx := absi(hash(nl * 2654435761 + 17)) % bucket.size()
	return bucket[idx]

## Tags a sect leader face dict for Endless risen-leader routing unless they are a founding leader or known disciple/kin.
static func tag_leader(g: Dictionary, face: Dictionary) -> Dictionary:
	var l: int = int(face.get("look", -1))
	if FOUNDING_LEADERS.has(l):
		return face
	if not g.is_empty():
		for p: Dictionary in Person.everyone(g):
			if int(p.get("look", -2)) == l:
				return face
		for k: Dictionary in g.get("kin", {}).values():
			var kf: Dictionary = k.get("face", {})
			if int(kf.get("look", -2)) == l:
				return face
	var out := face.duplicate()
	out["leader"] = true
	return out

## Picks a fresh random look that resolves to a visibly different portrait than `cur`.
static func next_look(cur: int) -> int:
	var prev := pick({"look": cur})
	var prev_id: String = prev.id
	var prev_file := resolved_file(prev)
	var fallback_cand := (cur + 23) % 10000
	for _i in 60:
		var cand := randi() % 10000
		if FOUNDING_LEADERS.has(cand):
			continue
		var p := pick({"look": cand})
		if p.id != prev_id:
			fallback_cand = cand
			if resolved_file(p) != prev_file:
				return cand
	return fallback_cand
