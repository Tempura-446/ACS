# Cloudroot Implementation Plan

**Goal:** the first playable version in the spec. **Spec:** `../specs/2026-12-25-cloudroot-design.md`
**Architecture:** `sim/` is a pure deterministic simulation over one plain Dictionary (no nodes; seeded RNG stored in
state; saved with `store_var`). `ui/` draws it and calls sim functions. Godot 4.8, Compatibility renderer.
**Execution:** inline.

## Review focus (each has a test)
- corrupt or old save must not crash the game or destroy the old data
- app killed mid-tribulation or mid-event resumes in the same place
- every disciple dead or gone ends the game instead of hanging
- a room cannot be placed where disciples can never reach
- no NaN / negative stock after long play on many seeds

## Tasks
- [ ] 1 `rng`, `data`, `world`: seeded map; centre always buildable; all nodes reachable
- [ ] 2 `fengshui`: `roomScore(g, room) -> {score, reasons}`; reasons sum to score
- [ ] 3 `disciple`, `cultivation`: creation, moods, qi rate, itemised breakthrough odds, scars
- [ ] 4 `ai`, `combat`: needs, priorities, jobs, raids, towers
- [ ] 5 `events`, `tribulation`, `objectives`, `save`, `game.step`
- [ ] 6 bot playthrough on several seeds reaches Golden Core; tune balance
- [ ] 7 `ui`: renderer, touch input, HUD, sheets, audio; checked by driving it on an emulated phone
- [ ] 8 Android export preset, icon, installable signed APK, CI that tests and builds it
