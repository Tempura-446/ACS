# Map Design & World Visual Overhaul — Change Log & Handoff Notes

**Branch:** `art/sword-and-fairy-maps`
**Stacked Base:** `art/sword-and-fairy-characters` (`76bae61`)
**Scope:** Structured **背山面水** cultivation mountain generation (`sim/world.gd` math-only lines 19–190, previously 19–116) plus full *The Legend of Sword and Fairy* (仙剑奇侠传 / 青绿山水) visual and atmosphere overhaul across all three map views: Sect Valley, Region Scroll Map, and Daughter Peak Vista.

---

## Tandem Safety Summary (for Claude's Chinese Translation Work)

- **Strictly minimal `sim/` footprint:** ONLY `sim/world.gd` lines 19–190 (`generate`, `_noise`, `_blob`, `_veins`, `_scatter`) were edited inside `sim/`.
  - **Zero English prose strings touched** in `sim/world.gd` (`World.wonders` and `World.place_problem` with its 5 error strings were left completely untouched).
  - Zero other `sim/` files modified (`git diff --stat art/sword-and-fairy-characters -- sim/` lists only `sim/world.gd`).
- **Zero new untranslated user-facing English UI strings** added anywhere (the Region Map compass seal is purely geometric, and `Art.tree_sprite` / `Valley.season_weights` match existing `Data.SEASONS` keys `"Spring"`, `"Summer"`, `"Late summer"`, `"Autumn"`, `"Winter"` with safe fallbacks).
- **Zero `ui/hud.gd` edits** — zero merge conflict with HUD translation work.
- **Full save compatibility:** `World.SIZE == 96`, `World.GRASS/WATER/ROCK`, `g.terrain` `PackedByteArray`, `g.vein` `PackedFloat32Array`, and `g.floors == {}` at `new_game` remain completely unchanged. Old saves keep their terrain and automatically gain all new valley visuals, seasonal shaders, stone bridges (where narrow river fords exist), flora, buildings, Region Scroll Map, and Daughter Peak Vista.
- **Separate test script:** All map-design tests live in `tests/maps_test.gd` rather than editing `tests/run.gd`.

---

## Files Added

| File | Purpose |
| --- | --- |
| `tests/maps_test.gd` | Dedicated Godot headless test suite covering 25-seed structured mountain invariants (determinism, `g.floors` empty, center altar fit, all 4 wonders reachable, all nodes reachable, `>= 3000` reachable tiles, northern backing ridge, southern jade river, unobstructed southern gate approach, northern alpine hinterlands, raid flank reachability), 7 new atlas sprites & seasonal/bamboo `Art.tree_sprite` dispatch, `Valley.season_weights`, `Valley.find_bridges` (including flat-valley & dead-end pond-spit edge cases), `ground.gdshader` / `mist.gdshader` contracts, `Studio.paint_smooth`, `RegionMap`, and `PeakView`. |
| `tools/maps_shot.gd` | Offscreen 7-panel visual QA contact sheet generator (Spring full overview with cloud-sea lacquer rim, Autumn valley, Winter dusk with lanterns, Feng Shui dragon-vein sight, 2× Shan-Shui RegionMap scroll, 2× PeakView dusk vista, and 1.0× hall+bridge close-up). |
| `docs/superpowers/specs/2026-12-25-sword-and-fairy-map-design.md` | Approved Project 2 design specification. |
| `docs/superpowers/plans/2026-12-25-sword-and-fairy-map-design.md` | Task-by-task implementation plan. |
| `docs/changes-map-design.md` | This handoff changelog. |

---

## Files Modified

| File | What Changed |
| --- | --- |
| `sim/world.gd` | Redesigned `generate(g)`, `_veins(g, c)`, and `_scatter(g, c)` (pure deterministic math, zero English strings touched; `wonders()` and `place_problem()` untouched) to produce classic **背山面水** valleys: outer mountain bowl with southern gate opening, curved northern backing ridge pierced by two alpine passes into walkable northern hinterlands, organic central sect plateau, winding southern jade river + lotus basin with 3 walkable `GRASS` ford crossings, 2 axial dragon-vein ley lines + 7 wild veins, and biome-clustered resource groves (eastern bamboo/forest slope, northwestern crystal/boulder crags, lighter southern foothills) with an unobstructed central southern approach lane. |
| `ui/art.gd` | Appended 7 new sprites to `SPRITES` (`bamboo0`, `bamboo1`, `maple`, `pine_snow`, `oak_snow`, `bridge_deck`, `bridge_post`); added `Art.tree_sprite(seed_, grown, lush, pos, season)` (eastern bamboo grove retained in Winter as "Three Friends of Winter", Winter snow pines/oaks, Autumn crimson maples/ginkgos, Spring southern blossoms); extended `Art.node(...)` with backward-compatible optional `pos` and `season` parameters. |
| `tools/bake.gd` | Added drawing routines for `bamboo0`, `bamboo1`, `maple`, `pine_snow`, `oak_snow`, `bridge_deck` (exact diamond mask matching `fl_*`), and `bridge_post` (cinnabar bridge lantern post); polished `spring` (miniature stone garden lantern), `stele` (carved dragon-scroll cap & golden Daoist glyphs), `elder` (6 crimson-gold wish ribbons), and `shrine` (flying upturned eaves & hanging lanterns); baked flora, wonders, and bridges with softer `0.4 / 24.0` quantization. |
| `art/atlas.png` | Re-baked with the 7 new flora/bridge sprites and upgraded wonders. |
| `ui/house.gd` | Enhanced `House.roof()` with deeper sweeping upturned flying-eave corner finials (`飞檐`) and golden ridge pearl ornaments; added hanging warm red-and-gold paper lanterns flanking south-facing hall doorways in `House.outside()`. |
| `ui/studio.gd` | Passed softer quantization (`0.4 / 24.0`) for `inside(r)` and `outside(r)`; added `Studio.paint_smooth(key, px, origin, scale, fn)` for smooth 2× mipmapped rendering without 4-bit VGA dither; hardened `_develop` with instance validity guards. |
| `ui/ground.gdshader` | Removed harsh 15-level Bayer VGA posterization while preserving 1-world-unit isometric texel alignment (`px = floor(...)`); added `season_w` and `center_tile` uniforms; implemented 24-bit mineral-pigment palettes for Spring (with wildflower flecks), Summer, Autumn, and Winter (snowfields + frosted ridges), visual worn southern mountain-gate path, dual-wave jade-cerulean water with shoreline foam, sculpted mossy/frosted mountain crags, and luminous gold-jade dragon-vein Feng Shui sight. |
| `ui/mist.gdshader` | Replaced flat dark smudge rim with a two-band rolling Shan-Shui cloud-sea curling along the outer crags and dissolving smoothly outward into exact `project.godot` dark lacquer clear color `vec3(0.075, 0.06, 0.045)` (zero bright-diamond seam at `0.25×` zoom; naturally tinted by `Valley`'s `CanvasModulate`). |
| `ui/valley.gd` | Expanded `_mist` padding from `10` to `18` tiles; added `Valley.season_weights(name)` and `Valley.find_bridges(g)` (detects narrow shore-connecting `GRASS` fords spanning `WATER` without modifying `g.floors`); wired smooth seasonal shader blending and season-change tree sprite refreshes; rendered `bridge_deck` tiles, y-sorted `bridge_post` balustrades, dusk/night hall eave & bridge lantern glow pools, and lightweight `_draw_ambient()` particles (spring peach petals, autumn maple leaves, night fireflies, and rising wonder/crystal qi motes). |
| `ui/region_map.gd` | Upgraded to smooth 2× `LINEAR_WITH_MIPMAPS` (`784×860` scroll, `88×88` painted site icons) via `Studio.paint_smooth`: aged silk-parchment wash, layered blue-green **青绿山水** mountain ranges with white cloud ribbons, winding river & southern lake, antique gold/lacquer scroll frame with fret corners and geometric vermilion compass seal, swirling ink-mist clouds over unexplored sites, upturned-eave sect pavilions, and curved quadratic-Bezier brushed-cinnabar travel trails (`RegionMap.trail_points`) with glowing party lanterns. |
| `ui/peak_view.gd` | Upgraded to smooth 2× `LINEAR_WITH_MIPMAPS` (`760×392`) via `Studio.paint_smooth`: added `PeakView.sky_band(hour)`, 32-band seasonal/time-of-day sky gradients, twinkling night stars & crescent moon, 4 layered blue-green mountain ridges with mist bands and drifting live cloud ribbons, curved stone-stepped approach path, seasonal framing trees, dusk/night glowing hall lantern halos, and zero-size/empty-peak guards. |
