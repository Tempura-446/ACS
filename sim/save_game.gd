class_name SaveGame
## Three places for a sect. Each holds one autosave, the one before it and the last three mornings.
## A file that cannot be read is set aside, never deleted.

const SPOTS := 3
static var spot := 0  ## the place in use

static func at(i := spot) -> String: return "user://sect.save" if i == 0 else "user://sect%d.save" % (i + 1)

## What stands in every place, {} where nothing does.
static func places() -> Array:
	return _aside(func() -> Array: return range(SPOTS).map(func(i: int) -> Dictionary:
		var g := _read(at(i))
		return g if g else _read(at(i) + ".old")))

## Reading a sect puts the names of its world in place. When we only look into it, those of the open one stay.
static func _aside(look: Callable) -> Variant:
	var was := Sects.ALL
	var out: Variant = look.call()
	Sects.ALL = was
	return out

## A place where nothing stands yet, or -1.
static func free_spot() -> int:
	for i in SPOTS: if not FileAccess.file_exists(at(i)) and not FileAccess.file_exists(at(i) + ".old"): return i
	return -1

# --- carried to another phone ---

const MARK := "CLOUDROOT1"
const MOST := 64 << 20  ## no sect is larger than this once unpacked

static func pack(g: Dictionary) -> PackedByteArray:
	var raw := var_to_bytes(g)
	var out := MARK.to_ascii_buffer()
	out.resize(MARK.length() + 4)
	out.encode_u32(MARK.length(), raw.size())
	out.append_array(raw.compress(FileAccess.COMPRESSION_ZSTD))
	return out

## The sect in a file somebody chose. {} when it is anything else, or from a newer game.
static func unpack(data: PackedByteArray) -> Dictionary:
	var n := MARK.length()
	if data.size() < n + 8 or data.slice(0, n) != MARK.to_ascii_buffer(): return {}
	var size := data.decode_u32(n)
	if size < 8 or size > MOST: return {}
	var raw := data.slice(n + 4).decompress(size, FileAccess.COMPRESSION_ZSTD)
	if raw.size() != size: return {}
	return _aside(func() -> Dictionary: return _check(bytes_to_var(raw)))

const KEYS := ["v", "rng", "time", "terrain", "vein", "disciples", "rooms", "stock", "goal", "trib", "event", "floors", "walls", "decor", "log_n"]

static func store(g: Dictionary, path := at()) -> bool:
	Sim.through(g)
	return _put(var_to_bytes(g), path)

## Puts a packed sect in its place, the way store_var would have written it.
static func _put(raw: PackedByteArray, path: String) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_32(raw.size())
	f.store_buffer(raw)
	var ok := f.get_error() == OK
	f.close()
	if not ok: return false
	if FileAccess.file_exists(path): DirAccess.rename_absolute(path, path + ".old")
	return DirAccess.rename_absolute(tmp, path) == OK

# --- a little at a time ---

static var _out := PackedByteArray()  ## what has been packed so far
static var _left := []  ## keys and people that still have to be
static var _of := {}
static var _mark := []

## Begins to pack a sect piece by piece: a large one takes as long as five pictures. Until `more` says it is through, nothing in it may
## change; `drop` gives up. The bytes are the same as in one go.
static func begin(g: Dictionary) -> void:
	_of = g
	_mark = _state(g)
	_out = var_to_bytes({})
	_out.encode_u32(4, g.size())
	_left = []
	for k: Variant in g:
		if k is String and k == "disciples" and (g.disciples as Array).get_typed_builtin() == TYPE_NIL:
			_left.append([k, "head"])
			for i in range(0, g.disciples.size(), 8): _left.append([i, "some"])
		else: _left.append([k, "all"])
	_left.reverse()

static func packing() -> bool: return not _of.is_empty()

static func drop() -> void:
	_of = {}
	_left = []
	_out = PackedByteArray()

static func _state(g: Dictionary) -> Array: return [g.time, g.log_n, g.next_id, g.edit_n, g.size(), g.disciples.size(), g.event.is_empty()]

## Packs on until the clock (in usec) has passed `until`. Gives back everything once it is through, and nothing before.
static func more(until: int) -> PackedByteArray:
	if _state(_of) != _mark: begin(_of)  # something happened after all
	while _left:
		var x: Array = _left.pop_back()
		match x[1]:
			"all":
				_out.append_array(var_to_bytes(x[0]))
				_out.append_array(var_to_bytes(_of[x[0]]))
			"head":
				_out.append_array(var_to_bytes(x[0]))
				var head := var_to_bytes([])
				head.encode_u32(4, _of.disciples.size())
				_out.append_array(head)
			"some": for d: Dictionary in _of.disciples.slice(x[0], x[0] + 8): _out.append_array(var_to_bytes(d))
		if _left and Time.get_ticks_usec() >= until: return PackedByteArray()
	var raw := _out
	drop()
	return raw

## The last few mornings, so that one bad day cannot cost a sect: ".day1" is the newest.
const DAYS := 3
static func keep_day(g: Dictionary, path := at(), raw := PackedByteArray()) -> bool:
	var tmp := path + ".day0"
	if not (_put(raw, tmp) if raw else store(g, tmp)): return false
	for i in range(DAYS, 0, -1):
		if FileAccess.file_exists(path + ".day%d" % (i - 1)): DirAccess.rename_absolute(path + ".day%d" % (i - 1), path + ".day%d" % i)
	return true

## Every save that can still be opened and is older than the present one, the newest first.
static func earlier(path := at()) -> Array: return _aside(_earlier.bind(path))

static func _earlier(path: String) -> Array:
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

static func forget_days(path := at()) -> void:
	for i in range(1, DAYS + 1): if FileAccess.file_exists(path + ".day%d" % i): DirAccess.remove_absolute(path + ".day%d" % i)

static func load_game(path := at()) -> Dictionary:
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
	return _check(f.get_var())

## Whether this is a sect we can go on with. Brings it up to date.
static func _check(v: Variant) -> Dictionary:
	if not v is Dictionary: return {}
	for k: String in KEYS:
		if not v.has(k): return {}
	# Older sects are brought up to date; one from a newer game is left alone.
	if not v.v is int or v.v < 1 or v.v > Data.SAVE_VERSION: return {}
	var older: bool = not v.has("karma")
	var before_tray: bool = not v.has("tray")
	Sim.upgrade(v)
	if before_tray: Tray.begin(v)
	if older: Karma.join(v)
	return v
