class_name Guard
## Remembers what the game was doing, so that if it closes by itself the next start knows where. That start leaves out
## what a phone is most likely to choke on, offers an earlier save, and has a report the player can copy. Nothing is
## ever sent anywhere.

static var path := "user://trail.txt"
static var logs := "user://logs"
static var crashed := false  ## the last start ended without saying goodbye
static var careful := false  ## this start leaves out sound, the language model and the finer lights
static var times := 0  ## how often in a row
static var report := ""
static var _file: FileAccess
static var _last := ""
static var _next := 0
static var phone_ := ""
static var _low := 9999  ## the fewest frames a second in the fight at hand
static var _most := 0  ## and the most people in it
static var _born := 0  ## when this start began

const SOON := 300  ## seconds since this start began: closing within this counts as failing to start

static func begin(phone := "") -> void:
	_born = Time.get_ticks_msec()
	phone_ = phone
	var was := FileAccess.get_file_as_string(path).strip_edges() if FileAccess.file_exists(path) else ""
	var lines := was.split("\n", false)
	crashed = lines.size() > 0 and not lines[-1].ends_with(" away") and not lines[-1].ends_with(" closed")
	times = int(lines[0].get_slice(" ", 1)) + 1 if crashed else 0
	careful = crashed and (times > 1 or int(lines[-1].get_slice(" ", 0)) < SOON)
	report = "\n".join(["Cloudroot %s, closed by itself (%d in a row)" % [_version(), times], phone, "--"] + Array(lines).slice(maxi(1, lines.size() - 30)) + ["--"] + _errors()) if crashed else ""
	_file = FileAccess.open(path, FileAccess.WRITE)
	_last = ""
	if _file:
		_file.store_line("crashes %d" % times)
		_file.flush()
	mark("start %s%s" % [_version(), " careful" if careful else ""])

static func _version() -> String: return ProjectSettings.get_setting("application/config/version", "0")

## One line, on the disk before anything else happens.
static func mark(what: String) -> void:
	if _file == null or what == _last: return
	_last = what
	_file.store_line("%d %s" % [(Time.get_ticks_msec() - _born) / 1000, what.replace("\n", " ").left(120)])
	_file.flush()

## How this start has run so far, to be copied from Settings: the last fifty lines.
static func so_far() -> String:
	var lines := FileAccess.get_file_as_string(path).strip_edges().split("\n", false)
	return "\n".join(["Cloudroot %s" % _version(), phone_, "--"] + Array(lines).slice(maxi(1, lines.size() - 50)))

## A fight is measured from its first blow to its last: how many were in it, and the slowest moment.
static func _fight(g: Dictionary) -> void:
	var n: int = g.enemies.size()
	if n:
		_most = maxi(_most, n + g.disciples.size())
		_low = mini(_low, int(Engine.get_frames_per_second()))
	elif _most:
		mark("fight of %d, slowest %d fps" % [_most, _low])
		_most = 0
		_low = 9999

## Every half minute, how things stand.
static func beat(g: Dictionary) -> void:
	_fight(g)
	if _file == null or Time.get_ticks_msec() < _next: return
	_next = Time.get_ticks_msec() + 30000
	mark("day %.1f, %d people, %d fps, %d MB" % [g.time / float(Data.DAY), g.disciples.size(), Engine.get_frames_per_second(), memory()])

## What the game holds in memory, in MB. Android does not let a game read its own /proc page, so there it is what Android
## says our own code has asked for, without pictures the graphics chip keeps.
static func memory() -> int:
	if OS.has_feature("android") and Engine.has_singleton("JavaClassWrapper"):
		var debug: Object = Engine.get_singleton("JavaClassWrapper").call("wrap", "android.os.Debug")
		return int(debug.call("getNativeHeapAllocatedSize")) >> 20 if debug else 0
	var f := FileAccess.open("/proc/self/status", FileAccess.READ)
	while f and not f.eof_reached():
		var l := f.get_line()
		if l.begins_with("VmRSS"): return l.get_slice(":", 1).strip_edges().to_int() / 1024
	return 0

## What to copy after a crash. Android's own word on it is asked for only here, when somebody taps the button, so that
## asking can never be what keeps the game from starting.
static func full_report() -> String:
	var why := ended()
	return report + ("\n--\n" + why if why else "")

const ENDS := ["unknown", "it ended itself", "a signal", "short of memory", "a crash", "a crash in native code", "not answering", "it could not start",
	"a permission changed", "too much of something", "asked by the user", "stopped by the user", "something it needs ended", "other", "frozen", "the app was changed", "the app was updated"]

## Why Android says the last three starts ended, newest first, or "" anywhere else.
static func ended() -> String:
	if not OS.has_feature("android") or not Engine.has_singleton("AndroidRuntime"): return ""
	var out := PackedStringArray()
	var app: Object = Engine.get_singleton("AndroidRuntime").call("getApplicationContext")
	if app == null: return ""
	var manager: Object = app.call("getSystemService", "activity")
	if manager == null: return ""
	var ends: Object = manager.call("getHistoricalProcessExitReasons", app.call("getPackageName"), 0, 3)
	if ends == null: return ""
	for i in int(ends.call("size")):
		var x: Object = ends.call("get", i)
		if x: out.append(end_line(int(x.call("getReason")), int(x.call("getStatus")), int(x.call("getRss")) / 1024, str(x.call("getDescription"))))
	return "\n".join(out)

static func end_line(reason: int, status: int, mb: int, more: String) -> String:
	return "Android: %s, status %d, %d MB%s" % [ENDS[reason] if reason >= 0 and reason < ENDS.size() else "reason %d" % reason, status, mb, ", " + more.replace("\n", " ").left(160) if more and more != "<null>" else ""]

## The errors in the log of the run before this one.
static func _errors() -> Array:
	if not DirAccess.dir_exists_absolute(logs): return []
	var names: Array = Array(DirAccess.get_files_at(logs)).filter(func(n: String) -> bool: return n != "godot.log" and n.ends_with(".log"))
	if names.is_empty(): return []
	names.sort()
	var out := []
	for l: String in FileAccess.get_file_as_string(logs + "/" + str(names[-1])).split("\n"):
		if l.contains("ERROR") or l.strip_edges().begins_with("at:") or l.contains("FATAL") or l.contains("panicked"): out.append(l.strip_edges().left(200))
	return out.slice(-16)
