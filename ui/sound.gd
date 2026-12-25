class_name Sound
extends Node
## All audio is made here from sums and noise when the game starts, off the main thread: no recordings.
## Music follows the season, the hour and the danger. Halls are heard when people work in them and they are on the screen.

const RATE := 22050
## steps: the scale in semitones. root: its first note in Hz. beat: seconds. lead: what carries the tune.
const MODES := {
	"Spring": {"steps": [0, 2, 4, 7, 9], "root": 196.0, "beat": 0.5, "lead": "flute", "rest": [2.0, 5.0]},
	"Summer": {"steps": [0, 2, 4, 7, 9], "root": 220.0, "beat": 0.36, "lead": "pluck", "rest": [1.5, 4.0]},
	"Late summer": {"steps": [0, 2, 5, 7, 10], "root": 196.0, "beat": 0.48, "lead": "pluck", "rest": [2.0, 5.0]},
	"Autumn": {"steps": [0, 3, 5, 7, 10], "root": 174.6, "beat": 0.62, "lead": "flute", "rest": [3.0, 6.0]},
	"Winter": {"steps": [0, 2, 3, 7, 8], "root": 164.8, "beat": 0.8, "lead": "bell", "rest": [3.5, 7.0]},
}
const BATTLE := {"steps": [0, 3, 5, 7, 10], "root": 130.8, "beat": 0.27, "lead": "pluck", "rest": [0.2, 0.6]}
## What each kind of room sounds like when someone is at work in it: [clip, pitch, seconds between].
const HALLS := {
	"forge": ["anvil", 1.0, 0.9], "loom": ["clack", 1.0, 0.7], "alchemy": ["bubble", 1.0, 0.8], "kitchen": ["sizzle", 1.0, 1.6], "library": ["page", 1.0, 2.4],
	"yard": ["thwack", 1.0, 1.0], "hall": ["bowl", 1.0, 6.0], "field": ["splash", 1.0, 1.8], "garden": ["page", 1.4, 2.2], "infirmary": ["bubble", 1.5, 2.6], "market": ["coin", 1.0, 1.7], "build": ["thwack", 0.7, 0.9],
}
var music := true
var effects := true
var _clips := {}
var _pool: Array[AudioStreamPlayer] = []
var _air := AudioStreamPlayer.new()
var _task := -1
var _rng := RandomNumberGenerator.new()
var _tune: Array = []  ## notes still to play: [seconds until it, clip, pitch, dB]
var _motif: Array = []
var _next := 1.5
var _near := {}
var mode := MODES.Spring
var soft := 0.0  ## how much quieter the hour asks for
var danger := false

func _ready() -> void:
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	add_child(_air)
	_task = WorkerThreadPool.add_task(_make)

func _exit_tree() -> void:
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task)

func ready_now() -> bool: return _clips.size() > 0

func play(clip: String, pitch := 1.0, db := -8.0) -> void:
	if effects: _play(clip, pitch, db)

func _play(clip: String, pitch: float, db: float) -> void:
	if not _clips.has(clip): return
	for p in _pool:
		if p.playing: continue
		p.stream = _clips[clip]
		p.pitch_scale = pitch
		p.volume_db = db
		p.play()
		return

## Tells the music and the halls what the valley is doing. at: the middle of the screen, reach: how far it shows, in tiles.
func listen(g: Dictionary, at: Vector2, reach: float, running: bool, dt: float) -> void:
	danger = running and Combat.alarm(g) if g.enemies else false
	mode = BATTLE if danger else MODES[Cultivation.season(g)[0]]
	var h := Brain.hour(g)
	soft = 0.0 if danger or h > 6 and h < 20 else 5.0
	_weather(g, dt, running)
	if not effects or not running: return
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
		_play(s[0], s[1] * _rng.randf_range(0.94, 1.06), -17.0 - 12.0 * loud[what] / reach - maxf(0, reach - 14) * 0.4)

func _weather(g: Dictionary, dt: float, running: bool) -> void:
	var sky := Sim.weather(g)
	var want := "rain" if sky == "rain" else ("wind" if Cultivation.season(g)[0] in ["Winter", "Autumn"] else "")
	var on := effects and running and want != "" and _clips.has(want)
	if on and _air.stream != _clips[want]:
		_air.stream = _clips[want]
		_air.volume_db = -60
		_air.play()
	elif on and not _air.playing: _air.play()
	_air.volume_db = move_toward(_air.volume_db, (-27.0 if want == "rain" else -31.0) if on else -60.0, dt * 24)
	if _air.volume_db <= -59 and _air.playing and not on: _air.stop()

func _process(dt: float) -> void:
	if not music or _clips.is_empty(): return
	for n: Array in _tune: n[0] -= dt
	while _tune and _tune[0][0] <= 0:
		var n: Array = _tune.pop_front()
		_play(n[1], n[2], n[3] - soft)
	if _tune: return
	_next -= dt
	if _next > 0: return
	_next = _rng.randf_range(mode.rest[0], mode.rest[1])
	_tune = phrase(mode)

func _pitch(m: Dictionary, step: int) -> float:
	var steps: Array = m.steps
	return pow(2.0, (steps[posmod(step, steps.size())] + 12 * floori(step / float(steps.size()))) / 12.0) * m.root / 196.0

## One phrase: a short motif, answered by itself a little changed, over a low note that holds it together.
func phrase(m: Dictionary) -> Array:
	var out := []
	if _motif.is_empty() or _rng.randf() < 0.45:
		_motif = []
		var at := _rng.randi_range(2, 5)
		for i in _rng.randi_range(4, 7):
			_motif.append([at, [0.5, 1.0, 1.0, 1.5, 2.0][_rng.randi_range(0, 4)]])
			at = clampi(at + [-2, -1, -1, 1, 1, 2][_rng.randi_range(0, 5)], 0, 9)
	var lead: String = m.lead
	var t := 0.0
	for turn in 2:
		out.append([t, "pluck", _pitch(m, 0) / 2.0, -20.0])
		if m == BATTLE:
			for i in 8: out.append([t + i * m.beat * 2, "drum", [1.0, 0.8, 1.3, 0.8][i % 4], -13.0 if i % 4 == 0 else -19.0])
		for i in _motif.size():
			var n: Array = _motif[i]
			var step: int = n[0] + (_rng.randi_range(-1, 1) if turn else 0)
			if turn and i == _motif.size() - 1: step = 5
			out.append([t, lead, _pitch(m, step), {"flute": -22.0, "pluck": -17.0, "bell": -23.0}[lead] + _rng.randf_range(-2, 1)])
			if lead != "pluck" and _rng.randf() < 0.3: out.append([t + m.beat * 0.5, "pluck", _pitch(m, step - 2), -23.0])
			t += n[1] * m.beat
		t += m.beat
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out

# --- making the sounds ---

func _make() -> void:
	var c := clips()
	(func() -> void: _clips = c).call_deferred()

func clips() -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	return {
		"pluck": _pluck(r, 196.0, 3.0), "tap": _tone(720.0, 0.07, 60.0), "hit": _tone(260.0, 0.12, 34.0), "good": _pluck(r, 523.0, 1.6), "bad": _pluck(r, 98.0, 1.6), "thunder": _thunder(r),
		"flute": _flute(r), "bell": _partials(196.0, 2.8, [[1.0, 1.0, 1.6], [2.0, 0.5, 2.4], [3.0, 0.35, 4.0], [4.2, 0.2, 7.0]]), "bowl": _partials(174.6, 4.0, [[1.0, 1.0, 0.9], [1.006, 0.7, 0.9], [2.71, 0.3, 2.0]]),
		"gong": _partials(65.4, 4.5, [[1.0, 1.0, 0.8], [1.48, 0.6, 1.1], [2.13, 0.5, 1.4], [2.95, 0.35, 2.2], [4.4, 0.2, 3.4]]),
		"drum": _drum(r, 74.0, 0.45), "thwack": _drum(r, 190.0, 0.12), "clack": _partials(620.0, 0.09, [[1.0, 0.7, 55.0], [2.3, 0.4, 70.0]]),
		"anvil": _partials(880.0, 0.9, [[1.0, 0.7, 7.0], [2.76, 0.5, 9.0], [5.4, 0.3, 14.0]]), "coin": _partials(2100.0, 0.35, [[1.0, 0.5, 16.0], [1.5, 0.5, 20.0]]),
		"bubble": _bubble(r), "sizzle": _hiss(r, 0.9, 0.75, 3.0), "page": _hiss(r, 0.28, 0.5, 12.0), "splash": _hiss(r, 0.4, 0.25, 9.0),
		"rise": _rise(), "rain": _loop(r, 0.55, 0.0), "wind": _loop(r, 0.045, 0.7),
	}

func _wav(v: PackedFloat32Array) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(v.size() * 2)
	for i in v.size(): b.encode_s16(i * 2, int(clampf(v[i], -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = b
	return w

func _pluck(r: RandomNumberGenerator, hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE / hz)
	var ring := PackedFloat32Array()
	for i in n: ring.append(r.randf_range(-0.6, 0.6))
	var out := PackedFloat32Array()
	out.resize(int(RATE * secs))
	for i in out.size():
		var a := ring[i % n]
		ring[i % n] = (a + ring[(i + 1) % n]) * 0.4985
		out[i] = a * minf(1.0, (out.size() - i) / 4000.0)
	return _wav(out)

func _tone(hz: float, secs: float, decay: float) -> AudioStreamWAV:
	return _partials(hz, secs, [[1.0, 0.6, decay]])

## Struck metal and glass: a few tones that do not quite agree, each fading at its own pace. [ratio, loudness, decay]
func _partials(hz: float, secs: float, list: Array) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	out.resize(int(RATE * secs))
	var sum := 0.0
	for p: Array in list: sum += p[1]
	for p: Array in list:
		var w: float = TAU * hz * p[0] / RATE
		var k: float = exp(-p[2] / RATE)
		var a: float = p[1] / maxf(1.0, sum) * 0.7
		for i in out.size():
			out[i] += sin(w * i) * a
			a *= k
	for i in mini(800, out.size()): out[out.size() - 1 - i] *= i / 800.0
	return _wav(out)

func _flute(r: RandomNumberGenerator) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var n := int(RATE * 1.5)
	out.resize(n)
	var breath := 0.0
	var at := 0.0
	for i in n:
		var t := float(i) / RATE
		at += TAU * 196.0 * (1.0 + 0.006 * sin(t * 32.0) * minf(1, t * 2)) / RATE
		breath = lerpf(breath, r.randf_range(-1, 1), 0.3)
		out[i] = (sin(at) + 0.28 * sin(at * 2) + 0.1 * sin(at * 3) + breath * 0.12) * 0.5 * minf(1.0, t * 12) * minf(1.0, (1.5 - t) * 1.7)
	return _wav(out)

func _drum(r: RandomNumberGenerator, hz: float, secs: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var at := 0.0
	for i in int(RATE * secs):
		var t := float(i) / RATE
		at += TAU * hz * (1.0 + 1.6 * exp(-t * 40)) / RATE
		out.append((sin(at) * exp(-t * 3.2 / secs) + r.randf_range(-1, 1) * exp(-t * 90) * 0.5) * 0.8 * minf(1.0, (secs - t) * 60))
	return _wav(out)

func _bubble(r: RandomNumberGenerator) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	out.resize(int(RATE * 0.7))
	for k in 4:
		var from := int(r.randf_range(0, 0.5) * RATE)
		var hz := r.randf_range(300, 520)
		var at := 0.0
		for i in int(RATE * 0.11):
			var t := i / float(RATE)
			at += TAU * hz * (1 + t * 7) / RATE
			out[from + i] += sin(at) * sin(PI * t / 0.11) * 0.4
	return _wav(out)

func _hiss(r: RandomNumberGenerator, secs: float, bright: float, decay: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var low := 0.0
	for i in int(RATE * secs):
		var t := float(i) / RATE
		low = lerpf(low, r.randf_range(-1, 1), bright)
		out.append(low * minf(1.0, t * 50) * exp(-t * decay) * 0.5 * minf(1.0, (secs - t) * 40))
	return _wav(out)

## Qi going up: a chord that climbs and opens.
func _rise() -> AudioStreamWAV:
	var out := PackedFloat32Array()
	out.resize(int(RATE * 2.6))
	for k in 5:
		var hz: float = 196.0 * [1.0, 1.25, 1.5, 2.0, 3.0][k]
		var from := int(k * 0.16 * RATE)
		for i in out.size() - from:
			var t := float(i) / RATE
			out[from + i] += sin(TAU * hz * t) * minf(1, t * 6) * exp(-t * 1.5) * 0.17
	for i in 2000: out[out.size() - 1 - i] *= i / 2000.0
	return _wav(out)

## Weather without a seam: the end is folded over the beginning.
func _loop(r: RandomNumberGenerator, bright: float, sway: float) -> AudioStreamWAV:
	var n := RATE * 3
	var over := RATE / 2
	var raw := PackedFloat32Array()
	var low := 0.0
	for i in n + over:
		low = lerpf(low, r.randf_range(-1, 1), bright)
		raw.append(low * (0.55 if bright > 0.2 else 2.4) * (1.0 - sway * 0.5 + sway * 0.5 * sin(TAU * i / n)))
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n: out[i] = raw[i] if i >= over else lerpf(raw[n + i], raw[i], i / float(over))
	var w := _wav(out)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w

func _thunder(r: RandomNumberGenerator) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var low := 0.0
	for i in int(RATE * 1.8):
		var t := float(i) / RATE
		low = lerpf(low, r.randf_range(-1, 1), 0.06 + 0.5 * exp(-t * 14))
		out.append(low * exp(-t * 2.2) * 2.2)
	return _wav(out)
