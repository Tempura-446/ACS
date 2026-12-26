# Cloudroot UI, GUI & UX Overhaul — Design Specification

**Date:** 2026-12-26
**Branch:** `gemini/ui-ux-overhaul` (branched from `origin/main` v0.18.1 `db063bf`)
**Scope:** Mobile-first usability, navigation, visual hierarchy, building placement, and map camera controls across Cloudroot's HUD and shared UI chrome.

---

## 1. Intent & Why

With Cloudroot's 63 painterly Sword & Fairy portraits and 24-bit seasonal Shan-Shui maps now merged on `main` (v0.18.1), the visual world looks rich—but daily mobile play is still slowed down by the interface:

1. **Navigation friction & dead-ends:** All 13 settings, pace, language, battery, and save buttons sit in a giant block at the top of **Chronicle**, pushing the event log off-screen. Navigating into nested views (e.g. `Disciples → Disciple → Realms`, or `Room → Stores`) has no Back button—closing drops you back to the valley. Checking multiple disciples requires closing and reopening the list for each one.
2. **Cramped sheets & flat visual hierarchy:** The Disciple sheet squeezes 7 tabs (`Self | Qi | Work | Ties | Talk | Gear | Life`) into one tight row that scrolls away with the portrait header. **Build** is an uncategorized list with a raw comma-separated paragraph of locked rooms, and **Shape the grounds** dumps 16+ chips into one overflowing wall. Almost every panel, button, card, toggle, and info box shares the same flat 0-radius dark-brown rectangle (`Look.box`), making clickable actions hard to distinguish at a glance.
3. **Map & building placement friction:** There are no one-handed map controls (Center Home, Qi Sight toggle, or Zoom `−/+`). Dragging a building ghost under a thumb makes exact 1-tile Feng Shui placement fussy, building multiple rooms forces reopening Build every time, and material chips don't signal elemental synergy (`+` / `−`) before tapping.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- Make every core mobile loop—navigating sheets, inspecting multiple disciples, checking notifications, building/painting, and panning/zooming the map—fast and comfortable one-handed.
- Establish clear xianxia visual hierarchy (ornate lacquer sheets, elevated tappable cards, unmistakable gold primary CTAs, crisp jade/gold active pills, recessed non-interactive info wells) aligned with the painterly *Legend of Sword and Fairy* tone.
- Keep **English and Simplified Chinese (`ZH=1`)** 100% translated (`ENGLISH LEFT 0`) and preserve all v0.18.1 features (Climate `%d°` readouts, `Simple effects` toggle, painted portraits, and `Pictures` overrides).
- Keep code modular (`ui/look.gd` + new `ui/ui_kit.gd` + `ui/icon.gd`) with surgical hooks in `ui/hud.gd` and `ui/main.gd` to minimize future merge friction with Claude's gameplay releases.

### Non-Goals
- Rewriting the internal layouts of all 25+ `ui/*_page.gd` sub-pages (they automatically inherit the upgraded `Look` theme, sticky headers, and sheet Back stack).
- Modifying any simulation rules under `sim/`.
- Audio synthesis or soundtrack overhaul (handled in the separate follow-up Audio project).

### Anti-Goals
- **Never break existing automated UI tests or screenshot selectors:** `tests/shots.gd` presses buttons by visible text (`"Build"`, `"Dormitory"`, `"Find a spot"`, `"Build here"`, `"Qi sight"`, `"Disciples"`, `"Work"`, `"Life"`, `"Stores"`, `"Chronicle"`, `"World"`, `"Missions"`, `"Show me"`). Every one of those labels and default flows must keep working out of the box.
- **Never shrink touch targets below `44×44` px** or leave raw untranslated English strings in Chinese mode.
- **Never crowd the valley viewport** with permanent opaque sidebars; floating map controls must stay compact, translucent, and auto-hide during modals/placement when appropriate.

---

## 3. Constraints

1. **Base version:** `origin/main` v0.18.1 (`db063bf`), including v0.18.0 Climate (`Climate.outside`, `Climate.reading`, `Look.heat`) and `WarLight.simple` (`"Simple effects"`).
2. **Ownership authorization & zero `sim/` edits:** Per `AGENTS.md` ("The owner decides"), the repo owner explicitly authorized Approach 2 on `gemini/ui-ux-overhaul`, including surgical updates to `ui/look.gd`, `ui/hud.gd`, `ui/main.gd`, `lang/zh.tsv`, and a 1-line update to `tests/shots.gd` (part `n`, where day-pace buttons move from Chronicle to Settings). Zero edits under `sim/`.
3. **Bilingual parity (`Zh`):** Every new English text string shown on screen must have a matching xianxia-toned Simplified Chinese entry in `lang/zh.tsv`, verified via `ZH=1` `tests/shots.gd` reporting `ENGLISH LEFT 0`.
4. **Responsive layout (`432×936` portrait & wide landscape):** Portrait `content_scale_size` is `432×936` (`404px` usable width inside a `14px`-padded sheet). All pinned headers, tab rows, and action bars must fit within `404px` without clipping, and adapt cleanly to `wide == true` landscape while respecting Android `DisplayServer.get_display_safe_area()`.
5. **Performance:** All `Look` styleboxes and icons are cached once (no per-frame `Image` allocation). `Hud._process` badge calculations run on the existing `0.15s` throttle tick, never per-frame.

---

## 4. Approaches Considered

| Approach | Summary | Tradeoff | Decision |
| --- | --- | --- | --- |
| **1. Visual Skin & Icon Polish Only** | Strict `AGENTS.md` Gemini-only files (`art/pictures/`, `ui/icon.gd`, `ui/medal.gd`), hand UX spec to Claude. | Zero merge risk, but fixes none of the real usability bottlenecks until Claude implements them. | Rejected |
| **2. Focused Mobile UX, Map Controls & Visual Hierarchy Overhaul** | Upgrade `ui/look.gd`, `ui/icon.gd`, add `ui/ui_kit.gd`, and wire surgical navigation, sticky-tab, Settings split, Build/Paint categorization, map rail, and placement nudge/repeat hooks in `ui/hud.gd` & `ui/main.gd`. | Touches `ui/hud.gd`, `ui/look.gd`, `ui/main.gd`, and `lang/zh.tsv` (authorized by owner; kept modular + documented in `docs/changes-ui-ux.md`), while directly fixing all three user pain areas cleanly. | **Selected** |
| **3. Full 25-Page Layout Rewrite** | Re-architect `hud.gd` and every `ui/*_page.gd` into a custom multi-column drawer framework. | High merge-conflict surface across 26+ files Claude actively updates; slow to ship and verify. | Rejected |

---

## 5. Detailed Design

### 5.1 Visual Design System & Icons (`ui/look.gd`, `ui/icon.gd`, `ui/ui_kit.gd`)

#### Layered Xianxia Style Hierarchy (`ui/look.gd`)
Replace single-style flat `0px`-radius boxes with explicit, cached semantic style helpers while keeping backward compatibility for `Look.box(...)` and `Look.board(...)`:
- **`Look.box(bg, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0)`**: Respect subtle corner rounding (`radius` clamped to `0..6` px, `anti_aliasing = true`) and optional crisp top/bottom bevel contrast instead of forcing `set_corner_radius_all(0)` everywhere.
- **`Look.board(bg := LACQUER, pad := 14)`**: Cache the generated 64×64 9-slice lacquer texture by `(bg, pad)` so reopening sheets/modals never regenerates pixels. Refine the pixel weave into an antique brocade lattice with warm gilded inner hairline and subtle bronze corner studs.
- **New semantic style helpers in `ui/look.gd`** (used by `Look.theme()` and `Hud` / `UiKit`):
  - `Look.card_box(pressed := false)` — elevated dark mahogany (`RAISED`) with 4px corners, bronze border (`LINE`), brighter top border highlight (`border_width_top = 2`, lighter bronze) to signal tappability; subtle warm gold wash when pressed.
  - `Look.primary_box(state := "normal")` — antique gold (`GOLD` / lightened on hover / darkened on press) with 5px corners and dark lacquer bottom shadow edge (`border_width_bottom = 2`), dark `INK` bold text.
  - `Look.pill_box(active := false)` — compact 6px-rounded toggle pill: active uses rich jade (`MALACHITE.darkened(0.12)`) with `GOLD` 1.5px border; inactive uses quiet recessed dark lacquer (`INK.lightened(0.12)`) with subtle `Color(LINE, 0.45)` border.
  - `Look.well_box(pad := 10)` — recessed dark ink well (`Color(INK, 0.72)`) with muted hairline border (`Color(LINE, 0.3)`) for non-interactive summaries, stats, and progress containers so users immediately distinguish *read* from *tap*.
  - `Look.badge_box(bg := CINNABAR)` — circular/pill counter badge (`radius = 9`, compact padding `2..6px`) for bottom-nav alerts.
  - `Look.bar_bg()` / `Look.bar_fill(color)` — 3px-rounded progress track (`INK` with subtle bronze rim) and bright rounded fill.
- **Section headers (`Hud.section`)**: Pair the gold heading label with a thin horizontal antique-bronze divider rule (`Color(LINE, 0.35)`, 1px) underneath so sections scan cleanly without walls of uniform text.

#### New Crisp 24×24 Pictograms (`ui/icon.gd`)
Extend `Icon._draw()` with clean geometric 24×24 icons (respecting `color` and existing `Pictures.find` overrides):
- `"back"` (left arrow `←`), `"prev"` (`‹`), `"next"` (`›`), `"chevron"` (small right disclosure chevron `›`),
- `"home"` (small upturned-eave sect pavilion silhouette for recentering camera),
- `"zoom_in"` (`+` inside subtle circle/ring), `"zoom_out"` (`−` inside subtle circle/ring),
- `"nudge_nw"`, `"nudge_ne"`, `"nudge_sw"`, `"nudge_se"` (exact isometric diagonal arrows for 1-tile building nudges),
- `"repeat"` (looping twin arrows for `Keep placing`).

---

### 5.2 Navigation, Settings Split, Back Stack & Nav Badges (`ui/hud.gd`, `ui/ui_kit.gd`)

#### A. Dedicated Settings Sheet (Decluttering Chronicle)
- **Top HUD bar**: Add a `44×44` **Settings (`gear`)** button on the right end of the top date/speed row (tightening speed buttons to `44×44` so `when` + 4 speed buttons + `gear` fit cleanly inside `432px` portrait width).
- **Chronicle sheet (`show_log`)**: Remove the 13-button settings/pace wall from the top of Chronicle. Replace it with a slim 1-row bar: filter chips **`All`** / **`Important`** (`tone != "info"`) + a compact **`Settings`** button (with gear icon) so v0.18.0's `"Chronicle turns them off"` toast remains discoverable. Immediately below that row starts `"Day N"` and the scrollable chronicle entries.
- **Settings sheet (`show_settings`)**: Opens a clean grouped sheet (`_sheet_kind = "settings"`) organized into 4 clear sections:
  1. **Audio**: `Music on/off`, `Sounds on/off`
  2. **Display**: `Large text`, `Save battery`, `Simple effects`, Language (`Zh.other()`)
  3. **Day pace**: `Short days`, `Long days`, `Very long days` + the dynamic seconds-per-day readout
  4. **Sect & Game**: `Annals`, `Voices`, `How things work`, `Updates`, `Save and leave`
- **Test update (our call):** Update `tests/shots.gd` part `n` (`ranks()`) by 1 line to tap `"Settings"` after `"Chronicle"` before pressing `"Long days"`, so automated screenshot verification tests the real Settings sheet too.

#### B. Sheet Navigation Back Stack (`_history`)
- Maintain `_history: Array[Callable] = []` in `Hud` (max depth 8) plus `_current_opener: Callable` storing how to reopen the current sheet.
- **When opening a sheet**:
  - Top-level bottom-nav taps (`Build`, `Disciples`, `Missions`, `World`, `Stores`, `Chronicle`) and `Settings` **reset `_history.clear()`** (clean root navigation).
  - Drilling from an already-open sheet into a child sheet (`Disciples → Disciple`, `Disciple → Law / Core / Spell`, `Room → Stores / Furnace / Beasts / Cell / Soul`, `Build → Flags`, `Chronicle → Settings → Annals / Lessons`) **pushes the previous `_current_opener`** onto `_history` (avoiding consecutive duplicates when switching disciples via `‹ / ›` or toggling tabs).
- **Header `←` Back button**: Whenever `_history` is non-empty, display a `44×44` **`back`** icon button to the left of the sheet title. Tapping it pops and invokes the parent opener (with `_suppress_push = true`).
- **Hardware / Escape Back (`Hud.back()`)**: Pops `_history` if non-empty before closing the sheet.
- `close_sheet()` clears `_history` and `_current_opener`.

#### C. Disciple `‹ / ›` Quick Switcher
- Whenever `show_people()` renders the disciple list, cache the visible ordered disciple IDs in `_people_order: Array[int]` (defaulting to `g.disciples.map(id)` if opened directly from the valley).
- Inside `open_disciple(id)`: if `_people_order.size() > 1` (and contains `id`), show two `44×44` icon buttons (`"prev"` `‹` and `"next"` `›`) in the sheet header beside `? / ^ / ×`.
- Tapping `‹` or `›` opens the adjacent disciple (wrapping around cleanly), preserves the active `_tab` (`Self/Qi/Work/Ties/Talk/Gear/Life`), preserves `_history` without pushing duplicate disciple frames, and smoothly focuses the valley camera on the new disciple.

#### D. Actionable Live Bottom-Nav Badges & Tappable Top Resource Strip
- **Bottom-nav badges (`UiKit.nav_counts(g)`) — (our call: strict actionable routing, zero phantom badges):** Every `Steward.asks(g)` entry is routed strictly to the bottom-nav tab where the player can actually inspect/resolve it:
  - `"people"`: deduplicated count of disciples with an ask (`a.to >= 0` or `a.to == -13` Golden Core), ready for a breakthrough (`Cultivation.can_break(d)`), or at a path fork (`d.stage >= 4 and not d.path`), plus master-card asks (`a.to in [-5, -6]` Gate/Heir, resolved via `Disciples → You`).
  - `"board"`: count of asks actually resolved on `board_page.gd` (`a.to in [-3, -4]`: Orders and Posts/payday).
  - `"world"`: deduplicated count of threatened player sites (`s.threat and s.owner == "us"`), stranded/captive trips (`t.stage == "lost"`), and world asks (`a.to == -2`).
  - `"stores"`: count of asks resolved under Stores (`a.to in [-8, -9, -12]`: Treasures/Beasts/Refining).
  - `"build"`: count of formation flag asks (`a.to == -10`).
  - Desk-only / valley-room asks (`-7`, `-11`, `-14`, `-15`, `-16`) stay surfaced by the existing top alert chips rather than inflating an unrelated nav badge.
  - Display a compact cinnabar-red pill badge (e.g. `2`, or `9+` if `> 9`) anchored to the upper-right of the nav icon when `count > 0`, while preserving the gold unlock pulse for newly revealed tabs.
- **Tappable Top Resource Strip**:
  - Wrap the 6-resource (`Data.RES`) row in a clean borderless interactive hit strip so tapping it jumps directly to `stores.show("Goods")`, keeping the top bar single-row and unclipped on `432px` phones.
- **Sleeker Goal Banner**: Add a subtle right-aligned `▾` / `▸` chevron icon to the Goal strip header so players immediately realize it collapses and expands on tap; keep the collapsed height a tidy `40px`.

---

### 5.3 Sticky Sheet Headers, 2-Row Disciple Tabs & Categorized Build/Paint (`ui/hud.gd`, `ui/ui_kit.gd`)

#### A. Sticky Sub-Header Slot in `_open_sheet`
- Add a `pinned: VBoxContainer` container directly between the sheet title bar and the `ScrollContainer`.
- Most sheets leave `pinned` empty (zero overhead, zero visual change for all 25 sub-pages).
- Sheets that benefit from persistent context—**Disciple detail** and **Build**—populate `pinned` so key controls stay anchored while the list scrolls underneath.

#### B. Disciple Sticky Header + 2-Row Pill Tab Grid (Our Call: Zero Horizontal Clipping on `432px`)
- Inside `open_disciple(id)`, render into `pinned`:
  1. Compact **Identity Row**: `72px` framed painterly `Portrait` + realm title (`Foundation, early 筑基初期`), rank/path, live current activity, and slim crimson Health bar.
  2. **2-Row Balanced Pill Tab Grid (`4 + 3`):**
     - Row 1: `Self | Qi | Work | Ties` (4 equal `SIZE_EXPAND_FILL` pills, `~96×40px` each inside `404px`)
     - Row 2: `Talk | Gear | Life` (2 or 3 equal `SIZE_EXPAND_FILL` pills when Gear is hidden/visible, `~130×40px` each)
     - Styled with `Look.pill_box(active)` so the active tab is unmistakably highlighted in jade + gold.
- Result: Every single one of the 7 tabs fits comfortably inside `432px` portrait width with huge thumb targets in both English and Chinese, zero hidden off-screen tabs, `tests/shots.gd` `press("Life")` works untouched, and the portrait + tabs stay pinned while scrolling.

#### C. Categorized Build Menu (`show_build`)
- Pin a compact category filter row in `pinned` with state var `_build_cat := "All"` (fitting cleanly across `404px` as a 2-row or compact 6-chip `HFlowContainer` of `All | Living | Qi | Craft | Defense | Grounds`):
  - **`All`** (default — preserves `tests/shots.gd` immediate `press("Dormitory")` and `press("Qi sight")`!)
  - **`Living`**: `dorm`, `kitchen`, `field`, `garden`, `infirmary`, `cellar`
  - **`Qi`**: `hall`, `library`, `alchemy`, `frost`, `kiln`, `altar`, `ancestral`
  - **`Craft`**: `forge`, `loom`, `treasury`, `market`, `den`
  - **`Defense`**: `tower`, `stage`, `cell`
  - **`Grounds`**: `Qi sight`, `Shape the grounds`, `Formation flags`
- Any unknown/future room type added by Claude in v0.19+ automatically falls into `All` + `Craft` (safe fallback, zero crashes).
- **Quick-action strip at the top of `All` (our call):** Keep a compact 1-row quick-action bar at the very top of `All` containing **`Qi sight`** (with eye icon, lighting up gold when active), **`Shape the grounds`** (when `g.goal > 0`), and **`Formation flags`** (when `Flags.open(g)`). This takes just ~`48px` vertically so unlocked room cards start immediately below it AND `tests/shots.gd:217` `press("Qi sight")` works untouched! (In `Grounds` mode, render them as full descriptive cards.)
- Collapse locked rooms behind a clean expandable **`Upcoming (%d)`** disclosure card (`_locked_open`, default collapsed) instead of a dense comma-separated paragraph.

#### D. Categorized "Shape the grounds" Paint Bar (`start_paint`)
- Keep formation flagging (`flagging == true`) clean as its 5 elemental flags + `Remove` + `Formations` + `Done`.
- For regular ground shaping (`flagging == false`), replace the 16+ overflowing chips with a compact 3-tab selector (`_paint_cat`: **`Floors`** | **`Walls`** | **`Decor`**) plus **`Remove`**:
  - `Floors`: `Data.FLOORS.keys()` (slate, jade, sand, carpet, timber, brick, stone, bronze)
  - `Walls`: `wall` (plus `Mirror on/off` toggle right beside it)
  - `Decor`: `Data.DECOR.keys()` (pagoda, blossom, lion, brazier, basin, etc.)
- Switching paint category automatically activates the first tool in that category (unless `"erase"` is active). The bar stays 2–3 rows tall maximum so 75%+ of the valley remains visible while painting.

---

### 5.4 Floating Map Controls & Building Placement Ergonomics (`ui/hud.gd`, `ui/main.gd`, `ui/ui_kit.gd`)

#### A. Floating Map-Edge Quick Toolbar (`map_bar`)
- Add a compact vertical `VBoxContainer` (`map_bar`, separation `6`) anchored to the right edge of the valley (above `sheet` / `place` / `nav`, below `top` + `alerts`, respecting Android right safe area `r`):
  - **`Qi sight`** (`44×44` icon button using `"sight"`): toggles `hud.toggle_sight()`; glows with gold border & icon when `valley.want_sight` is ON.
  - **`Center`** (`44×44` icon button using `"home"`): smoothly centers the camera on `World.center(g)` at default zoom (`main.center_sect()`).
  - **`Zoom +`** (`44×44` icon button using `"zoom_in"`): calls `main.zoom_step(1.28)` around viewport center.
  - **`Zoom −`** (`44×44` icon button using `"zoom_out"`): calls `main.zoom_step(1.0 / 1.28)` around viewport center.
- Auto-hide `map_bar` while `modal` is open or when a full-height sheet (`_tall and not wide`) covers the valley; keep it visible during normal valley play AND during building placement (`place.visible`) so you can zoom/toggle Qi Sight while placing.
- Register `map_bar` inside `Hud.covers(p)` so taps on it never select ground tiles underneath.
- Add two tiny methods to `ui/main.gd`:
  - `func zoom_step(k: float) -> void`: zooms around `get_viewport().get_visible_rect().size * 0.5` via existing `_zoom(k, centre)`.
  - `func center_sect() -> void`: sets `cam.zoom = Vector2(1.0, 1.0)` and focuses on `Vector2(World.center(g))` via `focus_on(..., true)`.

#### B. Upgraded Building Placement Bar (`start_place`, `ghost_moved`)
- **Smart Default Material**: In `start_place(type)`, if the room has an element (`Data.ROOMS[type].el != ""`), and the current `_mat` cannot be afforded OR stifles the room's element (`Elements.stifles(mat_el, room_el)`), auto-pick the first affordable material that feeds or matches the room's element (falling back to `"timber"` if none). Players can still tap any of the 5 materials freely.
- **Element Synergy Hints on Material Chips**: On each material chip (`Timber`, `Brick`, `Stone`, `Bronze`, `Jade`), append a clean non-verbal sign when the room has an element: `+` (feeds the room's element, tinted emerald/element color) or `−` (stifles it, tinted muted cinnabar), making Feng Shui material selection instant without guesswork.
- **1-Tile Directional Nudge Pad**: Add a compact row of 4 `44×44` isometric diagonal nudge buttons (`↖` `↗` `↙` `↘` via `"nudge_nw"`, `"nudge_ne"`, `"nudge_sw"`, `"nudge_se"`, mapped to `(-1, 0)`, `(0, -1)`, `(0, +1)`, `(+1, 0)`) alongside a **`Keep placing`** toggle chip. Each tap shifts `valley.ghost.x` / `valley.ghost.y` by 1 tile (clamped to `[0, g.w - d.w]` / `[0, g.h - d.h]`), re-scores Feng Shui & temperature (`%d°` via `Climate.reading`), and keeps the ghost framed above the bar—zero parity-skipping and exact visual direction match.
- **Keep Placing Toggle (`_keep_placing := false`)**:
  - Default OFF (so `tests/shots.gd` closes the placement bar after `press("Build here")` just as before).
  - When toggled ON, tapping **`Build here`** places the room, plays `"good"`, shows the toast, and if `Sim.can_afford(g, Sim.room_cost(type, mat))`, immediately places a fresh ghost of the same room/material at the nearest valid spot (`Sim.suggest(g, type, mat)`) and focuses on it; if out of materials, closes placement cleanly with a brief toast.

---

### 5.5 Architecture & File Plan

| File | Role |
| --- | --- |
| `ui/look.gd` | Cached semantic stylebox builders (`card_box`, `primary_box`, `pill_box`, `well_box`, `badge_box`, `bar_bg`, `bar_fill`), refined cached `board(...)`, rounded/beveled `box(...)`, updated `theme()`. |
| `ui/icon.gd` | Add crisp 24×24 icons (`back`, `prev`, `next`, `chevron`, `home`, `zoom_in`, `zoom_out`, `nudge_nw`, `nudge_ne`, `nudge_sw`, `nudge_se`, `repeat`). |
| `ui/ui_kit.gd` *(new)* | Pure, testable helper module: `nav_counts(g)`, `build_category(type)`, `room_matches_category(type, cat)`, `paint_tools_for(cat)`, `material_synergy(room_type, mat)`, `best_material(g, room_type, current_mat)`, `nudge_ghost(ghost, delta, g)`, `step_disciple(order, current_id, dir)`, and reusable `badge_pill(...)` / `divider()` / `pill_grid(...)` builders. |
| `ui/hud.gd` | Surgical integration: `pinned` sheet sub-header slot, `_history` Back stack + `Hud.back()`, Settings drawer + clean filtered Chronicle, Disciple sticky header + `‹/›` switcher + 2-row pill tabs, categorized Build + Paint bars, actionable live nav badges, tappable top stock bar, floating `map_bar`, placement nudge pad + `Keep placing` + material synergy hints. |
| `ui/main.gd` | Add `zoom_step(k)` and `center_sect()` (~10 lines). |
| `lang/zh.tsv` | Add xianxia Simplified Chinese translations for every new UI label (`Settings`, `Important`, `All`, `Living`, `Craft`, `Defense`, `Grounds`, `Floors`, `Walls`, `Decor`, `Upcoming (%d)`, `Keep placing`, `Audio`, `Display`, `Day pace`, `Sect & Game`, etc.). |
| `tests/shots.gd` | 1-line update in part `n` (`ranks()`) to tap `"Settings"` before `"Long days"`. |
| `tests/ui_ux_test.gd` *(new)* | Dedicated headless Godot test suite covering all `UiKit` logic, `Look` stylebox caching, `Icon` rendering, `Hud` Back-stack push/pop, Disciple `‹/›` cycling, Chronicle vs. Settings separation, Build/Paint categorization, ghost nudging bounds, `Keep placing`, actionable nav badge routing, and `lang/zh.tsv` translation coverage. |
| `docs/changes-ui-ux.md` *(new)* | Handoff changelog for Claude noting every touched file, new strings in `lang/zh.tsv`, and zero `sim/` edits. |

---

## 6. Verification Criteria

1. `godot --headless --import` succeeds cleanly (commit any `.uid` files created).
2. `godot --headless -s tests/ui_ux_test.gd` passes with **0 failed**.
3. `godot --headless -s tests/run.gd` (all 4 shards) passes with **0 failed**.
4. `godot --headless -s tests/portraits_test.gd` and `tests/maps_test.gd` pass with **0 failed**.
5. `tests/shots.gd` renders real screens in **both English and Chinese (`ZH=1`)** (parts `a`, `b`, `d`, `n`) with **`ENGLISH LEFT 0`**, and screenshots of Title, Gameplay HUD (with floating map rail & badges), Categorized Build, Upgraded Placement Bar (with nudge pad & synergy marks), Disciples, Sticky-Header Disciple Tabs, Clean Chronicle, and Grouped Settings are visually inspected via `view_file`.

---

## 7. Left to the Builder

- Exact pixel spacing, subtle border alpha values, and corner radii within `Look` (4–6px) to match the existing lacquer/bronze palette harmoniously.
- Order of individual rooms within each Build category (preserving `Data.ROOMS` order).

