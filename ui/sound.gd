class_name Sound
extends Node
## All audio is synthesised at start: plucked strings, a bell, a wood block, thunder.

const RATE := 22050
const SCALE := [1.0, 9.0 / 8, 5.0 / 4, 3.0 / 2, 5.0 / 3, 2.0]
var music := true
var effects := true
var _clips := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 2.0
var _step := 2

func _ready() -> void:
	seed(5)
	_clips.pluck = _pluck(196.0, 3.0)
	_clips.tap = _tone(720.0, 0.07, 60.0)
	_clips.hit = _tone(260.0, 0.12, 34.0)
	_clips.good = _pluck(523.0, 1.6)
	_clips.bad = _pluck(98.0, 1.6)
	_clips.thunder = _thunder()
	randomize()
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)

func play(clip: String, pitch := 1.0, db := -8.0) -> void:
	if not effects and clip != "pluck": return
	for p in _pool:
		if p.playing: continue
		p.stream = _clips[clip]
		p.pitch_scale = pitch
		p.volume_db = db
		p.play()
		return

func _process(dt: float) -> void:
	if not music: return
	_next -= dt
	if _next > 0: return
	_step = clampi(_step + randi_range(-2, 2), 0, SCALE.size() - 1)
	play("pluck", SCALE[_step], -17.0)
	if randf() < 0.25: play("pluck", SCALE[_step] / 2.0, -20.0)
	_next = [0.6, 0.9, 1.4, 2.6, 4.5].pick_random()

func _wav(v: PackedFloat32Array) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(v.size() * 2)
	for i in v.size(): b.encode_s16(i * 2, int(clampf(v[i], -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = b
	return w

func _pluck(hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE / hz)
	var ring := PackedFloat32Array()
	for i in n: ring.append(randf_range(-0.6, 0.6))
	var out := PackedFloat32Array()
	out.resize(int(RATE * secs))
	for i in out.size():
		var a := ring[i % n]
		ring[i % n] = (a + ring[(i + 1) % n]) * 0.4985
		out[i] = a * minf(1.0, (out.size() - i) / 4000.0)
	return _wav(out)

func _tone(hz: float, secs: float, decay: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for i in int(RATE * secs):
		var t := float(i) / RATE
		out.append(sin(TAU * hz * t) * exp(-t * decay) * 0.6)
	return _wav(out)

func _thunder() -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var low := 0.0
	for i in int(RATE * 1.8):
		var t := float(i) / RATE
		low = lerpf(low, randf_range(-1, 1), 0.06 + 0.5 * exp(-t * 14))
		out.append(low * exp(-t * 2.2) * 2.2)
	return _wav(out)
