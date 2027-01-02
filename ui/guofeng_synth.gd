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
	["might_giant", 81], ["might_swords", 82], ["might_beans", 83], ["might_sleeve", 84],
	["might_stars", 85], ["might_ice", 86], ["might_skyfire", 87], ["might_mountain", 88],
	["might_flowers", 89], ["might_double", 90], ["might_return", 91], ["might_gold", 92],
	["might_road", 93], ["might_sun", 94],
]

const EXTRA_SPECS := [
	["slash", 101], ["blunt", 102], ["parry", 103], ["crit_gong", 104],
	["paper_flip", 105], ["jade_chime", 106], ["wood_clack", 107],
]

static func build_all() -> Dictionary:
	return _build_specs(CLIP_SPECS)

static func build_extra() -> Dictionary:
	return _build_specs(EXTRA_SPECS)

static func _build_specs(specs: Array) -> Dictionary:
	var n := specs.size()
	var built: Array = []
	built.resize(n)
	var job := func(idx: int) -> void:
		var spec: Array = specs[idx]
		var r := RandomNumberGenerator.new()
		r.seed = int(spec[1])
		built[idx] = _build_one(str(spec[0]), r)
	var tid := WorkerThreadPool.add_group_task(job, n, -1, true, "GuofengSynth")
	WorkerThreadPool.wait_for_group_task_completion(tid)
	var out := {}
	for i in n:
		out[str(specs[i][0])] = built[i]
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
		"might_giant": return _might_giant(r)
		"might_swords": return _might_swords(r)
		"might_beans": return _might_beans(r)
		"might_sleeve": return _might_sleeve(r)
		"might_stars": return _might_stars()
		"might_ice": return _might_ice(r)
		"might_skyfire": return _might_skyfire(r)
		"might_mountain": return _might_mountain(r)
		"might_flowers": return _might_flowers()
		"might_double": return _might_double()
		"might_return": return _might_return()
		"might_gold": return _might_gold(r)
		"might_road": return _might_road(r)
		"might_sun": return _might_sun()
		"slash": return _sword_slash(r)
		"blunt": return _blunt_impact(r)
		"parry": return _bronze_parry(r)
		"crit_gong": return _crit_gong(r)
		"paper_flip": return _paper_flip(r)
		"jade_chime": return _jade_chime()
		"wood_clack": return _wood_clack(r)
		_: return _wood_tap(r)

# --- packing & normalization ---

static func _pack(v: PackedFloat32Array, peak_target := 0.8, loop := false) -> AudioStreamWAV:
	var n := v.size()
	var peak := 0.0001
	var sum_sq := 0.0
	for i in n:
		var x := v[i]
		var a := absf(x)
		if a > peak: peak = a
		sum_sq += x * x
	var rms := sqrt(sum_sq / float(maxi(1, n)))
	var crest := peak / maxf(rms, 0.0001)
	# Soft-knee warmth strictly for ultra-spiky transient SFX (crest > 6.5, e.g. ember/thunder/anvil/coin)
	# so percussive crackles read clearly alongside sustained instruments with zero clipping.
	if not loop and crest > 6.5:
		var drive := clampf((crest - 5.5) * 0.45, 1.0, 2.8)
		var norm := peak_target / tanh(drive)
		var inv_p := drive / peak
		for i in n:
			v[i] = tanh(v[i] * inv_p) * norm
		peak = peak_target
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

# --- 2.2.0 Fourteen Great Powers (大神通) SFX ---

## Helper: mixes a decaying chime/bell partial pair into `out` starting at `from_s` seconds.
static func _mix_chime(out: PackedFloat32Array, from_s: float, hz: float, gain: float, decay: float, ratio := 2.003) -> void:
	var n := out.size()
	var from := clampi(int(from_s * RATE), 0, n - 1)
	var inv_r := 1.0 / float(RATE)
	var w1 := TAU * hz * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
	var w2 := TAU * hz * ratio * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
	var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0
	var k1 := exp(-decay * inv_r); var k2 := exp(-decay * 2.1 * inv_r)
	var e1 := gain; var e2 := gain * 0.34
	for i in range(from, n):
		var atk := minf(1.0, float(i - from) / 72.0)
		out[i] += (s1 * e1 + s2 * e2) * atk
		var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
		var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
		e1 *= k1; e2 *= k2

## 法天象地: colossal seismic earth-gong impact & rising bronze Dharma resonance.
static func _might_giant(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.55
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var rum := 0.0
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * (48.0 + 44.0 * exp(-t * 4.5)) * inv_r
		rum = lerpf(rum, r.randf_range(-1.0, 1.0), 0.06 + 0.18 * exp(-t * 8.0))
		var env := minf(1.0, t * 22.0) * exp(-t * 1.65)
		out[i] = (sin(ph) * 0.95 + sin(ph * 1.5) * 0.42 + rum * 0.52) * env
	_mix_chime(out, 0.06, 98.0, 0.55, 1.5, 2.756)
	_mix_chime(out, 0.18, 196.0, 0.35, 2.0, 2.002)
	return _pack(out, 0.85)

## 万剑归宗: choir of cascading metallic sword-rings swelling and plunging together.
static func _might_swords(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.65
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var notes := [587.3, 784.0, 880.0, 1174.7, 1318.5, 1568.0, 1760.0, 2093.0]
	for k in 10:
		_mix_chime(out, float(k) * 0.065, float(notes[k % notes.size()]) * r.randf_range(0.98, 1.02), 0.38, 3.6, 2.756)
	var sw := 0.0
	for i in n:
		var t := float(i) * inv_r
		sw = lerpf(sw, r.randf_range(-1.0, 1.0), 0.42)
		var rain := exp(-maxf(0.0, t - 0.58) * 3.8) * smoothstep(0.42, 0.62, t)
		out[i] += sw * 0.28 * rain
	return _pack(out, 0.84)

## 撒豆成兵: crisp rattling bean scatter bursting into martial wooden-drum snap.
static func _might_beans(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.15
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	for k in 9:
		_mix_chime(out, float(k) * 0.048 + r.randf_range(0.0, 0.015), r.randf_range(680.0, 1480.0), 0.42, 28.0, 1.85)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var low := 0.0
	for i in range(int(0.44 * RATE), n):
		var t := float(i - int(0.44 * RATE)) * inv_r
		ph += TAU * (135.0 * exp(-t * 6.5) + 64.0) * inv_r
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.22)
		out[i] += (sin(ph) * 0.85 + low * 0.45) * exp(-t * 4.8) * minf(1.0, t * 140.0)
	return _pack(out, 0.84)

## 袖里乾坤: sweeping silk wind-vortex drawing inward into a hollow cosmic bell.
static func _might_sleeve(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.45
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var w_lo := 0.0; var w_hi := 0.0
	for i in n:
		var t := float(i) * inv_r
		var u := t / secs
		var swell := sin(PI * pow(u, 0.72))
		ph += TAU * lerpf(160.0, 74.0, u) * inv_r
		var x := r.randf_range(-1.0, 1.0)
		w_lo = lerpf(w_lo, x, 0.05 + 0.26 * swell)
		w_hi = lerpf(w_hi, w_lo, 0.16)
		out[i] = ((w_lo - w_hi * 0.5) * 0.9 + sin(ph) * 0.62) * swell
	_mix_chime(out, 0.55, 196.0, 0.45, 2.2, 2.76)
	return _pack(out, 0.82)

## 斗转星移: rotating seven-star crystalline chime constellation & cool harmonic shimmer.
static func _might_stars() -> AudioStreamWAV:
	var secs := 1.55
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var dipper := [783.99, 987.77, 1174.66, 1318.51, 1567.98, 1760.0, 1975.53]
	for k in dipper.size():
		_mix_chime(out, float(k) * 0.075, float(dipper[k]), 0.48, 2.8, 2.004)
	_mix_chime(out, 0.05, 196.0, 0.55, 1.8, 1.502)
	return _pack(out, 0.82)

## 冰封千里: sharp glacial freeze-crack cascading into sparkling hoarfrost chimes.
static func _might_ice(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.50
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var prev := 0.0
	for i in n:
		var t := float(i) * inv_r
		var x := r.randf_range(-1.0, 1.0)
		var hp := x - prev; prev = x
		out[i] = hp * 0.35 * exp(-t * 2.8) * minf(1.0, t * 40.0)
	var crystals := [1760.0, 2093.0, 2349.3, 2637.0, 3136.0, 3520.0, 4186.0]
	for k in crystals.size():
		_mix_chime(out, 0.04 + float(k) * 0.072, float(crystals[k]), 0.46, 4.2, 2.41)
	return _pack(out, 0.82)

## 天火焚野: screaming descending solar meteor slamming into a colossal volcanic firestorm.
static func _might_skyfire(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.65
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var low := 0.0; var rum := 0.0
	var hit_s := 0.52
	for i in n:
		var t := float(i) * inv_r
		var x := r.randf_range(-1.0, 1.0)
		if t < hit_s:
			var u := t / hit_s
			ph += TAU * lerpf(620.0, 180.0, u * u) * inv_r
			low = lerpf(low, x, 0.34)
			out[i] = (sin(ph) * 0.32 + low * 0.55) * (0.25 + 0.75 * u)
		else:
			var dt := t - hit_s
			ph += TAU * (54.0 + 95.0 * exp(-dt * 9.0)) * inv_r
			low = lerpf(low, x, 0.09 + 0.45 * exp(-dt * 7.0))
			rum = lerpf(rum, low, 0.12)
			out[i] = (sin(ph) * 0.85 + low * 0.55 + rum * 1.15) * exp(-dt * 1.95)
	return _pack(out, 0.85)

## 移山: deep tectonic mountain-lifting rumble over solemn temple-bell tones.
static func _might_mountain(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.65
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var rum := 0.0; var grit := 0.0
	for i in n:
		var t := float(i) * inv_r
		var u := t / secs
		ph += TAU * lerpf(42.0, 68.0, u) * inv_r
		var x := r.randf_range(-1.0, 1.0)
		rum = lerpf(rum, x, 0.055)
		grit = lerpf(grit, x, 0.22)
		var env := sin(PI * pow(u, 0.65))
		out[i] = (sin(ph) * 0.75 + rum * 1.25 + grit * 0.18) * env
	_mix_chime(out, 0.15, 110.0, 0.42, 1.6, 2.756)
	return _pack(out, 0.84)

## 花开顷刻: lush ascending spring pentatonic guzheng bloom & breezy petal chimes.
static func _might_flowers() -> AudioStreamWAV:
	var secs := 1.75
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var notes := [293.66, 329.63, 392.0, 440.0, 587.33, 659.25, 783.99, 880.0, 1174.66]
	for k in notes.size():
		_mix_chime(out, float(k) * 0.088, float(notes[k]), 0.46, 2.1, 2.0)
	return _pack(out, 0.82)

## 身外化身: twin echoing mirror-phase harmonic chimes splitting cleanly into an octave.
static func _might_double() -> AudioStreamWAV:
	var secs := 1.25
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	_mix_chime(out, 0.0, 440.0, 0.55, 2.6, 2.0)
	_mix_chime(out, 0.12, 443.0, 0.52, 2.5, 2.0)
	_mix_chime(out, 0.24, 659.25, 0.48, 2.4, 2.002)
	_mix_chime(out, 0.36, 880.0, 0.58, 2.2, 2.003)
	return _pack(out, 0.82)

## 起死回生: sacred temple-bowl rebirth harmonic ascending into a radiant lotus chord.
static func _might_return() -> AudioStreamWAV:
	var secs := 1.80
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var chord := [[0.0, 196.0, 0.55], [0.18, 293.66, 0.55], [0.36, 392.0, 0.62], [0.54, 493.88, 0.58], [0.72, 587.33, 0.55], [0.88, 783.99, 0.52]]
	for c_n: Array in chord:
		_mix_chime(out, float(c_n[0]), float(c_n[1]), float(c_n[2]), 1.65, 2.002)
	return _pack(out, 0.82)

## 点石成玉: mineral crack transforming into a dazzling cascade of jade & gold chimes.
static func _might_gold(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.40
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	for i in mini(int(0.14 * RATE), n):
		var t := float(i) * inv_r
		out[i] = r.randf_range(-1.0, 1.0) * 0.45 * exp(-t * 36.0)
	var gems := [1046.5, 1318.5, 1568.0, 1760.0, 2093.0, 2349.3, 2637.0, 3136.0]
	for k in gems.size():
		_mix_chime(out, 0.06 + float(k) * 0.075, float(gems[k]), 0.44, 4.5, 1.498)
	return _pack(out, 0.82)

## 纵地金光: blazing high-velocity golden light streak with celestial bronze shimmer.
static func _might_road(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.35
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var hi := 0.0
	for i in n:
		var t := float(i) * inv_r
		var u := t / secs
		var sweep := 260.0 + 1320.0 * sin(PI * pow(u, 0.6))
		ph += TAU * sweep * inv_r
		hi = lerpf(hi, r.randf_range(-1.0, 1.0), 0.45)
		var env := sin(PI * pow(u, 0.55))
		out[i] = (sin(ph) * 0.52 + sin(ph * 1.5) * 0.28 + hi * 0.36) * env
	_mix_chime(out, 0.25, 1174.66, 0.48, 3.0, 2.002)
	return _pack(out, 0.82)

## 回天返日: reverse-envelope golden temple gong swelling backward into a radiant dawn fanfare.
static func _might_sun() -> AudioStreamWAV:
	var secs := 1.85
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var split := int(0.85 * RATE)
	var ph1 := 0.0; var ph2 := 0.0
	for i in split:
		var u := float(i) / float(split)
		ph1 += TAU * 130.81 * inv_r
		ph2 += TAU * 196.0 * inv_r
		var rev := pow(u, 2.2)
		out[i] = (sin(ph1) * 0.68 + sin(ph2) * 0.42 + sin(ph1 * 2.76) * 0.22) * rev
	var dawn := [[0.82, 261.63, 0.62], [0.92, 329.63, 0.58], [1.02, 392.0, 0.65], [1.12, 523.25, 0.72], [1.24, 783.99, 0.52]]
	for dn: Array in dawn:
		_mix_chime(out, float(dn[0]), float(dn[1]), float(dn[2]), 1.9, 2.002)
	return _pack(out, 0.84)

# --- Tactile Combat & UI Palette v2 ---

## Crisp steel sword slash: aerodynamic pitch-sweeping blade air-cut + bright cold steel ring.
static func _sword_slash(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.22
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var lp1 := 0.0; var lp2 := 0.0
	var ph1 := 0.0; var ph2 := 0.0
	for i in n:
		var t := float(i) * inv_r
		var u := t / secs
		var wn := r.randf_range(-1.0, 1.0)
		var cut := clampf(0.18 + 0.58 * sin(PI * minf(1.0, u * 1.4)), 0.1, 0.85)
		lp1 = lerpf(lp1, wn, cut)
		lp2 = lerpf(lp2, lp1, cut * 0.45)
		var swish := (lp1 - lp2) * sin(PI * pow(u, 0.55)) * exp(-t * 9.5)
		ph1 += TAU * (2620.0 - 480.0 * u) * inv_r
		ph2 += TAU * (4180.0 - 620.0 * u) * inv_r
		var steel := (sin(ph1) * 0.42 + sin(ph2) * 0.24) * exp(-t * 24.0) * minf(1.0, t * 180.0)
		out[i] = swish * 0.92 + steel * 0.55
	return _pack(out, 0.82)

## Heavy blunt weapon / martial palm strike: deep sub-thud pitch drop + damped oak-wood body punch.
static func _blunt_impact(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.24
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var ph := 0.0; var wph := 0.0; var low := 0.0
	for i in n:
		var t := float(i) * inv_r
		ph += TAU * (56.0 + 96.0 * exp(-t * 34.0)) * inv_r
		wph += TAU * 295.0 * inv_r
		low = lerpf(low, r.randf_range(-1.0, 1.0), 0.18)
		var thud := sin(ph) * exp(-t * 14.0)
		var wood := sin(wph) * 0.34 * exp(-t * 36.0)
		var grit := low * 0.48 * exp(-t * 48.0)
		out[i] = (thud + wood + grit) * minf(1.0, t * 280.0)
	return _pack(out, 0.84)

## Bright steel-on-bronze parry clash: crisp metallic transient + shimmering inharmonic ring.
static func _bronze_parry(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.46
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var modes := [[1610.0, 0.72, 11.0], [2540.0, 0.58, 14.5], [3890.0, 0.36, 20.0], [5120.0, 0.18, 28.0]]
	for m: Array in modes:
		var w := TAU * float(m[0]) * inv_r
		var cw := cos(w); var sw := sin(w)
		var k := exp(-float(m[2]) * inv_r)
		var c := 1.0; var s := 0.0; var amp := float(m[1])
		for i in n:
			out[i] += s * amp
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			amp *= k
	for i in mini(int(0.03 * RATE), n):
		var t := float(i) * inv_r
		out[i] += r.randf_range(-1.0, 1.0) * 0.55 * exp(-t * 140.0)
	return _pack(out, 0.80)

## Weight-3 critical impact war-gong accent: punchy bronze bloom with warm low sub-harmonic resonance.
static func _crit_gong(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 1.35
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var modes := [[82.4, 0.95, 1.8], [130.8, 0.78, 2.2], [244.0, 0.52, 3.6], [412.0, 0.34, 5.4], [690.0, 0.18, 8.5]]
	for m: Array in modes:
		var w := TAU * float(m[0]) * inv_r
		var cw := cos(w); var sw := sin(w)
		var k := exp(-float(m[2]) * inv_r)
		var c := 1.0; var s := 0.0; var amp := float(m[1])
		for i in n:
			out[i] += s * amp
			var nc := c * cw - s * sw; s = s * cw + c * sw; c = nc
			amp *= k
	for i in n:
		var t := float(i) * inv_r
		var atk := minf(1.0, t * 75.0)
		var mal := r.randf_range(-1.0, 1.0) * 0.25 * exp(-t * 65.0)
		out[i] = (out[i] * (0.88 + 0.12 * cos(TAU * 4.2 * t)) + mal) * atk
	return _pack(out, 0.82)

## Soft xuan-paper scroll flip for opening sheets, chronicles, and handbook pages.
static func _paper_flip(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.20
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var lp1 := 0.0; var lp2 := 0.0
	for i in n:
		var t := float(i) * inv_r
		var u := t / secs
		var wn := r.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, wn, 0.52)
		lp2 = lerpf(lp2, lp1, 0.18)
		var env := sin(PI * u) * (0.65 + 0.35 * sin(PI * minf(1.0, u * 2.2))) * exp(-t * 5.2)
		out[i] = (lp1 - lp2) * env
	return _pack(out, 0.74)

## Luminous 3-note pentatonic jade-pendant chime for breakthroughs, Golden Cores, and relics.
static func _jade_chime() -> AudioStreamWAV:
	var secs := 1.15
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var notes := [[0.0, 783.99, 0.72], [0.085, 987.77, 0.82], [0.175, 1174.66, 0.92]]
	for nt: Array in notes:
		_mix_chime(out, float(nt[0]), float(nt[1]), float(nt[2]), 3.6, 2.003)
	return _pack(out, 0.80)

## Warm lacquered rosewood / Go-stone snap for desk cards, board tiles, and building placement.
static func _wood_clack(r: RandomNumberGenerator) -> AudioStreamWAV:
	var secs := 0.078
	var n := int(RATE * secs)
	var out := PackedFloat32Array(); out.resize(n)
	var inv_r := 1.0 / float(RATE)
	var w1 := TAU * 540.0 * inv_r; var cw1 := cos(w1); var sw1 := sin(w1)
	var w2 := TAU * 1190.0 * inv_r; var cw2 := cos(w2); var sw2 := sin(w2)
	var w3 := TAU * 2420.0 * inv_r; var cw3 := cos(w3); var sw3 := sin(w3)
	var c1 := 1.0; var s1 := 0.0; var c2 := 1.0; var s2 := 0.0; var c3 := 1.0; var s3 := 0.0
	var k1 := exp(-48.0 * inv_r); var e1 := 1.0
	var k2 := exp(-74.0 * inv_r); var e2 := 0.58
	var k3 := exp(-125.0 * inv_r); var e3 := 0.28
	var nk := exp(-260.0 * inv_r); var ne := 0.32
	for i in n:
		out[i] = s1 * e1 + s2 * e2 + s3 * e3 + r.randf_range(-1.0, 1.0) * ne
		var nc1 := c1 * cw1 - s1 * sw1; s1 = s1 * cw1 + c1 * sw1; c1 = nc1
		var nc2 := c2 * cw2 - s2 * sw2; s2 = s2 * cw2 + c2 * sw2; c2 = nc2
		var nc3 := c3 * cw3 - s3 * sw3; s3 = s3 * cw3 + c3 * sw3; c3 = nc3
		e1 *= k1; e2 *= k2; e3 *= k3; ne *= nk
	return _pack(out, 0.78)




