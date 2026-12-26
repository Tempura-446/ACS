# Cloudroot: Sword & Fairy Character Art Overhaul — Design

**Date:** 2026-12-25
**Scope:** Project 1 of the visual/audio/map overhaul (Character Art first; Map Design next).
**Target Aesthetic:** *The Legend of Sword and Fairy* (仙剑奇侠传) — specifically lush, high-resolution painterly guofeng portraits (*Xianjian 4 / 5 / 7* brushwork, silk robes, hairpins, soft lighting) paired with refined, readable *Xianjian*-style isometric map sprites.

---

## Intent & Why

Cloudroot's current character art ([`ui/painter.gd`](file:///home/antigravity/Tempura-446/ACS/ui/painter.gd) + [`ui/pixel.gd`](file:///home/antigravity/Tempura-446/ACS/ui/pixel.gd)) draws portraits and valley figures from code-defined polygons squeezed through a harsh 4-bit VGA ordered dither. All disciples share one base face/body silhouette, 6 hair styles (which collapse to 2 silhouettes on the map), and a single human raider sprite across all five rival sects. As a result, characters feel flat and indistinguishable in menus and on the mountain.

The owner wants Cloudroot — built for purely personal use with no asset-licensing restrictions — to capture the romantic, expressive **painterly guofeng** spirit of *The Legend of Sword and Fairy*. Upgrading character art first immediately elevates every screen in the game (disciple cards, character pages, conversations, ties, family tree, rival sects, and the valley itself).

---

## Goals, Non-Goals, and Anti-Goals

### Goals
1. **Painterly Guofeng Portrait Library (`art/portraits/`) — Sized for Endless Mode**: Replace code-drawn pixelized busts with **63 curated, high-resolution painted portraits** (320×400 px, 4:5 aspect ratio, WebP) sharing one unified *Sword & Fairy* painterly art direction:
   - **48 disciple & master portraits** so multi-generation Endless runs, heirs, marriages, and large sects stay fresh:
     - **20 masculine** (`"male"`, `not is_soft and not is_elder`): young sword prodigies, stoic bladesmen, scholars, carefree wanderers, apothecaries, noble heirs, scarred veterans, martial guards, Daoist mystics, austere duelists.
     - **20 feminine** (`"female"`, `is_soft`): 17 youthful/mature cultivators (ethereal sword maidens, lotus healers, fiery crimson adepts, lively twin-bun apprentices, frost-silk senior sisters, scholar-poetesses, wood/forest mystics, graceful noblewomen, spirited duelists) plus 3 distinguished senior/matriarch cultivators.
     - **8 male elders & sages** (`"elder_male"`, `not is_soft and is_elder`): white-bearded grandmasters, stern senior masters, Daoist sages, and weathered mountain veterans.
   - **15 dedicated rival sect leader portraits**:
     - **5 bespoke founding rival sect leaders** explicitly mapped to the five founding `look` IDs in [`sim/sects.gd`](file:///home/antigravity/Tempura-446/ACS/sim/sects.gd) (preserving legacy gender/beard traits except fixing Grandfather Ku):
       - `1221` — **Gan Tieshan** (Iron Lotus, Metal): stern armored male martial conqueror (`soft=false, beard=false`)
       - `1144` — **Ye Lianqing** (Reed Court, Water): graceful female lakeside scholar-healer (`soft=true, beard=false`)
       - `1326` — **Rong Baiyan** (Cinder Hall, Fire): sharp-eyed bearded male crimson alchemist (`soft=false, beard=true`)
       - `1035` — **Grandfather Ku** (Mossback Grotto, Earth): ancient white-bearded male mountain hermit (`soft=false, beard=true`, fixing legacy `soft=true`)
       - `1067` — **Fei Qiuyue** (Kite Pavilion, Wood): breezy, mischievous young female emerald sword duelist (`soft=true, beard=false`)
     - **10 Endless-Mode risen sect leaders** (2 per element — one refined/austere and one bold/fierce across Wood, Fire, Earth, Metal, and Water) so every time a sect falls and a new one rises on that peak, its chief gets an imposing grandmaster portrait rather than recycling a junior disciple face.
2. **Crisp, Non-Dithered Portrait Presentation**: Bypass `pixel.gd`'s 4-bit VGA dither for portraits and render them with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` so brushwork and faces stay smooth from 40×50 px list thumbnails up to 128×160 px modal portraits.
3. **Live Gameplay State Overlays**: Keep portraits responsive to every dynamic field already passed in Cloudroot's face dictionaries (`law`, `stage`/realm, `mood`, `scars`, `focus`):
   - Elemental backdrop/lower-vignette mist tint matching `law` (Wood jade, Fire cinnabar, Earth amber, Metal silver, Water azure; neutral warm ink for mortals).
   - Escalating ornate xianxia portrait frames by cultivation realm (Mortal/Qi Refining bronze-lacquer → Foundation silver-jade brackets → Golden Core luminous gold + subtle floating qi motes → Nascent Soul+ transcendent celestial gold-jade aura).
   - Mood response (subtle cool desaturation & darker vignette when `mood < 30`; subtle warm radiance when `mood >= 75`).
   - Scar visual indicator when `scars` is non-empty.
4. **Deterministic, Save-Safe Assignment (Including Endless Risen Sects)**: Map `d.look` (0..9999) deterministically to a portrait within the same gender/elder bucket (`soft` and `beard` logic preserved from legacy `Painter.traits`, except explicit founding leader IDs). For newly risen sect leaders in Endless Mode, the 2 actual leader UI call sites displaying `Sects.leader(id)` (`ui/hud.gd:1090` and `ui/hud.gd:1271`) tag a shallow face copy with `"leader": true` (skipped if that `look` matches a known former disciple in `g.kin` or `Person.everyone(g)` so promoted daughter-peak heads keep their original face!). Contest of Five Peaks challengers (`ui/hud.gd:1448`) are NOT tagged as leaders and use the 48-portrait disciple cast. Existing saves, family trees (`g.kin`), and replays stay stable.
5. **Matching *Sword & Fairy* On-Map Sprites**:
   - Sync `Painter.map_traits(d)` to the selected portrait's catalog metadata (`skin`, `hair`, `hair_style`, `beard`, `ribbon`, `soft`) so every disciple walking the valley visually matches their painted portrait.
   - Upgrade `Painter.body()` with 6 distinct map hair silhouettes, richer flowing hanfu sleeves/sashes, elemental sword/guard details, subtle high-realm aura/spirit-sword cues, and softer map-sprite color quantization (cleaner silhouettes, less muddy dither).
   - Add distinct sprites for all 5 elemental sect fighter archetypes (`Iron Lotus blade`, `Reed Court sword`, `Cinder Hall adept`, `Mossback monk`, `Kite Pavilion duellist`) baked into `art/atlas.png`, mapped purely inside `ui/art.gd` and `ui/valley.gd` — and in Endless Mode, newly risen sects' `"<Name> sword"` fighters automatically use the raider sprite matching that sect's element (`Sects.ALL[g.raid_sect].el`).
6. **Clean Coexistence with Claude's Parallel Work**:
   - **Zero edits to `sim/`**. All changes live strictly in `ui/`, `art/`, `tools/`, and `docs/`.
   - Develop on a dedicated git branch (`art/sword-and-fairy-characters`).
   - Maintain a clear handoff changelog (`docs/changes-character-art.md` + detailed commit/PR notes) recording every modified/added file and behavior.

### Non-Goals
- Overhauling valley terrain, buildings, trees, or the region map (Project 2: Map Design).
- Redesigning HUD screens, menus, typography, or audio (later passes).
- Modifying `sim/` save schemas, disciple fields, or sect definitions.
- Multi-expression sprite sheets or Live2D/rigged portrait animation per character.
- Replacing the 3 beast raider sprites (`wolf`, `boar`, `lynx`) beyond minor compatibility if needed.

### Anti-Goals
- **Style drift / mismatched AI portraits**: Mixing 3D renders, chibi anime, and oil painting across the cast. Every portrait must obey one locked painterly guofeng art bible (consistent 3/4 bust angle, warm atmospheric lighting, dark-ink vignette backdrop, matching eye/line sensibility).
- **Bloated APK**: Keeping the full 63-portrait library well under ~5 MB compressed (targeting ~40–75 KB per WebP image → ~3–4 MB total).
- **Unreadable tiny thumbnails**: Portraits are displayed down to `40×50 px` on list cards (`stores_page.gd`, `halls_page.gd`, `board_page.gd`, `tree_view.gd`). Faces must sit cleanly in the upper-center framing and remain clear at small sizes without frame ornaments obscuring them.
- **Breaking existing tests or headless CI**: `godot --headless --import`, `tests/run.gd`, `tests/run.gd -- bot 1`, and `tests/shots.gd` must all pass cleanly.

---

## Constraints

- **Engine & Target**: Godot 4.8-stable (typed GDScript), Android 7.0+ 64-bit APK built by `.github/workflows/build.yml`.
- **Existing UI Call Contract**: ~15 UI files call `Portrait.make(d, px)` (with `px` between `40` and `128`, aspect `1 : 1.25`) and `valley.gd` / `peak_view.gd` call `Studio.me.picture(d, pose)` (96×80 px, feet at `(48, 72)`). Minimal face dicts (`Master.face`, `Sects.leader`, `Kin.entry.face`, `_new_sect`) supply only `{"look", "law", "stage", "mood", "scars", "focus"}` — portrait and sprite code must never assume extra disciple fields exist without `.get()` fallbacks.
- **No `sim/` Touch**: Even for rival sect leaders and fighters, leader tagging happens strictly at the 2 actual leader UI call sites in `ui/hud.gd` (`1090` sect panel, `1271` sect event dialog — NOT `1448` Contest of Five Peaks challengers) and fighter sprite lookup happens in `ui/art.gd` and `ui/valley.gd` rather than editing `sim/sects.gd`.
- **Atlas Compatibility**: `ui/art.gd` indexes `art/atlas.png` by `Art.cells()` order (10 columns, 96×128 px per cell, `FOOT = (48, 112)`). Appending new sect raider sprites to `Art.SPRITES` and re-baking `art/atlas.png` via `tools/bake.gd` keeps all existing sprite names intact.

---

## Approaches Considered

1. **Approach 1 — Curated Painted Portrait Library + Live Elemental/Realm Overlays + Matching Map Sprites *(Chosen)***
   - Bundle 63 high-res painterly guofeng portraits (48 disciples/masters + 5 founding leaders + 10 Endless-Mode risen sect leaders), bypass VGA dither on portraits, layer live Godot shader + frame overlays for `law`/realm/`mood`/`scars`, and upgrade `Painter.body()` + elemental sect raiders to sync with the portraits.
   - *Tradeoffs*: Genuine painted *Sword & Fairy* brushwork and character charm sized for multi-generation Endless play; modest ~3–4 MB APK growth; after many generations two characters can eventually share a base portrait (still differentiated by elemental tint, realm frame, and mood/scar overlays).
2. **Approach 2 — Modular Painted Paper-Doll Layers**
   - Generate transparent painted face/hair/robe/accessory layers and composite them from `d.look`.
   - *Tradeoffs*: Hundreds of combinations and dynamic outfit swaps, but generated modular parts frequently suffer seam/lighting mismatches and a stiff paper-doll look that undermines painterly guofeng cohesion.
3. **Approach 3 — Pure Code-Painted High-Res Vector Upgrade**
   - Keep everything procedural in `Painter.bust()` without image assets, removing the 4-bit dither.
   - *Tradeoffs*: Zero APK size growth, but Godot polygon curves still read as flat vector art rather than painterly *Sword & Fairy* illustration.

The owner selected **Approach 1** and asked to expand the portrait and leader pools specifically for Endless Mode.

---

## Detailed Design

### 1. Portrait Art Bible & Generation Pipeline (`art/portraits/`)

- **Format & Dimensions** *(builder-verified call)*: `320×400 px` (exact 4:5 ratio), WebP (lossy quality ~88–90, fallback PNG if headless Godot import flags any issue). Stored at:
  - `art/portraits/p00.webp` … `art/portraits/p47.webp` (48 disciple & master portraits)
  - `art/portraits/leader_iron.webp`, `leader_reed.webp`, `leader_cinder.webp`, `leader_moss.webp`, `leader_kite.webp` (5 founding sect leaders)
  - `art/portraits/leader_00.webp` … `art/portraits/leader_09.webp` (10 Endless-Mode risen sect leaders, 2 per element)
- **Shared Visual Direction**:
  - Classic *Legend of Sword and Fairy* (仙剑奇侠传) painterly Chinese xianxia/wuxia bust illustration: soft mineral-pigment brushwork, fine dark-brown ink contours, expressive warm anime-realistic eyes (not Western photorealism, not chibi), flowing layered silk hanfu collars, hairpins/jade crowns/ribbons.
  - **Framing**: 3/4 bust portrait, head and shoulders clearly framed with ~12% headroom so circular/rectangular crops and ornate corners never clip hair crowns or chins, and faces read cleanly even at `40×50 px`.
  - **Lighting & Backdrop**: Warm soft key light from upper-left, subtle luminous rim light, moody dark warm-ink / faint mountain-mist backdrop (`#1a1216`–`#2a1d22`) so every portrait integrates cleanly into Cloudroot's dark lacquer panels and accepts elemental tinting cleanly.
  - **Neutral-to-versatile robe palettes** for the 48 disciple portraits (ivory, ink-slate, muted celadon, indigo, warm parchment, deep plum, amber-bronze, vermilion accents) so elemental backdrop glows complement rather than clash with them.
  - **Grandmaster presence for the 15 leader portraits**: more ornate hairpieces/crowns, layered silk cloaks or pauldrons, commanding posture, and element-aligned accents (2 per element for the 10 Endless leaders — one refined/austere, one bold/fierce, both versatile enough for any risen sect of that element).
- **Post-Processing & QA Script**:
  - Generate portraits at `3:4` using `generate_image`, then run a small Python/Pillow script (`tools/process_portraits.py`) to standardize exact `320×400` framing, subtle edge vignette into dark lacquer tone, and WebP encoding.
  - Compile visual contact sheets of all 63 portraits (`scratch/portraits_sheet_*.png`) and inspect every portrait visually; regenerate any portrait with style drift, cropped heads, extra artifacts, or mismatched lighting before finalizing.

### 2. Portrait Catalog & Deterministic Mapping (`ui/portraits.gd`)

Create `class_name Portraits` in `ui/portraits.gd`:

- `FOUNDING_LEADERS: Dictionary` mapping exact founding leader `look` integers (`1221`, `1144`, `1326`, `1035`, `1067`) to their dedicated leader portrait metadata (`Gan Tieshan` male, `Ye Lianqing` female, `Rong Baiyan` bearded male, `Grandfather Ku` bearded male elder, `Fei Qiuyue` female — *designer's call matching legacy traits & Chinese names, with Grandfather Ku fixed*).
- `RISEN_LEADERS: Dictionary` mapping each element (`"wood"`, `"fire"`, `"earth"`, `"metal"`, `"water"`) to its 2 dedicated Endless-Mode leader entries (10 total), plus a flat list fallback if element is unset.
- `CAST: Array[Dictionary]` containing the 48 disciple portraits, partitioned strictly into three gender-preserving buckets (*designer's call to prevent any gender flip on existing saves*):
  - `"male"` (20 portraits: `p00`–`p19`, youthful & mature men)
  - `"female"` (20 portraits: `p20`–`p39`, 17 youthful/mature women + 3 senior female matriarchs)
  - `"elder_male"` (8 portraits: `p40`–`p47`, bearded male sages, stern masters, weathered veterans)
- Each entry stores:
  ```gdscript
  {
      "id": "p00",
      "file": "res://art/portraits/p00.webp",
      "bucket": "male",          # "male" | "female" | "elder_male" | "leader"
      "skin": Color("..."),      # synced to map sprite
      "hair": Color("..."),      # synced to map sprite
      "style": 0,                # 0..5 map hair silhouette matching portrait
      "soft": false,
      "beard": false,
      "ribbon": Color("..."),
  }
  ```
- `Portraits.pick(d: Dictionary) -> Dictionary`:
  1. Look up `int(d.get("look", 0))` in `FOUNDING_LEADERS`; if present, return that entry.
  2. If `d.get("leader", false)` is true (set on shallow face copies strictly at `ui/hud.gd:1090` and `ui/hud.gd:1271`, skipped if that `look` matches a known disciple/kin entry in `g.kin` or `Person.everyone(g)` so promoted daughter-peak heads keep their original face): determine element from `Data.LAWS.get(d.get("law", ""), {}).get("el", "")` and pick deterministically from the 2 element-matched entries in `RISEN_LEADERS[el]` via `absi(hash(l)) % 2` (*designer's call: avoids locking every righteous sect of the same element to a single portrait and requires no `sect_side` plumbing*; falls back to flat list if `el` is empty).
  3. Otherwise compute legacy gender/elder flags from `l = int(d.get("look", 0))`:
     - `legacy_style := (l / 20) % 6`
     - `is_soft := legacy_style >= 3`
     - `is_elder_male := (not is_soft) and ((l / 11) % 5 == 0)`
  4. Select bucket (`"female"` if `is_soft`, `"elder_male"` if `is_elder_male`, else `"male"`) and deterministically index using `absi(hash(l * 2654435761)) % bucket.size()` so consecutive or arbitrary `look` integers distribute evenly across every entry in the bucket.
- `Portraits.texture(entry: Dictionary) -> Texture2D`: lazy-loads and caches `load(entry.file)`.
- **Character Creation Polish (`ui/hud.gd`)**: In `_new_sect`, clicking **"Another"** picks a new `look` whose `Portraits.pick(...).id` differs from the current one so every tap shows a visibly new portrait.

### 3. Portrait Widget & Live Overlays (`ui/portrait.gd`, `ui/portrait.gdshader`, `ui/studio.gd`)

- **`Studio.picture(d, "bust")`** (`ui/studio.gd`):
  - For `"bust"`, directly returns `Portraits.texture(Portraits.pick(d))` instead of dispatching a 4-bit VGA `Pixel.rig` SubViewport. This also eliminates startup/UI frame stutter when scrolling long disciple lists!
  - All map poses (`"stand"`, `"walk0"`, `"walk1"`, `"back_*"`, `"sit"`, `"fight"`) continue through `Studio.paint(...)` / `Painter.body(...)`.
- **`ui/portrait.gdshader`**:
  - Applied via a lightweight `ShaderMaterial` inside `Portrait` (or on a child `TextureRect` so `Portrait._draw()` can draw crisp vector frames over the shaded image — using a child `TextureRect` or shader on `Portrait` keeps rendering trivial and works cleanly with Godot's CanvasItem pipeline).
  - Uniforms driven from `d`:
    - `el_color: vec3` + `el_strength: float` (0.0 for mortals; subtle atmospheric mist tint along lower edge & dark background pixels without washing out skin tones).
    - `mood_desat: float` (0.0 normal, ~0.28 when `mood < 30`) and `mood_warmth: float` (subtle golden lift when `mood >= 75`).
    - `realm_glow: float` (0.0 for Mortal/Qi, 0.25 Foundation, 0.55 Golden Core, 0.85 Nascent Soul+ — adds a gentle luminous upper-rim halo in the darker backdrop regions).
- **Ornate Xianxia Frames & Indicators (`ui/portrait.gd`)**:
  - Uses `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` on the portrait texture.
  - Scales frame ornamentation cleanly based on `size.x` (simplified crisp border at `size.x < 56` so 40–52 px thumbnails stay clean; full corner cloud-brackets, inner hairline, and subtle golden qi motes at `size.x >= 56`).
  - Realm tiers:
    - Realm 0–1 (Mortal / Qi Refining): dark ink bevel + warm bronze border (`Look.LINE`).
    - Realm 2 (Foundation): bronze-and-jade corner brackets + subtle elemental accent dot/trim.
    - Realm 3 (Golden Core): gold frame (`Look.GOLD`), corner cloud-scroll ornaments, subtle halo glow and delicate floating golden motes.
    - Realm 4+ (Nascent Soul & Endless realms): double gold-and-celestial-jade frame with richer aura glow.
  - Scar mark: if `d.get("scars", []).size() > 0`, draw a small, readable cinnabar scar sigil in the lower-right corner (or subtle cheek-edge badge at large sizes) so scars remain legible without painting over the illustrated face.

### 4. Matching *Sword & Fairy* On-Map Sprites (`ui/painter.gd`, `ui/studio.gd`, `ui/art.gd`, `ui/valley.gd`, `tools/bake.gd`)

- **Portrait ↔ Map Sync**:
  - `Painter.map_traits(d)` delegates to `Portraits.pick(d)` to obtain `skin`, `hair`, `style` (0..5), `soft`, `beard`, and `ribbon`. Every character on the valley map automatically matches their painted portrait's hair color, hairstyle, skin tone, and gender/elder look.
- **Refined Map Figure Quality (`ui/studio.gd`, `ui/pixel.gd`)**:
  - Keep exact `96×80` sprite size and `(48, 72)` foot anchor so all placement, y-sorting, shadows, and child scaling in `ui/valley.gd` and `ui/peak_view.gd` work untouched.
  - Pass softer quantization parameters to `Pixel.rig` for character sprites (`levels = 24.0`, `dither = 0.35`, dark crisp outline kept) so *Sword & Fairy* robe folds, hair highlights, and sashes look crisp instead of gritty.
- **Expanded Map Figure Details (`ui/painter.gd` `body()`)**:
  - **6 distinct hair silhouettes** (front & back views):
    - `0`: High martial ponytail + flowing headband ribbons
    - `1`: Scholar/daoist tied topknot + jade/gold hairpin & crown
    - `2`: Long loose flowing hair cascading down the back
    - `3`: Twin buns with trailing ribbons
    - `4`: Long half-up hair with side floral ornament & trailing silk
    - `5`: Swept side-tail / loose braid + elder long beard support when `beard == true`
  - **Richer *Sword & Fairy* robes**: Flowing layered hanfu hem, crisp white inner crossover collar (`交领`), wider tapered sleeves with elemental trim, fluttering waist sash + jade pendant, and subtle elemental tint on the guard/fight sword blade.
  - **High-realm visual distinction**: Golden Core+ (`realm >= 3`) disciples gain a subtle glowing spirit-sword hovering behind the shoulder or a delicate golden qi halo ribbon behind them on the map so masters and elders look unmistakably immortal in the valley.
- **5 Distinct Elemental Sect Raiders (`ui/painter.gd`, `ui/art.gd`, `ui/valley.gd`, `tools/bake.gd`, `art/atlas.png`)**:
  - Add 4 new raider sprites alongside `"blade"` in `Art.SPRITES` and `Art.FOE`:
    - `"Iron Lotus blade"` / Metal → `"blade"` (upgraded iron-gauntlet & bamboo-hat conqueror)
    - `"Reed Court sword"` / Water → `"reed_sword"` (azure-and-white lakeside scholar swordsman)
    - `"Cinder Hall adept"` / Fire → `"cinder_adept"` (crimson-and-charcoal fire alchemist with flame censer/blade)
    - `"Mossback monk"` / Earth → `"moss_monk"` (ochre-and-stone mountain monk with prayer beads/staff)
    - `"Kite Pavilion duellist"` / Wood → `"kite_duelist"` (emerald-and-gold nimble duelist with twin ribbons & light sword)
  - In `ui/valley.gd`, when drawing an enemy whose `e.kind` isn't directly in `Art.FOE` (such as an Endless-mode risen sect's `"<Name> sword"`), look up `Sects.ALL[g.raid_sect].el` (when `g.raid_sect` is active) and select the matching elemental raider sprite via `Art.FOE_EL`, falling back to `"blade"`.
  - Re-bake `art/atlas.png` using `tools/bake.gd`.

### 5. Contact Sheet, Verification & Handoff

- **Update `tools/faces.gd`**: Render a side-by-side contact sheet displaying the painterly portraits (rendered through `Portrait` with varied laws, realms 0–4, low/high mood, and scars) alongside their matching `stand`/`walk0`/`back_stand`/`sit`/`fight` map sprites, plus the 5 rival sect leaders & raiders.
- **Verification**:
  - Run `godot --headless --import` to ensure all new WebP portraits and updated `art/atlas.png` import cleanly without warnings or errors.
  - Run `godot --headless -s tests/run.gd` (full rule suite) and `godot --headless -s tests/run.gd -- bot 1` (end-to-end playthrough).
  - Run `tools/faces.gd` and visually inspect the generated contact sheets using `view_file`.
- **Change Tracking for Claude (`docs/changes-character-art.md`)**:
  - Document every file added/modified, exact API changes (e.g., `Portraits` class, `Studio.picture(..., "bust")`, `Art.SPRITES`/`Art.FOE`), and confirm `sim/` was not modified.

---

## Left to the Builder

- Exact image-generation prompts and iterative visual QA/regeneration of individual portraits to enforce style lock.
- Exact shader blend coefficients in `ui/portrait.gdshader` so elemental tinting and mood shading feel atmospheric without muddying skin tones.
- Exact vector control points for the 6 map hairstyles, high-realm floating spirit sword/ribbon, and 4 new sect raider sprites in `ui/painter.gd`.
- Exact WebP compression quality (88–92) and whether PNG is needed if Godot 4.8 headless import requires it.
- Exact ornament geometry and scaling thresholds in `ui/portrait.gd`.
