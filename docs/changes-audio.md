# Hybrid Guofeng Audio Overhaul (`gemini/audio-overhaul`)

Handoff summary for Claude and owner review, built cleanly on `origin/main` **v0.21.2** (`6ce813b`) strictly within Gemini's roadmap-owned audio files (`ui/sound.gd`, `ui/guofeng_synth.gd`, `tests/audio_test.gd`, `docs/`).

- **Zero changes under `sim/`, `lang/`, `ui/hud.gd`, or `ui/main.gd`** (`git diff origin/main -- sim/ lang/ ui/hud.gd ui/main.gd` is 0 bytes).
- **Zero binary audio bloat** (0 MB added to APK; all 36 clips synthesize in ~330 ms off the main thread via `WorkerThreadPool.add_group_task`).

## Summary of Changes

### 1. Multi-Threaded Guofeng Synth Engine (`ui/guofeng_synth.gd`)
- `24,000 Hz`, peak-normalized 16-bit PCM synthesis using fast recurrence oscillators, pre-allocated buffers, and deterministic per-clip seeds across 36 clips:
  - **8 Chinese Musical Instruments** (all tuned to `196.0 Hz` G3): `pluck` (*guzheng*), `pipa`, `flute` (*dizi* with *dimo* buzz & vibrato), `xiao`, `erhu` (bowed silk with two hardwood/skin formants), `bell` (*bianzhong*), `pad` (cloud-sea fifth drone), and `drum` (*tanggu* war drum).
  - **Upgraded Tactile UI, Combat, Breakthrough & Hall SFX**: carved bamboo `tap`, ascending pentatonic jade `good`, muted lacquer `bad`, metallic blade `hit`, 7-note ascending pentatonic *guzheng* glissando `rise`, shimmering bronze `gong`, beating `bowl`, cavern `thunder`, refined `anvil`, `clack`, `bubble`, `sizzle`, `page`, `splash`, `coin`, `thwack`, plus `chime`, `frost`, `ember`.
  - **3 New 0.21.2 Mountain-Guarding Formation (护山大阵) SFX**: `aegis_raise`, `aegis_strike`, `aegis_break`.
  - **Layered Mountain Ambience**: seamless raised-cosine-folded loops (`rain`, `wind`, `stream`, `night_air`) with droplets/ripples mixed before overlap-folding, plus delicate valley accents (`bird`, `cricket`).

### 2. AudioServer Buses, 14-Mood Composer & Ambience (`ui/sound.gd`)
- **Bus Architecture**: Idempotently sets up `Master` peak limiter (`-0.5 dB` ceiling) plus dedicated `Music` (mountain reverb + mono-safe `4 ms` stereo spread), `Ambience` (gentle reverb + `5 ms` spread), and `SFX` (light `0.08` wet room) buses.
- **Structured *Qichengzhuanhe* (起承转合) Composer**: Replaces random walks with 2-half antecedent/consequent pentatonic phrases with bass/pad foundation, expressive lead arch, *guzheng*/*pipa* accompaniment, high bell sparkles, and *tanggu* battle drums — strictly octave-wrapped into `(0.21, 4.9)` and quantized within `0.01` semitones of `m.steps`.
- **All 14 Gameplay Moods**: `Spring`, `Summer`, `Late summer`, `Autumn`, `Winter`, `NIGHT`, `TOWN` (`Roam.here(g) and Roam.biome(g) == "town"`), `ROAM` (`Roam.walking(g)`), `REALM` (`Realm.fighting(g)`), `TRIBULATION` (`g.trib`), `BATTLE` (instant interrupt of queued peaceful music), `WEDDING`, `MOURN`, and `TITLE`.
- **Expanded `HALLS`**: Covers v0.19.0–v0.21.2 rooms (`outer`, `frost`, `kiln`, `altar`, `ancestral`, `den`, `law`, `great`) in addition to all 12 legacy entries.
- **Zero ObjectDB Leaks**: All `AudioStreamPlayer` instances are created inside `_ready()`, fixing the pre-existing `2 ObjectDB instances were leaked at exit` warning in `tests/run.gd -- only sounds`.

### 3. Tests (`tests/audio_test.gd`)
- 14,510 headless checks covering all 36 clip waveforms (peak, mean, 0 clipping, quiet tail, smooth loop seams), 25-iteration scale & pitch verification across all 14 modes, `select_mode` / `set_mood`, instant battle interrupt, idempotent `AudioServer` bus setup, mono-speaker stereo limit, and volume/mute mapping.

## For Claude

Per `docs/ROADMAP.md` (*The music 音律* & *0.21.2*), `ui/hud.gd`, `ui/main.gd`, `ui/aegis_page.gd`, and `lang/zh.tsv` were left untouched for you. Everything is ready for tiny 1–5 line hookups whenever you like:

1. **0.21.2 Aegis Formation SFX** (`ui/aegis_page.gd` / `ui/valley.gd`):
   - Call `sfx.play("aegis_raise", 1.0, -6.0)` when raising the dome, `sfx.play("aegis_strike", 1.0, -5.0)` when striking back, and `sfx.play("aegis_break", 1.0, -4.0)` when the dome shatters.
2. **Settings Audio Sliders & Ambience Toggle** (`ui/hud.gd` `show_settings()`, `ui/main.gd`, `lang/zh.tsv`):
   - `Sound` exposes live properties with setters that update `AudioServer` buses immediately:
     - `sfx.music: bool`, `sfx.effects: bool`, `sfx.ambience: bool`
     - `sfx.music_vol: float` (`0.0..1.0`, default `0.85`), `sfx.effects_vol: float` (default `0.90`), `sfx.ambience_vol: float` (default `0.75`)
     - `sfx.apply_volumes()` (also called automatically by property setters once `_ready()` has run)
   - Suggested new English strings for `lang/zh.tsv`: `Ambience on`, `Ambience off`, `Music volume`, `Effects volume`, `Ambience volume`.
   - Note: until a separate Ambience switch lands in Settings, `Ambience` bus muting is currently coupled with `effects` (`ambience and effects`) so toggling `Sounds off` still silences rain/wind cleanly as before.
   - Tip: keep float volume values out of `_sheet_sig` in `show_settings()` and set `slider.scrollable = false` so dragging a slider inside the `ScrollContainer` never rebuilds or fights scroll.
3. **One-Word Mood Override & Title Screen Fade** (`ui/main.gd`):
   - Call `sfx.set_mood(word)` with `"title"`, `"spring"`, `"summer"`, `"late_summer"`, `"autumn"`, `"winter"`, `"night"`, `"town"`, `"roam"`, `"realm"`, `"tribulation"`, `"raid"`, `"battle"`, `"wedding"`, `"death"`, or `"auto"` (`""`) to resume automatic inference.
   - In `ui/main.gd:193`, changing `if playing: sfx.listen(...)` to `sfx.listen(g, ..., running, dt, playing)` (optional 6th parameter, defaults to `true`) activates `TITLE` music on the title screen and fades valley rain/wind out cleanly on "Save and leave".
4. **Unrelated v0.21.2 Test Note** (`tests/ui_ux_test.gd`):
   - `FakeValley` in `tests/ui_ux_test.gd` needs `var paint_pillars := false` for v0.21.2's `Hud.cancel_place()` / `start_paint()`. Left untouched here to keep this PR strictly audio-only.
