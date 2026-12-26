# Sword & Fairy Map Design & World Visual Overhaul Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign Cloudroot's valley generator into a deliberate **背山面水** cultivation mountain with walkable river fords and scenic biomes, and overhaul all three map views (Sect Valley, Region Scroll Map, Daughter Peak Vista) into a cohesive painterly *Sword & Fairy* (青绿山水) world.

**Architecture:** `sim/world.gd` (math-only lines 19–130, zero strings) generates a northern backing ridge band with alpine passes, central sect plateau, winding southern jade river with 3 walkable `GRASS` ford crossings, axial dragon-vein ley lines, and clustered biomes using existing `GRASS/WATER/ROCK` terrain enums. `ui/ground.gdshader` removes 15-level Bayer posterization while keeping 1-world-unit isometric texel alignment for crisp 24-bit seasonal ground, bridges, and water; `ui/mist.gdshader` frames the valley in a rolling cloud-sea fading cleanly to dark lacquer `#130f0b`; `tools/bake.gd` + `ui/house.gd` upgrade flora, wonders, bridges, and lantern-lit upturned-eave pavilions; and a new `Studio.paint_smooth` helper renders `RegionMap` and `PeakView` at crisp 2× `LINEAR_WITH_MIPMAPS` without VGA dither.

**Tech Stack:** Godot 4.8-stable (typed GDScript, GLSL CanvasItem shaders), `xvfb-run` + Mesa llvmpipe for offscreen atlas baking and visual QA renders.

**Spec:** [`docs/superpowers/specs/2026-12-25-sword-and-fairy-map-design.md`](file:///home/antigravity/Tempura-446/ACS/docs/superpowers/specs/2026-12-25-sword-and-fairy-map-design.md)

## Global Constraints

- **Godot 4.8-stable** (`project.godot`), Android 7.0+ 64-bit APK.
- **Branch stacking**: branch `art/sword-and-fairy-maps` cleanly from `art/sword-and-fairy-characters` (keeping `art/atlas.png`, `ui/art.gd`, `ui/valley.gd`, and `tools/bake.gd` conflict-free across both art branches).
- **Tandem safety with Claude's Chinese translation**: touch **ONLY** `sim/world.gd` lines 19–130 inside `sim/` (zero English strings exist in lines 1–182; do not touch `place_problem` at lines 183+ or any other `sim/` file), and add **zero new untranslated user-facing English UI strings**.
- **Save & rule compatibility**: keep `World.SIZE == 96`, `World.GRASS == 0`, `World.WATER == 1`, `World.ROCK == 2`, `g.terrain` `PackedByteArray`, `g.vein` `PackedFloat32Array`, `g.floors == {}` at `new_game`, deterministic seed generation, `World.wonders()` untouched, and all `tests/run.gd` invariants green.
- **Resolution & void rules**: keep 1-world-unit isometric texel snap (`px = floor(...)`) in `ui/ground.gdshader` with full 24-bit mineral color (no 15-level Bayer dither); dissolve `ui/mist.gdshader` cloud-sea outward into exact `project.godot` clear color `vec3(0.075, 0.06, 0.045)` with 18-tile padding; render `RegionMap` (784×860) and `PeakView` (760×392) at 2× smooth `LINEAR_WITH_MIPMAPS`.

## Review Focus

- **Old saves loading into the new valley renderer**: old `v0.4.save`/`v0.5.save` and legacy noise-blob terrains have no guaranteed central river ford and may have arbitrary water/rock shapes — `Valley.find_bridges(g)`, `ground.gdshader`, `Art.node()`, and ambient particles must handle any terrain cleanly without floating bridge posts over open grass or crashing on missing keys (pinned in Task 3).
- **Extreme seeds & raid flank reachability**: across 25+ seeds, the northern ridge passes and southern river fords must guarantee all 4 `World.wonders` spawn, every resource node is reachable, `altar` fits at center, reachable tiles exceed 3,000, and perimeter raid spawns (`Combat._across` radius 14..19) always find walkable paths to center (pinned in Task 1).
- **Zoomed-out `0.25×` camera & off-map mist edge**: panning to valley corners at minimum zoom must never show a hard bright cutoff against the `#130f0b` background or double-tint clouds under `CanvasModulate` (pinned in Tasks 3 & 6).
- **Season transitions & Winter bamboo preservation**: switching between all 5 seasons (`Spring`, `Summer`, `Late summer`, `Autumn`, `Winter`) must update ground weights smoothly, refresh valley tree sprites, swap pines/oaks to snow in Winter while keeping eastern bamboo frost-green, and never break unknown season strings (pinned in Tasks 2 & 3).
- **Zero-size layout & uninitialized `Studio.me` safety**: `RegionMap` and `PeakView` rendered before layout (`size == Vector2.ZERO`) or on minimal test dicts (`g.peak == {}`, `g.region.trips == []`) must no-op cleanly without crashing (pinned in Tasks 4 & 5).

---

### Task 1: Branch Setup & Structured Cultivation Mountain Generator (`sim/world.gd`, `tests/maps_test.gd`)

**Files:**
- Modify: `sim/world.gd:19-130`
- Create: `tests/maps_test.gd`

**Interfaces:**
- Consumes: `Rng`, `World.GRASS`, `World.WATER`, `World.ROCK`, `World.SIZE`, `World.reachable`, `World.wonders`.
- Produces: Redesigned `World.generate(g)`, `World._veins(g, c)`, and `World._scatter(g, c)` producing deterministic **背山面水** valleys with northern backing ridge + alpine passes, central plateau, winding southern jade river + 3 walkable `GRASS` fords, axial dragon veins, and scenic biomes.

- [ ] **Step 1: Create stacked branch `art/sword-and-fairy-maps` and commit spec & plan**

Run:
```bash
git checkout -b art/sword-and-fairy-maps
git add docs/superpowers/specs/2026-12-25-sword-and-fairy-map-design.md docs/superpowers/plans/2026-12-25-sword-and-fairy-map-design.md
git commit -m "docs: add Project 2 Sword & Fairy map design spec and implementation plan"
```
Expected: clean working tree on `art/sword-and-fairy-maps`.

- [ ] **Step 2: Write failing tests in `tests/maps_test.gd`**

Create `tests/maps_test.gd` extending `SceneTree` asserting across 25 seeds (`s in 25`):
1. `test_structured_mountain_invariants`:
   - `g.terrain == Sim.new_game(s, "Test").terrain` (deterministic)
   - `g.floors.is_empty()` (never pre-populates floors)
   - `World.place_problem(g, "altar", c.x - 2, c.y - 2) == ""`
   - `g.wonders.size() == Data.WONDERS.size()` (all 4 wonders placed & reachable)
   - All `g.nodes` reachable; `tree >= 90`, `boulder >= 45`, `crystal >= 18`; reachable tile count `>= 3000`.
2. `test_feng_shui_mountain_and_river_layout`:
   - Northern backing rock exists within `x ∈ [c.x - 6, c.x + 6], y ∈ [c.y - 16, c.y - 9]`.
   - No `World.WATER` immediately north of center (`x ∈ [c.x - 4, c.x + 4], y ∈ [c.y - 6, c.y - 1]`).
   - Winding southern jade river has `World.WATER` within `x ∈ [c.x - 10, c.x + 10], y ∈ [c.y + 8, c.y + 19]`.
   - Walkable central southern approach: `World.path(g, Vector2(c), Vector2i(c.x, c.y + 22)).size() > 0` AND central gate approach (`|x - c.x| <= 1, y ∈ [c.y + 2, c.y + 22]`) contains zero `g.nodes`.
   - Northern alpine hinterlands reachable behind the backing ridge: at least 80 reachable tiles with `y < c.y - 19`.
   - Perimeter raid flank reachability (`Combat._across` radius `14..19`): reachable tiles exist in all 4 cardinal/diagonal outer flanks around center.

- [ ] **Step 3: Run test to verify it fails**

Run: `godot --headless -s tests/maps_test.gd`
Expected: FAIL (legacy random noise fails structured river/approach/northern-ridge checks).

- [ ] **Step 4: Implement structured mountain generation in `sim/world.gd` (lines 19–130 only)**

Rewrite `generate(g)`, `_veins(g, c)`, and `_scatter(g, c)` (touching zero lines below line 130):
- Outer mountain bowl (`edge < 4..6` noise-warped, with wide southern valley opening at `|x - c| < 10, y > c + 24`).
- Curved northern backing ridge band (`y ≈ c - 13.5..c - 18.5` modulated by simplex noise + guaranteed central backing outcrop near `(c + side * Rng.i(g, 1, 5), c - 12.5)`), pierced by two 5-tile-wide flanking mountain passes around `x ≈ c - 17` and `x ≈ c + 17` opening into walkable alpine glades behind the ridge.
- Organic central plateau (`((x - c)/14.0)^2 + ((y - c)/11.5)^2 < 1.0` noise-warped) guaranteed `GRASS`.
- Winding southern jade river (`y_river(x) = c + 12.5 + sin((x - c) * 0.085 + phase) * 3.5 + noise(x) * 2.2`, half-width `1.7..2.3`, with a small lotus basin widening near center-south) + 3 clean `GRASS` ford crossings (`|x - c| <= 1`, `|x - (c - 20)| <= 1`, `|x - (c + 20)| <= 1`, guaranteed non-rock/non-water across `y_river ± 4`).
- 2 axial dragon veins descending north→center→south plus 7 wild branching veins.
- Biome-clustered `_scatter` (eastern dense grove, northwestern crystal/boulder crags, lighter southern foothills) keeping central radius `< 6` and the 3-tile central southern approach (`|x - c| <= 1, y ∈ [c + 2, c + 22]`) free of obstacles.

- [ ] **Step 5: Run tests and commit**

Run:
```bash
godot --headless -s tests/maps_test.gd
godot --headless -s tests/run.gd -- only world
git diff art/sword-and-fairy-characters -- sim/world.gd | grep -E '^\+.*"' || true
```
Expected: `tests/maps_test.gd` `0 failed`, `tests/run.gd -- only world` `0 failed`, zero new English strings in `sim/world.gd` diff.

```bash
git add sim/world.gd tests/maps_test.gd tests/maps_test.gd.uid 2>/dev/null; git add sim/world.gd tests/maps_test.gd
git commit -m "feat(world): generate structured xianxia mountain valley with northern ridge, jade river fords, and biomes"
```

---

### Task 2: Xianxia Flora, Seasonal Trees, Bridges & Lantern-Lit Architecture (`ui/art.gd`, `ui/house.gd`, `ui/studio.gd`, `tools/bake.gd`, `art/atlas.png`)

**Files:**
- Modify: `ui/art.gd:26-68`
- Modify: `ui/house.gd:68-177`
- Modify: `ui/studio.gd:29-37`
- Modify: `tools/bake.gd:57-226`
- Regenerate: `art/atlas.png`
- Test: `tests/maps_test.gd`

**Interfaces:**
- Consumes: `Pixel.rig(..., dither, levels)` from Project 1.
- Produces:
  - 7 new sprites appended to `Art.SPRITES`: `"bamboo0"`, `"bamboo1"`, `"maple"`, `"pine_snow"`, `"oak_snow"`, `"bridge_deck"`, `"bridge_post"`.
  - `Art.tree_sprite(seed_: int, grown: bool, lush: bool, pos := Vector2i.ZERO, season := "Spring") -> String`
  - Backward-compatible `Art.node(ci: CanvasItem, kind: String, seed_: int, grown: bool, lush: bool, pos := Vector2i.ZERO, season := "Spring") -> void`
  - Softer quantization (`dither=0.4, levels=24.0`) for `Studio.inside`/`outside` and upgraded flying-eave roofs + hanging dusk lanterns in `House.outside`.

- [ ] **Step 1: Add failing tests to `tests/maps_test.gd` for new atlas sprites and seasonal/biome tree dispatch**

Append `test_flora_sprites_and_seasonal_dispatch` asserting:
- `Art.SPRITES` contains all 7 new sprites (`bamboo0`, `bamboo1`, `maple`, `pine_snow`, `oak_snow`, `bridge_deck`, `bridge_post`).
- `Art.tree_sprite(1, false, false, Vector2i(60, 50), "Winter") == "stump"`.
- `Art.tree_sprite(1, true, true, Vector2i(40, 40), "Spring") == "pale"`.
- Eastern grove (`pos = Vector2i(65, 50)`) across 40 seeds yields `bamboo0`/`bamboo1` in Spring AND retains bamboo in Winter (Three Friends of Winter), while non-bamboo trees in Winter return `pine_snow` or `oak_snow`.
- Non-bamboo deciduous trees in Autumn return `autumn` or `maple` (at least one `maple` across 40 seeds).
- Unknown season string (`"Eclipse"`) falls back cleanly without error.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/maps_test.gd`
Expected: FAIL (`tree_sprite` not found in `Art`).

- [ ] **Step 3: Implement `Art.tree_sprite` & updated `Art.node` in `ui/art.gd`**

Append `"bamboo0"`, `"bamboo1"`, `"maple"`, `"pine_snow"`, `"oak_snow"`, `"bridge_deck"`, `"bridge_post"` to `Art.SPRITES`, implement `Art.tree_sprite(...)`, and update `Art.node(...)` to delegate `"tree"` to `Art.tree_sprite(...)` with backward-compatible defaults (`pos := Vector2i.ZERO, season := "Spring"`).

- [ ] **Step 4: Upgrade flora, wonders, bridges in `tools/bake.gd` and upturned eaves + lanterns in `ui/house.gd` & `ui/studio.gd`**

- In `tools/bake.gd`:
  - Add drawing routines for `"bamboo0"`, `"bamboo1"` (clustered emerald segmented stalks + swaying layered bamboo leaves), `"maple"` (layered crimson-vermilion canopy), `"pine_snow"`, `"oak_snow"` (snow-capped boughs), `"bridge_deck"` (dressed warm-stone diamond decking with bevelled curb edges, trimmed to exact diamond like `fl_*`), and `"bridge_post"` (carved stone & cinnabar bridge balustrade lantern post).
  - Polish existing wonders (`spring`, `stele`, `elder`, `shrine`) with richer *Sword & Fairy* detail (stone lantern by the hot spring, golden carved seal on stele, fluttering talismans on elder tree, upturned eaves + warm lanterns on shrine).
  - Add all 7 new sprites to `GROW` (ensuring `GROW.has(name)` runs before underscore checks) and pass softer `0.4, 24.0` quantization for flora, wonders, and bridges.
- In `ui/house.gd`:
  - Enhance `House.roof()` with graceful upturned flying-eave corner tips (`飞檐`) and subtle ridge cloud-scroll gold finials.
  - Hang two small warm glowing paper lanterns under the south-facing eaves flanking the doorway in `House.outside()`.
- In `ui/studio.gd`:
  - Pass `true, 0.4, 24.0` to `paint(...)` in `inside(r)` and `outside(r)`.
- Re-bake `art/atlas.png` via `LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 -s tools/bake.gd` and visually inspect `art/atlas.png` via `view_file`.

- [ ] **Step 5: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/maps_test.gd
```
Expected: PASS (`0 failed`), visually crisp `art/atlas.png`.

```bash
git add ui/art.gd ui/house.gd ui/studio.gd tools/bake.gd art/atlas.png art/atlas.png.import tests/maps_test.gd
git commit -m "feat(art): add bamboo, seasonal trees, stone bridges, richer wonders, and lantern-lit flying eaves"
```

---

### Task 3: Painterly 24-Bit Seasonal Ground, Stone Bridges, Cloud-Sea Mist & Ambient Particles (`ui/ground.gdshader`, `ui/mist.gdshader`, `ui/valley.gd`)

**Files:**
- Modify: `ui/ground.gdshader`
- Modify: `ui/mist.gdshader`
- Modify: `ui/valley.gd`
- Test: `tests/maps_test.gd`

**Interfaces:**
- Consumes: `Art.node(..., pos, season)`, `"bridge_deck"`, `"bridge_post"` from Task 2; `Cultivation.season(g)`, `World.at(g, x, y)`.
- Produces:
  - `Valley.season_weights(season_name: String) -> Vector4`
  - `Valley.find_bridges(g: Dictionary) -> Dictionary` (maps `Vector2i` ford tiles to `"ns"` or `"ew"` orientation, without modifying `g.floors`)
  - 24-bit resolution-matched seasonal `ui/ground.gdshader`, lacquer-dissolving cloud-sea `ui/mist.gdshader`, seasonal tree refresh, bridge deck + parapet rendering, night hall lantern pools, and lightweight ambient particles (`_draw_ambient`).

- [ ] **Step 1: Add failing tests to `tests/maps_test.gd` for seasonal weights, bridge detection, and shader contracts**

Append tests asserting:
1. `test_valley_season_weights`: `Valley.season_weights` returns normalized `Vector4` for `"Spring"`, `"Summer"`, `"Late summer"`, `"Autumn"`, `"Winter"`, and falls back safely for unknown strings.
2. `test_valley_bridge_detection`: on a generated valley (`Sim.new_game(7, "Test")`), `Valley.find_bridges(g)` returns a non-empty `Dictionary` of `Vector2i` tiles, every bridge tile is `World.GRASS` and not covered by a room/wall, `g.floors` remains empty, and on a completely flat all-grass valley `find_bridges` returns `{}` (no phantom bridges on legacy flat areas).
3. `test_valley_shader_contracts`: `ui/ground.gdshader` keeps `px = floor(` texel alignment, drops 15-level Bayer posterization (`not code.contains("col * 15.0")`), and declares `season_w` and `center_tile` uniforms; `ui/mist.gdshader` fades outward to dark lacquer (`0.075, 0.06, 0.045`).

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/maps_test.gd`
Expected: FAIL (`season_weights` / `find_bridges` not found on `Valley`; shader contracts fail).

- [ ] **Step 3: Rewrite `ui/ground.gdshader` and `ui/mist.gdshader`**

- `ui/ground.gdshader`:
  - Keep 1-world-unit isometric texel grid (`px = floor(...)`).
  - Add `uniform vec4 season_w = vec4(1.0, 0.0, 0.0, 0.0);` and `uniform vec2 center_tile = vec2(48.0, 48.0);`.
  - Blend 4 seasonal ground palettes (Spring emerald + pale pink/ivory wildflower flecks, Summer rich mountain moss/jade, Autumn russet-gold & ochre, Winter snowfields with frosted ridges), subtle worn warm-stone southern mountain-gate approach path (`abs(t.x - center_tile.x)` near center south of plateau, fading cleanly at edges), upgraded dual-wave jade-cerulean water with turquoise shallows & shoreline foam, sculpted stepped ink-crevice crags (mossy in spring/summer, frosted in winter), and luminous golden-jade flowing dragon veins under `sight > 0.0`.
  - Remove the 15-level Bayer quantization line (`COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);`).
- `ui/mist.gdshader`:
  - Two-band rolling Shan-Shui cloud-sea: pale luminous misty clouds (`vec3(0.84, 0.89, 0.86)`) swirling across the valley perimeter (`0.60..0.82`) and smoothly dissolving outward (`0.82..0.97`) into exact dark lacquer void `vec3(0.075, 0.06, 0.045)`, plus faint drifting valley wisps over the interior (`alpha <= 0.06`). Let `Valley`'s `CanvasModulate` tint it naturally.

- [ ] **Step 4: Wire seasonal ground, bridges, seasonal trees, lantern glow, and ambient particles in `ui/valley.gd`**

- Expand `_mist` padding from `10` to `18` tiles (`Vector2(-18, -18) * T`, `Vector2(g.w + 36, g.h + 36) * T`).
- Add `static func season_weights(name: String) -> Vector4` and `static func find_bridges(g: Dictionary) -> Dictionary` (detects narrow `GRASS` ford tiles where water lies within 1–2 tiles on both east & west sides — or both north & south sides — and no room/wall occupies the tile).
- Smoothly blend `_season_w` toward `season_weights(Cultivation.season(g)[0])` in `refresh()` and pass `season_w` + `center_tile` to `ground.material`.
- Track `_season_sig` so trees re-trigger `show_as([grown, lush, season])` and call `Art.node(ci, n.kind, n.id, ci.key[0], ci.key[1], Vector2i(n.x, n.y), ci.key[2])` when season changes.
- Draw `"bridge_deck"` on `_bridges` tiles in `_draw_tiles()` (under player floors) and place y-sorted `"bridge_post"` markers on water-adjacent edges of bridges in `refresh()` (prefixed `"bp..."` so cleanup matches `"o"`/`"w"`).
- Enhance `_draw_glow()` with warm amber eave-lantern pools on completed enclosed rooms at dusk/night, and add a lightweight `_draw_ambient()` layer (spring peach petals, autumn maple leaves, night water/spirit-grass fireflies, and rising qi motes over `g.wonders` and grown `crystal` nodes).

- [ ] **Step 5: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/maps_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/ground.gdshader ui/mist.gdshader ui/valley.gd tests/maps_test.gd
git commit -m "feat(valley): add 24-bit seasonal ground, stone river bridges, cloud-sea mist, and ambient life"
```

---

### Task 4: Blue-Green Shan-Shui Region Scroll Map (`ui/studio.gd`, `ui/region_map.gd`)

**Files:**
- Modify: `ui/studio.gd:38-56`
- Modify: `ui/region_map.gd`
- Test: `tests/maps_test.gd`

**Interfaces:**
- Consumes: `Region.HOME`, `Region.KIND`, `Sects.ALL`, `Relics.here`, `Look`.
- Produces:
  - `Studio.paint_smooth(key: String, px: Vector2i, origin: Vector2, scale: float, fn: Callable) -> Texture2D` (renders crisp smooth offscreen SubViewport with mipmaps, no `pixel.gd` VGA crush).
  - `RegionMap` rendered at 2× smooth resolution (`784×860` scroll backdrop, `88×88` painted site medallions, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`) with curved brushed-cinnabar travel trails and zero-size safety.

- [ ] **Step 1: Add failing tests to `tests/maps_test.gd` for `Studio.paint_smooth` and `RegionMap`**

Append `test_region_map_smooth_scroll` asserting:
- `Studio` exposes `paint_smooth` returning a `Texture2D` of exact requested size (`Vector2(784, 860)`).
- `RegionMap.new()` uses `CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
- `RegionMap.trail_points(a, b, steps)` produces a smooth arched quadratic-Bezier curve of `steps + 1` points starting at `a` and ending at `b` with non-zero curve offset when `a != b`.
- `RegionMap` with `g = {}` or `size == Vector2.ZERO` handles `_draw()` safely without error.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/maps_test.gd`
Expected: FAIL (`paint_smooth` not found on `Studio`; `trail_points` not found on `RegionMap`).

- [ ] **Step 3: Add `Studio.paint_smooth` in `ui/studio.gd` and overhaul `ui/region_map.gd`**

- In `ui/studio.gd`: add `paint_smooth(key: String, px: Vector2i, origin: Vector2, scale: float, fn: Callable) -> Texture2D` using a single transparent `SubViewport` (`size = px`, `Canvas` child at `origin`/`scale`, developed into an `ImageTexture` with mipmaps — zero `pixel.gd` VGA shader!).
- In `ui/region_map.gd`:
  - Switch `texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
  - Render base scroll via `Studio.me.paint_smooth("land2x_%d" % g.seed, Vector2i(SIZE * 2.0), Vector2.ZERO, 2.0, _paint_land)`:
    - Aged silk-parchment wash (`#d9cca9` → `#c4b68c`) blended with subtle mineral-celadon valley tints, soft watercolor wash patches, ink-bordered winding river & southern lake with water ripples, layered blue-green **青绿山水** mountain ranges (mineral malachite/azurite shaded slopes, ink ridgelines, misty white cloud ribbons curling at mountain bases), delicate ink-wash pine groves, and an antique double-line scroll frame with cloud corners and a tiny vermilion compass seal in the lower-left.
  - Render all 9 site icons (`home`, `seat`, `village`, `ruin`, `lair`, `vale`, `vein`, `shrine`, `rift`, `mist`) at 2× via `Studio.me.paint_smooth("site2x/" + key, Vector2i(88, 88), Vector2(44, 60), 2.0, ...)` with richer multi-layered xianxia architecture, swirling ink-mist fog banks for unexplored sites, and luminous purple-gold portals for secret rifts.
  - Add `static func trail_points(a: Vector2, b: Vector2, steps := 14) -> PackedVector2Array` and draw curved brushed-cinnabar travel trails with glowing gold-and-cinnabar party lantern markers along the curve!
  - Guard `_draw()` when `g.is_empty()` or `size.x <= 0.0`.

- [ ] **Step 4: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/maps_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/studio.gd ui/region_map.gd tests/maps_test.gd
git commit -m "feat(region-map): paint smooth 2x blue-green Shan-Shui world scroll with curved travel trails"
```

---

### Task 5: Painterly Daughter Peak Vista (`ui/peak_view.gd`)

**Files:**
- Modify: `ui/peak_view.gd`
- Test: `tests/maps_test.gd`

**Interfaces:**
- Consumes: `Studio.paint_smooth` from Task 4; `Cultivation.season(g)`, `Brain.hour(g)`, `Region.site(g, id)`.
- Produces:
  - `PeakView.sky_band(hour: float) -> String` (`"dawn"`, `"day"`, `"dusk"`, `"night"`)
  - Smooth 2× (`760×392`) painterly mountain vista in `ui/peak_view.gd` cached per `(site.id, season, sky_band)` with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, seasonal skies, drifting mountain clouds, twilight stars/moon, seasonal foliage, and glowing night hall lanterns.

- [ ] **Step 1: Add failing tests to `tests/maps_test.gd` for `PeakView`**

Append `test_peak_view_smooth_vista` asserting:
- `PeakView.sky_band(6.0) == "dawn"`, `PeakView.sky_band(12.0) == "day"`, `PeakView.sky_band(18.5) == "dusk"`, `PeakView.sky_band(23.0) == "night"`.
- `PeakView.make(g)` uses `CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` and `custom_minimum_size == PeakView.SIZE`.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/maps_test.gd`
Expected: FAIL (`sky_band` not found on `PeakView`).

- [ ] **Step 3: Upgrade `ui/peak_view.gd`**

- Switch `texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
- Add `static func sky_band(hour: float) -> String`.
- Render landscape via `Studio.me.paint_smooth("peak2x_%d_%s_%s" % [s.id, season, band], Vector2i(SIZE * 2.0), Vector2.ZERO, 2.0, ...)` featuring smooth seasonal sky gradients, twinkling night stars & pale crescent moon, 4 layered blue-green ink-wash distant mountain ranges fading into atmospheric mist, soft curved stone mountain path, seasonal framing trees (pines, bamboo, blossoms, autumn maples, snowy winter boughs), plus live slowly drifting translucent cloud bands, warm glowing lantern pools on the daughter-house roofs at dusk/night, and gentle curling hearth smoke.

- [ ] **Step 4: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/maps_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/peak_view.gd tests/maps_test.gd
git commit -m "feat(peak-view): upgrade daughter peak vignette to smooth 2x painterly seasonal mountain vista"
```

---

### Task 6: Visual QA Showcase, Full Regression Suite & Claude Handoff Log (`tools/maps_shot.gd`, `docs/changes-map-design.md`)

**Files:**
- Create: `tools/maps_shot.gd`
- Create: `docs/changes-map-design.md`

**Interfaces:**
- Consumes: `World`, `Valley`, `RegionMap`, `PeakView`, `Studio`, `tests/maps_test.gd`, `tests/portraits_test.gd`, `tests/run.gd`.
- Produces: multi-panel visual QA sheet (`scratch/maps_check.png`), verified green test suite across all shards, and Claude handoff log (`docs/changes-map-design.md`).

- [ ] **Step 1: Create `tools/maps_shot.gd` and visually inspect every map view**

Create `tools/maps_shot.gd` rendering a 6-panel visual QA sheet (`1280×860`):
- Panel 1: Valley in **Spring** (showing northern ridge, central plateau with lantern-lit halls, southern jade river, stone bridges, eastern bamboo grove, cloud-sea rim).
- Panel 2: Valley in **Autumn** (russet-gold ground + crimson maples/ginkgo).
- Panel 3: Valley in **Winter** (snow-blanketed ground + frosted crags + snowy pines + frost-green bamboo).
- Panel 4: Valley in **Feng Shui Sight** (blue-ink wash + luminous gold-jade dragon veins).
- Panel 5: **Shan-Shui Region Scroll Map** (`RegionMap` with active travel trail & relic shimmer).
- Panel 6: **Daughter Peak Vista** (`PeakView` at dusk with glowing lanterns & drifting clouds).

Run:
```bash
OUT="/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/c2fc78a4-4bbf-4a14-854a-61d9c14c1c54/scratch/maps_check.png"
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 -s tools/maps_shot.gd -- "$OUT"
```
Inspect `$OUT` via `view_file` and fix any contrast, bridge placement, cloud-rim seam, or framing issues discovered.

- [ ] **Step 2: Run full verification suite & verify minimal string-free `sim/` diff**

Run:
```bash
godot --headless --import
godot --headless -s tests/maps_test.gd
godot --headless -s tests/portraits_test.gd
(godot --headless -s tests/run.gd -- part 0 4 > /tmp/mp0.log 2>&1 & P0=$!; godot --headless -s tests/run.gd -- part 1 4 > /tmp/mp1.log 2>&1 & P1=$!; godot --headless -s tests/run.gd -- part 2 4 > /tmp/mp2.log 2>&1 & P2=$!; godot --headless -s tests/run.gd -- part 3 4 > /tmp/mp3.log 2>&1 & P3=$!; godot --headless -s tests/run.gd -- bot 1 > /tmp/mbot.log 2>&1 & PB=$!; wait $P0 $P1 $P2 $P3 $PB)
grep -E "checks,|FAIL" /tmp/mp0.log /tmp/mp1.log /tmp/mp2.log /tmp/mp3.log /tmp/mbot.log
git diff --stat art/sword-and-fairy-characters -- sim/
```
Expected: `0 failed` on every test script & shard, `sim/` diff touches ONLY `sim/world.gd` (lines 19–130, zero English strings).

- [ ] **Step 3: Write `docs/changes-map-design.md` for Claude handoff and commit**

Write a concise, factual changelog documenting branch `art/sword-and-fairy-maps`, every added/modified file, exact `sim/world.gd` line range touched (confirming zero English strings touched), and confirming zero new UI strings.

```bash
git add tools/maps_shot.gd tools/maps_shot.gd.uid docs/changes-map-design.md 2>/dev/null; git add tools/maps_shot.gd docs/changes-map-design.md
git commit -m "docs: add Project 2 map design QA sheet tool and Claude handoff changelog"
```
