class_name UpdatePage
extends RefCounted
## Is there a newer game, what is in it, and one button to have it.

var h: Hud
var u: Updater:
	get: return h.main.updater

func show() -> void:
	h.close_sheet()
	var v := h._modal("Updates", "", true)
	h.modal.set_meta("updates", true)
	h.modal.set_meta("title", not h.main.playing)
	var said: String = {"": "This is version %s." % Updater.here(), "asking": "Asking GitHub...", "same": "Version %s is the newest." % Updater.here(),
		"found": "Version %s is out. This is %s." % [u.found.get("version", ""), Updater.here()], "fetching": "Downloading version %s" % u.found.get("version", ""), "ready": "Version %s is ready to install." % u.found.get("version", "")}.get(u.state, u.state)
	var status := h.lab(said, 18, Look.GOLD, true)
	v.add_child(status)
	match u.state:
		"found":
			v.add_child(h.btn("Download, %d MB" % (int(u.found.size) >> 20), u.get_it, true))
			_notes(v)
		"fetching":
			var line := ProgressBar.new()
			line.show_percentage = false
			line.max_value = 1.0
			line.step = 0.001
			line.custom_minimum_size.y = 10
			line.add_theme_stylebox_override("fill", Look.box(Look.GOLD, 3, 0))
			v.add_child(line)
			var tick := Timer.new()
			tick.wait_time = 0.3
			tick.autostart = true
			tick.timeout.connect(func() -> void:
				line.value = u.share()
				status.text = "Downloading version %s, %d%%" % [u.found.version, int(u.share() * 100)])
			v.add_child(tick)
			v.add_child(h.lab("You can close this and play on.", 16, Look.MUTED))
			v.add_child(h.btn("Stop", u.stop))
		"ready":
			v.add_child(h.lab("Your sect is saved first and stays as it is. Android asks before it installs, and the first time it also asks whether Cloudroot may install apps. After that, press Install again.", 16))
			v.add_child(h.btn("Install", func() -> void:
				h.main.save_now()
				u.install(), true))
			_notes(v)
		"asking": pass
		_: v.add_child(h.btn("Check now", u.ask, true))
	v.add_child(h.section("By itself"))
	v.add_child(h.flow([
		h.chip("Check once a day", u.check, func() -> void:
			u.check = not u.check
			u.store()
			show()),
		h.chip("Download too", u.fetch, func() -> void:
			u.fetch = not u.fetch
			u.store()
			show()
			if u.fetch and u.state == "found": u.get_it())]))
	v.add_child(h.lab("The check goes to GitHub and sends nothing about you or your sect. Downloads are large, so leave the second one off if you pay for data.", 16, Look.MUTED))
	v.add_child(h.btn("Close", _close))

func _notes(v: VBoxContainer) -> void:
	if not u.found.get("notes", ""): return
	v.add_child(h.section("What is new"))
	v.add_child(h.lab(u.found.notes, 16))

func _close() -> void:
	if h.modal.get_meta("title", false): h.show_title(h.can_go_on)
	else: h.close_modal()

## A page that is open follows along. Otherwise the player is told once, in passing.
func _changed() -> void:
	if h.modal and h.modal.has_meta("updates"): show()
	elif h.modal and h.modal.has_meta("front") and u.state in ["found", "ready"]: h.show_title(h.can_go_on)
	elif h.main.playing and u.state == "found": h.toast("Version %s is out. See Updates in the Chronicle." % u.found.version, "good")
	elif h.main.playing and u.state == "ready": h.toast("Version %s is ready to install. See Updates in the Chronicle." % u.found.version, "good")
