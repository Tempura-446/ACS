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
		_e("leader_07", "leader", "f6d8be", "181922", 0, true, false, "b83d32"),
	],
	"water": [
		_e("leader_08", "leader", "f6dec8", "1d2438", 2, false, false, "78a8d4"),
		_e("leader_09", "leader", "f6d8be", "182032", 4, true, false, "5896c8"),
	],
}

## 48 disciple & master portraits partitioned into gender-preserving buckets (20 male, 20 female, 8 elder_male).
static var CAST: Array[Dictionary] = [
	# 20 masculine disciples (p00..p19)
	_e("p00", "male", "f4d0ae", "1c1a22", 0, false, false, "c84032"),
	_e("p01", "male", "f4d2b2", "1c1d24", 1, false, false, "5088c4"),
	_e("p02", "male", "e8be96", "4a3122", 2, false, false, "58a466"),
	_e("p03", "male", "fae4d0", "d4dae2", 2, false, false, "9ab4d4"),
	_e("p04", "male", "e2b48a", "1c1d22", 1, false, false, "988664"),
	_e("p05", "male", "f4d0ae", "291e2b", 0, false, false, "d6422c"),
	_e("p06", "male", "e8be98", "543824", 5, false, false, "b89a64"),
	_e("p07", "male", "f6d8bc", "1b2030", 1, false, false, "6cb884"),
	_e("p08", "male", "cfa076", "1e1c22", 0, false, false, "c83c2c"),
	_e("p09", "male", "fae0c8", "1c1a20", 2, false, false, "e6bc4a"),
	_e("p10", "male", "e8be96", "2c201b", 1, false, false, "566c8a"),
	_e("p11", "male", "f4d0ae", "1f2a3d", 5, false, false, "4fa866"),
	_e("p12", "male", "e4b48c", "6a3822", 0, false, false, "d63d2c"),
	_e("p13", "male", "fae4d0", "c4c6da", 1, false, false, "7ec2c4"),
	_e("p14", "male", "f2ceb0", "1c1a1e", 2, false, false, "c99a4a"),
	_e("p15", "male", "f6d6b8", "281d28", 1, false, false, "c83a2c"),
	_e("p16", "male", "d6a880", "2a2826", 5, false, false, "9c845c"),
	_e("p17", "male", "f4d2b4", "1b3032", 0, false, false, "6cc0a4"),
	_e("p18", "male", "f4d2b4", "48281c", 2, false, false, "dfa842"),
	_e("p19", "male", "f6d8bc", "1a1c24", 1, false, false, "5678a8"),
	# 20 feminine disciples (p20..p36 youthful/mature, p37..p39 senior matriarchs)
	_e("p20", "female", "fae2cc", "1b1c24", 4, true, false, "7eb8e0"),
	_e("p21", "female", "f8dcc4", "5c3c28", 4, true, false, "58aa68"),
	_e("p22", "female", "fae0c8", "1d1b20", 3, true, false, "dc3e2e"),
	_e("p23", "female", "f6d8bc", "3a2a20", 4, true, false, "6cb274"),
	_e("p24", "female", "f4d4b6", "36241b", 4, true, false, "d49c42"),
	_e("p25", "female", "fae2cc", "1c202c", 2, true, false, "f0a4b4"),
	_e("p26", "female", "f8dcc4", "5c3c26", 3, true, false, "e8b648"),
	_e("p27", "female", "fae0c8", "1a1920", 4, true, false, "cc3a28"),
	_e("p28", "female", "f4d2b2", "2c2018", 5, true, false, "4ea662"),
	_e("p29", "female", "f6dec8", "1e323c", 2, true, false, "7cb4d8"),
	_e("p30", "female", "fae0c8", "201c20", 3, true, false, "ec9aa8"),
	_e("p31", "female", "f6d8bc", "422c1e", 4, true, false, "dca848"),
	_e("p32", "female", "fce6d4", "dce2ec", 2, true, false, "8cc8e6"),
	_e("p33", "female", "e8be98", "281d2a", 5, true, false, "cc3e2c"),
	_e("p34", "female", "f6d8bc", "4a2e20", 4, true, false, "62b478"),
	_e("p35", "female", "fae0c8", "1d2840", 3, true, false, "7ca8d4"),
	_e("p36", "female", "fae0c8", "36222c", 5, true, false, "ec98aa"),
	_e("p37", "female", "ecd0b4", "bec4cc", 4, true, false, "7ab8a8"),
	_e("p38", "female", "e6c2a0", "4a484e", 4, true, false, "b88c48"),
	_e("p39", "female", "f0d0b4", "d4d8de", 4, true, false, "5ca876"),
	# 8 male elders & sages (p40..p47)
	_e("p40", "elder_male", "e2b48c", "dde0e4", 1, false, true, "6c8a52"),
	_e("p41", "elder_male", "dfb088", "6a6e74", 1, false, true, "c49448"),
	_e("p42", "elder_male", "dfa880", "281c18", 1, false, true, "cc3e2a"),
	_e("p43", "elder_male", "e6be98", "d8dce2", 2, false, true, "72b8a8"),
	_e("p44", "elder_male", "d6a47c", "5c5e62", 5, false, true, "7a8694"),
	_e("p45", "elder_male", "e4ba92", "242022", 1, false, true, "d8a846"),
	_e("p46", "elder_male", "e6be98", "dce0e4", 2, false, true, "72b894"),
	_e("p47", "elder_male", "dfb088", "4c4e54", 1, false, true, "cc3c2a"),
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
