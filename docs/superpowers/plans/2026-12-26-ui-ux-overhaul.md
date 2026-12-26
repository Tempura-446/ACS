# Cloudroot UI, GUI & UX Overhaul Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Overhaul Cloudroot's mobile UI, GUI visual hierarchy, navigation, sheet ergonomics, building placement, and one-handed map controls while preserving full English/Chinese parity and zero `sim/` changes.

**Architecture:** Build a cached xianxia style tier system in `ui/look.gd`, 12 crisp 24×24 navigation/map/placement pictograms in `ui/icon.gd`, and a pure, testable helper module `ui/ui_kit.gd` (badge routing, room/paint categorization, Wu Xing material synergy, ghost nudging, disciple cycling, and reusable widgets). Wire surgical hooks into `ui/hud.gd` and `ui/main.gd` with full Simplified Chinese entries in `lang/zh.tsv`, verified by a dedicated `tests/ui_ux_test.gd` suite plus `tests/shots.gd` in both EN and `ZH=1`.

**Tech Stack:** Godot 4.8-stable (typed GDScript), GLES3 Compatibility, `lang/zh.tsv` + `ui/zh.gd` localization.

**Spec:** `docs/superpowers/specs/2026-12-26-ui-ux-overhaul-design.md`

## Global Constraints

- Base branch is `gemini/ui-ux-overhaul` off `origin/main` v0.18.1 (`db063bf`).
- **Zero edits under `sim/`** (strictly `ui/`, `lang/zh.tsv`, `tests/ui_ux_test.gd`, 1-line `tests/shots.gd`, and `docs/`).
- Preserve all v0.18.0 features: top-bar `%d°` (`Climate.outside`), placement/room `%d°` (`Climate.reading`, `Look.heat`), and `"Simple effects"` (`WarLight.simple`).
- Portrait `content_scale_size` is `432×936` (`404px` usable sheet width inside `14px` margins); touch targets `>= 44×44` px; landscape `wide == true` and Android `DisplayServer.get_display_safe_area()` preserved.
- Preserve every `tests/shots.gd` selector (`"Build"`, `"Dormitory"`, `"Find a spot"`, `"Build here"`, `"Qi sight"`, `"Disciples"`, `"Work"`, `"Life"`, `"Stores"`, `"Chronicle"`, `"World"`, `"Missions"`, `"Show me"`) and verify `ZH=1` prints `ENGLISH LEFT 0`.
- Cache all `Look` styleboxes/textures once (zero per-frame `Image` allocation); compute nav badges on the existing `0.15s` HUD tick.

## Review Focus

1. **Stale disciple IDs in `_people_order` or `_history`:** A disciple dies, ascends, or leaves on a trip while the sheet is open or in `_history`; `UiKit.step_disciple` and Back-stack replay must safely skip missing IDs or close cleanly without null/empty crashes.
2. **Ghost nudge out-of-bounds or during rapid `Keep placing` with exhausted stock:** Nudging near map edges (`0` or `g.w - d.w`) must clamp strictly; `Keep placing` when materials run out after placing a room must cleanly exit placement with a toast instead of leaving an unaffordable stuck ghost.
3. **Rapid Back-stack pushes / duplicate history frames:** Cycling disciples via `‹/›`, rebuilding on `_sig` tick, or tapping tabs inside a sheet must NOT push duplicate frames onto `_history`, and `_history` must cap at depth 8 and clear on bottom-nav root switches.
4. **Top bar & 2-row Disciple tab fit at `432px` with `Large text` (`Look.scale == 1.15`) and Chinese (`ZH=1`):** Top row (`when` + 4 speed buttons + gear) and 2-row Disciple tabs must stay within `432px` without clipping or horizontal overflow in both EN and ZH.
5. **Floating `map_bar` input leakage & overlap:** Taps on `map_bar` must be absorbed by `Hud.covers(p)` (never selecting tiles/disciples behind it), and `map_bar` must stay above `sheet`/`place`/`nav` and auto-hide during `modal` or full-height portrait sheets (`_tall and not wide`).

---

### Task 1: Visual Design System & Icons (`ui/look.gd`, `ui/icon.gd`, `tests/ui_ux_test.gd`)

**Files:**
- Modify: `ui/look.gd`
- Modify: `ui/icon.gd`
- Create: `tests/ui_ux_test.gd`

**Interfaces:**
- Produces in `Look`:
  - `Look.box(bg: Color, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0) -> StyleBoxFlat` (respects `radius` clamped `0..6`, `anti_aliasing = radius > 0`)
  - `Look.board(bg := LACQUER, pad := 14) -> StyleBoxTexture` (cached by `[bg.to_html(), pad]`, antique brocade lattice + gilded inner hairline + corner studs)
  - `Look.card_box(pressed := false) -> StyleBoxFlat`
  - `Look.primary_box(state := "normal") -> StyleBoxFlat`
  - `Look.pill_box(active := false) -> StyleBoxFlat`
  - `Look.well_box(pad := 10) -> StyleBoxFlat`
  - `Look.badge_box(bg := CINNABAR) -> StyleBoxFlat`
  - `Look.bar_bg() -> StyleBoxFlat`
  - `Look.bar_fill(color: Color) -> StyleBoxFlat`
  - `Look.float_btn_box(active := false) -> StyleBoxFlat`
- Produces in `Icon`:
  - `Icon.KINDS` constant listing all supported icon names including `"back"`, `"prev"`, `"next"`, `"chevron"`, `"home"`, `"zoom_in"`, `"zoom_out"`, `"nudge_nw"`, `"nudge_ne"`, `"nudge_sw"`, `"nudge_se"`, `"repeat"`.

- [ ] **Step 1: Write failing tests in `tests/ui_ux_test.gd`**

Create `tests/ui_ux_test.gd` (SceneTree runner matching `tests/maps_test.gd` style) with `test_look_style_hierarchy_and_caching()` and `test_icon_new_kinds()`:
- Assert `Look.board(Look.LACQUER, 14) == Look.board(Look.LACQUER, 14)` (reference identity — cached!).
- Assert `Look.box(Look.RAISED, 6, 8).corner_radius_top_left == 6` and `Look.box(Look.RAISED, 0, 8).corner_radius_top_left == 0`.
- Assert `Look.card_box(false).border_width_top == 2`, `Look.primary_box("normal").bg_color == Look.GOLD`, `Look.pill_box(true).border_color == Look.GOLD`, `Look.pill_box(false).bg_color != Look.pill_box(true).bg_color`, `Look.well_box().bg_color.a < 0.85`, `Look.badge_box().corner_radius_top_left >= 8`, `Look.float_btn_box(true).border_color == Look.GOLD`.
- Assert all 12 new icon kinds exist in `Icon.KINDS` and `Icon.make(k, 24)` constructs cleanly.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: FAIL (missing `card_box`, `primary_box`, `pill_box`, `Icon.KINDS`, etc.)

- [ ] **Step 3: Implement semantic styles & caching in `ui/look.gd` and new icons in `ui/icon.gd`**

- In `ui/look.gd`:
  - Add `static var _boards := {}` cache for `board(bg, pad)` and refine the 32×32 → 64×64 pixel lacquer texture with a subtle brocade diamond weave, warm gold outer bevel (`#e0b254` top-left, `#8c5d28` bottom-right), dark ink inner frame, and tiny gilded corner studs.
  - Update `box(bg, radius := 6, pad := 12, border := Color.TRANSPARENT, width := 0)` to set `var r := clampi(radius, 0, 6)`, `s.set_corner_radius_all(r)`, `s.anti_aliasing = r > 0`.
  - Implement `card_box`, `primary_box`, `pill_box`, `well_box`, `badge_box`, `bar_bg`, `bar_fill`, `float_btn_box`.
  - Update `theme()` so default `Button`, `LineEdit`, `ProgressBar`, and `PanelContainer` use the refined rounded/beveled hierarchy.
- In `ui/icon.gd`:
  - Add `const KINDS` with all existing + 12 new icon names.
  - Draw `"back"` (`←`), `"prev"` (`‹`), `"next"` (`›`), `"chevron"` (smaller right `›`), `"home"` (miniature upturned-eave sect pavilion), `"zoom_in"` (ring + `+`), `"zoom_out"` (ring + `−`), `"nudge_nw"` (`↖`), `"nudge_ne"` (`↗`), `"nudge_sw"` (`↙`), `"nudge_se"` (`↘`), `"repeat"` (two curved chasing arrows).

- [ ] **Step 4: Run test to verify it passes**

Run: `godot --headless --import && godot --headless -s tests/ui_ux_test.gd`
Expected: `0 failed`

- [ ] **Step 5: Commit**

```bash
git add ui/look.gd ui/icon.gd tests/ui_ux_test.gd tests/ui_ux_test.gd.uid
git commit -m "feat(ui): add layered xianxia style tiers, cached lacquer boards, and navigation/map icons"
```

---

### Task 2: Pure UX Logic Helpers & Simplified Chinese Entries (`ui/ui_kit.gd`, `lang/zh.tsv`, `tests/ui_ux_test.gd`)

**Files:**
- Create: `ui/ui_kit.gd`
- Modify: `lang/zh.tsv`
- Modify: `tests/ui_ux_test.gd`

**Interfaces:**
- Consumes: `Look`, `Icon`, `Data`, `Steward`, `Cultivation`, `Zh`
- Produces in `UiKit` (`class_name UiKit`):
  - `const BUILD_CATS := ["All", "Living", "Qi", "Craft", "Defense", "Grounds"]`
  - `const PAINT_CATS := ["Floors", "Walls", "Decor"]`
  - `static func nav_counts(g: Dictionary) -> Dictionary` — returns `{"people": int, "board": int, "world": int, "stores": int, "build": int}` with strict actionable routing per spec §5.2 D (no phantom badges, no double-counting)
  - `static func build_category(type: String) -> String` — maps every `Data.ROOMS` key (`Living`, `Qi`, `Craft`, `Defense`; unknown defaults to `"Craft"`)
  - `static func room_matches_category(type: String, cat: String) -> bool`
  - `static func paint_tools_for(cat: String) -> Array[String]`
  - `static func paint_category_of(tool: String) -> String`
  - `static func material_synergy(room_type: String, mat: String) -> int` — returns `20` (feeds), `14` (matches), `-20` (stifles), `-6` (drains), or `0` (neutral / `d.el == ""`), matching `FengShui.score`
  - `static func best_material(g: Dictionary, room_type: String, current_mat: String) -> String`
  - `static func nudge_ghost(ghost: Dictionary, delta: Vector2i, g: Dictionary) -> Vector2i` — mutates `ghost.x`/`ghost.y` clamped to `[0, g.w - d.w]` and `[0, g.h - d.h]` and returns new `Vector2i`
  - `static func step_disciple(order: Array, current_id: int, dir: int, live_ids: Array) -> int` — filters `order` to `live_ids` (handling dead/away disciples cleanly, Review Focus #1), wraps by `dir` (`-1`/`+1`), returns `-1` if empty
  - `static func divider() -> ColorRect`
  - `static func badge_label(count: int) -> String` (`""` if `<= 0`, `"9+"` if `> 9`, else `str(count)`)
  - `static func badge_pill(count: int) -> PanelContainer`

- [ ] **Step 1: Write failing tests in `tests/ui_ux_test.gd`**

Add tests covering:
- `test_uikit_nav_counts_actionable_routing()`:
  - Fresh game has zero phantom counts on `"board"`, `"stores"`, `"build"`.
  - Disciple ready to break (`stage == 3` with full qi) increments `"people"` once (even if also having an ask — deduplicated).
  - Threatened player site increments `"world"` once (not `"board"`).
  - Unrelated desk-only ask does NOT inflate `"board"`.
- `test_uikit_build_and_paint_categories()`:
  - Every key in `Data.ROOMS` maps to one of `["Living", "Qi", "Craft", "Defense"]`.
  - Unknown room `"future_hall"` maps safely to `"Craft"` and matches `"All"`.
  - `paint_tools_for("Floors")` contains `"slate"`, `paint_tools_for("Walls")` equals `["wall"]`, `paint_tools_for("Decor")` contains `"pagoda"`.
- `test_uikit_material_synergy_and_best_material()`:
  - `"dorm"` (`earth`): `"brick"` (`fire`, feeds earth) == `+20`, `"stone"` (`earth`, matches) == `+14`, `"timber"` (`wood`, stifles earth) == `-20`, `"bronze"` (`metal`, drains earth) == `-6`, `"jade"` (`water`) == `0`.
  - `"hall"` (`el == ""`): every material returns `0`.
  - `best_material(g, "dorm", "timber")` picks `"brick"` or `"stone"` when affordable instead of stifling `"timber"`, and falls back to `"timber"` when player only has wood.
- `test_uikit_nudge_ghost_and_step_disciple()` (Review Focus #1 & #2):
  - Nudging at `(0, 0)` by `(-1, 0)` clamps to `(0, 0)`; nudging at `(g.w - 3, g.h - 3)` by `(1, 1)` clamps to `(g.w - 3, g.h - 3)`.
  - `step_disciple([1, 2, 3], 2, 1, [1, 2, 3]) == 3`, wraps `3 -> 1`, and skips dead/missing disciple `2` (`step_disciple([1, 2, 3], 1, 1, [1, 3]) == 3`).
- `test_new_ui_strings_have_chinese_translations()`:
  - Enable `Zh.turn(true)` (restore `Zh.turn(false)` in cleanup), assert `Zh.of(s)` contains no ASCII letters (`[A-Za-z]`) for every new UI label: `"Settings"`, `"Important"`, `"All"`, `"Living"`, `"Qi"`, `"Craft"`, `"Defense"`, `"Grounds"`, `"Floors"`, `"Walls"`, `"Decor"`, `"Keep placing"`, `"Audio"`, `"Display"`, `"Day pace"`, `"Sect & Game"`, `"Upcoming (3)"`, `"Center on sect"`, `"Zoom in"`, `"Zoom out"`.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: FAIL (`UiKit` not defined + missing `lang/zh.tsv` entries)

- [ ] **Step 3: Implement `ui/ui_kit.gd` and add xianxia Chinese translations to `lang/zh.tsv`**

- Create `ui/ui_kit.gd` implementing every interface listed above cleanly in typed GDScript.
- Add idiomatic xianxia translations to `lang/zh.tsv` (checking for existing keys first so zero duplicate keys are introduced):
  - `Settings	设置`
  - `Important	要事`
  - `All	全部`
  - `Living	居食`
  - `Defense	防务`
  - `Grounds	山门`
  - `Floors	铺地`
  - `Walls	筑墙`
  - `Decor	景物`
  - `Upcoming (%d)	未启（%d）`
  - `Keep placing	连续营造`
  - `Audio	雅乐声效`
  - `Display	画面与字号`
  - `Day pace	光阴快慢`
  - `Sect & Game	宗门与杂项`
  - `Center on sect	回到山门`
  - `Zoom in	放大`
  - `Zoom out	缩小`
  - `No important entries yet.	暂无要事记述。`
  - `Not enough materials for another.	资材不足，暂止营造。`

- [ ] **Step 4: Run test to verify it passes**

Run: `godot --headless --import && godot --headless -s tests/ui_ux_test.gd`
Expected: `0 failed`

- [ ] **Step 5: Commit**

```bash
git add ui/ui_kit.gd ui/ui_kit.gd.uid lang/zh.tsv tests/ui_ux_test.gd
git commit -m "feat(ui): add UiKit UX helpers and xianxia Chinese translations"
```

---

### Task 3: Navigation, Settings Split, Back Stack, Sticky Disciple Header & Nav Badges (`ui/hud.gd`, `tests/ui_ux_test.gd`)

**Files:**
- Modify: `ui/hud.gd`
- Modify: `tests/ui_ux_test.gd`

**Interfaces:**
- Consumes: `Look` semantic boxes, `Icon` new pictograms, `UiKit.nav_counts`, `UiKit.step_disciple`, `UiKit.divider`, `UiKit.badge_label`
- Produces in `Hud`:
  - `var pinned: VBoxContainer` (sticky sub-header inside sheet, between title row and `ScrollContainer`)
  - `var _history: Array[Callable] = []` (capped at 8, cleared on root nav / `close_sheet`, popped by `Hud.back()` and header `←` button)
  - `func show_settings() -> void` (clean 4-section Settings sheet)
  - `func _go_back() -> void` (pops `_history` and invokes parent without pushing)
  - `func _step_disciple(dir: int) -> void` (cycles disciple via `UiKit.step_disciple`, keeping `_tab` & `_history`)

- [ ] **Step 1: Write failing headless HUD integration tests in `tests/ui_ux_test.gd`**

Add `test_hud_navigation_back_stack_settings_and_disciple_cycle()` (instantiating a lightweight `Hud` with mock `main` or real `Main` node added briefly to root—wait: check how `Hud` interacts with `main`: `hud.main` only needs `playing`, `speed`, `pace`, `sfx`, `valley`, `voice`, `set_speed`, `save_settings`, `focus_on`, `save`—or we can instantiate `Hud` + a tiny inner `FakeMain` in `tests/ui_ux_test.gd` for super fast zero-GPU headless testing!):
- Assert opening `Disciples` → `open_disciple(id)` pushes onto `_history` (`_history.size() == 1`), `hud.back()` returns `true` and returns to `_sheet_kind == "people"` with `_history.is_empty()`.
- Assert cycling `_step_disciple(1)` switches to next disciple without growing `_history` (Review Focus #3), and handles a removed disciple cleanly (Review Focus #1).
- Assert `show_log()` shows `"All"`, `"Important"`, `"Settings"` and does NOT render `"Save and leave"` inside Chronicle; `show_settings()` renders `"Audio"`, `"Display"`, `"Day pace"`, `"Sect & Game"` and `"Save and leave"`, and pushing from Chronicle → Settings allows `hud.back()` to return to Chronicle.
- Assert `show_build()` / bottom-nav root switches clear `_history` and `_history` never exceeds depth 8.

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: FAIL (`show_settings` / `_history` / `pinned` not yet implemented in `ui/hud.gd`)

- [ ] **Step 3: Wire visual hierarchy, Settings split, Back stack, sticky Disciple header + 2-row tabs, `‹/›` switcher, tappable top stock bar, and live nav badges in `ui/hud.gd`**

Key surgical updates in `ui/hud.gd`:
1. **Builders (`btn`, `chip`, `bar`, `section`, `_card`)**:
   - `btn(..., primary)`: use `Look.primary_box("normal"/"hover"/"pressed")` when `primary`.
   - `chip(..., on)`: use `Look.pill_box(on)` for crisp active jade+gold vs inactive recessed pill.
   - `bar(...)`: use `Look.bar_bg()` and `Look.bar_fill(color)`.
   - `section(text)`: return a compact `VBoxContainer` containing the gold label + `UiKit.divider()` (note: update return type from `Label` to `Control`—verify no caller accesses `.text` on `section(...)`!).
   - `_card(content, cb)`: use `Look.card_box(false)` + subtle right chevron icon (`Icon.make("chevron", 14, Look.MUTED)`) when card is a row/column, with `Look.card_box(true)` on press.
2. **Top HUD bar (`_build_top`)**:
   - Tighten speed buttons to `44×44`, add a `44×44` **Settings (`gear`)** button on the right (`show_settings(false)` — root open).
   - Wrap the `stock` resource row inside a flat transparent button that opens `stores.show("Goods")` on tap.
   - Add a `down` / `chevron` indicator on the Goal strip header so expand/collapse is unmistakable.
3. **Bottom Nav (`_build_nav`)**:
   - Attach a compact cinnabar `UiKit.badge_pill` anchored to upper-right of each nav icon, refreshed via `live(...)` from a cached `_nav_counts` dictionary updated once per `0.15s` tick in `_process`.
4. **Sheet Chrome (`_open_sheet`, `close_sheet`, `back`)**:
   - Add `pinned = col([], 6)` between header row and `ScrollContainer`.
   - Track `_history` (max 8) and `_current_opener` / `_suppress_push`. Add `←` `back` button left of title when `_history` is non-empty; `back()` pops `_history` first.
   - Support optional header extra controls (used by `open_disciple` for `‹` and `›` buttons).
5. **Settings (`show_settings`) & Clean Chronicle (`show_log`)**:
   - `show_log()` pins a slim 1-row bar (`All` | `Important` | `Settings`) and filters `g.log` when `_log_important` is true; shows `"No important entries yet."` if empty.
   - `show_settings(from_log := false)` opens `_sheet_kind = "settings"` with 4 clean sections (`Audio`, `Display`, `Day pace`, `Sect & Game`) preserving every v0.18.0 toggle (`Music`, `Sounds`, `Large text`, `Save battery`, `Simple effects`, `Zh.other()`, `Short/Long/Very long days`, `Annals`, `Voices`, `Updates`, `How things work`, `Save and leave`).
6. **Disciple Sticky Header + 2-Row Pill Tabs + `‹ / ›` (`show_people`, `open_disciple`, `_person_body`)**:
   - Record `_people_order` in `show_people()` (and fallback to `g.disciples` IDs).
   - In `open_disciple(id)`: add `‹`/`›` header buttons (`_step_disciple(-1/+1)`), render compact `72px` Portrait + status/HP row AND the **2-row balanced pill tab grid** (`Self | Qi | Work | Ties` on Row 1, `Talk | Gear | Life` on Row 2, all `Look.pill_box`) inside `pinned`, leaving the `ScrollContainer` purely for the active tab's body!

- [ ] **Step 4: Run tests to verify they pass**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: `0 failed`

- [ ] **Step 5: Commit**

```bash
git add ui/hud.gd tests/ui_ux_test.gd
git commit -m "feat(hud): add Back stack, Settings sheet, clean Chronicle, sticky Disciple tabs, and nav badges"
```

---

### Task 4: Categorized Build/Paint, Floating Map Controls & Building Placement Ergonomics (`ui/hud.gd`, `ui/main.gd`, `tests/ui_ux_test.gd`)

**Files:**
- Modify: `ui/main.gd`
- Modify: `ui/hud.gd`
- Modify: `tests/ui_ux_test.gd`

**Interfaces:**
- Consumes: `UiKit.BUILD_CATS`, `UiKit.PAINT_CATS`, `UiKit.room_matches_category`, `UiKit.paint_tools_for`, `UiKit.paint_category_of`, `UiKit.material_synergy`, `UiKit.best_material`, `UiKit.nudge_ghost`
- Produces in `Main`:
  - `func zoom_step(k: float) -> void`
  - `func center_sect() -> void`
- Produces in `Hud`:
  - `var map_bar := VBoxContainer.new()` (floating right-edge rail with `Qi sight`, `Center`, `Zoom +`, `Zoom −`, registered in `covers(p)` and positioned in `_layout()`)
  - `var _build_cat := "All"`, `var _locked_open := false`, `var _paint_cat := "Floors"`, `var _keep_placing := false`

- [ ] **Step 1: Write failing tests in `tests/ui_ux_test.gd`**

Add `test_hud_build_paint_mapbar_and_placement_ergonomics()` (covering Review Focus #2 & #5):
- Assert `show_build()` defaults to `_build_cat == "All"` with `"Qi sight"` and `"Dormitory"` immediately present; switching `_build_cat = "Defense"` hides `"Dormitory"`; locked rooms collapse behind `"Upcoming (%d)"` and expand when `_locked_open == true`.
- Assert `start_paint("slate")` sets `_paint_cat == "Floors"`, shows category tabs `Floors | Walls | Decor`, and keeps floor tools visible without dumping decor chips.
- Assert `map_bar` is visible during play, `hud.covers(pt)` returns `true` for a point inside `map_bar` (Review Focus #5), and `map_bar.visible` becomes `false` when `modal != null` or `_tall and not wide`.
- Assert `start_place("dorm")` auto-selects a non-stifling affordable material when `_mat == "timber"`, nudging shifts `valley.ghost` within bounds, and with `_keep_placing == true`, placing a `"dorm"` spawns a fresh ghost when wood remains and exits cleanly when wood is insufficient (Review Focus #2).

- [ ] **Step 2: Run test to verify it fails**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: FAIL (`map_bar`, `_build_cat`, `_keep_placing`, `zoom_step`, `center_sect` missing)

- [ ] **Step 3: Implement `zoom_step`/`center_sect` in `ui/main.gd` and Build/Paint/MapBar/Placement upgrades in `ui/hud.gd`**

- In `ui/main.gd`:
  - Add `zoom_step(k: float)` calling `_zoom(k, get_viewport().get_visible_rect().size * 0.5)`.
  - Add `center_sect()` setting `cam.zoom = Vector2.ONE` and calling `focus_on(Vector2(World.center(g)), true)`.
- In `ui/hud.gd`:
  - Build `map_bar` (`44×44` floating buttons using `Look.float_btn_box`: `sight`, `home`, `zoom_in`, `zoom_out`), add to `root` below `sheet`/`place`, position in `_layout()` along right edge above `sheet`/`place`/`nav` and below `top` + `alerts`, auto-hide on `modal != null` or `(_tall and not wide and sheet.visible)`, and include `map_bar` in `covers(p)`.
  - Upgrade `show_build()`: pin category filter chips (`UiKit.BUILD_CATS`) in `pinned`; in `"All"` put compact 1-row quick-action bar (`Qi sight`, `Shape the grounds`, `Formation flags`) at top of `body`, followed by unlocked room cards, followed by collapsible `"Upcoming (%d)"` card. In `"Grounds"` show full action cards.
  - Upgrade `start_paint(tool)`: for non-flagging, show 3 compact category pills (`Floors | Walls | Decor`) + `Remove` + only the active category's tool chips + `Mirror` (on Walls) + `Done`.
  - Upgrade `start_place(type)` & `ghost_moved()`:
    - Smart default `_mat = UiKit.best_material(g, type, _mat)`.
    - Material chips display `+` (feeds/matches) or `−` (stifles) when room has an element.
    - Compact 1-row isometric nudge strip (`nudge_nw`, `nudge_ne`, `nudge_sw`, `nudge_se` → `(-1, 0)`, `(0, -1)`, `(0, +1)`, `(+1, 0)`) + `Keep placing` toggle chip (`_keep_placing`).
    - When `_keep_placing` is true and `Sim.build(...)` succeeds: if `Sim.can_afford(g, Sim.room_cost(r.type, r.mat))`, place next ghost at `Sim.suggest(g, r.type, r.mat)` and refresh `ghost_moved()`; else `cancel_place()` + toast `"Not enough materials for another."`.

- [ ] **Step 4: Run test to verify it passes**

Run: `godot --headless -s tests/ui_ux_test.gd`
Expected: `0 failed`

- [ ] **Step 5: Commit**

```bash
git add ui/main.gd ui/hud.gd tests/ui_ux_test.gd
git commit -m "feat(hud): add floating map controls, categorized build/paint, and placement nudge/repeat"
```

---

### Task 5: Screenshot Selector Update, Bilingual Visual QA (`EN` + `ZH=1`), Full Suite & Handoff Log

**Files:**
- Modify: `tests/shots.gd` (1 line in part `n` to tap `"Settings"` before `"Long days"`)
- Create: `docs/changes-ui-ux.md`

**Interfaces:**
- Verifies all screens and `ZH=1` `ENGLISH LEFT 0` across real gameplay flows.

- [ ] **Step 1: Update `tests/shots.gd` part `n` (`ranks()`) for the Settings sheet**

Add `await press("Settings")` + `await wait(5)` right after `await press("Chronicle")` before `await press("Long days")` in `tests/shots.gd:1098`.

- [ ] **Step 2: Run full automated verification suite**

Run:
```bash
godot --headless --import
godot --headless -s tests/ui_ux_test.gd
godot --headless -s tests/portraits_test.gd
godot --headless -s tests/maps_test.gd
# All 4 shards of tests/run.gd in parallel
```
Expected: `0 failed` across EVERY suite, and `git diff origin/main -- sim/` is `0` bytes.

- [ ] **Step 3: Capture & visually inspect real screenshots in English AND Chinese (`ZH=1`)**

Run `tests/shots.gd` for parts `a`, `b`, `d`, `n` in English AND `ZH=1` into `<artifact-dir>/scratch/ui_qa_en` and `ui_qa_zh`.
Expected:
- `ENGLISH LEFT 0` on EVERY `ZH=1` run.
- Visually inspect via `view_file`: `03-start.png` (top bar + gear + map rail + badges), `04-build.png` (categorized Build + compact quick-action row), `05-place.png` (nudge pad + synergy hints + Keep placing), `08-people.png` (upgraded cards + chevrons), `09-qi.png` (sticky portrait + 2-row 4+3 tabs + `‹/›` + `←`), `13-log.png` (clean Chronicle), `N7-pace.png` (grouped Settings), plus Chinese `ZH=1` counterparts for zero truncation/overlap (Review Focus #4).
- Fix any visual spacing/clipping issue found in screenshots before finishing.

- [ ] **Step 4: Write `docs/changes-ui-ux.md` and commit**

Document every changed file, zero `sim/` edits, new `lang/zh.tsv` entries, and the 1-line `tests/shots.gd` update for Claude, then commit and run a fresh whole-branch code review before reporting ready to push/PR.

```bash
git add tests/shots.gd docs/changes-ui-ux.md
git commit -m "chore(ui): update shots.gd for Settings sheet and add Claude handoff log"
```
