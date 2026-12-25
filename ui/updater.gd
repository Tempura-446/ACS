class_name Updater
extends Node
## Looks for a newer build among the releases on GitHub, fetches it, checks it, and hands it to Android to install.
## It asks one address, says nothing about the player or the phone, and the game plays the same without it.
## Android always asks before it installs, and only accepts a build signed with the same key as this one.

signal changed
const API := "https://api.github.com/repos/Tempura-446/ACS/releases/latest"
const HOME := "https://github.com/Tempura-446/ACS/releases/download/"
const FILE := "user://update.apk"
const DAY := 86400

var api := API
var home := HOME
var state := ""  ## "", "asking", "same", "found", "fetching", "ready", or a problem in words
var found := {}  ## version, notes, url, size, sum
var check := true  ## ask once a day, when the game starts
var fetch := false  ## download without being asked
var config: ConfigFile
var _http: HTTPRequest
var _quiet := false

static func here() -> String: return ProjectSettings.get_setting("application/config/version", "0")

## True when version a comes after version b.
static func newer(a: String, b: String) -> bool:
	var x := a.trim_prefix("v").split(".")
	var y := b.trim_prefix("v").split(".")
	for i in maxi(x.size(), y.size()):
		var p := x[i].to_int() if i < x.size() else 0
		var q := y[i].to_int() if i < y.size() else 0
		if p != q: return p > q
	return false

## What a release holds for us, or {} if anything about it is not as it should be.
static func read(text: String, from: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(text) != OK: return {}
	var r: Variant = j.data
	if not r is Dictionary or not r.get("tag_name") is String or not r.get("assets") is Array: return {}
	for a: Variant in r.assets:
		if not a is Dictionary: continue
		var url := str(a.get("browser_download_url", ""))
		var sum := str(a.get("digest", ""))
		if not url.ends_with(".apk") or not url.begins_with(from) or not sum.begins_with("sha256:") or sum.length() != 71: continue
		return {"version": r.tag_name.trim_prefix("v"), "notes": plain(str(r.get("body", ""))), "url": url, "size": int(a.get("size", 0)), "sum": sum.trim_prefix("sha256:")}
	return {}

## Release notes without their markings, and without the paragraph on how to install by hand.
static func plain(notes: String) -> String:
	var out := []
	# English first, then the same in Chinese under its own heading.
	var both := notes.replace("\r", "").split("\n## 中文")
	for l: String in both[both.size() - 1 if Zh.on else 0].split("\n"):
		l = l.strip_edges()
		if l == "" or l.begins_with("#") or l.contains(".apk") or l.begins_with("!["): continue
		out.append(l.replace("**", "").replace("`", ""))
	return "\n".join(out).left(1400)

func setup(c: ConfigFile) -> void:
	config = c
	check = c.get_value("update", "check", true)
	fetch = c.get_value("update", "fetch", false)
	# What was fetched for an older game than this one has done its work.
	if FileAccess.file_exists(FILE) and not newer(c.get_value("update", "got", "0"), here()): DirAccess.remove_absolute(FILE)
	DirAccess.remove_absolute(FILE + ".part") if FileAccess.file_exists(FILE + ".part") else OK
	var now := int(Time.get_unix_time_from_system())
	if check and OS.has_feature("android") and absi(now - int(c.get_value("update", "at", 0))) > DAY: ask(true)

func store() -> void:
	if config == null: return
	config.set_value("update", "check", check)
	config.set_value("update", "fetch", fetch)
	config.save("user://settings.cfg")

func busy() -> bool: return state in ["asking", "fetching"]

func _say(s: String) -> void:
	state = s
	changed.emit()

func _request() -> HTTPRequest:
	if _http: _http.queue_free()
	_http = HTTPRequest.new()
	_http.use_threads = true
	add_child(_http)
	return _http

## Quietly means that being without a connection is not worth a word.
func ask(quiet := false) -> void:
	if busy(): return
	_quiet = quiet
	var h := _request()
	h.timeout = 20
	h.body_size_limit = 1 << 20
	h.request_completed.connect(_answered)
	_say("asking")
	if h.request(api, ["User-Agent: Cloudroot", "Accept: application/vnd.github+json"]) != OK: _fail("Could not reach GitHub. Is there a connection?")

func _fail(why: String) -> void: _say("" if _quiet else why)

func _answered(result: int, code: int, _heads: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS: return _fail("Could not reach GitHub. Is there a connection?")
	if code != 200: return _fail("GitHub did not answer as expected (%d). Try again later." % code)
	var r := read(body.get_string_from_utf8(), home)
	if r.is_empty(): return _fail("The newest release has no build this game can use.")
	if config:
		config.set_value("update", "at", int(Time.get_unix_time_from_system()))
		config.save("user://settings.cfg")
	if not newer(r.version, here()):
		found = {}
		return _say("same")
	found = r
	if whole(): return _say("ready")
	_say("found")
	if fetch and OS.has_feature("android"): get_it()

## Whether the file on the phone is exactly the one that was published.
func whole() -> bool:
	return not found.is_empty() and FileAccess.file_exists(FILE) and FileAccess.get_sha256(FILE) == found.sum

func get_it() -> void:
	if busy() or found.is_empty(): return
	_quiet = false
	var h := _request()
	h.download_file = FILE + ".part"
	h.download_chunk_size = 1 << 18
	h.request_completed.connect(_fetched)
	_say("fetching")
	if h.request(found.url, ["User-Agent: Cloudroot"]) != OK: _fail("The download could not start.")

func share() -> float:
	return clampf(_http.get_downloaded_bytes() / maxf(1, found.get("size", 1)), 0, 1) if _http and state == "fetching" else 0.0

func stop() -> void:
	if state != "fetching": return
	_http.cancel_request()
	_drop()
	_say("found")

func _drop() -> void:
	if FileAccess.file_exists(FILE + ".part"): DirAccess.remove_absolute(FILE + ".part")

func _fetched(result: int, code: int, _heads: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_drop()
		return _say("The download did not finish. It needs a connection and %d MB of storage." % (int(found.size) >> 20))
	if FileAccess.get_sha256(FILE + ".part") != found.sum:
		_drop()
		return _say("What arrived is not what was published, so it was thrown away. Try again.")
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(FILE)
	DirAccess.rename_absolute(FILE + ".part", FILE)
	if config:
		config.set_value("update", "got", found.version)
		config.save("user://settings.cfg")
	_say("ready")

## Android takes over from here. It asks once whether this game may install things, and each time whether to go on.
func install() -> void:
	if not whole():
		_say("found")
		return
	if OS.shell_open(ProjectSettings.globalize_path(FILE)) != OK: _say("Android would not open the installer. The file is also on the releases page on GitHub.")
