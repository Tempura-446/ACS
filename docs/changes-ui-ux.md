# UI, GUI & UX Overhaul (`gemini/ui-ux-overhaul`)

Handoff summary for Claude and owner review. All changes were built on `origin/main` v0.18.1 (`db063bf`) with **zero changes under `sim/`** (`git diff origin/main -- sim/` is 0 bytes).

## Summary of Changes

### 1. Visual Design System & Icons
- `ui/look.gd`
  - Cached `Look.board(bg, pad)` antique lacquer brocade texture with warm gilded bevel, dark ink inner hairline, and corner studs (zero per-frame `Image` allocation).
  - Updated `Look.box(...)` to honor `radius` (`0..6`) with anti-aliasing when rounded.
  - Added semantic style tiers: `card_box`, `primary_box`, `pill_box`, `well_box`, `badge_box`, `float_btn_box`, `bar_bg`, `bar_fill`, and updated `Look.theme()`.
  - Preserved `Look.heat(t)` (v0.18.0 climate warmth ramp).
- `ui/icon.gd`
  - Added `Icon.KINDS` and 12 crisp 24×24 navigation, map, and placement icons: `back`, `prev`, `next`, `chevron`, `home`, `zoom_in`, `zoom_out`, `nudge_nw`, `nudge_ne`, `nudge_sw`, `nudge_se`, `repeat`.

### 2. Pure UX Helpers & Simplified Chinese Parity
- `ui/ui_kit.gd` (+ `ui/ui_kit.gd.uid`)
  - `UiKit.nav_counts(g)` — strict actionable badge routing across `people`, `board`, `world`, `stores`, and `build` with no phantom counts or cross-tab double counting.
  - `UiKit.BUILD_CATS` / `UiKit.PAINT_CATS` / `build_category` / `room_matches_category` / `paint_tools_for` / `paint_category_of`.
  - `UiKit.material_synergy` (matching `FengShui.score` Wu Xing rules) and `UiKit.best_material`.
  - `UiKit.nudge_ghost` (bounds-clamped) and `UiKit.step_disciple` (skips dead/departed disciple IDs).
  - `UiKit.divider`, `UiKit.badge_label`, `UiKit.badge_pill`.
- `lang/zh.tsv`
  - Added 20 idiomatic xianxia Simplified Chinese translations for all new UI labels, filters, Settings sections, and placement controls. Verified `ENGLISH LEFT 0` on `ZH=1` screenshot runs.

### 3. Navigation, Settings Split, Sticky Disciple Header & Floating Map Controls
- `ui/hud.gd`
  - **Sheet Back stack (`_history`, max depth 8)**: `←` header button and Android/Esc `Hud.back()` pop parent sheets cleanly; `_open_seq` skips stale frames if a disciple/room disappeared; root nav taps clear history via `_reset_root()`.
  - **Settings split**: Top bar adds a 44×44 Settings gear button opening a dedicated 4-section `Settings` sheet (`Audio`, `Display`, `Day pace`, `Sect & Game`) preserving all v0.18.0 toggles (`Simple effects`, `Climate` `%d°` displays). `Chronicle` is now clean with pinned `All | Important` filter pills and a `Settings` shortcut.
  - **Disciple ergonomics**: Sticky `pinned` sub-header inside sheets holds the recessed identity well (`72px` portrait + HP) and a balanced 2-row 4+3 pill tab grid (`Self | Qi | Work | Ties` / `Talk | Gear | Life`) fitting `432px` portrait width in both EN and ZH. Header `‹ / ›` arrows cycle disciples without pushing duplicate Back frames.
  - **Top bar & bottom nav**: Tappable top resource strip opens `Stores → Goods`; Goal header shows an unmistakable expand/collapse chevron; bottom nav icons display live cinnabar count badges refreshed on the `0.15s` HUD tick.
  - **Floating `map_bar`**: Right-edge one-handed rail (`Qi sight`, `Center on sect`, `Zoom +`, `Zoom −`) respecting safe area, registered in `Hud.covers(p)`, and auto-hidden on modals and expanded portrait sheets.
  - **Categorized Build & Paint**: `Build` pins `All | Living | Qi | Craft | Defense | Grounds`, keeps a compact quick-action row (`Qi sight`, `Shape the grounds`, `Formation flags`) at top of `All`, and collapses locked rooms into `Upcoming (%d)`. `Shape the grounds` groups tools under `Floors | Walls | Decor | Remove`.
  - **Building placement**: Auto-selects non-stifling affordable material via `UiKit.best_material`, shows `+` / `−` Wu Xing synergy indicators on material chips, adds a 4-button isometric nudge pad (`↖ ↗ ↙ ↘`), and adds a `Keep placing` toggle (off by default; auto-exits with toast when stock runs out).
- `ui/main.gd`
  - Added `zoom_step(k: float)` and `center_sect()` for the floating map rail.

### 4. Tests & Screenshot Selector Update
- `tests/ui_ux_test.gd` (+ `tests/ui_ux_test.gd.uid`)
  - 210 headless assertions covering style tiers/caching, all 12 new icons, `UiKit` routing/synergy/nudging/cycling, Chinese translations, Back stack & stale-disciple safety, Chronicle/Settings split, floating `map_bar` `covers(p)` & auto-hide, categorized Build/Paint, and `Keep placing` repeat/exit.
- `tests/shots.gd`
  - 1-line addition in `ranks()` (part `n`, line 1099): taps `Settings` after `Chronicle` before tapping `Long days`.

## For Claude

- No `sim/` files were touched.
- In `ui/hud.gd`, `section(text: String)` now returns `Control` (a `VBoxContainer` containing the gold header `Label` and a gilded `UiKit.divider()`) rather than a bare `Label`. All existing callers only add it to a container.
- The `tests/shots.gd` update in `ranks()` reflects moving day-pace buttons from `Chronicle` to `Settings`.
- Design spec and implementation plan live at `docs/superpowers/specs/2026-12-26-ui-ux-overhaul-design.md` and `docs/superpowers/plans/2026-12-26-ui-ux-overhaul.md`.
