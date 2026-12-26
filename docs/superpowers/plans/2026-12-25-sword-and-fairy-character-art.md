# Sword & Fairy Character Art Overhaul Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace Cloudroot's 4-bit VGA code-drawn portraits with a 63-portrait painterly guofeng (*The Legend of Sword and Fairy*) library featuring live elemental/realm/mood/scar overlays, paired with matching 6-hairstyle valley sprites and 5 elemental rival sect raiders.

**Architecture:** All character portraits load directly as smooth mipmapped `320×400` WebP textures from `art/portraits/` via a new deterministic catalog (`ui/portraits.gd`), rendered through a lightweight Godot shader (`ui/portrait.gdshader`) and scalable xianxia frames in `ui/portrait.gd`. Valley sprites in `ui/painter.gd` sync their hair, skin, beard, and accent palette directly from `Portraits.pick(d)` and use softer quantization in `ui/pixel.gd`, while 5 elemental sect raiders bake into `art/atlas.png` and resolve translation-safely by element in `ui/art.gd` and `ui/valley.gd`.

**Tech Stack:** Godot 4.8-stable (typed GDScript, GLSL CanvasItem shaders), Python 3.12 + Pillow (portrait post-processing & contact sheets), `generate_image` (painterly guofeng portrait generation).

**Spec:** [`docs/superpowers/specs/2026-12-25-sword-and-fairy-character-art-design.md`](file:///home/antigravity/Tempura-446/ACS/docs/superpowers/specs/2026-12-25-sword-and-fairy-character-art-design.md)

## Global Constraints

- **Godot 4.8-stable** (`project.godot`), Android 7.0+ 64-bit APK built by `.github/workflows/build.yml`.
- **Zero edits to `sim/`**: all code changes stay strictly in `ui/`, `art/`, `tools/`, `tests/`, and `docs/` to avoid merge conflicts with Claude's parallel Chinese translation branch.
- **Zero new untranslated user-facing English strings**: do not introduce new UI labels or prose text anywhere in this branch.
- **Branch isolation**: commit all work to dedicated branch `art/sword-and-fairy-characters`; never commit directly to `main`.
- **Portrait library budget**: 63 portraits (`320×400` px WebP, exact 4:5 aspect ratio), total directory size strictly under 5 MB.
- **Backward-compatible UI contracts**: preserve `Portrait.make(d, px)` (40–128 px), `Studio.me.picture(d, kind)` (`"bust"` and all map poses `"stand"`, `"walk0"`, `"walk1"`, `"back_stand"`, `"back_walk0"`, `"back_walk1"`, `"sit"`, `"fight"`), map sprite canvas `96×80` with feet at `(48, 72)`, and `art/atlas.png` cell layout (`10` columns, `96×128` px, `FOOT = (48, 112)`).
- **Save & gender compatibility**: preserve legacy `soft` (`(look / 20) % 6 >= 3`) and `elder_male` (`not soft and (look / 11) % 5 == 0`) routing for all non-founding looks; preserve all 5 founding leader IDs (`1221`, `1144`, `1326`, `1035`, `1067`), fixing Grandfather Ku (`1035`) to `soft=false, beard=true`.

## Review Focus

- **Minimal or Endless-realm face dictionaries**: dicts missing optional keys (`scars`, `mood`, `law`, `focus`), negative or out-of-range `look`, or Endless `stage` values (`stage >= Data.STAGES.size()` or `realm >= 4`) must never crash `Portraits.pick`, `Portrait`, `Studio.picture`, or `Painter.body` (pinned in Tasks 3 & 4).
- **Chinese-translated enemy fighter names**: when `e.kind` is translated to Chinese (or belongs to an Endless risen sect), `Art.foe_sprite(e)` must resolve human raiders via `e.el` (`Art.FOE_EL`) and never return a missing atlas key (pinned in Task 5).
- **Promoted disciple becoming a rival sect leader**: when a former disciple or daughter-peak head becomes a sect leader (`Sects.fall(..., head)`), `Portraits.tag_leader(g, face)` must detect their `look` in `g.kin` or `Person.everyone(g)` and keep their original disciple portrait instead of swapping them to `RISEN_LEADERS` (pinned in Task 3).
- **Small thumbnail & zero-size layout rendering**: `Portrait.make(d, 40)` must switch to simplified borders without obscuring the face, and `_draw()` when `size == Vector2.ZERO` must no-op cleanly (pinned in Task 4).
- **Headless CI import & zero-regression verification**: all 63 portraits and the re-baked `art/atlas.png` must import cleanly under `godot --headless --import` and pass `tests/portraits_test.gd`, `tests/run.gd`, and `tests/run.gd -- bot 1` (pinned in Tasks 2, 5, and 6).

---

### Task 1: Branch Setup, Godot 4.8 Environment & Portrait Post-Processing Tooling

**Files:**
- Create: `tools/process_portraits.py`
- Create: `tools/test_process_portraits.py`

**Interfaces:**
- Consumes: raw generated PNG images (`3:4` aspect ratio) from artifact/scratch directories.
- Produces: `process_portrait(src: Path, dst: Path, quality: int = 88) -> tuple[int, int]` (writes `320×400` WebP with subtle dark-lacquer vignette) and `make_contact_sheet(paths: list[Path], out: Path, cols: int = 8) -> Path` in `tools/process_portraits.py`, plus verified Godot 4.8-stable CLI on `PATH` and clean `art/sword-and-fairy-characters` branch.

- [ ] **Step 1: Create feature branch and commit spec & plan**

Run:
```bash
git checkout -b art/sword-and-fairy-characters
git add docs/superpowers/specs/2026-12-25-sword-and-fairy-character-art-design.md docs/superpowers/plans/2026-12-25-sword-and-fairy-character-art.md
git commit -m "docs: add Sword & Fairy character art design spec and implementation plan"
```
Expected: clean working tree on `art/sword-and-fairy-characters`.

- [ ] **Step 2: Install Godot 4.8-stable (matching `.github/workflows/build.yml`) and verify baseline tests**

Install `Godot_v4.8-stable_linux.x86_64` to `/usr/local/bin/godot` with SHA-512 checksum verification (same URL/check as `.github/workflows/build.yml:22-27`), and verify `python3 -c "import PIL"` (installing `pillow` if needed).
Run:
```bash
godot --version
godot --headless --import
godot --headless -s tests/run.gd -- only world
```
Expected: Godot `4.8.stable`, import succeeds with exit code 0, `tests/run.gd -- only world` prints `0 failed`.

- [ ] **Step 3: Write failing tests for portrait post-processing in `tools/test_process_portraits.py`**

```python
from pathlib import Path
from PIL import Image
from process_portraits import process_portrait, make_contact_sheet

def test_process_portrait_crops_to_320x400_webp(tmp_path: Path):
    src = tmp_path / "raw.png"
    dst = tmp_path / "p00.webp"
    Image.new("RGB", (768, 1024), (200, 160, 120)).save(src)
    w, h = process_portrait(src, dst)
    assert (w, h) == (320, 400)
    assert dst.exists()
    with Image.open(dst) as im:
        assert im.size == (320, 400)
        assert im.format == "WEBP"
        # Bottom corners receive subtle dark-lacquer vignette
        corner = im.getpixel((2, 397))
        center = im.getpixel((160, 180))
        assert sum(corner[:3]) < sum(center[:3])

def test_make_contact_sheet_grids_images(tmp_path: Path):
    imgs = []
    for i in range(5):
        p = tmp_path / f"p{i:02d}.webp"
        Image.new("RGB", (320, 400), (40 * i, 80, 120)).save(p, "WEBP")
        imgs.append(p)
    out = tmp_path / "sheet.png"
    make_contact_sheet(imgs, out, cols=3, thumb=(160, 200))
    assert out.exists()
    with Image.open(out) as sheet:
        assert sheet.size == (160 * 3, 200 * 2)
```

- [ ] **Step 4: Run test to verify it fails**

Run: `python3 -m pytest tools/test_process_portraits.py -v` (or `python3 -m unittest` if pytest isn't installed; write tests runnable under `pytest` or `unittest`).
Expected: FAIL with `ModuleNotFoundError: No module named 'process_portraits'`.

- [ ] **Step 5: Implement `tools/process_portraits.py`**

Implement:
- `process_portrait(src: Path, dst: Path, size: tuple[int, int] = (320, 400), quality: int = 88) -> tuple[int, int]`: center-top crop (preserving upper headroom for crowns/hairpins: bias vertical crop to top 15% when source is taller than 4:5), Lanczos resize to `320×400`, apply a soft radial/bottom-edge warm-lacquer (`#1a0e0c`) vignette keeping the face region untouched, and save lossless-alpha-free RGB WebP at `quality=88`.
- `make_contact_sheet(paths: list[Path], out: Path, cols: int = 8, thumb: tuple[int, int] = (160, 200)) -> Path`: arranges portraits in a labeled grid (drawing filename stem in bottom-left) for visual QA.
- CLI entrypoint supporting `process <src> <dst>` and `sheet <out> <dir>` so batches can be processed cleanly from shell.

- [ ] **Step 6: Run tests and commit**

Run: `python3 -m pytest tools/test_process_portraits.py -v`
Expected: PASS (all tests green).

```bash
git add tools/process_portraits.py tools/test_process_portraits.py
git commit -m "tools: add painterly portrait WebP processor and contact sheet builder"
```

---

### Task 2: Generate & Visually QA the 63 Painterly Guofeng Portraits (`art/portraits/`)

**Files:**
- Create: `art/portraits/leader_iron.webp`, `leader_reed.webp`, `leader_cinder.webp`, `leader_moss.webp`, `leader_kite.webp` (5 founding leaders)
- Create: `art/portraits/leader_00.webp` … `art/portraits/leader_09.webp` (10 Endless-Mode risen sect leaders, 2 per element)
- Create: `art/portraits/p00.webp` … `art/portraits/p19.webp` (20 masculine disciples)
- Create: `art/portraits/p20.webp` … `art/portraits/p39.webp` (20 feminine disciples, incl. 3 senior matriarchs `p37`–`p39`)
- Create: `art/portraits/p40.webp` … `art/portraits/p47.webp` (8 male elders/sages)

**Interfaces:**
- Consumes: `tools/process_portraits.py` (`process_portrait`, `make_contact_sheet`), `generate_image` (`AspectRatio: "3:4"`).
- Produces: 63 style-locked `320×400` WebP portraits in `art/portraits/` imported cleanly by Godot 4.8 (`art/portraits/*.webp.import`), total size < 5 MB.

- [ ] **Step 1: Lock the shared *Legend of Sword and Fairy* art-bible prompt prefix and generate a 3-image style calibration batch**

Use a single consistent prompt prefix across all 63 images:
> *"Painterly Chinese guofeng xianxia RPG bust portrait in the classic Legend of Sword and Fairy (仙剑奇侠传) illustration style, refined mineral-pigment brushwork, fine dark sepia ink contours, expressive warm anime-realistic face, 3/4 bust angle centered with generous headroom above hair crown, soft golden-hour key light from upper left, subtle luminous rim lighting, moody dark warm-ink mountain mist background (#1a1216), no text, no watermark, no frame or border"*

Generate the first 3 calibration portraits (`leader_iron`, `leader_reed`, `p00`), process via `tools/process_portraits.py`, and visually inspect via `view_file` to verify framing, headroom, dark-ink backdrop blend, and brushwork harmony before generating the rest.

- [ ] **Step 2: Generate all 15 rival sect leader portraits (5 founding + 10 Endless-Mode)**

Generate in parallel batches (3–4 at a time), post-processing each directly to `art/portraits/`:
- 5 founding leaders:
  - `leader_iron.webp` — Gan Tieshan (Metal, stern armored male conqueror, dark iron pauldrons, topknot with iron-silver crown)
  - `leader_reed.webp` — Ye Lianqing (Water, composed female lakeside scholar-healer, pale azure & ivory silk robes, jade hairpin)
  - `leader_cinder.webp` — Rong Baiyan (Fire, sharp-eyed bearded male alchemist, crimson-charcoal robes, gold-bronze collar)
  - `leader_moss.webp` — Grandfather Ku (Earth, ancient white-bearded male mountain hermit, moss-ochre rough silk robes, serene eyes)
  - `leader_kite.webp` — Fei Qiuyue (Wood, breezy mischievous young female emerald sword duelist, green-gold fluttering ribbons, side-swept hair)
- 10 Endless-Mode risen sect leaders (`leader_00`..`leader_09`, 2 per element — one refined/austere, one bold/fierce):
  - Wood: `leader_00` (austere emerald bamboo sage), `leader_01` (fierce forest blade matriarch)
  - Fire: `leader_02` (regal phoenix-crest flame lady), `leader_03` (intense volcanic sword warlord)
  - Earth: `leader_04` (dignified golden-bronze mountain patriarch), `leader_05` (stoic stone-armored earth warden)
  - Metal: `leader_06` (silver-haired cold sword immortal), `leader_07` (imperious steel-clad swordswoman)
  - Water: `leader_08` (ethereal frost-mist cloud grandmaster), `leader_09` (mysterious deep-tide night strategist)

Build `scratch/sheet_leaders.png` via `tools/process_portraits.py`, inspect with `view_file`, and regenerate any outliers.

- [ ] **Step 3: Generate the 20 masculine disciple portraits (`p00`–`p19`)**

Vary hairstyles across all 6 map styles (`0` high ponytail + headband, `1` topknot + pin, `2` long loose hair, `5` side-swept/braid), hair colors (ink-black, deep chestnut, midnight-blue, silver-grey), skin tones, ages (late teens to 30s), and expressions (earnest sword prodigy, calm scholar, carefree wanderer, stern guard, gentle apothecary, noble heir, etc.) with neutral-to-versatile robes (ivory, slate, celadon, indigo, parchment, bronze, plum).
Compile `scratch/sheet_male.png`, inspect via `view_file`, regenerate any mismatches.

- [ ] **Step 4: Generate the 20 feminine disciple portraits (`p20`–`p39`)**

17 youthful/mature cultivators (`p20`–`p36`: sword maidens, lotus healers, lively twin-bun apprentices, frost senior sisters, poetesses, forest mystics, spirited duelists — covering hair styles `2`, `3` twin buns, `4` long half-up with flower pin, `5` side tail) + 3 distinguished senior/matriarch cultivators (`p37`–`p39`: composed silver-streaked abbess, dignified elder swordmistress, serene jade matriarch).
Compile `scratch/sheet_female.png`, inspect via `view_file`, regenerate any mismatches.

- [ ] **Step 5: Generate the 8 male elder & sage portraits (`p40`–`p47`)**

Bearded Daoist sages, stern hall masters, warm grandfatherly alchemists, weathered scarred veterans, white-haired sword elders (covering hair styles `1`, `2`, `5`, all with distinct beards).
Compile `scratch/sheet_elder.png`, inspect via `view_file`, regenerate any mismatches.

- [ ] **Step 6: Verify size budget, Godot headless import, and commit**

Run:
```bash
ls art/portraits/*.webp | wc -l
du -sh art/portraits/
godot --headless --import
```
Expected: `63` files, total size `< 5.0M`, `godot --headless --import` exits 0 with `.webp.import` files generated and no import errors.

```bash
git add art/portraits/
git commit -m "art: add 63 painterly guofeng Sword & Fairy portraits for disciples and Endless leaders"
```

---

### Task 3: Portrait Catalog, Deterministic Routing & Endless Leader Tagging (`ui/portraits.gd`, `ui/hud.gd`)

**Files:**
- Create: `ui/portraits.gd`
- Modify: `ui/hud.gd:1090`, `ui/hud.gd:1271`, `ui/hud.gd:1408`
- Test: `tests/portraits_test.gd`

**Interfaces:**
- Consumes: `art/portraits/*.webp` from Task 2; `Data.LAWS`, `Person.everyone(g)`, `Sects.FOUNDING`.
- Produces (`class_name Portraits`):
  - `FOUNDING_LEADERS: Dictionary` (keys `1221`, `1144`, `1326`, `1035`, `1067`)
  - `RISEN_LEADERS: Dictionary` (keys `"wood"`, `"fire"`, `"earth"`, `"metal"`, `"water"`, each an `Array[Dictionary]` of 2 entries)
  - `CAST: Array[Dictionary]` (48 entries: 20 `"male"`, 20 `"female"`, 8 `"elder_male"`)
  - `static func pick(d: Dictionary) -> Dictionary`
  - `static func texture(entry: Dictionary) -> Texture2D`
  - `static func tag_leader(g: Dictionary, face: Dictionary) -> Dictionary`
  - `static func next_look(cur: int) -> int`

- [ ] **Step 1: Write failing Godot test script `tests/portraits_test.gd`**

Create `tests/portraits_test.gd` extending `SceneTree` with `ok()`/`eq()` helpers and tests asserting:
1. `test_catalog_complete`: `FOUNDING_LEADERS.size() == 5`, `RISEN_LEADERS` has 5 elements × 2 entries = 10, `CAST.size() == 48` (20 `"male"`, 20 `"female"`, 8 `"elder_male"`), every entry has keys `id`, `file`, `bucket`, `skin`, `hair`, `style` (0..5), `soft`, `beard`, `ribbon`, every `ResourceLoader.exists(e.file)` is true, and `Portraits.texture(e).get_size() == Vector2(320, 400)`.
2. `test_founding_leaders`: `1221` → `leader_iron` (`soft=false, beard=false`), `1144` → `leader_reed` (`soft=true, beard=false`), `1326` → `leader_cinder` (`soft=false, beard=true`), `1035` → `leader_moss` (`soft=false, beard=true`), `1067` → `leader_kite` (`soft=true, beard=false`).
3. `test_legacy_gender_and_distribution`: across `look` in `0..999` (skipping founding leader IDs), `pick({"look": l}).soft == ((l / 20) % 6 >= 3)`, bearded male legacy looks (`not soft and (l / 11) % 5 == 0`) route strictly to `"elder_male"`, and all 48 `CAST` IDs are hit.
4. `test_risen_leaders_and_promoted_disciple`:
   - Fresh risen sect leader (`tag_leader(g, {"look": 5555, "law": "ember", "stage": 5})`) sets `"leader": true` and `pick()` returns one of `RISEN_LEADERS["fire"]`.
   - Promoted disciple whose `look` exists in `g.disciples` or `g.kin` is NOT tagged `"leader": true` by `tag_leader(g, face)` and keeps their original `CAST` portrait.
   - Untapped dict (e.g. Contest of Five Peaks challenger without `"leader": true`) routes to `CAST`, never `RISEN_LEADERS`.
5. `test_edge_inputs_and_next_look`: `pick({})`, `pick({"look": -42})`, `pick({"look": 999999, "law": "unknown", "stage": 99})` all return valid entries without error; `Portraits.next_look(l)` always returns a `look` whose `pick().id != pick({"look": l}).id` across 50 trials.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/portraits_test.gd`
Expected: FAIL (script parse error: `Portraits` not defined).

- [ ] **Step 3: Implement `ui/portraits.gd`**

Create `ui/portraits.gd` (`class_name Portraits`) with accurate hand-matched `skin`, `hair`, `style` (0..5), `soft`, `beard`, and `ribbon` metadata matching every generated portrait from Task 2:
- `pick(d: Dictionary) -> Dictionary`:
  1. `var l: int = int(d.get("look", 0))`
  2. If `FOUNDING_LEADERS.has(l)`: return `FOUNDING_LEADERS[l]`.
  3. If `d.get("leader", false)`: resolve `el` from `Data.LAWS.get(d.get("law", ""), {}).get("el", "")`; if `RISEN_LEADERS.has(el)`, pick `RISEN_LEADERS[el][absi(hash(l)) % RISEN_LEADERS[el].size()]`; else pick from flat all-risen array by `absi(hash(l))`.
  4. Compute `var nl := posmod(l, 10000)`, `var is_soft := (nl / 20) % 6 >= 3`, `var is_elder := (not is_soft) and ((nl / 11) % 5 == 0)`. Pick from pre-partitioned `"female"` / `"elder_male"` / `"male"` bucket via `absi(hash(nl * 2654435761)) % bucket.size()`.
- `texture(entry: Dictionary) -> Texture2D`: caches `load(entry.file)` in static `_cache`.
- `tag_leader(g: Dictionary, face: Dictionary) -> Dictionary`: checks if `int(face.get("look", -1))` belongs to any person in `Person.everyone(g)` or any entry in `g.get("kin", {}).values()` (comparing `e.face.look`) or `FOUNDING_LEADERS`; if not, returns a shallow duplicate with `"leader": true`, else returns `face`.
- `next_look(cur: int) -> int`: picks a random `0..9999` look whose `pick({"look": candidate}).id != pick({"look": cur}).id` (bounded loop of 40 attempts).

- [ ] **Step 4: Wire the 3 string-free single-line call sites in `ui/hud.gd`**

Update strictly these 3 lines (zero English prose touched for Claude merge safety):
- `ui/hud.gd:1090`: `Portrait.make(Portraits.tag_leader(g, Sects.leader(id)), 84)`
- `ui/hud.gd:1271`: `elif g.event.get("sect", ""): face = Portraits.tag_leader(g, Sects.leader(g.event.sect))`
- `ui/hud.gd:1408`: `_new.look = Portraits.next_look(_new.look)`

- [ ] **Step 5: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/portraits_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/portraits.gd ui/hud.gd tests/portraits_test.gd
git commit -m "feat(portraits): add 63-portrait catalog, deterministic routing, and Endless leader tagging"
```

---

### Task 4: Smooth Painterly Portrait Rendering, Elemental/Mood Shader & Ornate Xianxia Frames (`ui/studio.gd`, `ui/portrait.gd`, `ui/portrait.gdshader`)

**Files:**
- Create: `ui/portrait.gdshader`
- Modify: `ui/portrait.gd`
- Modify: `ui/studio.gd:14-19`
- Test: `tests/portraits_test.gd`

**Interfaces:**
- Consumes: `Portraits.pick(d)`, `Portraits.texture(entry)` from Task 3; `Data.LAWS`, `Data.STAGES`, `Look`.
- Produces:
  - `Studio.picture(d, "bust") -> Texture2D` returning smooth `320×400` portrait texture directly (no `Pixel.rig` VGA dither).
  - `Portrait` control (`ui/portrait.gd`) using `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, `ui/portrait.gdshader` uniforms (`el_color`, `el_strength`, `mood_desat`, `mood_warmth`, `realm_glow`), size-adaptive realm frames (0–1 bronze, 2 silver-jade, 3 gold + qi motes, 4+ celestial gold-jade), and cinnabar scar sigil.

- [ ] **Step 1: Add failing tests to `tests/portraits_test.gd` for `Studio.picture(..., "bust")` and `Portrait`**

Append tests asserting:
1. `test_studio_bust_is_highres_painterly`: `Studio.new().picture({"look": 1221, "law": "blade", "stage": 5, "mood": 60, "scars": [], "focus": "balanced"}, "bust")` returns a `320×400` `Texture2D` immediately (without waiting for SubViewport development frames).
2. `test_portrait_overlay_params`: calling `Portrait.overlay_params(d)` across:
   - mortal (`law == ""`, `stage == 0`, `mood == 60`, `scars == []`): `el_strength == 0.0`, `realm_tier == 0`, `mood_desat == 0.0`, `scarred == false`.
   - low-mood Foundation wood (`law == "greenwood"`, `stage == 4`, `mood == 15`, `scars == ["limp"]`): `el_strength > 0.0`, `realm_tier == 2`, `mood_desat > 0.0`, `scarred == true`.
   - Golden Core (`stage == 7`): `realm_tier == 3`, `realm_glow > 0.4`.
   - Endless realm (`stage == Data.STAGES.size() - 1` or out-of-range `stage == 999`): `realm_tier == 4`, `realm_glow > 0.7`, no crash.
   - Minimal dict `{}`: valid defaults, no crash.
3. `test_portrait_widget_sizes`: `Portrait.make(d, px)` for `px` in `[40.0, 56.0, 92.0, 128.0]` sets `custom_minimum_size == Vector2(px, px * 1.25)` and constructs its shaded `TextureRect` child cleanly with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/portraits_test.gd`
Expected: FAIL (`Studio.picture` returns `128×160` empty ImageTexture; `Portrait.overlay_params` does not exist).

- [ ] **Step 3: Create `ui/portrait.gdshader`**

Write a clean CanvasItem fragment shader with uniforms:
- `vec3 el_color = vec3(0.0)`
- `float el_strength = 0.0` (tints dark backdrop pixels & lower mist gradient only, weighted by `(1.0 - smoothstep(0.18, 0.48, luma))` plus gentle bottom vignette so painted skin & facial features stay natural and crisp)
- `float mood_desat = 0.0` (desaturates & slightly cools/darkens edges when tired/distressed)
- `float mood_warmth = 0.0` (subtle warm golden glow when `mood >= 75`)
- `float realm_glow = 0.0` (soft radial aura behind upper-center head in dark backdrop regions for Foundation/Golden Core/Endless realms)

- [ ] **Step 4: Update `ui/studio.gd` and `ui/portrait.gd`**

- In `ui/studio.gd:15-18`:
  - If `kind == "bust"`: return `Portraits.texture(Portraits.pick(d))` directly.
- In `ui/portrait.gd`:
  - Add `static func overlay_params(d: Dictionary) -> Dictionary` computing `el_color`, `el_strength`, `mood_desat`, `mood_warmth`, `realm_glow`, `realm_tier` (`0` Mortal/Qi, `2` Foundation, `3` Golden Core, `4` Nascent Soul+ — mapping safely via `Data.STAGES[clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)].realm` so Endless stages never crash), and `scarred: bool`.
  - Keep `Portrait.make(who, px)` signature identical. Inside `_ready()` (or on first sync), add a `TextureRect` child (`expand_mode = EXPAND_IGNORE_SIZE`, `stretch_mode = STRETCH_KEEP_ASPECT_COVERED`, `texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, `mouse_filter = IGNORE`) inset by 2px carrying the `ShaderMaterial` for `ui/portrait.gdshader`, plus a top overlay `Control` (or draw frame on a top-most child `_Frame` node so frame lines & corner ornaments draw cleanly *above* the `TextureRect`!).
  - Guard `_draw()` when `size.x <= 0.0 or size.y <= 0.0`.
  - Scale ornamentation cleanly:
    - `size.x < 56.0`: crisp 1.5–2px realm-colored border + tiny elemental corner pips (keeps 40–52 px cards clean and readable).
    - `size.x >= 56.0`: dark ink outer bevel, realm-tiered border (bronze → silver-jade corner brackets → double gold with corner cloud-scrolls + subtle golden qi motes → celestial gold-jade double aura), and small cinnabar scar sigil in lower-right corner when `scarred`.

- [ ] **Step 5: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/portraits_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/portrait.gdshader ui/portrait.gd ui/studio.gd tests/portraits_test.gd
git commit -m "feat(portraits): render smooth painterly portraits with elemental/mood shader and xianxia realm frames"
```

---

### Task 5: Matching *Sword & Fairy* Valley Sprites & 5 Elemental Sect Raiders (`ui/pixel.gd`, `ui/painter.gd`, `ui/studio.gd`, `ui/art.gd`, `ui/valley.gd`, `tools/bake.gd`, `art/atlas.png`)

**Files:**
- Modify: `ui/pixel.gd:10-34`
- Modify: `ui/studio.gd:18,38-46`
- Modify: `ui/painter.gd:324-555`
- Modify: `ui/art.gd:26-57`
- Modify: `ui/valley.gd:285-292`
- Modify: `tools/bake.gd:82-84`
- Regenerate: `art/atlas.png`
- Test: `tests/portraits_test.gd`

**Interfaces:**
- Consumes: `Portraits.pick(d)` from Task 3.
- Produces:
  - `Pixel.rig(px, origin, scale, fn, edge := true, dither := 0.8, levels := 17.0) -> SubViewport`
  - `Painter.map_traits(d: Dictionary) -> Dictionary` synced to `Portraits.pick(d)`
  - `Art.FOE_EL: Dictionary` (`"metal": "blade"`, `"water": "reed_sword"`, `"fire": "cinder_adept"`, `"earth": "moss_monk"`, `"wood": "kite_duelist"`)
  - `Art.foe_sprite(e: Dictionary) -> String` (checks `Art.FOE.get(e.get("kind", ""), "")`, then if `e.get("human", false)` uses `Art.FOE_EL.get(e.get("el", ""), "blade")`, else `"blade"`, and always guarantees the returned key exists in `Art.SPRITES`).

- [ ] **Step 1: Add failing tests to `tests/portraits_test.gd` for map-sprite sync and translation-safe raider sprites**

Append tests asserting:
1. `test_map_traits_sync_with_portrait`: for founding leaders (`1221`, `1035`, `1144`) and 20 varied disciple `look`s, `Painter.map_traits(d)` returns exact matching `skin`, `hair`, `style`, `soft`, `beard`, and `ribbon` from `Portraits.pick(d)`.
2. `test_raider_sprites_and_translation_safety`:
   - `Art.SPRITES` contains `"blade"`, `"reed_sword"`, `"cinder_adept"`, `"moss_monk"`, `"kite_duelist"`.
   - Founding English fighter names map to their dedicated sprite (`"Reed Court sword"` → `"reed_sword"`, `"Cinder Hall adept"` → `"cinder_adept"`, `"Mossback monk"` → `"moss_monk"`, `"Kite Pavilion duellist"` → `"kite_duelist"`, `"Iron Lotus blade"` → `"blade"`).
   - Translated / Endless-mode human raiders (`{"kind": "青云剑修", "human": true, "el": "water"}`, `{"kind": "Ninth Court sword", "human": true, "el": "fire"}`) resolve via `e.el` to `"reed_sword"` and `"cinder_adept"`.
   - Beasts (`{"kind": "Ash wolf", "human": false, "el": "metal"}`) still resolve to `"wolf"`, and unknown non-human kinds fall back safely to a valid `Art.SPRITES` key without crashing.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/portraits_test.gd`
Expected: FAIL (`Art.foe_sprite` not found; `Painter.map_traits` does not match `Portraits.pick`).

- [ ] **Step 3: Update `ui/pixel.gd` and `ui/studio.gd` for softer character sprite pixelization**

- Add `levels := 17.0` parameter to `Pixel.rig(...)` and set `m.set_shader_parameter("levels", levels)`.
- Add optional `dither := 0.8, levels := 17.0` parameters to `Studio.paint(...)` and pass `dither = 0.35, levels = 24.0` from `Studio.picture(d, pose)` for map figures (leaving buildings/tiles/atlas untouched).

- [ ] **Step 4: Upgrade `Painter.map_traits()`, `Painter.body()`, and `Painter.enemy()` in `ui/painter.gd`**

- `Painter.map_traits(d)`: delegate to `var p := Portraits.pick(d)` and return `{"skin": p.skin, "hair": p.hair, "style": p.style, "soft": p.soft, "beard": p.beard, "ribbon": p.ribbon, "mark": (int(d.get("look", 0)) / 13) % 5}`.
- `Painter.body()`: keep exact `96×80` footprint & all 8 poses (`stand`, `walk0`, `walk1`, `back_stand`, `back_walk0`, `back_walk1`, `sit`, `fight`), upgrading:
  - All 6 distinct hair silhouettes in both front and back views (`0` high martial ponytail + headband ribbons, `1` topknot + hairpin/crown, `2` long flowing loose hair, `3` twin buns + trailing ribbons, `4` half-up long hair + floral ornament, `5` swept side-tail/braid), plus flowing long beard when `t.beard`.
  - Richer *Sword & Fairy* hanfu silhouette: wider flowing sleeves, crisp crossover inner collar, fluttering waist sash + jade pendant, elemental-tinted sword blade & aura sheen when fighting/guarding.
  - High-realm cue (`Data.STAGES[clampi(int(d.get("stage", 0)), 0, Data.STAGES.size() - 1)].realm >= 3`): subtle hovering spirit-sword behind the shoulder (and soft golden qi ribbon for `realm >= 4`).
- `Painter.enemy()`: upgrade `"blade"` and add distinct visuals for `"reed_sword"` (azure/ivory lakeside scholar swordsman), `"cinder_adept"` (crimson/charcoal fire alchemist with flame blade/censer), `"moss_monk"` (ochre-stone mountain monk with prayer beads & staff), and `"kite_duelist"` (emerald-gold nimble duelist with fluttering twin ribbons & light sword).

- [ ] **Step 5: Wire `ui/art.gd`, `ui/valley.gd`, `tools/bake.gd`, and re-bake `art/atlas.png`**

- Append `"reed_sword"`, `"cinder_adept"`, `"moss_monk"`, `"kite_duelist"` to `Art.SPRITES`.
- Expand `Art.FOE`, add `Art.FOE_EL`, and implement `Art.foe_sprite(e: Dictionary) -> String`.
- In `ui/valley.gd:289-291`: use `Art.foe_sprite(e)` instead of `Art.FOE.get(e.kind, "blade")`, and key `f.show_as(Art.foe_sprite(e))`.
- In `tools/bake.gd:82`: include `"reed_sword"`, `"cinder_adept"`, `"moss_monk"`, `"kite_duelist"` in the enemy baking match arm.
- Re-bake `art/atlas.png` (using `xvfb-run` + `godot --rendering-driver opengl3 -s tools/bake.gd` if needed for offscreen GL in this VM), inspect `art/atlas.png` via `view_file` to verify every cell looks crisp and aligned.

- [ ] **Step 6: Run tests and commit**

Run:
```bash
godot --headless --import
godot --headless -s tests/portraits_test.gd
```
Expected: PASS (`0 failed`).

```bash
git add ui/pixel.gd ui/studio.gd ui/painter.gd ui/art.gd ui/valley.gd tools/bake.gd art/atlas.png art/atlas.png.import tests/portraits_test.gd
git commit -m "feat(sprites): sync 6-hairstyle Sword & Fairy valley sprites and add 5 elemental sect raiders"
```

---

### Task 6: Contact Sheet QA, Full Test Suite Verification & Claude Handoff Log (`tools/faces.gd`, `docs/changes-character-art.md`)

**Files:**
- Modify: `tools/faces.gd`
- Create: `docs/changes-character-art.md`

**Interfaces:**
- Consumes: `Portrait`, `Portraits`, `Studio`, `Art`, `tests/portraits_test.gd`, `tests/run.gd`.
- Produces: updated visual contact sheet tool (`tools/faces.gd`), full passing test evidence, and a concise Claude handoff changelog (`docs/changes-character-art.md`).

- [ ] **Step 1: Update `tools/faces.gd` to showcase painterly portraits + live overlays + matching valley sprites + 5 sect raiders**

Update `tools/faces.gd` to render a contact sheet containing:
- Row 1–2: 10 disciples + 5 founding leaders rendered through the real `Portrait` widget (testing all 5 laws, realms 0–4, low/high mood, and scars) paired with their matching `stand`/`walk0`/`back_stand`/`sit`/`fight` sprites from `Studio.picture`.
- Row 3: all 5 elemental sect raiders (`blade`, `reed_sword`, `cinder_adept`, `moss_monk`, `kite_duelist`) from `art/atlas.png`.

Run `tools/faces.gd` (via `xvfb-run` + `godot --rendering-driver opengl3 -s tools/faces.gd -- scratch/faces_check.png`) and visually inspect `scratch/faces_check.png` via `view_file`. Fix any visual misalignment, clipping, or frame/shader issue discovered.

- [ ] **Step 2: Run full repository verification suite and verify zero `sim/` diff**

Run:
```bash
godot --headless --import
godot --headless -s tests/portraits_test.gd
godot --headless -s tests/run.gd
godot --headless -s tests/run.gd -- bot 1
git diff main -- sim/
```
Expected:
- `tests/portraits_test.gd`: `0 failed`
- `tests/run.gd`: `0 failed`
- `tests/run.gd -- bot 1`: `0 failed`
- `git diff main -- sim/`: empty output (zero edits to `sim/`).

- [ ] **Step 3: Write `docs/changes-character-art.md` for Claude handoff and commit**

Write a concise, factual changelog covering:
- Branch name (`art/sword-and-fairy-characters`) and scope summary.
- Every file added (`art/portraits/*.webp`, `ui/portraits.gd`, `ui/portrait.gdshader`, `tools/process_portraits.py`, `tools/test_process_portraits.py`, `tests/portraits_test.gd`).
- Every file modified (`ui/portrait.gd`, `ui/studio.gd`, `ui/painter.gd`, `ui/pixel.gd`, `ui/art.gd`, `ui/valley.gd`, `ui/hud.gd` lines 1090/1271/1408 only, `tools/bake.gd`, `tools/faces.gd`, `art/atlas.png`).
- Explicit confirmation: **zero edits to `sim/`**, **zero new untranslated English UI strings**, and **Chinese-translation-safe enemy sprite lookup** via `Art.foe_sprite(e)` (`e.el` fallback).

```bash
git add tools/faces.gd docs/changes-character-art.md
git commit -m "docs: add character art handoff changelog and updated faces contact sheet"
```
