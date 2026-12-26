# Map Design & World Visual Overhaul — Change Log & Handoff Notes

**Branch:** `art/sword-and-fairy-maps`
**Stacked Base:** `art/sword-and-fairy-characters` (merged with `main` v0.17.0)
**Scope:** Full *The Legend of Sword and Fairy* (仙剑奇侠传 / 青绿山水) visual and atmosphere overhaul across all three map views — Sect Valley, Region Scroll Map, and Daughter Peak Vista — with **zero `sim/` edits** (respecting `AGENTS.md` ownership introduced in v0.10.0).

---

## Tandem Safety Summary (for Claude)

- **Zero `sim/` edits (`git diff origin/main -- sim/` is empty):** Per `AGENTS.md`, `sim/` is owned by Claude. The visual map overhaul works cleanly on top of `origin/main`'s `sim/world.gd` and passes all v0.17.0 simulation & formation-flag tests with `0 failed`.
- **Zero new untranslated user-facing English UI strings** added anywhere (the Region Map compass seal is purely geometric, and `Art.tree_sprite` / `Valley.season_weights` match existing `Data.SEASONS` keys `"Spring"`, `"Summer"`, `"Late summer"`, `"Autumn"`, `"Winter"` with safe fallbacks; Region Map labels preserve `Zh.of(...)`).
- **Zero `ui/hud.gd` edits** beyond the 3 string-free lines inherited from `art/sword-and-fairy-characters`.
- **Full v0.17.0 & save compatibility:** Preserves `Pictures.find` override hooks in `ui/art.gd`, `ui/studio.gd`, and `ui/region_map.gd`, `CellView`/`HallView` room interiors, v0.11 Secret Realms, v0.13 formation flags (excluded from bridge tiles), v0.14 Demonic seats/banners, and `v0.4.save` / `v0.5.save` compatibility.
- **Separate test script:** All map-visual tests live in `tests/maps_test.gd` rather than editing `tests/run.gd`.

---

## For Claude (Optional Follow-up in `sim/world.gd`)

We prototyped a structured **背山面水** mountain valley generator in `sim/world.gd` (outer mountain bowl with southern gate opening, curved northern backing ridge pierced by two alpine passes, winding southern jade river + lotus basin with 3 walkable `GRASS` fords for automatic stone bridges, and biome-clustered groves). It is preserved in commit `f1b2b1b` for reference, and was reverted from this PR to respect `AGENTS.md` `sim/` ownership and keep v0.13's `test_formation_in_a_raid` (whose 8-seed damage comparison expects open grass around raid meeting points at radius ~14–16) green. If you'd like to land the structured **背山面水** valley generator inside `sim/`, you can port `generate`/`_veins`/`_scatter` from `f1b2b1b` alongside any formation-test tuning.

---

## Files Added

| File | Purpose |
| --- | --- |
| `tests/maps_test.gd` | Dedicated Godot headless test suite (~46,500+ checks) covering 25-seed terrain invariants, legacy save loading (`v0.4.save`, `v0.5.save`), 7 new atlas sprites & seasonal/bamboo `Art.tree_sprite` dispatch, `Studio.PAD` margin & off-tree `paint_smooth` leak guard, `House.roof` pillar guard, `Valley.season_weights`, `Valley.find_bridges` (obstacle, formation-flag, flat-valley & dead-end pond-spit edge cases), `ground.gdshader` / `mist.gdshader` contracts, null-`Studio.me` safe `RegionMap` / `PeakView` draws, and `PeakView` open-air lantern guard. |
| `tools/maps_shot.gd` | Offscreen 7-panel visual QA contact sheet generator (Spring full overview with authentic unmodulated clear-color cloud-sea fade, Autumn valley, Winter dusk with lanterns, Feng Shui dragon-vein sight, 2× Shan-Shui RegionMap scroll, 2× PeakView dusk vista with 5 disciples / 3 buildings, and 1.0× hall+bridge close-up). |
| `docs/superpowers/specs/2026-12-25-sword-and-fairy-map-design.md` | Approved Project 2 design specification. |
| `docs/superpowers/plans/2026-12-25-sword-and-fairy-map-design.md` | Task-by-task implementation plan. |
| `docs/changes-map-design.md` | This handoff changelog. |

---

## Files Modified

| File | What Changed |
| --- | --- |
| `ui/art.gd` | Appended 7 new sprites to `SPRITES` (`bamboo0`, `bamboo1`, `maple`, `pine_snow`, `oak_snow`, `bridge_deck`, `bridge_post`); added `Art.tree_sprite(seed_, grown, lush, pos, season)` (eastern bamboo grove retained in Winter as "Three Friends of Winter", Winter snow pines/oaks, Autumn crimson maples/ginkgos, Spring southern blossoms); extended `Art.node(...)` with backward-compatible optional `pos` and `season` parameters while preserving `Pictures.find` overrides. |
| `tools/bake.gd` | Added drawing routines for `bamboo0`, `bamboo1`, `maple`, `pine_snow`, `oak_snow`, `bridge_deck` (seamless dressed-stone diamond mask matching `fl_*` with no interior runner stripes across multi-tile bridges), and `bridge_post` (cinnabar bridge lantern post); polished `spring` (miniature stone garden lantern), `stele` (carved dragon-scroll cap & golden Daoist glyphs), `elder` (6 crimson-gold wish ribbons), and `shrine` (flying upturned eaves & hanging lanterns); baked flora, wonders, and bridges with softer `0.4 / 24.0` quantization. |
| `art/atlas.png` | Re-baked with the 7 new flora/bridge sprites, clean wall caps, and upgraded wonders. |
| `ui/house.gd` | Enhanced `House.roof()` with deeper sweeping upturned flying-eave corner finials (`飞檐`, guarded to `w >= 24.0` so `12×12` rampart wall pillars stay clean) and golden ridge pearl ornaments; added hanging warm red-and-gold paper lanterns flanking south-facing hall doorways in `House.outside()`. |
| `ui/studio.gd` | Expanded horizontal `PAD.x` to `24` (`PAD = Vector2(24, 116)`) so upturned flying-eave finials are never clipped; passed softer quantization (`0.4 / 24.0`) for `inside(r)` and `outside(r)`; added `Studio.paint_smooth(key, px, origin, scale, fn)` for smooth 2× mipmapped rendering without 4-bit VGA dither; added `_exit_tree()` `me` cleanup and off-tree no-leak guard returning an empty texture when `Studio` is not in the scene tree. |
| `ui/ground.gdshader` | Removed harsh 15-level Bayer VGA posterization while preserving 1-world-unit isometric texel alignment (`px = floor(...)`) and Android `mediump`-safe `mod(p, 256.0)` speck hashing; added `season_w` and `center_tile` uniforms; implemented 24-bit mineral-pigment palettes for Spring (with wildflower flecks), Summer, Autumn, and Winter (snowfields + frosted ridges), visual worn southern mountain-gate path, dual-wave jade-cerulean water with shoreline foam, sculpted mossy/frosted mountain crags, and luminous gold-jade dragon-vein Feng Shui sight. |
| `ui/mist.gdshader` | Replaced flat dark smudge rim with a rolling Shan-Shui cloud-sea whose inner opaque band (`0.55..0.67`) covers the straight ground polygon boundary before `0.727` and whose outer edge (`0.76..0.94`) fades alpha smoothly to `0.0` so `CanvasModulate` never introduces a tinted-box seam against the unmodulated `#130f0b` clear color at any time of day. |
| `ui/valley.gd` | Expanded `_mist` padding from `10` to `18` tiles; added `Valley.season_weights(name)` and `Valley.find_bridges(g)` (detects narrow shore-connecting `GRASS` fords spanning `WATER` while excluding walls, rooms, wonders, decor, nodes, and `g.post`, without modifying `g.floors`); wired normalized smooth seasonal shader blending and season-change tree sprite refreshes; rendered `bridge_deck` tiles, y-sorted `bridge_post` balustrades, dusk/night hall eave & bridge lantern glow pools + additive night fireflies in `_draw_glow()`, and lightweight `_draw_ambient()` particles (spring peach petals, autumn maple leaves, and rising wonder/crystal qi motes). |
| `ui/region_map.gd` | Upgraded to smooth 2× `LINEAR_WITH_MIPMAPS` (`784×860` scroll, `88×88` painted site icons) via `Studio.paint_smooth` with static value-capturing paint helpers and `is_instance_valid(Studio.me)` guards: aged silk-parchment wash, layered blue-green **青绿山水** mountain ranges with white cloud ribbons, winding river & southern lake, antique gold/lacquer scroll frame with fret corners and geometric vermilion compass seal, swirling ink-mist clouds over unexplored sites, upturned-eave sect pavilions, and curved quadratic-Bezier brushed-cinnabar travel trails (`RegionMap.trail_points`) with glowing party lanterns. |
| `ui/peak_view.gd` | Upgraded to smooth 2× `LINEAR_WITH_MIPMAPS` (`760×392`) via `Studio.paint_smooth` with static value-capturing `_land` helper and `is_instance_valid(Studio.me)` guards: added `PeakView.sky_band(hour)`, 32-band seasonal/time-of-day sky gradients, twinkling night stars & crescent moon, 4 layered blue-green mountain ridges with mist bands and drifting live cloud ribbons, curved stone-stepped approach path, seasonal framing trees (dimmed at night), night dimming veil before glowing dusk/night hall lantern halos (guarded to enclosed non-`OPEN_AIR` non-tower halls), and zero-size/empty-peak guards. |
