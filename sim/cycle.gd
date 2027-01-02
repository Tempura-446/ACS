class_name Cycle
## The turning wheel 轮回: what is carried from one game to the next. It is kept in a file of its own, beside the sect.
## The rules never read it: whoever founds a sect hands them what has been opened (see Story.begin).

static var path := "user://cycle.save"
static var _book := {}
static var _read := ""

static func book() -> Dictionary:
	if _read == path: return _book
	_read = path
	_book = {"v": 1, "runs": 0, "ends": {}, "foes": {}, "last": {}, "step": -1, "wills": []}
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		var whole: bool = f != null and f.get_length() >= 8 and f.get_32() + 4 == f.get_length()
		if whole: f.seek(0)
		var v: Variant = f.get_var() if whole else null
		if v is Dictionary: for k: String in _book: if v.has(k) and typeof(v[k]) == typeof(_book[k]): _book[k] = v[k]
	return _book

## Which endings have been seen, in any game: each one opens something.
static func open() -> Array: return book().ends.keys()

static func seen(foe: String) -> int: return book().foes.get(foe, 0)

## Writes down how a game ended. Once for each game. Returns whether this ending was new.
static func record(g: Dictionary) -> bool:
	var s: Dictionary = g.story
	if not s.ending or s.get("written", false): return false
	s.written = true
	var b := book()
	var first: bool = not b.ends.has(s.ending)
	b.runs += 1
	b.ends[s.ending] = b.ends.get(s.ending, 0) + 1
	b.foes[s.foe] = b.foes.get(s.foe, 0) + 1
	b.last = {"sect": g.sect, "master": g.me.name, "look": g.me.look, "foe": s.foe, "ending": s.ending, "days": int(g.time / Data.DAY) + 1}
	_store()
	return first

## The highest of the nine heavens that may be tried: none before the first win in any game, then one above the last that was won.
static func reach() -> int:
	var b := book()
	var won: int = maxi(b.step, 0 if b.ends.keys().any(func(k: String) -> bool: return k != "fall") else -1)
	return clampi(won + 1, 0, Heaven.NINE.size())

## Writes down a golden core won under a heaven. Once for each game. Returns whether it opened the next one.
static func climb(g: Dictionary) -> bool:
	if not g.won or g.heaven.climbed: return false
	g.heaven.climbed = true
	var was := reach()
	if g.heaven.step > book().step:
		book().step = g.heaven.step
		_store()
	return reach() > was

## The sects that can be found again in another life, the latest first (see Bygone).
static func wills() -> Array: return book().wills.filter(func(w: Variant) -> bool: return w is Dictionary and w.has("me") and w.has("souls"))

## Keeps what a sect leaves behind. One that goes on afterwards is written down anew.
static func keep(g: Dictionary) -> void:
	if not Bygone.ready(g): return
	var w := Bygone.will(g)
	var b := book()
	b.wills = [w] + wills().filter(func(o: Dictionary) -> bool: return o.id != w.id)
	b.wills = b.wills.slice(0, Bygone.KEEP)
	_store()

static func _store() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_var(_book)
	var ok := f.get_error() == OK
	f.close()
	if ok: DirAccess.rename_absolute(path + ".tmp", path)
