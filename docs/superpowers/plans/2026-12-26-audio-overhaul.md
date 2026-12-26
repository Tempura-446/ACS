# Cloudroot Audio Overhaul Implementation Plan (Hybrid Guofeng Synth & Ambience Engine)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Overhaul Cloudroot's audio into a lush, Legend of Sword & Fairy-inspired guofeng procedural synth & layered mountain ambience engine with dedicated `Music`/`Ambience`/`SFX` buses, structured pentatonic music across 10 contexts (5 seasons + Night + Battle + Title + Roam + Town), tactile SFX, and live Settings volume sliders — with 0 MB APK bloat, zero `sim/` edits, and full `ZH=1` parity.

**Architecture:** Extract synthesis into a stateless, multi-threaded `ui/guofeng_synth.gd` (`24,000 Hz`, peak-normalized 16-bit PCM, recurrence oscillators, `WorkerThreadPool.add_group_task`), upgrade `ui/sound.gd` with `AudioServer` buses (`Master` limiter + `Music`/`Ambience`/`SFX` reverb & mono-safe stereo), *Qichengzhuanhe* (起承转合) composer, reactive `select_mode()` + instant battle interrupt, and layered valley ambience; wire live sliders & persistence into `ui/look.gd`, `ui/hud.gd`, `ui/main.gd`, and `lang/zh.tsv`.

**Tech Stack:** Godot 4.8-stable (typed GDScript), `AudioServer` buses/effects, `WorkerThreadPool`, `lang/zh.tsv` + `ui/zh.gd`.

**Spec:** `docs/superpowers/specs/2026-12-26-audio-overhaul-design.md`

## Global Constraints

- Base branch is `gemini/audio-overhaul` (stacked cleanly on `gemini/ui-ux-overhaul` / `main` v0.19.0).
- **Zero edits under `sim/`** (`git diff origin/main -- sim/` == `0 bytes`).
- 100% compatibility with `tests/run.gd` `test_sounds()` (all 22 legacy clips + new clips pass peak `> 3000`, mean `> 60`, clipping `< n / 200`, quiet tail `< 1300`, loop seam `< 9000`; `phrase(m)` strictly in scale within `0.01` semitones and `(0.2, 5.0)` pitch bounds; `HALLS` keys in `Data.ROOMS`).
- Zero `AudioStreamPlayer` field initializers (all created in `_ready()`) so `Sound.new()` + `free()` leaks 0 ObjectDB instances.
- Full Simplified Chinese parity (`ZH=1` `tests/shots.gd` prints `ENGLISH LEFT 0`).

## Review Focus

1. **`test_sounds()` mathematical invariants:** Every clip has `0` clipped samples (`>= 31990`), peak `> 3000`, mean `> 60`, quiet tail `< 1300`, seamless loop `< 9000` (transients mixed before overlap-fold); every non-drum note in `phrase(m)` stays strictly in `(0.21, 4.9)` and within `0.01` semitones of `m.steps`.
2. **Context routing & Title/Battle transitions:** `TOWN` uses `Roam.here(g) and Roam.biome(g) == "town"` (not `Town.here(g)`); entering `BATTLE` immediately clears peaceful queued `_tune`; returning to Title (`playing == false`) switches to `TITLE` and fades out looping valley ambience cleanly.
3. **Settings `HSlider` stability & mobile ergonomics:** Float volumes are NOT in `_sheet_sig` (no slider teardown mid-drag); `scrollable = false` on all sliders; `>= 44px` row/touch height; `apply_volumes()` updates live bus volume immediately and `save_settings()` persists on `drag_ended`.
4. **Bus idempotency & mono-speaker safety:** Repeated `Sound.new()` / `_setup_buses()` never duplicates `Music`/`Ambience`/`SFX` buses or stacks multiple `AudioEffectLimiter`s on `Master`; `AudioEffectStereoEnhance.time_pullout_ms` stays `<= 6 ms` to avoid mono phone comb-filtering.
5. **Startup & test performance:** Parallel `WorkerThreadPool.add_group_task` + recurrence oscillators keep `Sound.clips()` synthesis fast and deterministic.

---

### Task 1: Multi-Threaded Guofeng Synth Engine (`ui/guofeng_synth.gd`, `tests/audio_test.gd`)

**Files:**
- Create: `ui/guofeng_synth.gd`
- Create: `tests/audio_test.gd`

**Interfaces:**
- Produces `GuofengSynth` (`class_name GuofengSynth`):
  - `const RATE := 24000`
  - `static func build_all() -> Dictionary` — synthesizes all 32 `AudioStreamWAV` clips in parallel using `WorkerThreadPool.add_group_task` (deterministic per-clip seeds so parallel order never changes waveforms!).
  - Legacy 22 clips (upgraded): `pluck`, `tap`, `hit`, `good`, `bad`, `thunder`, `flute`, `bell`, `bowl`, `gong`, `drum`, `thwack`, `clack`, `anvil`, `coin`, `bubble`, `sizzle`, `page`, `splash`, `rise`, `rain`, `wind`.
  - New 10 clips: `pipa`, `xiao`, `erhu`, `pad`, `chime`, `frost`, `ember`, `bird`, `cricket`, `stream`, `night_air` (33 clips total!).
  - Peak-normalizes every clip (`0.68..0.85`), guarantees smooth fade-out tail (`< 200`), and cosine-crossfades seamless loops (`rain`, `wind`, `stream`, `night_air`) *after* mixing any transients so wrap seam is `< 800`.

- [ ] **Step 1: Write failing tests in `tests/audio_test.gd`**
  - Verify `GuofengSynth.build_all()` produces all 33 expected clips, every clip is `FORMAT_16_BITS` at `GuofengSynth.RATE`, passes peak `> 3000`, mean `> 60`, zero clipping (`full == 0`), quiet tail `< 1300` (non-looped), seamless wrap `< 2000` (looped), and finishes cleanly.
- [ ] **Step 2: Run test to confirm RED (`godot --headless -s tests/audio_test.gd`)**
- [ ] **Step 3: Implement `ui/guofeng_synth.gd`** with recurrence oscillators, pre-resized `PackedFloat32Array`s, peak normalization, deterministic per-clip RNG seeds, and `WorkerThreadPool.add_group_task`.
- [ ] **Step 4: Run `godot --headless --import && godot --headless -s tests/audio_test.gd` → verify GREEN (`0 failed`) and measure synthesis ms.**
- [ ] **Step 5: Commit Task 1.**

---

### Task 2: Bus Architecture, Structured Guofeng Composer & Layered Ambience (`ui/sound.gd`, `tests/audio_test.gd`)

**Files:**
- Modify: `ui/sound.gd`
- Modify: `tests/audio_test.gd`

**Interfaces:**
- Produces in `Sound`:
  - Constants: `MODES` (5 seasons: Spring *dizi*, Summer *pipa*, Late summer *pluck*, Autumn *erhu*, Winter *bell*), `BATTLE`, plus `TITLE`, `NIGHT`, `ROAM`, `TOWN`, and expanded `HALLS` (18 valid `Data.ROOMS` keys + `"build"`).
  - Properties: `music := true`, `effects := true`, `ambience := true`, `music_vol := 0.85`, `effects_vol := 0.9`, `ambience_vol := 0.75`.
  - `func apply_volumes() -> void` (idempotently sets up `Music`, `Ambience`, `SFX` buses + `Master` limiter, applies mute + linear-to-dB volumes live).
  - `func select_mode(g: Dictionary, playing: bool, running: bool) -> Dictionary` (handles Title, Battle, Town via `Roam.here(g) and Roam.biome(g) == "town"`, Roam via `Roam.walking(g)`, Night, and 5 Seasons).
  - `func phrase(m: Dictionary) -> Array` (4-part *Qichengzhuanhe* multi-voice pentatonic composer with `_safe_pitch` octave wrapping into `(0.21, 4.9)`).
  - `func listen(g: Dictionary, at: Vector2, reach: float, running: bool, dt: float, playing := true) -> void` (instant battle interrupt, smooth dual-bed weather/stream/night ambience crossfade, peaceful nature accents `bird`/`cricket`/`chime`, spatial hall work sounds).
  - Zero `AudioStreamPlayer` field initializers (all created in `_ready()`).

- [ ] **Step 1: Add failing Task 2 tests to `tests/audio_test.gd`** (all 10 modes `phrase(m)` scale & pitch bounds, `select_mode` routing including `TOWN`/`ROAM`/`NIGHT`/`TITLE`/`BATTLE`, instant battle interrupt, `apply_volumes` bus idempotency & mute/dB mapping, zero ObjectDB leaks).
- [ ] **Step 2: Run test to confirm RED.**
- [ ] **Step 3: Upgrade `ui/sound.gd`** delegating `clips()` to `GuofengSynth.build_all()` and implementing buses, composer, `select_mode`, instant battle interrupt, and layered ambience.
- [ ] **Step 4: Run `godot --headless -s tests/audio_test.gd` and `godot --headless -s tests/run.gd -- only sounds` → verify GREEN (`0 failed`, 0 ObjectDB leaks).**
- [ ] **Step 5: Commit Task 2.**

---

### Task 3: Settings Audio Sliders, Persistence, `HSlider` Theme & Chinese Translations (`ui/look.gd`, `ui/hud.gd`, `ui/main.gd`, `lang/zh.tsv`, `tests/ui_ux_test.gd`, `tests/audio_test.gd`)

**Files:**
- Modify: `ui/look.gd`
- Modify: `ui/hud.gd`
- Modify: `ui/main.gd`
- Modify: `lang/zh.tsv`
- Modify: `tests/ui_ux_test.gd`
- Modify: `tests/audio_test.gd`

**Interfaces:**
- `Look.theme()` styles `HSlider` (`slider`, `grabber_area`, `grabber_area_highlight`) in matching lacquer + gold palette.
- `Hud.show_settings()` Audio section renders `Music on/off`, `Sounds on/off`, `Ambience on/off` + 3 `44px`-tall `HSlider` volume rows (`Music volume`, `Effects volume`, `Ambience volume`, `scrollable = false`, live `%d%%` readout without tearing down on `_sheet_sig`).
- `Main` loads/saves `sound/ambience`, `sound/music_vol`, `sound/effects_vol`, `sound/ambience_vol`, calls `sfx.apply_volumes()`, and calls `sfx.listen(g, ..., running, dt, playing)` even on the Title screen (so Title music plays & valley ambience fades cleanly on "Save and leave").
- `FakeSfx` in `tests/ui_ux_test.gd` updated with new audio fields + `apply_volumes()`.
- `lang/zh.tsv` appends 5 idiomatic xianxia translations.

- [ ] **Step 1: Add failing Task 3 tests to `tests/audio_test.gd`** (Settings Audio section renders 3 toggles + 3 `HSlider`s with `>= 44px` height and `scrollable == false`, slider drag updates `sfx` volumes live without tearing down slider, all 5 new strings translate cleanly in `ZH=1` with zero ASCII letters).
- [ ] **Step 2: Run test to confirm RED.**
- [ ] **Step 3: Implement `HSlider` styling in `ui/look.gd`, Settings controls in `ui/hud.gd`, config persistence + continuous `sfx.listen(..., playing)` in `ui/main.gd`, 5 translations in `lang/zh.tsv`, and `FakeSfx` update in `tests/ui_ux_test.gd`.**
- [ ] **Step 4: Run `tests/audio_test.gd` and `tests/ui_ux_test.gd` → verify GREEN (`0 failed`).**
- [ ] **Step 5: Commit Task 3.**

---

### Task 4: Full Verification, Bilingual Settings Visual QA, Handoff Log & Whole-Branch Code Review

**Files:**
- Create: `docs/changes-audio.md`

- [ ] **Step 1: Write `docs/changes-audio.md`** documenting every modified/added file, zero `sim/` edits, `AudioServer` bus layout, and Claude handoff notes. Commit Task 4.
- [ ] **Step 2: Run full verification suite**:
  - `godot --headless --import`
  - `tests/audio_test.gd`, `tests/ui_ux_test.gd`, `tests/portraits_test.gd`, `tests/maps_test.gd`
  - All 4 parallel shards of `tests/run.gd`
  - `tests/shots.gd` part `n` in English & `ZH=1` (`ENGLISH LEFT 0`, visually inspect `N7-pace.png` in EN & ZH to confirm the new Audio sliders look balanced at `432px`!)
  - `git diff origin/main -- sim/` == `0 bytes`.
- [ ] **Step 3: Dispatch fresh whole-branch code reviewer** (`research` subagent) against `gemini/ui-ux-overhaul..HEAD`, re-grade findings, fix all Critical/Important in one TDD pass, re-verify, and push/open PR #21!
