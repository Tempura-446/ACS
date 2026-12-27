class_name SavesPage
extends RefCounted
## The three save places: open one, found a sect in one, go back a few mornings, and carry a sect to another phone and back.

var h: Hud
var _bytes := PackedByteArray()  ## what is about to be written to the file somebody chooses

func show() -> void:
	var v := h._modal("Save places 存档", "Three sects can stand side by side.", true)
	h.modal.set_meta("title", true)
	var all := SaveGame.places()
	for i: int in all.size():
		var g: Dictionary = all[i]
		if g.is_empty():
			v.add_child(h._card(h.col([h.lab("An empty place", 18, Look.MUTED, true), h.lab("Found a sect here, or bring one from a file.", 16, Look.MUTED)], 0), func() -> void: _place(i, g)))
			continue
		var here: bool = i == SaveGame.spot
		v.add_child(h._card(h.row([Portrait.make({"look": g.me.look, "law": "", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}, 56),
			h.col([h.lab(g.sect, 19, Look.GOLD if here else Look.TEXT, true), h.lab("Day %d, %d people" % [_day(g), Person.everyone(g).size()], 16), h.lab("The one you play now" if here else Data.HARD[g.hard][0], 16, Look.MUTED)], 0)], 12), func() -> void: _place(i, g)))
	v.add_child(h.btn("Back", func() -> void: h.show_title(h.can_go_on)))

static func _day(g: Dictionary) -> int: return int(g.time / Data.DAY) + 1

func _place(i: int, g: Dictionary) -> void:
	var v := h._modal(g.sect if g else "An empty place", "Day %d, %d people" % [_day(g), Person.everyone(g).size()] if g else "", true)
	h.modal.set_meta("title", true)
	if g:
		v.add_child(h.btn("Open", func() -> void:
			h.main.open_place(i)
			h.show_title(true), true))
		var list := SaveGame.earlier(SaveGame.at(i))
		if list: v.add_child(h.section("Earlier"))
		for old: Dictionary in list:
			v.add_child(h.btn(("Go back to day %d, %02d:%02d" if old.sect == g.sect else "The sect before it, day %d, %02d:%02d") % [_day(old), int(Brain.hour(old)), int(fposmod(Brain.hour(old), 1.0) * 60)], func() -> void:
				h.main.open_place(i)
				h.main.back_to(old)
				h.show_title(true)))
		v.add_child(h.section("Copy"))
		v.add_child(h.lab("A copy is one small file. Keep it somewhere safe, or open it on another phone.", 16, Look.MUTED))
		v.add_child(h.btn("Copy to a file", func() -> void: _out(g)))
		v.add_child(h.btn("Found a new sect here", func() -> void:
			h.main.open_place(i)
			h._new_sect(true, true, i)))
	else:
		v.add_child(h.btn("Found a sect here", func() -> void: h._new_sect(false, true, i), true))
		v.add_child(h.btn("Bring one from a file", func() -> void: _in(i)))
	v.add_child(h.btn("Back", show))

# --- files ---

func _can() -> bool:
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE): return true
	h.toast("This device cannot choose files.", "bad")
	return false

func _out(g: Dictionary) -> void:
	if not _can(): return
	_bytes = SaveGame.pack(g)
	DisplayServer.file_dialog_show("Copy to a file", "", "cloudroot-day%d.sect" % _day(g), false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray(), func(done: bool, paths: PackedStringArray, _filter: int) -> void:
		if done and paths: write.call_deferred(paths[0]))

func write(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	var fine := f != null and f.store_buffer(_bytes)
	if f: f.close()
	h.toast("Copied." if fine else "Could not write the file.", "good" if fine else "bad")
	return fine

func _in(i: int) -> void:
	if not _can(): return
	DisplayServer.file_dialog_show("Bring one from a file", "", "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, PackedStringArray(), func(done: bool, paths: PackedStringArray, _filter: int) -> void:
		if done and paths: read.call_deferred(paths[0], i))

func read(path: String, i: int) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	var g := SaveGame.unpack(f.get_buffer(f.get_length())) if f and f.get_length() < SaveGame.MOST else {}
	if g.is_empty() or not SaveGame.store(g, SaveGame.at(i)):
		h.toast("That is not a sect this game can open.", "bad")
		return false
	h.main.open_place(i)
	h.toast("%s is here." % g.sect, "good")
	h.show_title(true)
	return true
