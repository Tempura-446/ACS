extends SceneTree
## Headless tests for Cloudroot Hybrid Guofeng Audio Overhaul:
## GuofengSynth 24kHz peak-normalized clips, Sound AudioServer buses,
## Qichengzhuanhe pentatonic composer (10 modes), ambience/hall routing,
## Settings volume sliders, and Simplified Chinese coverage.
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
	]
	for k: String in expected:
		ok(clips.has(k), "GuofengSynth produces clip '%s'" % k)
	eq(clips.size(), expected.size(), "clip count matches expected 36 clips")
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
			eq(w.loop_end, n, "%s sets loop_end to sample count" % name)
			var seam := absi(w.data.decode_s16(0) - w.data.decode_s16(n * 2 - 2))
			ok(seam < 2000, "%s loop seam smooth (%d < 2000)" % [name, seam])
		else:
			eq(w.loop_mode, AudioStreamWAV.LOOP_DISABLED, "%s is one-shot" % name)
			var tail := absi(w.data.decode_s16(n * 2 - 2))
			ok(tail < 1300, "%s ends quietly (%d < 1300)" % [name, tail])
