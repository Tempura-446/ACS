# Character Art Overhaul — Change Log & Handoff Notes

**Branch:** `art/sword-and-fairy-characters`
**Base:** `main` (`0270e41`)
**Scope:** Painterly guofeng (*The Legend of Sword and Fairy*) portrait pipeline, live elemental/realm/mood/scar portrait overlays, portrait-synced 6-hairstyle valley sprites, and 5 elemental rival sect raiders.

---

## Tandem Safety Summary (for Claude's Chinese Translation Work)

- **Zero edits to `sim/`** — verified empty via `git diff main -- sim/`.
- **Zero new untranslated user-facing English strings** — no UI labels or prose added anywhere.
- **Minimal touchpoints in `ui/hud.gd`** — only **3 single-line code calls** (`1090`, `1271`, `1408`), none of which contain English prose text, keeping rebases against translation changes trivial.
- **Chinese-translation-safe enemy sprites** — `Art.foe_sprite(e)` checks `Art.FOE` first, then resolves human raiders (`e.human == true`) by element (`e.el` via `Art.FOE_EL`), so translating fighter names like `"Iron Lotus blade"` or `"Reed Court sword"` into Chinese will never break their sprites.
- **Separate test script** — all character-art tests live in `tests/portraits_test.gd` rather than editing `tests/run.gd`.

---

## Portrait Asset Status (13 Generated, 50 Queued After Image Quota Reset)

- **Generated & bundled now (`art/portraits/`, 380 KB total, 320×400 WebP):**
  - All 5 founding rival sect leaders: `leader_iron.webp` (Gan Tieshan), `leader_reed.webp` (Ye Lianqing), `leader_cinder.webp` (Rong Baiyan), `leader_moss.webp` (Grandfather Ku), `leader_kite.webp` (Fei Qiuyue).
  - 7 of 10 Endless-Mode risen sect leaders: `leader_00.webp`–`leader_06.webp`.
  - Disciple portrait `p00.webp`.
- **Queued for next quota window (50 remaining portraits via 2×2 grids using `tools/process_portraits.py split2x2`):**
  - `leader_07.webp`–`leader_09.webp` (3 remaining Endless-Mode risen sect leaders)
  - `p01.webp`–`p47.webp` (47 remaining disciple & master portraits)
- Until those 50 WebP files are added, `Portraits.texture()` and `Portraits.visual_entry()` automatically resolve ungenerated slots to matching-gender/elder/element fallbacks from the 13 generated portraits, and valley sprites sync to the displayed portrait's exact hair/skin/style.

---

## Files Added

| File | Purpose |
| --- | --- |
| `art/portraits/*.webp` (+ `.import`) | 13 painterly guofeng 320×400 WebP portraits (5 founding leaders, 7 Endless leaders, `p00`). |
| `ui/portraits.gd` (+ `.uid`) | `class_name Portraits`: 63-slot catalog (`5` founding leaders, `10` Endless risen leaders across 5 elements, `48` disciples in gender-preserving `male`/`female`/`elder_male` buckets), deterministic `pick(d)`, `visual_entry(e)`, `texture(e)`, `tag_leader(g, face)`, and `next_look(cur)`. |
| `ui/portrait.gdshader` (+ `.uid`) | CanvasItem fragment shader adding subtle elemental backdrop mist, mood desaturation/warmth, and high-realm golden/celestial halo shimmer while preserving dark-ink contrast and natural skin tones. |
| `tools/process_portraits.py` | Python/Pillow processor: 4:5 crown-preserving crop → 320×400 Lanczos resize → warm-lacquer vignette → WebP (`process`), 2×2 sheet slicer (`split2x2`), and labeled QA contact sheets (`sheet`). |
| `tools/test_process_portraits.py` | Unit tests for `tools/process_portraits.py`. |
| `tests/portraits_test.gd` (+ `.uid`) | Dedicated Godot headless test suite for catalog integrity, founding leaders, legacy gender/elder preservation, Endless risen-leader routing, promoted disciple protection, portrait overlay params/widgets, valley sprite sync, and translation-safe raider sprite lookup. |
| `docs/superpowers/specs/2026-12-25-sword-and-fairy-character-art-design.md` | Approved design specification. |
| `docs/superpowers/plans/2026-12-25-sword-and-fairy-character-art.md` | Task-by-task implementation plan. |

---

## Files Modified

| File | What Changed |
| --- | --- |
| `ui/portrait.gd` | Replaced nearest-neighbor `Studio.picture` draw with smooth `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` `TextureRect` + `ui/portrait.gdshader`, added `overlay_params(who)`, size-adaptive ornate xianxia realm frames (bronze → silver-jade → gold + gold-leaf qi motes → celestial gold-jade), elemental jewel pip, and lower-right cinnabar scar sigil. |
| `ui/studio.gd` | `picture(d, "bust")` now returns `Portraits.texture(Portraits.pick(d))` directly (bypassing 4-bit VGA `Pixel.rig`); map figures pass softer quantization (`dither=0.35, levels=24.0`); hardened `look_key()` for Endless stages and minimal dicts. |
| `ui/pixel.gd` | Added optional `levels := 17.0` parameter to `Pixel.rig()` (default unchanged for buildings/atlas tiles). |
| `ui/painter.gd` | Synced `map_traits(d)` to `Portraits.visual_entry(Portraits.pick(d))`; expanded `body()` to 6 distinct front/back hairstyles, flowing hanfu sashes, elemental sword glow, Golden Core hovering spirit-sword, and Nascent Soul+ floating silk ribbon; added 5 distinct elemental sect raiders in `enemy()` (`blade`, `reed_sword`, `cinder_adept`, `moss_monk`, `kite_duelist`). |
| `ui/art.gd` | Appended `reed_sword`, `cinder_adept`, `moss_monk`, `kite_duelist` to `SPRITES`; expanded `FOE`, added `FOE_EL`, and added translation-safe `Art.foe_sprite(e)`. |
| `ui/valley.gd` | Enemy rendering (`lines 289–292`) now resolves sprites via `Art.foe_sprite(e)`. |
| `ui/hud.gd` | Surgical 3-line update (no prose touched): lines `1090` & `1271` wrap `Sects.leader(...)` with `Portraits.tag_leader(g, ...)`; line `1408` uses `Portraits.next_look(_new.look)` for character creation's "Another" button. |
| `tools/bake.gd` | Added the 4 new elemental sect raiders to the enemy baking arm and `GROW` (1.25 scale, softer `0.35 / 24.0` quantization). |
| `art/atlas.png` (+ `.import`) | Re-baked with the 4 new elemental sect raider sprites. |
| `tools/faces.gd` | Updated contact sheet generator to render real `Portrait` widgets (with live shader + realm frames), synced valley sprites, 44px compact thumbnails, Endless risen leaders, and all 5 elemental sect raiders. |
