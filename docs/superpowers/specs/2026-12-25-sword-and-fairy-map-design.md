# Cloudroot: Sword & Fairy Map Design & World Visual Overhaul — Design

**Date:** 2026-12-25
**Scope:** Project 2 of the visual/audio/map overhaul (following Project 1: Character Art).
**Target Aesthetic:** *The Legend of Sword and Fairy* (仙剑奇侠传) — classic Chinese Shan-Shui (青绿山水) mineral-pigment landscapes, atmospheric mountain cloud-seas, seasonal xianxia groves, upturned-eave pavilions lit by dusk lanterns, and deliberate **背山面水** ("mountain at the back, water at the front") cultivation-sect geography.

---

## Intent & Why

Cloudroot currently renders its three map views with minimal flat geometry and a harsh 4-bit VGA dither:
- **Sect Valley** ([`sim/world.gd`](file:///home/antigravity/Tempura-446/ACS/sim/world.gd), [`ui/ground.gdshader`](file:///home/antigravity/Tempura-446/ACS/ui/ground.gdshader), [`ui/mist.gdshader`](file:///home/antigravity/Tempura-446/ACS/ui/mist.gdshader), [`ui/valley.gd`](file:///home/antigravity/Tempura-446/ACS/ui/valley.gd)): a flat 96×96 noise field of random rock blobs and ponds with uniformly scattered trees, no seasonal ground shifts (winter only tints the screen slightly blue), a dark smudge rim fog, and 15-level Bayer-dithered ground.
- **Region Map** ([`ui/region_map.gd`](file:///home/antigravity/Tempura-446/ACS/ui/region_map.gd)): a 392×430 pixelized canvas of flat green ovals, a polyline blue river, and tiny triangle peaks/trees.
- **Daughter Peak View** ([`ui/peak_view.gd`](file:///home/antigravity/Tempura-446/ACS/ui/peak_view.gd)): a 380×196 flat polygon mountain silhouette.

Because Project 1 elevated Cloudroot's characters to painterly guofeng *Sword & Fairy* quality, upgrading both **how the valley is geographically composed** and **how all three map views look and breathe** makes the world match its characters and turns building a cultivation sect into a genuinely scenic experience.

---

## Goals, Non-Goals, and Anti-Goals

### Goals
1. **Structured Cultivation Mountain Generation (`sim/world.gd` lines 19–130 only)**:
   - Redesign `World.generate`, `_veins`, and `_scatter` so every newly founded valley follows classic xianxia **背山面水** geography while preserving `World.GRASS/WATER/ROCK`, `SIZE = 96`, `g.floors` empty at start, deterministic seed output, and all `test_world()` invariants:
     - **Northern Backing Mountain Ridge**: a dramatic, natural crescent of crags (`World.ROCK`) along the northern rim and upper flanks, with an accessible backing crag ridge within Feng Shui reach just north of the central plateau (`y ≈ c - 10..-13`) so early halls easily earn *"Mountain at its back (north) +10"*.
     - **Open Central Sect Plateau**: a generous, softly organic central terrace (`radius ≈ 13–15` tiles around `World.center(g)`) clear for immediate sect founding and courtyard symmetry, without pre-populating `g.floors`.
     - **Winding Southern Jade River with Walkable Ford/Bridge Crossings**: a scenic curving river (`World.WATER`, 3–5 tiles wide) meandering east-to-west across the southern foothills (`y ≈ c + 10..15`, placing water naturally south of central halls for *"Water at its front (south) +10"*), spanned by **2–3 clean walkable `World.GRASS` ford/bridge crossings** (a central 3-tile-wide southern mountain-gate crossing plus 1–2 flanking side fords) so disciples, caravans, and raiders cross smoothly without pathfinding bottlenecks.
     - **Distinct Scenic Biomes & Resource Groves (Seed-Deterministic)**: replace uniform random scatter with intentional mountain zones:
       - **Eastern Bamboo & Spirit Grove** (clustered dense trees & bamboo groves east of the plateau),
       - **Northwestern Crystal & Pine Crags** (rock ledges rich in spirit crystals and boulders near the northern ridge),
       - **Southern Foothill Meadow & Lotus Basin** (softer riverbanks, blossom groves, open approach south of the river),
       - Guaranteeing at least `90` trees, `45` boulders, `18` crystals, `> 3,500` reachable tiles, and 100% node/wonder reachability across every seed.
     - **Harmonious Ley Lines (`_veins`)**: anchor ley lines so veins flow down from the northern mountain spine through the central plateau toward the southern jade river (creating natural high-Feng-Shui dragon-vein seats along the mountain axis).
2. **Painterly *Sword & Fairy* Valley Terrain, Water, Bridges & Cloud-Sea Mist (`ui/ground.gdshader`, `ui/mist.gdshader`, `ui/valley.gd`)**:
   - **Drop the harsh 4-bit VGA dither** in `ui/ground.gdshader` in favor of smooth mineral-pigment brushwork & fine ink-wash contour lines:
     - **True Seasonal Ground Shifts** (driven by a smooth uniform `season_t` / `season_vec` from `Cultivation.season(g)[0]`):
       - *Spring*: fresh emerald-jade turf with delicate pale blossom/wildflower speckles.
       - *Summer / Late summer*: deep lush celadon-moss & warm sun-dappled gold.
       - *Autumn*: warm golden-ochre & russet-maple earth tones.
       - *Winter*: soft snow-blanketed meadows with frosted slate crags and icy-blue shallow river edges.
     - **Richer Water & Crags**: multi-layered animated jade-azure river/pond water with shallow turquoise sandbars, shoreline foam ripples, subtle specular shimmer, and sculpted ink-outlined mountain crags with mossy upper ledges and stepped cliff shadows.
     - **Natural Southern Mountain Path & Stone Bridge Spans**: visually render a worn warm-flagstone mountain-gate trail leading south from the central plateau across the central river ford (purely visual — does not touch `g.floors` or walkability!), and automatically draw **isometric arched stone/timber bridge crossings** over any `World.GRASS` ford tiles flanked by `World.WATER`!
     - **Upgraded Feng Shui Sight**: flowing luminous gold-and-jade dragon-vein currents pulsing gracefully over the dimmed ink-wash valley.
   - **Rolling Cloud-Sea Mountain Mist (`ui/mist.gdshader`)**: replace the dark brown smudge rim with layered drifting pale ink-wash cloud-sea banks curling along the valley borders and peaks (tinting subtly with sky/dusk/night/tribulation).
   - **Live Ambient Valley Atmosphere (`ui/valley.gd`)**: add lightweight, zero-allocation screen/world ambient particles that react to season, hour, and location:
     - Spring drifting peach/plum petals,
     - Autumn falling amber/crimson leaves,
     - Nighttime warm glowing fireflies drifting near water & lush spirit grass,
     - Subtle rising turquoise/gold qi motes over spirit veins, wonders, and crystal clusters.
3. **Richer Xianxia Flora, Seasonal Foliage, Landmarks & Lantern-Lit Architecture (`ui/art.gd`, `ui/house.gd`, `tools/bake.gd`, `art/atlas.png`, `ui/valley.gd`)**:
   - **New & Upgraded Flora in `art/atlas.png`** (softer `levels=24.0, dither=0.35` character/scenery cohesion):
     - Add **emerald bamboo cluster** sprites (`bamboo0`, `bamboo1`) for the eastern valley biome, **snow-dusted pine/oak** winter variants (`pine_snow`, `oak_snow`), and **crimson maple** (`maple`) autumn trees — with `Art.node(...)` selecting biome + season sprites deterministically from position & current season!
     - Upgrade existing pines (gnarled ink-wash mountain pines), peach blossoms, mossy scholar rocks, glowing spirit crystals, lotus-pad water basins, and the 4 valley wonders (`spring` steaming jade hot spring with stone lantern, `stele` carved dragon-head Daoist monolith, `elder` grand crimson-ribbon wish tree, `shrine` upturned-eave mountain spirit pavilion).
   - **Upgraded Xianxia Architecture (`ui/house.gd`, `ui/studio.gd`, `ui/valley.gd`)**:
     - Soften building quantization slightly (`levels=24.0, dither=0.35` in `Studio.inside`/`outside`) for cleaner roof ridges and timber grain.
     - Enhance roofs with deeper curved upturned flying eaves (`飞檐`), gold ridge finials, subtle ridge cloud ornament, and carved stone terrace plinth steps.
     - Hang **warm glowing paper lanterns** beneath south-facing eaves that softly illuminate in `valley.gd`'s `_draw_glow()` at dusk & night!
4. **Painted Chinese Shan-Shui Region Scroll Map (`ui/region_map.gd`)**:
   - Bypass `pixel.gd`'s 4-bit VGA crush on the Region Map and render at crisp **2× logical resolution (`784×860`)** with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (cached cleanly in `Studio` or a local `ImageTexture` per seed):
     - Warm aged silk-scroll / mineral-pigment **青绿山水** (blue-green Shan-Shui) palette: misty celadon-and-ochre valley floor, layered ink-wash mountain ranges with mineral-malachite peaks and white cloud ribbons wrapping the bases, an ink-bordered winding river & mountain lake, subtle antique scroll border & compass seal in the corner.
     - Unexplored sites veiled in soft swirling ink-clouds (instead of harsh dark blobs); known sites drawn with crisp, high-detail painted icons (multi-tiered sect pagodas, glowing secret-realm rifts, ancient stone ruins, misty spirit vales, lantern-lit villages, cave lairs).
     - Brushed cinnabar-and-gold dotted travel arcs with glowing traveling party lantern markers and refined sect-colored silk banners + crisp seal badges.
5. **Painterly Daughter Peak Vista (`ui/peak_view.gd`)**:
   - Upgrade from `pixel.gd` nearest-neighbor polygons to a smooth **2× painterly vignette (`760×392`)** with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`:
     - Seasonal sky gradients (spring jade dawn, summer azure, autumn amber-gold, winter pale-silver) plus smooth twilight stars & crescent moon at night.
     - Multi-layered blue-green ink-wash distant mountain silhouettes with drifting translucent cloud bands.
     - Seasonal foliage framing the daughter-house clearing, stone-stepped path, glowing hall lanterns at night, and softer smoke wisps.
6. **Tandem Safety with Claude's Chinese Translation**:
   - **Zero English prose strings modified or added** anywhere!
   - The **only** `sim/` edit is inside `sim/world.gd` lines 19–130 (`generate`, `_veins`, `_scatter`, `wonders`, plus helper math) — **0 English strings exist in lines 1–182** of `sim/world.gd` (all 5 error strings sit below line 185 in `place_problem` and will not be touched).
   - Dedicated stacked branch `art/sword-and-fairy-maps` (branched cleanly from `art/sword-and-fairy-characters` so `art/atlas.png`, `ui/art.gd`, `ui/valley.gd`, and `tools/bake.gd` never conflict across our two art branches), with a dedicated handoff log `docs/changes-map-design.md`.

### Non-Goals
- Redesigning HUD menus, buttons, typography, or audio (later passes).
- Adding new gameplay mechanics, room types, terrain enums, or save-schema fields (`World.GRASS/WATER/ROCK` and `g.terrain` `PackedByteArray` remain 100% unchanged).
- Modifying `sim/region.gd` site coordinates or travel math (`Region.HOME`, `Region.SPOTS`, `Region.PLACES` stay untouched).
- Using external AI image generation (`generate_image`) for maps (keeping image-gen quota reserved for the remaining 50 character portraits at 6:28 PM PST — all map art here is crafted cleanly in Godot shaders, high-res procedural ink-wash painting, and baked sprites).

### Anti-Goals
- **Breaking existing saves or `tests/run.gd`**: Old saves keep their saved `g.terrain` and still gain 100% of the new valley visuals, seasonal shaders, bridges (where fords exist), flora, buildings, region scroll, and peak vista. New games pass every `test_world()` and `bot 1` check with zero failures.
- **Unbuildable or cramped central valleys**: Northern ridge and southern river must NEVER crowd the central `radius ≈ 13` founding plateau or isolate resource nodes/wonders/raid edges.
- **Mobile GPU/CPU lag on Android**: Keep shaders lightweight (no heavy multi-tap blur loops in `ground.gdshader` or `mist.gdshader`), cache Region Map & Peak View textures per `(seed, season)`, and cap ambient particles cleanly (~40–60 lightweight vector draws per frame).
- **Pre-populating `g.floors`**: Never write into `g.floors` during `World.generate()` (would break `test_free_building` at `tests/run.gd:261`).

---

## Constraints

- **Engine & Target**: Godot 4.8-stable (typed GDScript + GLSL CanvasItem shaders), Android 7.0+ 64-bit APK.
- **Save & Rule Invariants**:
  - `World.SIZE == 96`, `World.GRASS == 0`, `World.WATER == 1`, `World.ROCK == 2`.
  - `g.terrain` stays a `96×96` `PackedByteArray`; `g.vein` stays a `96×96` `PackedFloat32Array`; `g.floors` stays `{}` on `new_game`.
  - `World.generate(g)` must be 100% deterministic from `g.rng` (same seed → identical `g.terrain`, `g.vein`, `g.nodes`).
  - `World.place_problem(g, "altar", c.x - 2, c.y - 2) == ""` and all `g.nodes` & `g.wonders` must be `World.reachable(g, x, y)`.
  - Total reachable tiles must exceed `1300` (targeting `3,800–5,200` reachable tiles across seeds).
  - Raid edge spawns (`sim/combat.gd:541-595`) look for reachable tiles around the valley perimeter / radius `< 19` from center — the northern ridge must leave broad east/west/south approaches and reachable perimeter pockets so raids always have clean paths.
- **Atlas Layout Compatibility**: `ui/art.gd` indexes `art/atlas.png` via `Art.cells()` (`COLS = 10`, `CELL = (96, 128)`, `FOOT = (48, 112)`). Appending new flora/bridge sprites to `Art.SPRITES` keeps every existing sprite name intact.
- **Zero English String Edits**: Do not modify any user-facing text strings in `sim/world.gd` (lines 183+) or any UI page.

---

## Approaches Considered

1. **Approach 1 — Full *Sword & Fairy* Visual & Atmosphere Overhaul Across All 3 Maps (100% `ui/` + `art/`, Zero `sim/` Touch)**
   - Upgrades shaders, seasonal ground, cloud-sea mist, ambient particles, flora, buildings, Region Map scroll, and Daughter Peak vista without touching `sim/world.gd`.
   - *Tradeoffs*: Zero `sim/` diff, works immediately on existing saves, but new valleys remain uniform random noise blobs.
2. **Approach 2 — Approach 1 + Structured Cultivation Mountain Generation (`sim/world.gd` + `ui/` + `art/`) *(Chosen)***
   - Combines the full *Sword & Fairy* visual/atmosphere overhaul across all 3 maps with a redesigned **背山面水** valley generator (northern mountain ridge, central plateau, winding southern jade river with walkable ford bridges, scenic biomes, and axial dragon-vein ley lines).
   - *Tradeoffs*: Fixes both map *design* and map *art*; touches `sim/world.gd` lines 19–130 (zero English strings, low merge risk with Claude); existing saves keep their saved terrain while still gaining all visual upgrades.
3. **Approach 3 — Playable Valley Only (Skip Region & Peak Maps)**
   - Focuses exclusively on the valley map.
   - *Tradeoffs*: Smaller scope, but leaves a jarring visual mismatch on the World/Region map and Daughter Peak screens.

The owner selected **Approach 2**.

---

## Detailed Design

#### 1. Structured Cultivation Mountain Generator (`sim/world.gd` lines 19–130)

Rewrite `World.generate(g)`, `_veins(g, c)`, and `_scatter(g, c)` (pure math, deterministic via `Rng`, zero new fields, zero string edits):

- **Topography Composition (`generate`)**:
  - **Outer Mountain Ring**: organic jagged crag perimeter (`edge < 4..6` modulated by simplex noise) framing the valley inside a mountain bowl, with a wide southern mountain-gate valley opening (`x ≈ c ± 8`, `y > c + 24`) so the valley feels nestled inside peaks yet open to travelers and raiders.
  - **Northern Backing Ridge Band (背山) + Alpine Hinterlands** *(designer's call)*: a sculpted curved rocky ridge band (`~5–8` tiles thick across `y ≈ c - 12..c - 18`, undulating with simplex noise and featuring a guaranteed central backing crag outcrop around `(c + side * Rng.i(g, 1, 5), c - 12.5)` so early central halls immediately earn *"Mountain at its back (north) +10"*), flanked by **two walkable mountain passes** (around `x ≈ c - 17` and `x ≈ c + 17`, ~4–5 tiles wide) opening into walkable **northern alpine glades, crystal ledges, and flank rock-pools** behind the ridge. This preserves all 4 quadrants at radius `12..28` so `World.wonders()` stays untouched, keeps `Combat._across()` northern raid flanks navigable, and yields `~4,000–5,500` reachable tiles across seeds.
  - **Central Sect Plateau**: organic flat emerald terrace around `(c, c)` (elliptical radius `~13.5` east-west × `11.5` north-south, gently noise-warped) guaranteed `World.GRASS`, ensuring `c - 2 .. c + 2` and surrounding courtyard space are always buildable.
  - **Winding Southern Jade River (面水) + Walkable Ford Crossings**:
    - Carve a gracefully meandering river flowing east-to-west across the valley at `y_river(x) = c + 12.5 + sin((x - c) * 0.085 + phase) * 3.8 + noise(x) * 2.5` (half-width `1.6..2.4` tiles, widening slightly into a scenic southern **Lotus Basin** pond near `(c + Rng.i(g, -6, 6), y_river)`).
    - Guarantee `World.WATER` does not encroach north of `y = c + 8` near center (preventing *"Water at its back"* penalties on the central plateau) and sits within Feng Shui front-water range south of central halls (`y ≈ c + 10..13`).
    - Carve **3 clean walkable `World.GRASS` ford/bridge spans** straight across the river:
      1. **Central Gate Ford**: 3 tiles wide (`x ∈ [c - 1, c + 1]`) directly south of the central plateau — the grand sect approach!
      2. **East & West Side Fords**: 2 tiles wide each at `x ≈ c - 20 ± 3` and `x ≈ c + 20 ± 3` (clamped inside reachable land) so disciples gathering resources and raiders flanking from south/east/west never bottleneck.
    - Optionally place 1–2 small quiet alpine rock-pools in the outer northern flanks (`|x - c| > 24`, `y < c - 20`), never behind the central plateau.
- **Axial Dragon-Vein Ley Lines (`_veins`)**:
  - Trace 9 ley-line filaments: 2 primary "dragon veins" descending from the northern backing ridge through the central plateau toward the southern river (rewarding classic central-axis hall layouts), plus 7 wild branching veins sweeping through the outer groves and crags so exploring and expanding across the 96×96 valley always uncovers rich Feng Shui pockets.
- **Scenic Biome Resource Scattering (`_scatter`)**:
  - Keep `g.nodes` schema identical (`{"id", "kind", "x", "y", "regrow"}` with kinds `"tree"`, `"boulder"`, `"crystal"`) and keep a clean `radius < 6` central clearing AND keep the 3-tile central southern approach path (`|x - c| <= 1`, `y ∈ [c + 2, c + 24]`) clear of trees/boulders so the mountain-gate vista stays stately and unobstructed!
  - Cluster resources organically by mountain zone:
    - **Eastern Bamboo & Forest Slope** (`x > c + 8`, `y > c - 14`): dense organic tree clusters (grove noise + soft clearings).
    - **Northwestern Crystal & Pine Crags** (`x < c + 4`, `y < c - 4` and rock-adjacent ledges, including the northern alpine glade behind the western pass): higher concentration of `crystal` and `boulder` outcrops framed by mountain pines.
    - **Southern Foothills** (`y > y_river + 2`): lighter scenic groves, blossoms, and meadow clearings.
  - Retain the guaranteed minimums (`tree >= 90`, `boulder >= 45`, `crystal >= 18`) and strict `World.reachable(g, x, y)` checks.

### 2. Painterly Terrain, Seasonal Ground, Bridges & Cloud-Sea Mist (`ui/ground.gdshader`, `ui/mist.gdshader`, `ui/valley.gd`)

- **`ui/ground.gdshader` — Resolution-Matched 24-Bit Mineral-Pigment Ground** *(designer's call)*:
  - **Keep the 1-world-unit isometric texel grid (`px = floor(...)`)** so terrain stays seamlessly resolution-locked to all 1× pixel-art paving tiles, stone bridges, trees, pavilions, and valley disciples (zero mixed-resolution blur or sub-pixel shimmer at 1.1×–3.0× zoom), while **completely removing the harsh 15-level Bayer VGA color posterization** (line 67) in favor of full 24-bit mineral-pigment gradients, subtle paper/grass grain, and crisp ink-wash contour transitions!
  - Add uniforms updated from `ui/valley.gd`:
    - `vec4 season_w = vec4(1.0, 0.0, 0.0, 0.0)` — weights for `(spring, summer, autumn, winter)` driven cleanly from `Cultivation.season(g)[0]` (blended smoothly with `move_toward` so seasonal transitions glide instead of snapping!).
    - `vec2 center_tile = vec2(48.0, 48.0)` — used to draw a subtle, worn warm-stone **southern mountain-gate dirt/flagstone path** leading from the central clearing down through the central river ford (strictly on `GRASS` tiles, smoothly blended so player-laid `g.floors` sit cleanly over it).
  - **Seasonal ground palettes**:
    - *Spring*: fresh emerald-jade grass with warm celadon patches and tiny pale-pink/ivory wildflower flecks.
    - *Summer / Late summer*: deep rich mountain green with sun-dappled moss and warm golden-sage glades.
    - *Autumn*: warm russet-gold, amber-ochre, and dried pine-needle earth tones.
    - *Winter*: soft sunlit snowfields (`#dce4ea`–`#c5d2dc`) with frost-rimmed grass peeking along slopes and crisp ice-blue water edges.
  - **Upgraded Water**: layered teal-jade shallows near shores (`smoothstep`), deeper ink-cerulean channel center, gentle dual-wave animated ripple highlights, soft white shoreline foam, and faint warm sky reflection.
  - **Upgraded Crag Cliffs**: stepped mountain-rock strata with warm mineral-ochre lit crowns, cool ink-slate cliff faces, subtle ink-brush crevice strokes, and mossy/snowy upper rims depending on season.
  - **Upgraded Feng Shui Sight (`sight > 0.0`)**: shifts valley into an atmospheric blue-ink Shan-Shui wash while dragon-vein ley lines pulse as flowing luminous gold-and-jade calligraphy currents!
- **Automatic Stone/Timber Bridge Crossings (`ui/valley.gd`, `ui/art.gd`, `tools/bake.gd`)**:
  - In `Valley._grounds()`, scan for `World.GRASS` tiles that sit in a narrow ford across water (e.g., `at(x-1,y)==WATER` or `at(x-2,y)==WATER` AND `at(x+1,y)==WATER` or `at(x+2,y)==WATER`, or north/south equivalent, and not covered by a room/wall).
  - Render warm dressed-stone bridge decking (`bridge_deck` baked in `art/atlas.png`) on those ford tiles in `_draw_tiles()` and subtle stone-and-cinnabar bridge parapet posts (`bridge_post`) along the water-facing edges of the crossing (`actors` y-sorted layer) so disciples literally walk *across* scenic mountain bridges over the jade river!
- **`ui/mist.gdshader` — Rolling Cloud-Sea Rim Dissolving into Dark Lacquer Void** *(designer's call)*:
  - Expand `_mist` padding in `ui/valley.gd` from `10` to `18` tiles past the 96×96 valley so zoomed-out framing feels generous.
  - Replace the flat dark brown smudge rim with a **two-band cloud-sea silhouette**: luminous rolling pale ink-wash mountain clouds (`vec3(0.84, 0.89, 0.86)`) swirling along the inner valley border, then softly dissolving outward into the exact `project.godot` warm-ink lacquer void (`vec3(0.075, 0.06, 0.045)`) before the mesh edge so there is NEVER a hard bright-diamond cutoff when panning or zooming out to `0.25×`!
  - Let `Valley`'s existing `CanvasModulate` (`tint.color = sky()`) tint the clouds naturally with dawn, dusk, night, rain, winter, and tribulation without adding a redundant shader uniform (preventing double-tinting).
- **Live Ambient Valley Atmosphere (`ui/valley.gd`)**:
  - Add a lightweight `_draw_ambient()` pass (world/screen-space, ~45 particles max, zero per-frame allocations) reacting to season & hour:
    - *Spring*: gently fluttering pale peach/plum petals drifting diagonally on the breeze.
    - *Autumn*: drifting golden ginkgo & crimson maple leaves.
    - *Night (`night() > 0.25`, non-Winter)*: warm golden fireflies lazily bobbing around water banks and lush spirit grass.
    - *Qi Wisps*: delicate rising pale-jade/gold spirit motes above valley wonders (`g.wonders`) and crystal nodes near the camera.

### 3. Richer Xianxia Flora, Seasonal Trees, Wonders & Lantern-Lit Buildings (`ui/art.gd`, `ui/house.gd`, `ui/studio.gd`, `tools/bake.gd`, `art/atlas.png`)

- **New & Upgraded Atlas Sprites (`ui/art.gd`, `tools/bake.gd`, `art/atlas.png`)**:
  - Append 7 new sprites to `Art.SPRITES` (leaving all existing indices intact and baking flora/wonders with softer `dither = 0.4, levels = 24.0` for painterly harmony with our new terrain and characters):
    - `"bamboo0"`, `"bamboo1"` — tall swaying emerald bamboo stalk clusters with layered ink-wash leaves (featured prominently in the eastern valley biome!).
    - `"maple"` — vivid crimson-vermilion autumn maple tree.
    - `"pine_snow"`, `"oak_snow"` — snow-laden winter mountain pine & frost-crowned oak.
    - `"bridge_deck"` — dressed warm-stone bridge decking diamond with subtle carved edges.
    - `"bridge_post"` — small stone-and-cinnabar bridge parapet lantern post for bridge sides.
  - Upgrade existing flora & wonders in `tools/bake.gd`:
    - More expressive gnarled cliffside pines (`pine0`–`pine2`), richer blossom trees (`pale`, `blossom`), mossy layered boulders (`boulder0`–`boulder1`), luminous faceted spirit crystals (`crystal`), and grander, more ornate wonders (`spring` jade hot-spring grotto with stone lantern & mist, `stele` dragon-carved monolith with golden seal inscription, `elder` sprawling crimson-talisman wish tree, `shrine` upturned-eave vermilion mountain pavilion).
  - **Biome & Season-Aware `Art.node(ci, kind, seed_, grown, lush, pos := Vector2i.ZERO, season := "Spring")`** *(backward-compatible default args so existing callers never break!)*:
    - In Winter (`season == "Winter"`): pines/oaks swap cleanly to `pine_snow`/`oak_snow` (bamboo stays frost-green emerald for iconic Chinese "Three Friends of Winter" 松竹梅!).
    - In Autumn (`season == "Autumn"`): deciduous trees shift naturally to `autumn` golden ginkgo and `maple` crimson maple!
    - In the eastern valley biome (`pos.x > 54` and `pos.y > 32`): ~45% of trees render as lush `bamboo0`/`bamboo1` groves!
    - In `valley.gd`, track `_season_sig` so tree sprites refresh smoothly when the season turns.
- **Upgraded Xianxia Pavilions & Night Lanterns (`ui/house.gd`, `ui/studio.gd`, `ui/valley.gd`)**:
  - Pass softer quantization (`dither = 0.4, levels = 24.0`) for `Studio.inside` and `Studio.outside` so tiled roofs, timber beams, and interior furnishings look crisp and painterly.
  - Enhance `House.roof()` with slightly sweeping upturned flying eaves (`飞檐`), gold ridge ornaments, richer tile highlights, and warm hanging paper lanterns beneath the south-facing eaves of completed enclosed halls.
  - Enhance `Valley._draw_glow()` so completed halls cast a warm amber lantern pool under their south door/eaves at dusk & night (complementing the existing soft window glow).

### 4. Painted Chinese Shan-Shui Region Scroll Map (`ui/region_map.gd`)

- **Drop `pixel.gd` VGA crush on the Region Map**: render the base landscape onto a crisp **2× offscreen SubViewport (`784×860`, no 4-bit dither)** cached once per `g.seed`, displayed with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (scaled smoothly to the control's `392×430` logical coordinates).
- **青绿山水 (Blue-Green Shan-Shui) Scroll Painting**:
  - Aged warm silk-parchment ground wash (`#d8cca8` blended with subtle celadon `#9db488` and ochre-mist ink washes — evoking classic *A Thousand Li of Rivers and Mountains* / *Sword & Fairy* world scrolls!).
  - Multi-layered distant & foreground mountain ranges with mineral-malachite & azurite shaded slopes, ink-brush contour ridges, and drifting white cloud ribbons wrapping the mountain feet.
  - Winding ink-rimmed jade-cerulean river widening into a southern lake/estuary with tiny painted ripples.
  - Subtle dark-lacquer & antique-gold scroll border with traditional cloud corners and a tiny vermilion compass seal in the corner (no English labels needed!).
- **High-Craft Site Medallions, Fog Clouds & Travel Trails**:
  - Render site icons cleanly at 2× without VGA dither (`_paint_site` upgraded with richer silhouettes: golden double-tiered mountain gate for Home, elemental sect pagodas for Seats, misty swirling cloud-banks for unknown sites, carved glowing portals for Secret Rifts, lantern villages, ancient broken arches for Ruins, rocky cavern mouths for Lairs, lotus valleys, crystal veins, mountain shrines).
  - Draw gently curving quadratic-Bezier brushed-cinnabar travel trails (instead of straight rigid dashes) with glowing gold-and-cinnabar party lantern markers and crisp sect banners.

### 5. Painterly Daughter Peak Vista (`ui/peak_view.gd`)

- **Drop `pixel.gd` VGA crush on Peak View**: render the backdrop onto a crisp **2× offscreen texture (`760×392`)** cached per `(s.id, season, sky_band)` with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
- **Lush *Sword & Fairy* Mountain Vista**:
  - Smooth seasonal sky gradients (spring warm celadon-gold, summer clear azure, autumn amber sunset, winter misty silver) plus twinkling stars & crescent moon at night.
  - 4 layered blue-green Shan-Shui mountain silhouettes fading into atmospheric mist, with slowly drifting translucent cloud ribbons.
  - Curved stone mountain path leading up to the daughter-house clearing, seasonal trees (bamboo/pines/blossoms/autumn maples/snowy pines), warm glowing lantern halos on the daughter-house roofs at night, and soft curling incense/hearth smoke.

### 6. Verification, Visual QA & Claude Handoff

- **Dedicated Test Suite (`tests/maps_test.gd`)**:
  - Tests deterministic mountain generation across 25 seeds (`same seed == same terrain/vein/nodes`, central altar buildable, `g.floors` empty, reachable tiles `> 3000`, all nodes & wonders reachable, northern backing rock present near north of center, southern water present near south of center, walkable ford crossings connecting north and south of the river, raid edge reachability).
  - Tests `Art.node(...)` seasonal & bamboo biome dispatch, `Art.SPRITES` containing all 7 new sprites, and `Valley` ford-bridge detection without touching `g.floors`.
  - Tests `RegionMap` and `PeakView` construction & cache generation safely across all seasons and site kinds.
- **Visual QA Script (`tools/maps_shot.gd`)**:
  - Renders a multi-panel verification image (`scratch/maps_check.png`) showing:
    - Valley overview across **Spring, Autumn, and Winter** (plus **Feng Shui Sight** mode), showing the northern ridge, central plateau, winding jade river, stone bridge crossings, bamboo groves, lantern-lit buildings, and cloud-sea mist!
    - The new **Shan-Shui Region Scroll Map**!
    - The new **Painterly Daughter Peak Vista**!
  - Visually inspect every panel via `view_file` and iterate on colors/contrast until it looks cohesive with Project 1's portraits!
- **Full Regression Suite & Claude Handoff (`docs/changes-map-design.md`)**:
  - Run `godot --headless --import`, `tests/maps_test.gd`, `tests/portraits_test.gd`, `tests/run.gd` (all 4 shards), and `tests/run.gd -- bot 1`.
  - Verify `git diff art/sword-and-fairy-characters -- sim/world.gd` touches ONLY lines 19–130 (zero English strings modified!) and zero other `sim/` files are modified.
  - Write `docs/changes-map-design.md` listing every changed file, line range in `sim/world.gd`, and confirming zero new English UI strings for Claude.

---

## Left to the Builder

- Exact simplex-noise frequencies, river sine amplitude, and ford offsets in `sim/world.gd` (verified across 25+ seeds to meet all reachability, Feng Shui, and raid-path invariants).
- Exact GLSL color curves, snow threshold blends, and water wave parameters in `ui/ground.gdshader` and `ui/mist.gdshader`.
- Exact vector geometry for the 7 new atlas sprites, upgraded wonders, flying eaves, and Shan-Shui scroll brushwork in `tools/bake.gd`, `ui/house.gd`, `ui/region_map.gd`, and `ui/peak_view.gd`.
- Exact ambient particle count and drift speeds in `ui/valley.gd`.
