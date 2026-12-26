# Cloudroot Audio Overhaul Design Spec (Hybrid Guofeng Synth & Ambience Engine)

**Branch:** `gemini/audio-overhaul` (stacked cleanly on `gemini/ui-ux-overhaul` / `main` v0.19.0)
**Date:** 2026-12-26
**Scope:** Audio engine (`ui/sound.gd`, new `ui/guofeng_synth.gd`), Settings volume/ambience controls (`ui/hud.gd`, `ui/main.gd`, `ui/look.gd`), Simplified Chinese strings (`lang/zh.tsv`), `FakeSfx` update (`tests/ui_ux_test.gd`), and automated audio verification (`tests/audio_test.gd`).
**Zero `sim/` edits.**

---

## 1. Goals & Mood

Elevate Cloudroot's audio from basic 22 kHz mono sine/Karplus-Strong bleeps and single-voice random walks to a lush, atmospheric **Legend of Sword and Fairy (仙剑奇侠传)** guofeng soundscape — 100% offline, zero binary audio bloat (0 MB added to APK), and faster startup on Android via multi-threaded synthesis.

### Core Pillars
1. **Rich Procedural Guofeng Instruments (`24,000 Hz`, 16-bit PCM, multi-threaded via `WorkerThreadPool.add_group_task`)** — Authentic Chinese timbres (*guzheng*, *pipa*, *dizi*, *xiao*, *erhu*, *bianzhong* chimes, *tanggu* war drums, cloud-sea pad) plus tactile physical-model UI, combat, breakthrough, and hall SFX, using fast recurrence oscillators and peak-normalized waveforms.
2. **Structured Pentatonic Music Composer (*Qichengzhuanhe* 起承转合)** — Coherent 4-part antecedent/consequent musical phrases with counter-melodies, arpeggiated accompaniment, and dynamic context themes for **5 Seasons**, **Night**, **Battle**, **Title**, **Roaming** (v0.19.0), and **Town** (v0.19.0).
3. **Stereo Mountain Space & Bus Architecture (`AudioServer`)** — Dedicated `Music`, `Ambience`, and `SFX` buses with mountain pavilion reverb, mono-safe stereo spread, and an idempotent `Master` peak limiter so dense fights never clip and volume sliders update live audio instantaneously.
4. **Layered Mountain Ambience** — Seamless weather/valley loops (`rain`, `wind`, `stream`, `night_air`) plus subtle, occasional spatial nature accents (`bird`, `chime`, `cricket`) and expanded room work sounds covering v0.19.0 rooms (`outer`, `frost`, `kiln`, `altar`, `ancestral`, `den`).
5. **Settings Audio Controls** — Independent `Music`, `Sounds`, and `Ambience` toggles plus tactile `Music volume`, `Effects volume`, and `Ambience volume` sliders (`scrollable = false`, `>= 44px` touch height) in the Settings sheet, persisted in `user://settings.cfg`, with full Simplified Chinese parity (`ENGLISH LEFT 0`).

---

## 2. Hard Invariants & Compatibility

Must preserve 100% compatibility with `tests/run.gd:2036-2066` (`test_sounds()`) and every existing `sfx.play(...)` caller across `ui/`:
- `Sound.clips() -> Dictionary` returns `AudioStreamWAV` 16-bit mono PCM clips (`w.mix_rate = 24000`, `w.data` 16-bit signed PCM; stereo width is applied live via `AudioServer` bus effects).
- Every clip in `Sound.clips()` is peak-normalized to `0.68..0.85` (zero clipping samples!) and satisfies:
  - Peak `> 3000` and mean `> 60`.
  - Clipping samples (`>= 31990`) `== 0` (well below `< n / 200`).
  - Non-looped clips end quietly (`abs(last_sample) < 1300`, target `< 200`).
  - Looped clips have seamless wrap (`abs(first_sample - last_sample) < 9000`, target `< 800`, `w.loop_end = n`) with all transients mixed into `raw` *before* overlap-folding.
- All **22** existing clip keys remain present (`pluck`, `tap`, `hit`, `good`, `bad`, `thunder`, `flute`, `bell`, `bowl`, `gong`, `drum`, `thwack`, `clack`, `anvil`, `coin`, `bubble`, `sizzle`, `page`, `splash`, `rise`, `rain`, `wind`).
- `Sound.MODES` (`Spring`, `Summer`, `Late summer`, `Autumn`, `Winter`) and `Sound.BATTLE` preserve their exact keys and `{steps, root, beat, lead, rest}` schema.
- `Sound.phrase(m)` returns monotonically time-sorted `[time, clip, pitch, db]` entries (`time >= 0.0`) where every `clip != "drum"` has `pitch` strictly on `m.steps` relative to `m.root / 196.0` (within `0.01` semitones) and strictly octave-wrapped into `(0.21, 4.9)` (safely inside `(0.2, 5.0)` for every root including `Summer` `220 Hz` and `BATTLE` `130.8 Hz`).
- Every key in `Sound.HALLS` is `"build"` or a valid `Data.ROOMS` key, and its clip exists in `_clips`.
- Zero `AudioStreamPlayer` field initializers (all created inside `_ready()`) so `Sound.new()` + `s.free()` in `test_sounds()` leaks **0** ObjectDB instances!
- Existing `sfx.music: bool`, `sfx.effects: bool`, and `sfx.play(clip, pitch, db)` remain intact; `sfx.listen(g, at, reach, running, dt, playing := true)` adds an optional trailing `playing` default so existing callers stay compatible.

---

## 3. Architecture

### 3.1 Modular Split
- **`ui/guofeng_synth.gd` (`class_name GuofengSynth`)**: Pure, stateless synthesis library (`const RATE := 24000`) producing all 32 `AudioStreamWAV` clips using pre-allocated `PackedFloat32Array`s, fast 2-mul recurrence oscillators (`c*cw - s*sw`), peak normalization, and parallel multi-core generation via `WorkerThreadPool.add_group_task(...)`.
- **`ui/sound.gd` (`class_name Sound`)**:
  - **AudioServer Bus Setup (`_setup_buses()`)**: Idempotently creates `Music`, `Ambience`, and `SFX` buses routed to `Master` (called on main thread in `_ready()` before assigning player buses, and safely callable from `apply_volumes()`).
    - `Master` (bus 0): adds `AudioEffectLimiter` (`ceiling_db = -0.5`, `threshold_db = -4.0`) only if bus 0 has no limiter yet.
    - `Music`: `AudioEffectReverb` (`room_size = 0.65`, `damping = 0.45`, `spread = 0.85`, `wet = 0.22`, `dry = 0.95`) + mono-safe `AudioEffectStereoEnhance` (`pan_pullout = 1.15`, `time_pullout_ms = 4.0`, `surround = 0.20`).
    - `Ambience`: `AudioEffectReverb` (`room_size = 0.55`, `spread = 0.9`, `wet = 0.16`, `dry = 0.95`) + gentle `AudioEffectStereoEnhance` (`time_pullout_ms = 5.0`, `surround = 0.25`).
    - `SFX`: Light `AudioEffectReverb` (`room_size = 0.28`, `damping = 0.6`, `wet = 0.08`, `dry = 1.0`).
  - **Dedicated Player Pools** (all created in `_ready()`):
    - `_music_pool`: 12 `AudioStreamPlayer`s on `"Music"` bus.
    - `_sfx_pool`: 12 `AudioStreamPlayer`s on `"SFX"` bus.
    - `_amb_pool`: 2 looping crossfade bed players (`_air` + `_bed`) and 2 accent players on `"Ambience"` bus.
  - **Live Volume & Mute Controls (`apply_volumes()`)**:
    - Properties: `music := true`, `effects := true`, `ambience := true`, `music_vol := 0.85`, `effects_vol := 0.9`, `ambience_vol := 0.75` (clamped `0.0..1.0`).
    - `apply_volumes()` updates `AudioServer.set_bus_mute(...)` and `AudioServer.set_bus_volume_db(..., linear_to_db(maxf(0.001, vol)))` immediately on `Music`, `SFX`, and `Ambience`.

### 3.2 Instrument, SFX & Ambience Palette (`GuofengSynth`, `24,000 Hz`)
All pitched musical instruments are tuned strictly to **196.0 Hz (G3)** (or exact octave):
- **Musical Instruments (8)**:
  - `pluck` (*Guzheng* 古筝): Karplus-Strong plucked silk string with pluck-position comb notch + warm wood soundboard low-pass filter (2.6s).
  - `pipa` (*Pipa* 琵琶): Bright fingernail-attack plucked lute with crisp 2nd/3rd harmonic sheen & brisk decay (1.3s).
  - `flute` (*Dizi* 竹笛): Bamboo flute with subtle *dimo* membrane buzz harmonic, gentle pitch-scoop onset, delayed 5.2 Hz vibrato, and soft air breath (1.6s).
  - `xiao` (*Xiao* 洞箫): Warm hollow vertical bamboo flute (rich fundamental + 3rd harmonic, airy breath, gentle envelope, 2.0s).
  - `erhu` (*Erhu* 二胡): Bowed silk string with rich harmonic stack shaped by two warm wooden-resonator formant filters (~920 Hz & ~2100 Hz), expressive swell attack, and 5.5 Hz vibrato (1.9s).
  - `bell` (*Bianzhong* 编钟): Crystalline jade/bronze partials with gentle warm shimmer beat (2.4s).
  - `pad` (Mountain Cloud Pad): Slow-blooming G3 + D4 (pure fifth, safe in every pentatonic mode) + G4 soft harmonic swell (2.8s).
  - `drum` (*Tanggu* 堂鼓): Punchy pitch-dropping war drum membrane (`74 Hz` with `1.8×` onset sweep) + crisp wooden rim knock (0.45s).
- **Upgraded Tactile UI, Combat, Breakthrough & World SFX (17)**:
  - `tap` (warm carved bamboo woodblock click, 0.065s), `good` (two-note ascending pentatonic jade chime bloom, 0.85s), `bad` (low muted lacquer/wood thud, 0.42s), `hit` (metallic sword clash + impact body, 0.18s), `rise` (7-note ascending pentatonic *guzheng* glissando + fifth harmonic swell, 2.4s), `gong` (deep 65.4 Hz temple bronze gong with slow shimmer modulation, 3.8s), `bowl` (singing bronze meditation bowl with 1.1 Hz warm beating, 3.2s), `thunder` (sharp crack + deep mountain cavern rumble, 1.8s), plus refined `anvil`, `clack`, `bubble`, `sizzle`, `page`, `splash`, `coin`, `thwack`, and new hall accents `chime` (temple eaves wind-chime), `frost` (crystalline ice shimmer), `ember` (warm hearth crackle with subtle fire bed).
- **Layered Ambience (6)**:
  - Seamless cosine-crossfaded loops (`2.6s`, `loop_end = n`, transients mixed before overlap-fold): `rain`, `wind`, `stream` (gentle babbling mountain brook), `night_air` (soft evening valley breeze).
  - Delicate one-shot nature accents (active across clip length for healthy mean, rendered soft via `volume_db`): `bird` (two-chirp mountain songbird), `cricket` (soft rhythmic mountain cricket trill).

### 3.3 Structured Guofeng Music Composer (`Sound.phrase(m)`) & Context Switching
- **4-Part *Qichengzhuanhe* (起承转合) Phrasing**:
  - Builds a memorable 4–6 note pentatonic motif with expressive rhythmic cells, answered by a varied second half that turns upward before resolving to tonic `0` or fifth `3`/`5`.
  - Multi-voice layering: soft `pad` or low `pluck` root anchor + expressive `m.lead` (`flute`, `pipa`, `pluck`, `erhu`, `xiao`, `bell`) + rolling *guzheng* arpeggio accompaniment or high `bell` sparkle + syncopated *tanggu* `drum` & driving *pipa* in `BATTLE`.
  - Helper `_safe_pitch(m, step)` guarantees every non-drum pitch lies strictly on `m.steps` and octave-wraps into `(0.21, 4.9)`.
- **Context Mode Selection (`select_mode(g, playing, running)`)**:
  - `not playing` → `TITLE` (initialized as default `mode := TITLE`, serene *guzheng* + *erhu*/*xiao*).
  - `running and g.enemies and Combat.alarm(g)` → `BATTLE` (**immediately clears** queued peaceful `_tune` so war drums start within `0.15s`; leaving `BATTLE` clears remaining battle drums smoothly).
  - `Roam.here(g) and Roam.biome(g) == "town"` → `TOWN` (lively market-town *pipa* + *dizi*).
  - `Roam.walking(g)` → `ROAM` (wandering *jianghu* *dizi* + *guzheng*).
  - Nighttime (`hour >= 20 or hour < 5`) → `NIGHT` (hushed *xiao* + *bell*).
  - Daytime valley → `MODES[season]` (`Spring` *dizi*, `Summer` *pipa*, `Late summer` *guzheng*, `Autumn` *erhu*, `Winter` *bell*).

### 3.4 Layered Ambience & Hall Soundscape
- `ui/main.gd:193` removes the `if playing:` gate so `sfx.listen(g, at, reach, running, dt, playing)` runs continuously — fading out valley weather cleanly on "Save and leave" and activating `TITLE` music on the title screen!
- Weather/valley bed crossfades smoothly (`rain` / `wind` / `stream` / `night_air`) gated by `ambience and running and playing`.
- Subtle nature accents (`bird`, `cricket`, `chime`) trigger every `5..12s` when peaceful, `playing`, `running`, `ambience`, and zoomed in (`reach < 18`).
- `HALLS` expands with `"outer"`, `"frost"`, `"kiln"`, `"altar"`, `"ancestral"`, `"den"` (all verified valid `Data.ROOMS` keys).

### 3.5 Settings UI, Styling & Persistence (`ui/hud.gd`, `ui/main.gd`, `ui/look.gd`, `lang/zh.tsv`, `tests/ui_ux_test.gd`)
- **`ui/look.gd`**: Style `HSlider` cleanly in `Look.theme()` (`slider` recessed lacquer track, `grabber_area` warm gold fill, `grabber_area_highlight` bright gold).
- **`ui/hud.gd` (`show_settings()` Audio section)**:
  - Keep `Music on/off`, `Sounds on/off`, add `Ambience on/off` (all calling `main.sfx.apply_volumes()` + `main.save_settings()`).
  - Add 3 volume rows (`Music volume`, `Effects volume`, `Ambience volume`), each `custom_minimum_size.y = 44`, with label + `HSlider` (`min = 0.0`, `max = 1.0`, `step = 0.05`, `scrollable = false`) + separate `%d%%` readout label updated directly inside `value_changed` (never placing floats in `_sheet_sig` so sliders never tear down mid-drag!), calling `main.sfx.apply_volumes()` live and `main.save_settings()` on `drag_ended`.
- **`ui/main.gd`**: Persist `sound/ambience`, `sound/music_vol`, `sound/effects_vol`, `sound/ambience_vol` in `user://settings.cfg` and call `sfx.apply_volumes()` on startup.
- **`tests/ui_ux_test.gd`**: Add `ambience`, `music_vol`, `effects_vol`, `ambience_vol`, `apply_volumes()` to `FakeSfx`.
- **`lang/zh.tsv`**: Add 5 idiomatic xianxia keys (`Ambience on`, `Ambience off`, `Music volume`, `Effects volume`, `Ambience volume`).

---

## 4. Verification Plan

1. **New `tests/audio_test.gd`** (headless):
   - All 32 clips in `Sound.clips()` pass peak, mean, zero-clipping (`full == 0`), quiet tail, and seamless loop assertions.
   - `Sound.phrase(m)` passes monotonic timing (`>= 0.0`), clip existence, strict pitch bounds `(0.2, 5.0)`, and strict `0.01`-semitone scale quantization across all 10 modes (`MODES` + `BATTLE` + `TITLE` + `NIGHT` + `ROAM` + `TOWN`).
   - `Sound.select_mode(...)` routes Title, Battle, Town (`Roam.biome == "town"`), Roam, Night, and 5 Seasons accurately; Battle immediately interrupts peaceful `_tune`; returning to Title (`playing = false`) fades out ambience cleanly.
   - `Sound.apply_volumes()` is idempotent on `Master` limiter and updates `Music`/`Ambience`/`SFX` bus mute & dB cleanly.
   - Zero ObjectDB leaks on `Sound.new()` + `clips()` + `free()`.
   - Settings UI renders all 3 toggles + 3 sliders (`>= 44px`, `scrollable == false`) without tearing down on slider drag, and all 5 new strings translate cleanly in `ZH=1`.
2. **Full Existing Suites**:
   - `godot --headless --import`
   - `tests/audio_test.gd`, `tests/ui_ux_test.gd`, `tests/portraits_test.gd`, `tests/maps_test.gd`, and all 4 shards of `tests/run.gd` (including `test_sounds()`) → `0 failed`.
   - `tests/shots.gd` part `n` in English & `ZH=1` (`N7-pace.png` Settings visual inspection, `ENGLISH LEFT 0`).
   - `git diff origin/main -- sim/` == `0 bytes`.
