class_name Sound
extends Node
## Procedural Guofeng audio engine: 24 kHz Chinese instruments, structured pentatonic
## music across all gameplay moods, dedicated AudioServer buses with mountain reverb,
## layered seasonal/weather ambience, and spatial hall work sounds.

const RATE := GuofengSynth.RATE

## Seasonal daytime modes. steps: pentatonic scale in semitones. root: tonic Hz. beat: seconds.
const MODES := {
	"Spring": {"steps": [0, 2, 4, 7, 9], "root": 196.0, "beat": 0.50, "lead": "flute", "support": "pluck", "rest": [2.0, 4.5]},
	"Summer": {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.38, "lead": "pipa", "support": "pluck", "rest": [1.5, 3.8]},
	"Late summer": {"steps": [0, 2, 5, 7, 10], "root": 196.0, "beat": 0.48, "lead": "pluck", "support": "erhu", "rest": [2.0, 4.5]},
	"Autumn": {"steps": [0, 3, 5, 7, 10], "root": 174.6, "beat": 0.62, "lead": "erhu", "support": "xiao", "rest": [2.8, 5.5]},
	"Winter": {"steps": [0, 2, 3, 7, 8], "root": 164.8, "beat": 0.78, "lead": "bell", "support": "xiao", "rest": [3.2, 6.2]},
}
const BATTLE := {"steps": [0, 3, 5, 7, 10], "root": 130.8, "beat": 0.26, "lead": "pipa", "support": "erhu", "rest": [0.15, 0.45], "drums": true}
const TITLE := {"steps": [0, 2, 4, 7, 9], "root": 196.0, "beat": 0.58, "lead": "erhu", "support": "pluck", "rest": [2.4, 4.8]}
const NIGHT := {"steps": [0, 3, 5, 7, 10], "root": 164.8, "beat": 0.74, "lead": "xiao", "support": "bell", "rest": [3.2, 6.0]}
const ROAM := {"steps": [0, 2, 4, 7, 9], "root": 196.0, "beat": 0.44, "lead": "flute", "support": "pipa", "rest": [1.8, 4.0]}
const TOWN := {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.36, "lead": "pipa", "support": "flute", "rest": [1.2, 3.0]}
const REALM := {"steps": [0, 2, 5, 7, 10], "root": 164.8, "beat": 0.66, "lead": "xiao", "support": "bell", "rest": [2.6, 5.2]}
const TRIBULATION := {"steps": [0, 3, 5, 7, 10], "root": 146.8, "beat": 0.32, "lead": "erhu", "support": "bell", "rest": [0.3, 0.8], "drums": true}
const WEDDING := {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.38, "lead": "flute", "support": "pipa", "rest": [1.0, 2.4]}
const MOURN := {"steps": [0, 3, 5, 7, 10], "root": 146.8, "beat": 0.82, "lead": "erhu", "support": "xiao", "rest": [3.6, 6.8]}
const UPPER := {"steps": [0, 2, 4, 7, 9], "root": 246.9, "beat": 0.62, "lead": "flute", "support": "bell", "rest": [2.4, 4.8]}
const UPPER_NIGHT := {"steps": [0, 2, 5, 7, 10], "root": 220.0, "beat": 0.76, "lead": "xiao", "support": "bell", "rest": [3.0, 5.8]}

## Long Story themes: one distinct motif mood per named enemy and per ending (routed via set_mood).
const STORY_MODES := {
	"foe-elder": {"steps": [0, 3, 5, 7, 10], "root": 146.8, "beat": 0.56, "lead": "erhu", "support": "pipa", "rest": [1.8, 3.6]},
	"foe-demon": {"steps": [0, 2, 3, 7, 8], "root": 138.6, "beat": 0.72, "lead": "xiao", "support": "bell", "rest": [2.4, 4.6]},
	"foe-thief": {"steps": [0, 2, 5, 7, 10], "root": 164.8, "beat": 0.42, "lead": "pipa", "support": "bell", "rest": [1.0, 2.2], "drums": true},
	"foe-turned": {"steps": [0, 3, 5, 7, 10], "root": 155.6, "beat": 0.34, "lead": "erhu", "support": "pipa", "rest": [0.6, 1.5], "drums": true},
	"foe-mask": {"steps": [0, 2, 5, 7, 9], "root": 196.0, "beat": 0.40, "lead": "flute", "support": "pipa", "rest": [1.2, 2.6]},
	"foe-exile": {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.68, "lead": "xiao", "support": "bell", "rest": [2.6, 5.0]},
	"foe-echo": {"steps": [0, 2, 4, 7, 9], "root": 174.6, "beat": 0.64, "lead": "pluck", "support": "erhu", "rest": [2.2, 4.4]},
	"end-fight": {"steps": [0, 2, 4, 7, 9], "root": 196.0, "beat": 0.44, "lead": "pipa", "support": "flute", "rest": [1.4, 3.0]},
	"end-friend": {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.46, "lead": "flute", "support": "pluck", "rest": [1.6, 3.2]},
	"end-seal": {"steps": [0, 2, 5, 7, 10], "root": 146.8, "beat": 0.76, "lead": "bell", "support": "xiao", "rest": [2.8, 5.4]},
	"end-ascend": {"steps": [0, 2, 4, 7, 9], "root": 246.9, "beat": 0.54, "lead": "flute", "support": "bell", "rest": [2.0, 4.0]},
	"end-fall": {"steps": [0, 2, 3, 7, 8], "root": 130.8, "beat": 0.86, "lead": "erhu", "support": "xiao", "rest": [3.8, 6.8]},
}

## What each room sounds like when someone works in it: [clip, pitch, seconds between].
const HALLS := {
	"forge": ["anvil", 1.0, 0.9], "loom": ["clack", 1.0, 0.7], "alchemy": ["bubble", 1.0, 0.8],
	"kitchen": ["sizzle", 1.0, 1.6], "library": ["page", 1.0, 2.4], "yard": ["thwack", 1.0, 1.0],
	"hall": ["bowl", 1.0, 6.0], "field": ["splash", 1.0, 1.8], "garden": ["page", 1.4, 2.2],
	"infirmary": ["bubble", 1.5, 2.6], "market": ["coin", 1.0, 1.7], "build": ["thwack", 0.7, 0.9],
	"outer": ["chime", 1.0, 5.5], "frost": ["frost", 1.0, 3.2], "kiln": ["ember", 1.0, 2.2],
	"altar": ["bowl", 1.25, 6.5], "ancestral": ["chime", 0.85, 7.0], "den": ["thwack", 0.65, 2.8],
	"law": ["clack", 0.82, 4.5], "great": ["chime", 0.92, 7.5], "stars": ["chime", 1.18, 6.2],
}

const LEAD_DB := {"flute": -21.0, "xiao": -20.5, "erhu": -21.5, "pluck": -17.5, "pipa": -18.5, "bell": -23.0}

var music := true:
	set(v):
		var was := music
		music = v
		if music and not was: _next = minf(_next, 0.35)
		if _buses_ready: apply_volumes()
var effects := true:
	set(v):
		effects = v
		if _buses_ready: apply_volumes()
var ambience := true:
	set(v):
		ambience = v
		if _buses_ready: apply_volumes()
var music_vol := 0.85:
	set(v):
		var was := music_vol
		music_vol = clampf(v, 0.0, 1.0)
		if music_vol > 0.001 and was <= 0.001: _next = minf(_next, 0.35)
		if _buses_ready: apply_volumes()
var effects_vol := 0.90:
	set(v):
		effects_vol = clampf(v, 0.0, 1.0)
		if _buses_ready: apply_volumes()
var ambience_vol := 0.75:
	set(v):
		ambience_vol = clampf(v, 0.0, 1.0)
		if _buses_ready: apply_volumes()

var _clips := {}
var _extra := {}
var _music_pool: Array[AudioStreamPlayer] = []
var _sfx_pool: Array[AudioStreamPlayer] = []
var _amb_pool: Array[AudioStreamPlayer] = []
var _air: AudioStreamPlayer
var _air_out: AudioStreamPlayer
var _buses_ready := false
var _task := -1
var _rng := RandomNumberGenerator.new()
var _tune: Array = []  ## queued notes: [seconds until play, clip, pitch, dB]
var _motif: Array = []
var _next := 1.2
var _nature_cd := 6.0
var _near := {}
var _mood_override := ""
var mode: Dictionary = TITLE
var soft := 0.0  ## quiet hours attenuation in dB
var danger := false

const HUMANIZE_CLIPS := ["tap", "hit", "thwack", "clack", "coin", "anvil", "slash", "blunt", "parry", "paper_flip", "wood_clack"]

func _ready() -> void:
	_setup_buses()
	for _i in 12:
		var mp := AudioStreamPlayer.new()
		mp.bus = &"Music"
		add_child(mp)
		_music_pool.append(mp)
	for _i in 12:
		var sp := AudioStreamPlayer.new()
		sp.bus = &"SFX"
		add_child(sp)
		_sfx_pool.append(sp)
	for _i in 2:
		var ap := AudioStreamPlayer.new()
		ap.bus = &"Ambience"
		add_child(ap)
		_amb_pool.append(ap)
	_air = AudioStreamPlayer.new()
	_air.bus = &"Ambience"
	add_child(_air)
	_air_out = AudioStreamPlayer.new()
	_air_out.bus = &"Ambience"
	add_child(_air_out)
	apply_volumes()
	_task = WorkerThreadPool.add_task(_make)

func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1

func ready_now() -> bool:
	return _clips.size() > 0

## Idempotently ensures Master limiter and Music / Ambience / SFX buses exist.
func _setup_buses() -> void:
	var has_lim := false
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectLimiter:
			has_lim = true
			break
	if not has_lim:
		var lim := AudioEffectLimiter.new()
		lim.ceiling_db = -0.5
		lim.threshold_db = -4.0
		AudioServer.add_bus_effect(0, lim)
	_ensure_bus("Music", true, 0.65, 0.45, 0.85, 0.22, 4.0, 1.15, 0.20)
	_ensure_bus("Ambience", true, 0.55, 0.50, 0.90, 0.16, 5.0, 1.10, 0.25)
	_ensure_bus("SFX", false, 0.28, 0.60, 0.70, 0.08, 0.0, 1.0, 0.0)
	_buses_ready = true

func _ensure_bus(bus_name: String, with_stereo: bool, room: float, damp: float, spread: float, wet: float, pull_ms: float, pan: float, surr: float) -> int:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0: return idx
	idx = AudioServer.bus_count
	AudioServer.add_bus(idx)
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, &"Master")
	var rev := AudioEffectReverb.new()
	rev.room_size = room
	rev.damping = damp
	rev.spread = spread
	rev.wet = wet
	rev.dry = 0.95 if with_stereo else 1.0
	AudioServer.add_bus_effect(idx, rev)
	if with_stereo:
		var st := AudioEffectStereoEnhance.new()
		st.pan_pullout = pan
		st.time_pullout_ms = minf(6.0, pull_ms)
		st.surround = surr
		AudioServer.add_bus_effect(idx, st)
	return idx

## Applies mute flags and 0..1 volume levels immediately to the AudioServer buses.
func apply_volumes() -> void:
	if not _buses_ready: _setup_buses()
	_apply_bus("Music", music, music_vol)
	_apply_bus("SFX", effects, effects_vol)
	_apply_bus("Ambience", ambience, ambience_vol)
	if not music or music_vol <= 0.001:
		_tune.clear()

func _apply_bus(bus_name: String, on: bool, vol: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0: return
	var v := clampf(vol, 0.0, 1.0)
	var muted := (not on) or v <= 0.001
	AudioServer.set_bus_mute(idx, muted)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.001, v)))

## Optional explicit one-word mood override (for story/event hooks); pass "" or "auto" to resume auto selection.
func set_mood(word: String) -> void:
	var k := word.strip_edges().to_lower()
	_mood_override = "" if k in ["", "auto"] else k

func _mode_by_word(word: String) -> Dictionary:
	if STORY_MODES.has(word): return STORY_MODES[word]
	match word:
		"title": return TITLE
		"spring": return MODES.Spring
		"summer": return MODES.Summer
		"late_summer", "late summer": return MODES["Late summer"]
		"autumn": return MODES.Autumn
		"winter": return MODES.Winter
		"night": return NIGHT
		"town": return TOWN
		"roam", "wilds": return ROAM
		"realm": return REALM
		"tribulation": return TRIBULATION
		"raid", "battle": return BATTLE
		"wedding": return WEDDING
		"death", "mourn": return MOURN
		"upper": return UPPER
		"upper_night": return UPPER_NIGHT
		_: return {}

func _alarmed(g: Dictionary, running: bool) -> bool:
	if g.is_empty() or g.get("enemies", []).is_empty(): return false
	if running: return Combat.alarm(g)
	var band: Dictionary = g.get("band", {})
	return band.get("kind", "") != "thief" or bool(band.get("seen", false))

func select_mode(g: Dictionary, playing: bool, running: bool, precomputed_alarm := -1) -> Dictionary:
	if _mood_override != "":
		var forced := _mode_by_word(_mood_override)
		if not forced.is_empty(): return forced
	if not playing or g.is_empty(): return TITLE
	if not g.get("trib", {}).is_empty(): return TRIBULATION
	var is_alarmed: bool = (precomputed_alarm == 1) if precomputed_alarm >= 0 else _alarmed(g, running)
	if is_alarmed: return BATTLE
	if Realm.inside(g) or Realm.fighting(g): return REALM
	if Upper.here(g):
		var uh := Brain.hour(g)
		return UPPER_NIGHT if Roam.biome(g) in ["star", "void"] or uh >= 20.0 or uh < 5.0 else UPPER
	if Roam.here(g) and Roam.biome(g) == "town": return TOWN
	if Roam.walking(g): return ROAM
	var h := Brain.hour(g)
	if h >= 20.0 or h < 5.0: return NIGHT
	var season: String = Cultivation.season(g)[0]
	return MODES.get(season, MODES.Spring)

func play(clip: String, pitch := 1.0, db := -8.0) -> void:
	if not effects: return
	if clip == "hit" and not _extra.is_empty():
		# Automatically enrich Impact.sound() blows: blunt weapons pass low pitch (~0.36..0.64),
		# edged weapons pass higher pitch (~0.85..1.12), and weight-3 criticals arrive at db >= -7.5.
		if pitch <= 0.72 and _extra.has("blunt"):
			_play_on(_sfx_pool, "blunt", clampf(pitch * 1.48, 0.72, 1.18), db)
		elif pitch >= 0.84 and _extra.has("slash") and _rng.randf() < 0.55:
			_play_on(_sfx_pool, "slash", pitch * _rng.randf_range(0.95, 1.05), db)
		else:
			_play_on(_sfx_pool, clip, pitch, db)
		if db >= -7.5 and _extra.has("crit_gong"):
			_play_on(_sfx_pool, "crit_gong", _rng.randf_range(0.94, 1.06), db - 5.5)
		return
	var p := pitch * _rng.randf_range(0.96, 1.04) if (absf(pitch - 1.0) < 0.001 and clip in HUMANIZE_CLIPS) else pitch
	_play_on(_sfx_pool, clip, p, db)

func _clip_stream(clip: String) -> AudioStream:
	if _clips.has(clip): return _clips[clip]
	if _extra.has(clip): return _extra[clip]
	return null

func _play_on(pool: Array[AudioStreamPlayer], clip: String, pitch: float, db: float) -> void:
	var stream := _clip_stream(clip)
	if stream == null or pool.is_empty(): return
	var target: AudioStreamPlayer = null
	for p in pool:
		if not p.playing:
			target = p
			break
	if target == null:
		# Voice stealing: prefer the quietest playing voice softer than db, else the furthest-along voice.
		var quiet_best: AudioStreamPlayer = null
		var quiet_db := db
		var oldest: AudioStreamPlayer = pool[0]
		var oldest_prog := -1.0
		for p in pool:
			if p.volume_db < quiet_db:
				quiet_db = p.volume_db
				quiet_best = p
			var len_s := p.stream.get_length() if p.stream != null else 1.0
			var prog := p.get_playback_position() / maxf(0.05, len_s)
			if prog > oldest_prog:
				oldest_prog = prog
				oldest = p
		target = quiet_best if quiet_best != null else oldest
	target.stream = stream
	target.pitch_scale = pitch
	target.volume_db = db
	target.play()

## Tells the music, ambience and halls what the valley is doing.
func listen(g: Dictionary, at: Vector2, reach: float, running: bool, dt: float, playing := true) -> void:
	var was_danger := danger
	var is_alarmed := playing and _alarmed(g, running)
	danger = is_alarmed
	var next_mode := select_mode(g, playing, running, 1 if is_alarmed else 0)
	if next_mode != mode:
		var urgent := (next_mode == BATTLE or next_mode == TRIBULATION) or (was_danger and not danger) or _mood_override != ""
		mode = next_mode
		if urgent:
			_tune.clear()
			_next = minf(_next, 0.12)
	var h := Brain.hour(g) if playing and not g.is_empty() else 12.0
	soft = 0.0 if (danger or not playing or (h > 6.0 and h < 20.0)) else 4.0
	_weather(g, dt, running, playing)
	_nature(g, reach, dt, running, playing)
	if not effects or not running or not playing or g.is_empty(): return
	var loud := {}
	for d: Dictionary in g.disciples:
		if d.task.is_empty() or d.task.path or d.task.kind in ["sleep", "eat", "rest", "chat"]: continue
		var r := Brain.room(g, d.task.get("room", -1))
		if r.is_empty(): continue
		var what: String = r.type if r.done else "build"
		var far := (Vector2(r.x, r.y) + Vector2(World.room_rect(r).size) / 2).distance_to(at)
		if HALLS.has(what) and far < reach: loud[what] = minf(loud.get(what, 99.0), far)
	for what: String in loud:
		_near[what] = _near.get(what, _rng.randf_range(0, 0.8)) - dt
		if _near[what] > 0: continue
		var s: Array = HALLS[what]
		_near[what] = s[2] * _rng.randf_range(0.7, 1.5)
		_play_on(_sfx_pool, s[0], s[1] * _rng.randf_range(0.94, 1.06), -17.0 - 12.0 * loud[what] / reach - maxf(0, reach - 14) * 0.4)

func _weather(g: Dictionary, dt: float, running: bool, playing: bool) -> void:
	if _air == null: return
	var want := ""
	var target_db := -30.0
	if playing and running and not g.is_empty():
		var sky := Sim.weather(g)
		var season: String = Cultivation.season(g)[0]
		var h := Brain.hour(g)
		if sky == "rain":
			want = "rain"; target_db = -26.0
		elif season in ["Winter", "Autumn"]:
			want = "wind"; target_db = -31.0
		elif h >= 20.0 or h < 5.0:
			want = "night_air"; target_db = -33.0
		else:
			want = "stream"; target_db = -33.0
	var on := ambience and ambience_vol > 0.001 and playing and running and want != "" and _clips.has(want)
	if on and _air.stream != _clips[want]:
		# Swap active deck to _air_out so the outgoing bed crossfades smoothly instead of hard-cutting
		if _air_out != null and _air.playing and _air.volume_db > -58.0:
			var prev := _air
			_air = _air_out
			_air_out = prev
		_air.stream = _clips[want]
		_air.volume_db = -60.0
		_air.play()
	elif on and not _air.playing:
		_air.play()
	_air.volume_db = move_toward(_air.volume_db, target_db if on else -60.0, dt * 24.0)
	if _air.volume_db <= -59.0 and _air.playing and not on:
		_air.stop()
	if _air_out != null and _air_out.playing:
		_air_out.volume_db = move_toward(_air_out.volume_db, -60.0, dt * 24.0)
		if _air_out.volume_db <= -59.0:
			_air_out.stop()

func _nature(g: Dictionary, reach: float, dt: float, running: bool, playing: bool) -> void:
	if not (ambience and ambience_vol > 0.001 and playing and running) or danger or g.is_empty() or reach > 18.0: return
	if Sim.weather(g) == "rain": return
	_nature_cd -= dt
	if _nature_cd > 0.0: return
	_nature_cd = _rng.randf_range(5.5, 11.5)
	var season: String = Cultivation.season(g)[0]
	var h := Brain.hour(g)
	if h >= 6.0 and h <= 18.0 and season in ["Spring", "Summer", "Late summer"]:
		_play_on(_amb_pool, "bird", _rng.randf_range(0.92, 1.16), _rng.randf_range(-27.0, -23.0))
	elif (h >= 20.0 or h < 5.0) and season in ["Summer", "Late summer", "Autumn"]:
		_play_on(_amb_pool, "cricket", _rng.randf_range(0.95, 1.06), _rng.randf_range(-29.0, -25.0))
	elif season in ["Autumn", "Winter"]:
		_play_on(_amb_pool, "chime", _rng.randf_range(0.94, 1.08), _rng.randf_range(-28.0, -24.0))

func _process(dt: float) -> void:
	if not music or music_vol <= 0.001 or _clips.is_empty(): return
	for n: Array in _tune: n[0] -= dt
	while _tune and _tune[0][0] <= 0.0:
		var n: Array = _tune.pop_front()
		_play_on(_music_pool, n[1], n[2], n[3] - soft)
	if _tune: return
	_next -= dt
	if _next > 0.0: return
	_next = _rng.randf_range(mode.rest[0], mode.rest[1])
	_tune = phrase(mode)

func _pitch(m: Dictionary, step: int) -> float:
	var steps: Array = m.get("steps", [])
	var root_hz: float = float(m.get("root", 0.0))
	if steps.is_empty() or root_hz <= 0.0: return 1.0
	var p := pow(2.0, (steps[posmod(step, steps.size())] + 12 * floori(step / float(steps.size()))) / 12.0) * root_hz / 196.0
	# Keep every emitted pitch strictly inside (0.21, 4.9) via octave wrap (preserves scale degree exactly).
	while p >= 4.9: p *= 0.5
	while p <= 0.21: p *= 2.0
	return p

## Structured Qichengzhuanhe (起承转合) pentatonic phrase with bass/pad anchor,
## lead melody, guzheng/pipa counter-voice, and rhythmic accents.
func phrase(m: Dictionary) -> Array:
	var out := []
	if _motif.is_empty() or _rng.randf() < 0.42:
		_motif = []
		var at := _rng.randi_range(2, 5)
		var lengths := [0.5, 1.0, 1.0, 1.5, 2.0]
		for _i in _rng.randi_range(4, 6):
			_motif.append([at, lengths[_rng.randi_range(0, lengths.size() - 1)]])
			at = clampi(at + [-2, -1, -1, 1, 1, 2][_rng.randi_range(0, 5)], 0, 8)
	var lead: String = m.lead
	var support: String = m.get("support", "pluck")
	var beat: float = float(m.beat)
	var has_drums: bool = m.get("drums", false)
	var lead_db: float = LEAD_DB.get(lead, -20.0)
	var span := beat
	for mn: Array in _motif: span += float(mn[1]) * beat
	var drum_hits := maxi(2, int(span / (beat * 2.0)))
	var second_pad_step := 2 if (m.steps.size() > 1 and int(m.steps[1]) == 3) else 3
	var t := 0.0
	for turn in 2:
		# Anchor bass & soft cloud-sea fifth pad on each half-phrase
		out.append([t, "pluck", _pitch(m, -5), -20.5])
		if not has_drums and turn == 0:
			out.append([t, "pad", _pitch(m, 0), -26.5])
		elif not has_drums and turn == 1:
			out.append([t, "pad", _pitch(m, second_pad_step), -27.5])
		if has_drums:
			for i in drum_hits:
				var dt_off := i * beat * 2.0
				out.append([t + dt_off, "drum", [1.0, 0.82, 1.25, 0.85][i % 4], -13.5 if i % 4 == 0 else -19.5])
		for i in _motif.size():
			var n: Array = _motif[i]
			var step: int = int(n[0])
			if turn == 1:
				# Turn (转) lifts near the middle, Resolution (合) settles cleanly on tonic or fifth
				if i == _motif.size() - 1:
					step = 5 if _rng.randf() < 0.65 else 0
				elif i == _motif.size() / 2:
					step = clampi(step + 1, 0, 8)
				else:
					step = clampi(step + _rng.randi_range(-1, 1), 0, 8)
			var dur: float = float(n[1])
			var arch := 1.5 * sin(PI * float(i + 1) / float(_motif.size() + 1))
			out.append([t, lead, _pitch(m, step), lead_db + arch + _rng.randf_range(-1.2, 0.8)])
			# Accompaniment: gentle guzheng/pipa arpeggio or delicate bell echo on longer notes
			if dur >= 1.0 and _rng.randf() < 0.45:
				out.append([t + beat * 0.5, support, _pitch(m, step - 2), -23.5])
			if not has_drums and dur >= 1.5 and _rng.randf() < 0.35:
				out.append([t + beat * 0.75, "bell", _pitch(m, step + 5), -26.5])
			t += dur * beat
		t += beat
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out

# --- making the sounds ---

func _set_clips(c: Dictionary, extra: Dictionary = {}) -> void:
	_clips = c
	_extra = extra

func _make() -> void:
	call_deferred("_set_clips", clips(), GuofengSynth.build_extra())

func clips() -> Dictionary:
	return GuofengSynth.build_all()
