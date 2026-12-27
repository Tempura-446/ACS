class_name GuofengSynth
## Stateless procedural Guofeng audio synthesizer (24 kHz 16-bit PCM).
## Generates all Chinese instruments, tactile UI/combat/hall SFX, and seamless
## mountain ambience loops in parallel via WorkerThreadPool with deterministic seeds.

const RATE := 24000
const SPARE := 16  ## samples after the end of a loop

const CLIP_SPECS := [
	["pluck", 11], ["pipa", 12], ["flute", 13], ["xiao", 14],
	["erhu", 15], ["bell", 16], ["pad", 17], ["drum", 18],
	["tap", 21], ["hit", 22], ["good", 23], ["bad", 24],
	["thunder", 25], ["bowl", 26], ["gong", 27], ["thwack", 28],
	["clack", 29], ["anvil", 30], ["coin", 31], ["bubble", 32],
	["sizzle", 33], ["page", 34], ["splash", 35], ["rise", 36],
	["chime", 41], ["frost", 42], ["ember", 43], ["bird", 44], ["cricket", 45],
	["rain", 51], ["wind", 52], ["stream", 53], ["night_air", 54],
	["aegis_raise", 61], ["aegis_strike", 62], ["aegis_break", 63],
	["guard_dragon", 71], ["guard_bird", 72], ["guard_tiger", 73], ["guard_tortoise", 74], ["guard_qilin", 75],
]

static func build_all() -> Dictionary:
	var n := CLIP_SPECS.size()
	var built: Array = []
	built.resize(n)
	var job := func(idx: int) -> void:
		var spec: Array = CLIP_SPECS[idx]
		var r := RandomNumberGenerator.new()
		r.seed = int(spec[1])
		built[idx] = _build_one(str(spec[0]), r)
	var tid := WorkerThreadPool.add_group_task(job, n, -1, true, "GuofengSynth")
	WorkerThreadPool.wait_for_group_task_completion(tid)
	var out := {}
	for i in n:
		out[str(CLIP_SPECS[i][0])] = built[i]
	return out

static func _build_one(name: String, r: RandomNumberGenerator) -> AudioStreamWAV:
	match name:
		"pluck": return _string(r, 196.0, 2.5, 0.4986, 6, 0.28)
		"pipa": return _string(r, 196.0, 1.3, 0.4958, 11, 0.55)
		"flute": return _dizi(r, 196.0, 1.55)
		"xiao": return _xiao(r, 196.0, 1.95)
		"erhu": return _erhu(r, 196.0, 1.85)
		"bell": return _partials(196.0, 2.3, [[1.0, 1.0, 1.7], [1.003, 0.6, 1.8], [2.0, 0.48, 2.6], [2.756, 0.3, 3.8], [4.07, 0.16, 6.2]], 0.78)
		"pad": return _pad(196.0, 2.6)
		"drum": return _drum(r, 74.0, 0.45, 1.8, 0.42)
		"tap": return _wood_tap(r)
		"hit": return _blade_hit(r)
		"good": return _jade_good()
		"bad": return _wood_bad()
		"thunder": return _thunder(r)
		"bowl": return _partials(174.6, 3.0, [[1.0, 1.0, 0.9], [1.0065, 0.78, 0.95], [2.76, 0.28, 2.1], [5.4, 0.1, 4.2]], 0.78)
		"gong": return _gong(65.4, 3.4)
		"thwack": return _drum(r, 185.0, 0.12, 1.3, 0.55)
		"clack": return _partials(640.0, 0.085, [[1.0, 0.8, 52.0], [2.28, 0.48, 66.0], [3.7, 0.22, 95.0]], 0.76)
		"anvil": return _partials(880.0, 0.85, [[1.0, 0.75, 6.5], [2.756, 0.52, 8.8], [5.404, 0.32, 13.5], [8.1, 0.14, 22.0]], 0.8)
		"coin": return _partials(2180.0, 0.34, [[1.0, 0.65, 14.0], [1.498, 0.55, 18.0], [2.32, 0.25, 28.0]], 0.76)
		"bubble": return _bubble(r)
		"sizzle": return _hiss(r, 0.85, 0.72, 3.2)
		"page": return _hiss(r, 0.26, 0.48, 12.5)
		"splash": return _hiss(r, 0.38, 0.26, 9.0)
		"rise": return _rise(r)
		"chime": return _chime()
		"frost": return _frost(r)
		"ember": return _ember(r)
		"bird": return _bird()
		"cricket": return _cricket()
		"rain": return _rain_loop(r)
		"wind": return _wind_loop(r)
		"stream": return _stream_loop(r)
		"night_air": return _night_loop(r)
		"aegis_raise": return _aegis_raise()
		"aegis_strike": return _aegis_strike(r)
		"aegis_break": return _aegis_break(r)
		"guard_dragon": return _guard_dragon(r)
		"guard_bird": return _guard_bird(r)
		"guard_tiger": return _guard_tiger(r)
		"guard_tortoise": return _guard_tortoise(r)
		"guard_qilin": return _guard_qilin()
		_: return _wood_tap(r)

# --- packing & normalization ---

static func _pack(v: PackedFloat32Array, peak_target := 0.8, loop := false) -> AudioStreamWAV:
	var n := v.size()
	var peak := 0.0001
	for i in n:
		var a := absf(v[i])
		if a > peak: peak = a
	var scale := peak_target / peak
	if not loop:
		var fade := mini(400, n / 4)
		for i in fade:
			var w := 0.5 - 0.5 * cos(PI * float(i) / float(fade))
			v[n - 1 - i] *= w
	var b := PackedByteArray()
	b.resize(n * 2)
	for i in n:
		b.encode_s16(i * 2, int(clampf(v[i] * scale, -0.95, 0.95) * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	# The engine reads past loop_end when a loop comes round, and on Android that closes the game. So the beginning
	# follows once more after the end, for it to read.
	if loop: b.append_array(b.slice(0, SPARE * 2))
	wav.data = b
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = n
	return wav

## Seamless loop fold: blends raw[n..n+over) onto raw[0..over) with an equal-power crossfade (constant RMS).
static func _fold_loop(raw: PackedFloat32Array, n: int, over: int, peak_target := 0.72) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		if i < over:
			var u := PI * 0.5 * float(i) / float(over)
			out[i] = raw[n + i] * cos(u) + raw[i] * sin(u)
		else:
			out[i] = raw[i]
	# Ensure broadband loops (like rain) never step sharply across the sample n-1 -> 0 wrap
	for k in 4:
		var w := float(k + 1) / 5.0
		out[n - 4 + k] = lerpf(out[n - 4 + k], out[0], w * 0.85)
	return _pack(out, peak_target, true)

# --- Chinese musical instruments (all tuned to 196.0 Hz G3) ---

## Plucked silk string (guzheng / pipa): Karplus-Strong with pluck-position comb notch + wood body resonance.
static func _string(r: RandomNumberGenerator, hz: float, secs: float, damp: float, pos_div: int, bright: float) -> AudioStreamWAV:
	# Compensate for the -0.5 sample phase delay of the 2-tap averaging loop filter (195.92 Hz vs 196.0 Hz, -0.71 cents).
	var period := maxi(8, roundi(float(RATE) / hz + 0.5))
	var ring := PackedFloat32Array()
	ring.resize(period)
	var prev_n := 0.0
	for i in period:
		var x := r.randf_range(-1.0, 1.0)
		prev_n = lerpf(prev_n, x, 0.35 + bright * 0.5)
		ring[i] = prev_n
	# Pluck-position comb filter (sculpts authentic guzheng/pipa harmonic warmth)
	var off := maxi(1, period / pos_div)
	var shaped := PackedFloat32Array()
	shaped.resize(period)
	for i in period:
		shaped[i] = ring[i] - ring[(i + off) % period] * 0.62
	# Remove DC from initial buffer
	var mean := 0.0
	for i in period: mean += shaped[i]
	mean /= float(period)
	for i in period: ring[i] = shaped[i] - mean
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var body := 0.0
	var idx := 0
	var body_k := 0.14 + bright * 0.22
	for i in n:
		var a := ring[idx]
		var nxt := idx + 1
		if nxt == period: nxt = 0
		ring[idx] = (a + ring[nxt]) * damp
		idx = nxt
		body = lerpf(body, a, body_k)
		var env := minf(1.0, float(i) / 48.0) * minf(1.0, float(n - i) / 2800.0)
		out[i] = (a * (0.55 + bright * 0.35) + body * 0.45) * env
	return _pack(out, 0.82)

## Dizi (bamboo transverse flute): pitch-scoop attack, dimo membrane buzz, delayed vibrato, airy breath.
static func _dizi(r: RandomNumberGenerator, hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var breath := 0.0
	var breath2 := 0.0
	for i in n:
		var t := float(i) * inv_r
		var vib := 0.0068 * sin(t * 32.7) * minf(1.0, maxf(0.0, (t - 0.12) * 3.0))
		var scoop := -0.022 * exp(-t * 18.0)
		ph += TAU * hz * (1.0 + vib + scoop) * inv_r
		var s1 := sin(ph)
		var s2 := sin(ph * 2.0)
		var s3 := sin(ph * 3.0)
		var s4 := sin(ph * 4.0)
		breath = lerpf(breath, r.randf_range(-1.0, 1.0), 0.34)
		breath2 = lerpf(breath2, breath, 0.25)
		var chiff := (breath - breath2) * (0.28 * exp(-t * 14.0) + 0.09)
		var env := minf(1.0, t * 11.0) * minf(1.0, (secs - t) * 1.9) * exp(-t * 0.25)
		out[i] = (s1 + 0.34 * s2 + 0.16 * s3 + 0.07 * s4 + chiff) * env
	return _pack(out, 0.78)

## Xiao (vertical bamboo flute): hollow meditative odd harmonics and warm soft breath.
static func _xiao(r: RandomNumberGenerator, hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var breath := 0.0
	for i in n:
		var t := float(i) * inv_r
		var vib := 0.0045 * sin(t * 26.4) * minf(1.0, maxf(0.0, (t - 0.2) * 2.2))
		ph += TAU * hz * (1.0 + vib - 0.012 * exp(-t * 12.0)) * inv_r
		breath = lerpf(breath, r.randf_range(-1.0, 1.0), 0.18)
		var env := minf(1.0, t * 6.5) * minf(1.0, (secs - t) * 1.4) * exp(-t * 0.3)
		out[i] = (sin(ph) + 0.12 * sin(ph * 2.0) + 0.21 * sin(ph * 3.0) + 0.05 * sin(ph * 5.0) + breath * 0.14) * env
	return _pack(out, 0.76)

## Erhu (bowed silk string): rich harmonic stack sculpted through two warm resonator formants (~920 Hz & ~2100 Hz).
static func _erhu(r: RandomNumberGenerator, hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	# Two 2-pole resonant formant filters mimicking python-skin & hardwood resonator box
	var f1_c := 2.0 * 0.92 * cos(TAU * 920.0 * inv_r)
	var f1_r2 := 0.92 * 0.92
	var f2_c := 2.0 * 0.88 * cos(TAU * 2100.0 * inv_r)
	var f2_r2 := 0.88 * 0.88
	var y1a := 0.0; var y1b := 0.0
	var y2a := 0.0; var y2b := 0.0
	var bow_n := 0.0
	for i in n:
		var t := float(i) * inv_r
		var vib := 0.0085 * sin(t * 35.2) * minf(1.0, maxf(0.0, (t - 0.18) * 2.8))
		var glide := -0.03 * exp(-t * 11.0)
		ph += TAU * hz * (1.0 + vib + glide) * inv_r
		# Bowed string sawtooth approximation (first 7 harmonics)
		var src := sin(ph) + 0.52 * sin(ph * 2.0) + 0.34 * sin(ph * 3.0) + 0.22 * sin(ph * 4.0) + 0.15 * sin(ph * 5.0) + 0.09 * sin(ph * 6.0) + 0.06 * sin(ph * 7.0)
		bow_n = lerpf(bow_n, r.randf_range(-1.0, 1.0), 0.25)
		src += bow_n * 0.05
		var y1 := src * 0.14 + f1_c * y1a - f1_r2 * y1b
		y1b = y1a; y1a = y1
		var y2 := src * 0.10 + f2_c * y2a - f2_r2 * y2b
		y2b = y2a; y2a = y2
		var env := minf(1.0, t * 5.2) * minf(1.0, (secs - t) * 1.6) * (0.85 + 0.15 * sin(PI * t / secs))
		out[i] = (src * 0.22 + y1 * 0.55 + y2 * 0.28) * env
	return _pack(out, 0.78)

## Cloud-sea mountain drone pad: slow-blooming tonic + pure fifth + octave (safe across all pentatonic modes).
static func _pad(hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var partials := [
		[1.0, 0.55], [1.002, 0.35],
		[1.4983, 0.32], [1.5015, 0.20],
		[2.0, 0.18], [2.9966, 0.08],
	]
	for p: Array in partials:
		var w := TAU * hz * float(p[0]) * inv_r
		var cw := cos(w)
		var sw := sin(w)
		var c := 1.0
		var s := 0.0
		var amp := float(p[1])
		for i in n:
			out[i] += s * amp
			var nc := c * cw - s * sw
			s = s * cw + c * sw
			c = nc
	for i in n:
		var t := float(i) * inv_r
		var env := sin(PI * t / secs)
		out[i] *= env * env
	return _pack(out, 0.74)

## Fast recurrence additive partials: [ratio, loudness, decay].
static func _partials(hz: float, secs: float, list: Array, peak_target := 0.8) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	for p: Array in list:
		var w := TAU * hz * float(p[0]) * inv_r
		var cw := cos(w)
		var sw := sin(w)
		var k := exp(-float(p[2]) * inv_r)
		var c := 1.0
		var s := 0.0
		var amp := float(p[1])
		for i in n:
			out[i] += s * amp
			var nc := c * cw - s * sw
			s = s * cw + c * sw
			c = nc
			amp *= k
	return _pack(out, peak_target)

## Temple bronze gong with slow shimmer amplitude modulation & rich inharmonic tail.
static func _gong(hz: float, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var list := [[1.0, 1.0, 0.72], [1.47, 0.62, 0.98], [2.11, 0.48, 1.35], [2.93, 0.36, 2.05], [4.38, 0.22, 3.3]]
	for p: Array in list:
		var w := TAU * hz * float(p[0]) * inv_r
		var cw := cos(w); var sw := sin(w)
		var k := exp(-float(p[2]) * inv_r)
		var c := 1.0; var s := 0.0
		var amp := float(p[1])
		for i in n:
			out[i] += s * amp
			var nc := c * cw - s * sw
			s = s * cw + c * sw
			c = nc
			amp *= k
	# Gentle bronze shimmer swell
	var mw := TAU * 2.9 * inv_r
	var mcw := cos(mw); var msw := sin(mw)
	var mc := 1.0; var ms := 0.0
	for i in n:
		var t := float(i) * inv_r
		var atk := minf(1.0, t * 28.0)
		out[i] *= atk * (0.86 + 0.14 * mc)
		var nc := mc * mcw - ms * msw
		ms = ms * mcw + mc * msw
		mc = nc
	return _pack(out, 0.82)

static func _drum(r: RandomNumberGenerator, hz: float, secs: float, drop: float, snap: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var rim_ph := 0.0
	var env_k := exp(-3.4 / maxf(0.05, secs) * inv_r)
	var env := 1.0
	var snap_k := exp(-85.0 * inv_r)
	var snap_env := snap
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * hz * (1.0 + drop * exp(-t * 36.0)) * inv_r
		rim_ph += TAU * (hz * 8.1) * inv_r
		var body := sin(ph) * env
		var hit := (r.randf_range(-1.0, 1.0) * 0.7 + sin(rim_ph) * 0.3) * snap_env
		out[i] = (body + hit) * minf(1.0, t * 240.0)
		env *= env_k
		snap_env *= snap_k
	return _pack(out, 0.84)

# --- Tactile UI, combat & world SFX ---

## Warm carved bamboo woodblock click (pleasant across hundreds of UI taps).
static func _wood_tap(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.068
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var w1 := TAU * 690.0 * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
	var w2 := TAU * 1360.0 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
	var c1 := 1.0; var s1 := 0.0
	var c2 := 1.0; var s2 := 0.0
	var k1 := exp(-58.0 * inv_r); var e1 := 1.0
	var k2 := exp(-92.0 * inv_r); var e2 := 0.45
	var nk := exp(-240.0 * inv_r); var ne := 0.35
	for i in n:
		out[i] = s1 * e1 + s2 * e2 + r.randf_range(-1.0, 1.0) * ne
		var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
		var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
		e1 *= k1; e2 *= k2; ne *= nk
	return _pack(out, 0.78)

## Ascending two-note pentatonic jade chime bloom.
static func _jade_good() -> AudioStreamWAV:
	var secs := 0.85
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var notes := [[0.0, 523.25, 0.75], [0.095, 659.25, 1.0], [0.17, 1046.5, 0.42]]
	for nt: Array in notes:
		var from := int(float(nt[0]) * RATE)
		var hz := float(nt[1])
		var gain := float(nt[2])
		var w1 := TAU * hz * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
		var w2 := TAU * hz * 2.004 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
		var c1 := 1.0; var s1 := 0.0
		var c2 := 1.0; var s2 := 0.0
		var k1 := exp(-4.8 * inv_r); var e1 := gain
		var k2 := exp(-9.5 * inv_r); var e2 := gain * 0.38
		for i in range(from, n):
			var atk := minf(1.0, float(i - from) / 70.0)
			out[i] += (s1 * e1 + s2 * e2) * atk
			var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
			var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
			e1 *= k1; e2 *= k2
	return _pack(out, 0.8)

## Low muted hollow lacquer thud for errors/warnings.
static func _wood_bad() -> AudioStreamWAV:
	return _partials(122.0, 0.42, [[1.0, 1.0, 7.2], [1.48, 0.55, 11.0], [2.25, 0.25, 19.0]], 0.8)

## Metallic sword clash + body impact.
static func _blade_hit(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.18
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var w1 := TAU * 168.0 * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
	var w2 := TAU * 1080.0 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
	var w3 := TAU * 1890.0 * inv_r; var cw3 := cos(w3); var sw3 := sin(w3)
	var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0; var c3 := 1.0; var s3 := 0.0
	var k1 := exp(-28.0 * inv_r); var e1 := 0.85
	var k2 := exp(-22.0 * inv_r); var e2 := 0.52
	var k3 := exp(-32.0 * inv_r); var e3 := 0.36
	var nk := exp(-90.0 * inv_r); var ne := 0.48
	for i in n:
		out[i] = s1 * e1 + s2 * e2 + s3 * e3 + r.randf_range(-1.0, 1.0) * ne
		var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
		var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
		var nc3 := c3 * cw3 - s3 * sw3; s3 = s3 * cw3 + c3 * sw3; c3 = nc3
		e1 *= k1; e2 *= k2; e3 *= k3; ne *= nk
	return _pack(out, 0.82)

## Transcendent 7-note ascending pentatonic guzheng glissando + fifth harmonic bloom.
static func _rise(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 2.4
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var freqs := [196.0, 220.0, 246.94, 293.66, 329.63, 392.0, 587.33]
	for k in freqs.size():
		var hz: float = freqs[k]
		var from := int(float(k) * 0.115 * RATE)
		var w1 := TAU * hz * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
		var w2 := TAU * hz * 2.0 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
		var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0
		var decay := exp(-(1.45 + 0.12 * k) * inv_r)
		var e1 := 0.55 + 0.06 * k
		var e2 := e1 * 0.36
		var pl := 0.25
		var pl_k := exp(-75.0 * inv_r)
		for i in range(from, n):
			var atk := minf(1.0, float(i - from) / 140.0)
			out[i] += (s1 * e1 + s2 * e2 + r.randf_range(-1.0, 1.0) * pl) * atk
			var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
			var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
			e1 *= decay; e2 *= decay; pl *= pl_k
	return _pack(out, 0.82)

static func _bubble(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.68
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	for _k in 4:
		var from := int(r.randf_range(0.0, 0.48) * RATE)
		var hz := r.randf_range(310.0, 530.0)
		var len_i := mini(int(RATE * 0.11), n - from)
		var ph := 0.0
		for i in len_i:
			var t := float(i) * inv_r
			ph += TAU * hz * (1.0 + t * 6.8) * inv_r
			out[from + i] += sin(ph) * sin(PI * t / 0.11) * 0.5
	return _pack(out, 0.78)

static func _hiss(r: RandomNumberGenerator, secs: float, bright: float, decay: float) -> AudioStreamWAV:
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var low := 0.0
	var k := exp(-decay * inv_r)
	var env := 1.0
	for i in n:
		low = lerpf(low, r.randf_range(-1.0, 1.0), bright)
		out[i] = low * minf(1.0, float(i) / 480.0) * env
		env *= k
	return _pack(out, 0.76)

static func _thunder(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.75
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var low := 0.0
	var rumble := 0.0
	for i in n:
		var t := float(i) * inv_r
		var x := r.randf_range(-1.0, 1.0)
		low = lerpf(low, x, 0.055 + 0.52 * exp(-t * 14.0))
		rumble = lerpf(rumble, low, 0.08)
		var swell := 0.78 + 0.22 * sin(t * 9.5)
		out[i] = (low * 0.55 + rumble * 1.45) * exp(-t * 2.05) * swell * minf(1.0, t * 90.0)
	return _pack(out, 0.84)

# --- New hall & valley nature accents ---

## Temple eaves pentatonic wind-chime (three delicate bronze tubes).
static func _chime() -> AudioStreamWAV:
	var secs := 1.35
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var tubes := [[0.0, 1174.66, 0.75], [0.14, 1567.98, 0.9], [0.29, 1760.0, 0.65]]
	for tb: Array in tubes:
		var from := int(float(tb[0]) * RATE)
		var hz := float(tb[1])
		var gain := float(tb[2])
		var w1 := TAU * hz * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
		var w2 := TAU * hz * 2.756 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
		var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0
		var k1 := exp(-2.9 * inv_r); var e1 := gain
		var k2 := exp(-7.5 * inv_r); var e2 := gain * 0.32
		for i in range(from, n):
			var atk := minf(1.0, float(i - from) / 60.0)
			out[i] += (s1 * e1 + s2 * e2) * atk
			var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
			var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
			e1 *= k1; e2 *= k2
	return _pack(out, 0.76)

## Crystalline frost shimmer for Frost rooms.
static func _frost(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.75
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var bells := [2349.3, 2959.9, 3520.0, 4186.0]
	for k in bells.size():
		var from := int(k * 0.055 * RATE)
		var w := TAU * float(bells[k]) * inv_r
		var cw := cos(w); var sw := sin(w)
		var c := 1.0; var s := 0.0
		var dec := exp(-6.2 * inv_r); var e := 0.6
		for i in range(from, n):
			out[i] += s * e * minf(1.0, float(i - from) / 50.0)
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			e *= dec
	var hi := 0.0
	for i in n:
		var x := r.randf_range(-1.0, 1.0)
		var hp := x - hi
		hi = x
		out[i] += hp * 0.14 * exp(-float(i) * inv_r * 4.5)
	return _pack(out, 0.74)

## Warm kiln/hearth fire crackle over subtle ember bed.
static func _ember(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.85
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var low := 0.0
	for i in n:
		var t := float(i) * inv_r
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.11)
		out[i] = low * 0.36 * sin(PI * t / secs)
	for _p in 6:
		var at := int(r.randf_range(0.06, 0.74) * RATE)
		var pop_len := mini(int(RATE * 0.022), n - at)
		var w := TAU * r.randf_range(1400.0, 3200.0) * inv_r
		var cw := cos(w); var sw := sin(w)
		var c := 1.0; var s := 0.0
		var dec := exp(-190.0 * inv_r); var e := r.randf_range(0.55, 1.0)
		for i in pop_len:
			out[at + i] += (s + r.randf_range(-0.35, 0.35)) * e
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			e *= dec
	return _pack(out, 0.78)

## Melodic mountain songbird two-chirp phrase (Spring/Summer daytime ambience).
static func _bird() -> AudioStreamWAV:
	var secs := 0.56
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var chirps := [[0.03, 0.19, 2350.0, 3280.0], [0.27, 0.24, 2850.0, 2120.0]]
	for ch: Array in chirps:
		var from := int(float(ch[0]) * RATE)
		var dur := float(ch[1])
		var len_i := mini(int(dur * RATE), n - from)
		var f0 := float(ch[2]); var f1 := float(ch[3])
		var ph := 0.0
		for i in len_i:
			var u := float(i) / float(len_i)
			var hz := lerpf(f0, f1, u * u) + 90.0 * sin(u * PI * 4.0)
			ph += TAU * hz * inv_r
			var env := sin(PI * u)
			out[from + i] += (sin(ph) + 0.18 * sin(ph * 2.0)) * env * env
	return _pack(out, 0.76)

## Rhythmic evening mountain cricket trill (active across clip for healthy PCM mean).
static func _cricket() -> AudioStreamWAV:
	var secs := 0.64
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var w1 := TAU * 4120.0 * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
	var w2 := TAU * 4260.0 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
	var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0
	for i in n:
		var t := float(i) * inv_r
		var pulse := maxf(0.0, sin(TAU * 15.5 * t))
		var phrase_env := sin(PI * t / secs)
		var env := (0.12 + 0.88 * pulse * pulse) * phrase_env
		out[i] = (s1 * 0.7 + s2 * 0.3) * env
		var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
		var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
	return _pack(out, 0.74)

# --- Seamless looping mountain ambience beds (2.6s, transients mixed before overlap fold) ---

static func _rain_loop(r: RandomNumberGenerator) -> AudioStreamWAV:
	var n := int(RATE * 2.6)
	var over := int(RATE * 0.45)
	var total := n + over
	var raw := PackedFloat32Array()
	raw.resize(total)
	var low := 0.0
	for i in total:
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.48)
		raw[i] = low * 0.65
	# Soft discrete raindrop taps mixed into raw BEFORE folding so loop seam stays seamless
	var inv_r := 1.0 / float(RATE)
	for _d in 26:
		var at := r.randi_range(0, n - 400)
		var hz := r.randf_range(900.0, 2400.0)
		var w := TAU * hz * inv_r; var cw := cos(w); var sw := sin(w)
		var c := 1.0; var s := 0.0
		var dec := exp(-120.0 * inv_r); var e := r.randf_range(0.18, 0.36)
		for j in 320:
			raw[at + j] += s * e
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			e *= dec
	return _fold_loop(raw, n, over, 0.74)

static func _wind_loop(r: RandomNumberGenerator) -> AudioStreamWAV:
	var n := int(RATE * 2.6)
	var over := int(RATE * 0.45)
	var total := n + over
	var raw := PackedFloat32Array()
	raw.resize(total)
	var low := 0.0
	var low2 := 0.0
	for i in total:
		var sway := 0.55 + 0.45 * sin(TAU * float(i) / float(n))
		var cut := 0.032 + 0.03 * sway
		low = lerpf(low, r.randf_range(-1.0, 1.0), cut)
		low2 = lerpf(low2, low, 0.14)
		raw[i] = low2 * (0.65 + 0.55 * sway)
	return _fold_loop(raw, n, over, 0.72)

## Gentle babbling mountain brook (Spring/Summer daytime ambience).
static func _stream_loop(r: RandomNumberGenerator) -> AudioStreamWAV:
	var n := int(RATE * 2.6)
	var over := int(RATE * 0.45)
	var total := n + over
	var raw := PackedFloat32Array()
	raw.resize(total)
	var lp := 0.0
	var bp := 0.0
	for i in total:
		var mod := 0.5 + 0.5 * sin(TAU * 2.0 * float(i) / float(n))
		var x := r.randf_range(-1.0, 1.0)
		lp = lerpf(lp, x, 0.18 + 0.08 * mod)
		bp = lerpf(bp, lp, 0.05)
		raw[i] = (lp - bp * 0.7) * (0.7 + 0.3 * mod)
	# Subtle water ripples mixed before folding
	var inv_r := 1.0 / float(RATE)
	for _b in 14:
		var at := r.randi_range(0, n - 900)
		var hz := r.randf_range(420.0, 860.0)
		var ph := 0.0
		for j in 750:
			var t := float(j) * inv_r
			ph += TAU * hz * (1.0 + t * 5.2) * inv_r
			raw[at + j] += sin(ph) * sin(PI * float(j) / 750.0) * 0.12
	return _fold_loop(raw, n, over, 0.72)

## Hushed mountain evening air bed.
static func _night_loop(r: RandomNumberGenerator) -> AudioStreamWAV:
	var n := int(RATE * 2.6)
	var over := int(RATE * 0.45)
	var total := n + over
	var raw := PackedFloat32Array()
	raw.resize(total)
	var low := 0.0
	var mid := 0.0
	for i in total:
		var sway := 0.65 + 0.35 * sin(TAU * float(i) / float(n))
		var x := r.randf_range(-1.0, 1.0)
		low = lerpf(low, x, 0.065)
		mid = lerpf(mid, x, 0.28)
		raw[i] = (low * 1.1 + (mid - low) * 0.14) * sway
	return _fold_loop(raw, n, over, 0.70)

# --- Mountain-guarding formation (护山大阵) SFX ---

## Raising the dome: deep pillar resonance swelling into a luminous pentatonic jade-bronze chord.
static func _aegis_raise() -> AudioStreamWAV:
	var secs := 1.65
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph_lo := 0.0
	for i in n:
		var t := float(i) * inv_r
		var rise_hz := lerpf(82.4, 164.8, minf(1.0, t / 0.75))
		ph_lo += TAU * rise_hz * inv_r
		var env := minf(1.0, t * 4.0) * exp(-maxf(0.0, t - 0.55) * 2.1)
		out[i] = (sin(ph_lo) * 0.7 + sin(ph_lo * 1.5) * 0.35) * env
	var chimes := [[0.22, 329.63, 0.5], [0.34, 493.88, 0.6], [0.46, 659.25, 0.75], [0.56, 987.77, 0.45]]
	for ch: Array in chimes:
		var from := int(float(ch[0]) * RATE)
		var w := TAU * float(ch[1]) * inv_r; var cw := cos(w); var sw := sin(w)
		var c := 1.0; var s := 0.0
		var dec := exp(-2.4 * inv_r); var e := float(ch[2])
		for i in range(from, n):
			out[i] += s * e * minf(1.0, float(i - from) / 90.0)
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			e *= dec
	return _pack(out, 0.82)

## Striking back: crystalline arcane crack + resonant descending discharge pulse.
static func _aegis_strike(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.92
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var w_hi := TAU * 1567.98 * inv_r; var cwh := cos(w_hi); var swh := sin(w_hi)
	var w_hi2 := TAU * 2349.32 * inv_r; var cwh2 := cos(w_hi2); var swh2 := sin(w_hi2)
	var ch1 := 1.0; var sh1 := 0.0; var ch2 := 1.0; var sh2 := 0.0
	var kh1 := exp(-5.8 * inv_r); var eh1 := 0.7
	var kh2 := exp(-9.2 * inv_r); var eh2 := 0.48
	var nk := exp(-24.0 * inv_r); var ne := 0.55
	var low := 0.0
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * (110.0 + 360.0 * exp(-t * 14.0)) * inv_r
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.35)
		var body := sin(ph) * exp(-t * 3.8) * 0.85
		out[i] = (body + sh1 * eh1 + sh2 * eh2 + low * ne) * minf(1.0, t * 220.0)
		var nc1 := ch1 * cwh - sh1 * swh; sh1 = sh1 * cwh + ch1 * swh; ch1 = nc1
		var nc2 := ch2 * cwh2 - sh2 * swh2; sh2 = sh2 * cwh2 + ch2 * swh2; ch2 = nc2
		eh1 *= kh1; eh2 *= kh2; ne *= nk
	return _pack(out, 0.84)

## Dome shattering: cascading crystal shards over a collapsing low bronze-gong fall.
static func _aegis_break(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.45
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var low := 0.0
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * (118.0 * exp(-t * 0.95) + 42.0) * inv_r
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.14 + 0.5 * exp(-t * 16.0))
		out[i] = (sin(ph) * 0.95 + low * 0.75) * exp(-t * 2.15) * minf(1.0, t * 140.0)
	# Cascading crystalline shards
	for _s in 9:
		var at := int(r.randf_range(0.0, 0.42) * RATE)
		var dur := mini(int(r.randf_range(0.16, 0.38) * RATE), n - at)
		var w := TAU * r.randf_range(1600.0, 4600.0) * inv_r
		var cw := cos(w); var sw := sin(w)
		var c := 1.0; var s := 0.0
		var dec := exp(-r.randf_range(9.0, 18.0) * inv_r)
		var e := r.randf_range(0.28, 0.55)
		for j in dur:
			out[at + j] += s * e
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			e *= dec
	return _pack(out, 0.84)

# --- 0.23.0 Four Guardians & Qilin battle cries ---

## Azure Dragon (青龙): deep resonant celestial roar rising over jade bell harmonics.
static func _guard_dragon(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.45
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var ph2 := 0.0
	var breath := 0.0
	for i in n:
		var t := float(i) * inv_r
		var f := lerpf(92.0, 148.0, minf(1.0, t / 0.42)) * (1.0 - 0.16 * maxf(0.0, t - 0.55)) + sin(t * 28.0) * 5.0
		ph += TAU * f * inv_r
		ph2 += TAU * (f * 2.01) * inv_r
		breath = lerpf(breath, r.randf_range(-1.0, 1.0), 0.14)
		var env := minf(1.0, t * 7.5) * exp(-maxf(0.0, t - 0.35) * 2.1)
		out[i] = (sin(ph) * 0.72 + sin(ph2) * 0.34 + sin(ph * 3.0) * 0.18 + breath * 0.28) * env
	return _pack(out, 0.84)

## Vermilion Bird (朱雀): soaring high phoenix cry with luminous harmonic trill & ember shimmer.
static func _guard_bird(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.15
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var hiss := 0.0
	for i in n:
		var t := float(i) * inv_r
		var sweep := 1180.0 + 960.0 * sin(minf(1.0, t / 0.55) * PI) - 340.0 * t
		var trill := sin(t * 54.0) * 75.0 * minf(1.0, t * 4.0)
		ph += TAU * maxf(320.0, sweep + trill) * inv_r
		hiss = lerpf(hiss, r.randf_range(-1.0, 1.0), 0.48)
		var env := minf(1.0, t * 14.0) * exp(-maxf(0.0, t - 0.22) * 3.0)
		out[i] = (sin(ph) * 0.68 + sin(ph * 2.0) * 0.28 + hiss * 0.18) * env
	return _pack(out, 0.82)

## White Tiger (白虎): fierce metallic roar with sharp bronze blade-ring overtone.
static func _guard_tiger(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.08
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var ph_m := 0.0
	var grit := 0.0
	for i in n:
		var t := float(i) * inv_r
		var f := 142.0 * exp(-t * 0.85) + 52.0 + sin(t * 42.0) * 9.0
		ph += TAU * f * inv_r
		ph_m += TAU * 880.0 * inv_r
		grit = lerpf(grit, r.randf_range(-1.0, 1.0), 0.24)
		var growl := tanh((sin(ph) * 1.4 + sin(ph * 1.52) * 0.7 + grit * 0.85) * 1.5)
		var ring := sin(ph_m) * exp(-t * 5.2) * 0.34
		var env := minf(1.0, t * 24.0) * exp(-maxf(0.0, t - 0.18) * 3.2)
		out[i] = (growl * 0.78 + ring) * env
	return _pack(out, 0.84)

## Black Tortoise (玄武): monumental abyssal deep bell rumble + frost-crystal shimmer.
static func _guard_tortoise(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.55
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0
	var ph_ice := 0.0
	var rum := 0.0
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * (56.0 + 18.0 * exp(-t * 2.5)) * inv_r
		ph_ice += TAU * (1318.5 + sin(t * 14.0) * 16.0) * inv_r
		rum = lerpf(rum, r.randf_range(-1.0, 1.0), 0.07)
		var env := minf(1.0, t * 5.0) * exp(-maxf(0.0, t - 0.45) * 1.9)
		var ice := sin(ph_ice) * exp(-t * 3.4) * 0.26
		out[i] = (sin(ph) * 0.82 + sin(ph * 1.5) * 0.32 + rum * 0.42 + ice) * env
	return _pack(out, 0.84)

## Auspicious Qilin (麒麟): radiant five-note golden jade chime fanfare + warm harmonic swell.
static func _guard_qilin() -> AudioStreamWAV:
	var secs := 1.65
	var n := int(RATE * secs)
	var out := PackedFloat32Array()
	out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var notes := [[0.0, 392.0, 0.55], [0.11, 493.88, 0.6], [0.22, 587.33, 0.65], [0.34, 783.99, 0.78], [0.46, 1174.66, 0.55]]
	for note: Array in notes:
		var from := int(float(note[0]) * RATE)
		var w := TAU * float(note[1]) * inv_r; var cw := cos(w); var sw := sin(w)
		var w2 := TAU * float(note[1]) * 2.002 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
		var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0
		var dec := exp(-2.2 * inv_r); var e := float(note[2])
		for i in range(from, n):
			out[i] += (s1 * 0.75 + s2 * 0.28) * e * minf(1.0, float(i - from) / 72.0)
			var nc1 := c1 * cw - s1 * sw; s1 = s1 * cw + c1 * sw; c1 = nc1
			var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
			e *= dec
	return _pack(out, 0.82)


