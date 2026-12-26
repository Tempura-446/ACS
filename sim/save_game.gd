class_name SaveGame
## One autosave plus the previous one. A file that cannot be read is set aside, never deleted.

const PATH := "user://sect.save"
const KEYS := ["v", "rng", "time", "terrain", "vein", "disciples", "rooms", "stock", "goal", "trib", "event", "floors", "walls", "decor", "log_n"]

static func store(g: Dictionary, path := PATH) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_var(g)
	var ok := f.get_error() == OK
	f.close()
	if not ok: return false
	if FileAccess.file_exists(path): DirAccess.rename_absolute(path, path + ".old")
	return DirAccess.rename_absolute(tmp, path) == OK

## The last few mornings, so that one bad day cannot cost a sect: ".day1" is the newest.
const DAYS := 3
static func keep_day(g: Dictionary, path := PATH) -> bool:
	var tmp := path + ".day0"
	if not store(g, tmp): return false
	for i in range(DAYS, 0, -1):
		if FileAccess.file_exists(path + ".day%d" % (i - 1)): DirAccess.rename_absolute(path + ".day%d" % (i - 1), path + ".day%d" % i)
	return true

## Every save that can still be opened and is older than the present one, the newest first.
static func earlier(path := PATH) -> Array:
	var out := []
	var now := _read(path)
	var times := [now.time] if now else []
	for end: String in [".old"] + range(1, DAYS + 1).map(func(i: int) -> String: return ".day%d" % i):
		var g := _read(path + end)
		if g.is_empty() or times.has(g.time): continue
		times.append(g.time)
		out.append(g)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.time > b.time)
	return out

static func forget_days(path := PATH) -> void:
	for i in range(1, DAYS + 1): if FileAccess.file_exists(path + ".day%d" % i): DirAccess.remove_absolute(path + ".day%d" % i)

static func load_game(path := PATH) -> Dictionary:
	var g := _read(path)
	if g: return g
	if FileAccess.file_exists(path): DirAccess.rename_absolute(path, path + ".broken")
	return _read(path + ".old")

static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 8: return {}
	var size := f.get_32()
	if size + 4 != f.get_length(): return {}
	f.seek(0)
	var v: Variant = f.get_var()
	if not v is Dictionary: return {}
	for k: String in KEYS:
		if not v.has(k): return {}
	# Older sects are brought up to date; one from a newer game is left alone.
	if not v.v is int or v.v < 1 or v.v > Data.SAVE_VERSION: return {}
	Sim.upgrade(v)
	return v
