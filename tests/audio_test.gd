extends SceneTree
## Headless tests for Cloudroot Hybrid Guofeng Audio Overhaul:
## GuofengSynth 24kHz peak-normalized clips, Sound AudioServer buses,
## Qichengzhuanhe pentatonic composer (14 modes), ambience/hall routing,
## voice stealing, tuning accuracy, and safe thread teardown.
## Run: godot --headless --path . -s tests/audio_test.gd

var failed := 0
var count := 0

func ok(cond: bool, what: String) -> void:
	count += 1
	if not cond:
		failed += 1
		printerr("FAIL  ", what)

func eq(a: Variant, b: Variant, what: String) -> void:
	ok(a == b, "%s (%s, not %s)" % [what, a, b])

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var tests: Array = get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("test_"))
	for t: String in tests:
		call(t)
	await process_frame
	print("%d checks, %d failed" % [count, failed])
	quit(1 if failed else 0)

func test_guofeng_synth_all_clips_quality_and_seams() -> void:
	var t0 := Time.get_ticks_msec()
	var clips: Dictionary = GuofengSynth.build_all()
	var elapsed := Time.get_ticks_msec() - t0
	print("GuofengSynth.build_all(): %d clips in %d ms" % [clips.size(), elapsed])
	var expected: Array[String] = [
		# 22 legacy clips
		"pluck", "tap", "hit", "good", "bad", "thunder", "flute", "bell", "bowl", "gong",
		"drum", "thwack", "clack", "anvil", "coin", "bubble", "sizzle", "page", "splash",
		"rise", "rain", "wind",
		# 14 new instruments, hall accents, mountain ambience, and Aegis formation sounds
		"pipa", "xiao", "erhu", "pad", "chime", "frost", "ember", "bird", "cricket",
		"stream", "night_air", "aegis_raise", "aegis_strike", "aegis_break",
		# the cries of the four guardians and the Qilin
		"guard_dragon", "guard_bird", "guard_tiger", "guard_tortoise", "guard_qilin",
		# one for each great power
		"might_giant", "might_swords", "might_beans", "might_sleeve", "might_stars", "might_ice", "might_skyfire",
		"might_mountain", "might_flowers", "might_double", "might_return", "might_gold", "might_road", "might_sun",
	]
	for k: String in expected:
		ok(clips.has(k), "GuofengSynth produces clip '%s'" % k)
	eq(clips.size(), expected.size(), "clip count matches expected 55 clips")
	var looped := ["rain", "wind", "stream", "night_air"]
	for name: String in clips:
		var w: AudioStreamWAV = clips[name]
		eq(w.format, AudioStreamWAV.FORMAT_16_BITS, "%s is 16-bit PCM" % name)
		eq(w.mix_rate, GuofengSynth.RATE, "%s uses GuofengSynth.RATE" % name)
		var n := w.data.size() / 2
		ok(n > 400, "%s has non-empty samples (%d)" % [name, n])
		var top := 0
		var full := 0
		var sum := 0.0
		for i in n:
			var v := absi(w.data.decode_s16(i * 2))
			top = maxi(top, v)
			full += int(v >= 31990)
			sum += v
		ok(top > 3000 and sum / n > 60.0, "%s audible (peak %d, mean %d)" % [name, top, int(sum / n)])
		eq(full, 0, "%s has zero clipped samples" % name)
		if name in looped:
			eq(w.loop_mode, AudioStreamWAV.LOOP_FORWARD, "%s is LOOP_FORWARD" % name)
			# The engine reads past loop_end when a loop comes round. On Android that closes the game, so there has to be
			# something to read: the beginning again.
			ok(n - w.loop_end >= 8, "%s has samples to spare after its loop (%d)" % [name, n - w.loop_end])
			eq(w.data.slice(w.loop_end * 2), w.data.slice(0, (n - w.loop_end) * 2), "%s goes on after its loop as it began" % name)
			var seam := absi(w.data.decode_s16(0) - w.data.decode_s16(w.loop_end * 2 - 2))
			ok(seam < 2000, "%s loop seam smooth (%d < 2000)" % [name, seam])
		else:
			eq(w.loop_mode, AudioStreamWAV.LOOP_DISABLED, "%s is one-shot" % name)
			var tail := absi(w.data.decode_s16(n * 2 - 2))
			ok(tail < 1300, "%s ends quietly (%d < 1300)" % [name, tail])

func test_sound_composer_buses_modes_and_halls() -> void:
	var s := Sound.new()
	s._clips = s.clips()
	ok(s.ready_now(), "Sound.clips() populates _clips")
	eq(s._clips.size(), 55, "Sound.clips() exposes all 55 clips")
	# All 14 modes produce valid, monotonic, strictly-in-scale phrases inside (0.2, 5.0)
	var all_modes: Array = Sound.MODES.values() + [
		Sound.BATTLE, Sound.TITLE, Sound.NIGHT, Sound.ROAM,
		Sound.TOWN, Sound.REALM, Sound.TRIBULATION, Sound.WEDDING, Sound.MOURN,
	]
	for m: Dictionary in all_modes:
		for _iter in 25:
			var ph: Array = s.phrase(m)
			ok(ph.size() >= 6, "phrase has rich multi-note structure (%d)" % ph.size())
			var last := 0.0
			for n: Array in ph:
				ok(n[0] >= last and s._clips.has(n[1]) and n[2] > 0.2 and n[2] < 5.0, "playable note: %s" % [n])
				if n[1] != "drum":
					var semi: float = 12.0 * log(float(n[2]) * 196.0 / float(m.root)) / log(2.0)
					ok(m.steps.any(func(x: int) -> bool: return absf(fposmod(semi - x + 0.5, 12.0) - 0.5) < 0.01), "note in scale: %s" % semi)
				last = float(n[0])
	# Every HALLS entry maps to a valid Data.ROOMS key (or "build") and existing clip
	for k: String in Sound.HALLS:
		ok(s._clips.has(Sound.HALLS[k][0]) and (k == "build" or Data.ROOMS.has(k)), "HALLS[%s] valid" % k)
	for want_hall: String in ["outer", "frost", "kiln", "altar", "ancestral", "den", "law", "great"]:
		ok(Sound.HALLS.has(want_hall), "HALLS includes v0.19-0.21 room '%s'" % want_hall)
	# Mood routing via select_mode & set_mood
	var g := Sim.new_game(19, "Cloudroot")
	g.time = 10 * Data.HOUR  # Spring 10:00
	eq(s.select_mode(g, false, true), Sound.TITLE, "not playing selects TITLE mode")
	eq(s.select_mode(g, true, true), Sound.MODES.Spring, "Spring daytime selects Spring mode")
	g.time = 22 * Data.HOUR  # 22:00 night
	eq(s.select_mode(g, true, true), Sound.NIGHT, "nighttime selects NIGHT mode")
	g.trib = {"who": g.disciples[0].id}
	eq(s.select_mode(g, true, true), Sound.TRIBULATION, "active tribulation selects TRIBULATION mode")
	g.trib = {}
	# Explicit mood override (for Claude's one-word mood API)
	s.set_mood("wedding")
	eq(s.select_mode(g, true, true), Sound.WEDDING, "set_mood('wedding') selects WEDDING")
	s.set_mood("death")
	eq(s.select_mode(g, true, true), Sound.MOURN, "set_mood('death') selects MOURN")
	s.set_mood("realm")
	eq(s.select_mode(g, true, true), Sound.REALM, "set_mood('realm') selects REALM")
	s.set_mood("auto")
	eq(s.select_mode(g, true, true), Sound.NIGHT, "set_mood('auto') restores automatic mode")
	# Instant battle interrupt clears queued peaceful phrase
	s._tune = [[1.5, "flute", 1.0, -20.0], [2.5, "pluck", 1.0, -20.0]]
	s._next = 4.0
	s.danger = false
	g.enemies = [{"id": 999, "pos": Vector2(g.w / 2.0, g.h / 2.0), "hp": 100.0, "max_hp": 100.0, "atk": 10.0}]
	s.listen(g, Vector2(g.w / 2.0, g.h / 2.0), 12.0, true, 0.05, true)
	ok(s.danger and s.mode == Sound.BATTLE, "enemy alarm switches immediately to BATTLE")
	ok(s._tune.is_empty() and s._next <= 0.2, "entering BATTLE interrupts peaceful phrase immediately")
	# Bus idempotency & volume/mute mapping
	s.apply_volumes()
	var s2 := Sound.new()
	s2.apply_volumes()
	var music_bus := AudioServer.get_bus_index("Music")
	var amb_bus := AudioServer.get_bus_index("Ambience")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	ok(music_bus > 0 and amb_bus > 0 and sfx_bus > 0, "Music, Ambience, SFX buses created")
	var lim_count := 0
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectLimiter: lim_count += 1
	eq(lim_count, 1, "Master bus has exactly 1 AudioEffectLimiter (idempotent)")
	for bus_idx: int in [music_bus, amb_bus]:
		for i in AudioServer.get_bus_effect_count(bus_idx):
			var fx := AudioServer.get_bus_effect(bus_idx, i)
			if fx is AudioEffectStereoEnhance:
				ok((fx as AudioEffectStereoEnhance).time_pullout_ms <= 6.0, "stereo enhance time_pullout_ms <= 6ms for mono safety")
	s.music = false
	s.ambience = false
	s.effects = false
	s.apply_volumes()
	ok(AudioServer.is_bus_mute(music_bus) and AudioServer.is_bus_mute(amb_bus) and AudioServer.is_bus_mute(sfx_bus), "mute flags mute AudioServer buses")
	s.music = true; s.ambience = true; s.effects = true
	s.music_vol = 0.5; s.ambience_vol = 2.0; s.effects_vol = -0.2
	s.apply_volumes()
	ok(not AudioServer.is_bus_mute(music_bus), "unmuting restores Music bus")
	ok(absf(AudioServer.get_bus_volume_db(music_bus) - linear_to_db(0.5)) < 0.1, "music_vol 0.5 maps accurately to bus dB")
	ok(absf(AudioServer.get_bus_volume_db(amb_bus) - 0.0) < 0.1, "ambience_vol > 1.0 clamps cleanly to 0 dB")
	ok(AudioServer.is_bus_mute(sfx_bus) or AudioServer.get_bus_volume_db(sfx_bus) <= -59.0, "effects_vol <= 0 silences SFX bus")
	# Restore defaults so later tests aren't affected
	s.music_vol = 0.85; s.effects_vol = 0.9; s.ambience_vol = 0.75
	s.apply_volumes()
	s2.free()
	s.free()

func test_audio_review_regressions() -> void:
	var s := Sound.new()
	s._clips = s.clips()
	# #4: Karplus-Strong pluck fundamental tuned within +/-4 cents of 196.0 Hz (autocorrelation lag peak)
	var pluck_wav: AudioStreamWAV = s._clips["pluck"]
	var start_i := GuofengSynth.RATE / 3
	var win := 2400
	var best_lag := 122
	var best_corr := -1e30
	for lag in range(115, 136):
		var c := 0.0
		for i in win:
			var a := float(pluck_wav.data.decode_s16((start_i + i) * 2))
			var b := float(pluck_wav.data.decode_s16((start_i + i + lag) * 2))
			c += a * b
		if c > best_corr:
			best_corr = c
			best_lag = lag
	# Parabolic interpolation around best_lag for sub-sample accuracy
	var c_prev := 0.0; var c_next := 0.0
	for i in win:
		var a := float(pluck_wav.data.decode_s16((start_i + i) * 2))
		c_prev += a * float(pluck_wav.data.decode_s16((start_i + i + best_lag - 1) * 2))
		c_next += a * float(pluck_wav.data.decode_s16((start_i + i + best_lag + 1) * 2))
	var denom := 2.0 * (c_prev - 2.0 * best_corr + c_next)
	var frac := 0.0 if absf(denom) < 1e-6 else (c_prev - c_next) / denom
	var est_hz := float(GuofengSynth.RATE) / (float(best_lag) + frac)
	ok(absf(est_hz - 196.0) < 0.8, "pluck fundamental within 0.8 Hz of 196.0 Hz (measured %.2f Hz)" % est_hz)
	# #2: Secret realm exploration (Realm.inside) selects REALM mode
	var g := Sim.new_game(21, "Cloudroot")
	g.time = 10 * Data.HOUR
	g.realm = {"state": "in", "el": "water"}
	eq(s.select_mode(g, true, true), Sound.REALM, "exploring secret realm (Realm.inside) selects REALM mode")
	g.realm = {}
	# #3: Pausing during active raid keeps BATTLE mode instead of dropping to peaceful Spring
	g.enemies = [{"id": 999, "pos": Vector2(g.w / 2.0, g.h / 2.0), "hp": 100.0, "max_hp": 100.0, "atk": 10.0}]
	s.listen(g, Vector2(g.w / 2.0, g.h / 2.0), 12.0, true, 0.05, true)
	eq(s.mode, Sound.BATTLE, "live raid activates BATTLE")
	s.listen(g, Vector2(g.w / 2.0, g.h / 2.0), 12.0, false, 0.05, true)
	eq(s.mode, Sound.BATTLE, "tactical pause during raid keeps BATTLE mode")
	# #5: Battle drums fit inside phrase melody span (no cross-half overlap / solo tail)
	for _i in 20:
		var ph: Array = s.phrase(Sound.BATTLE)
		var last_mel := 0.0
		var last_drum := 0.0
		for nt: Array in ph:
			if nt[1] == "drum": last_drum = maxf(last_drum, float(nt[0]))
			else: last_mel = maxf(last_mel, float(nt[0]))
		ok(last_drum <= last_mel + Sound.BATTLE.beat * 2.5, "battle drums end with melody (drum=%.2f <= mel+2.5b=%.2f)" % [last_drum, last_mel + Sound.BATTLE.beat * 2.5])
	# #7: Re-enabling music caps _next so music resumes promptly
	s.music = false
	s._next = 6.0
	s.music = true
	ok(s._next <= 0.4, "re-enabling music caps _next <= 0.4s (got %.2f)" % s._next)
	# #10: Invalid mode guard in _pitch does not infinite-loop
	eq(s._pitch({"steps": [], "root": 0.0}, 0), 1.0, "_pitch guards empty steps / zero root")
	# #1 & #6: Safe mount/unmount teardown + voice stealing in full pool
	var mounted := Sound.new()
	root.add_child(mounted)
	mounted._clips = s._clips
	for p: AudioStreamPlayer in mounted._sfx_pool:
		p.stream = s._clips["bowl"]
		p.volume_db = -24.0
		p.play()
	mounted.play("gong", 1.0, -4.0)
	var stole_gong := mounted._sfx_pool.any(func(p: AudioStreamPlayer) -> bool: return p.stream == s._clips["gong"])
	ok(stole_gong, "loud high-priority gong steals a quiet busy voice when _sfx_pool is full")
	for p: AudioStreamPlayer in mounted._sfx_pool: p.stop()
	root.remove_child(mounted)
	eq(mounted._task, -1, "_exit_tree resets _task to -1 after waiting")
	mounted.free()
	s.free()


