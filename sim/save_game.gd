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
