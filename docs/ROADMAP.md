# The road ahead 路线图

**Draft.** The owner decides what is in it and in which order. Gemini and Claude both read it before starting anything.

## The idea

Claude builds a system and ships it with plain drawings. Gemini paints it one step behind, when it no longer moves.
Neither waits for the other, and no two people hold the same file.

    version      0.19.0       0.19.1          0.20.0            0.21.0           0.22.0
    Claude    walk the world  map made ready  living world      valley terrain   the long story
    Gemini    interface ....  interface done  world map .....   valley & rooms   story pictures

## Who holds what now

Change this table in the first commit of a piece of work and clear it in the last. If a file you need is held, write what
you need under **For Claude** or **For Gemini** in your pull request.

| Work | Who | Files held | State |
| --- | --- | --- | --- |
| Interface refresh | Gemini | `ui/look.gd`, the layout in `ui/hud.gd` and `ui/*_page.gd` | under way, no branch on GitHub yet |
| World map made ready | Claude | `ui/region_map.gd`, `ui/pictures.gd`, `show_world` in `ui/hud.gd` | in review |
| World map | Gemini | `ui/region_art.gd`, `art/pictures/region`, `sites`, `lands` | after the two above |

## The versions

### 0.19.1, the new interface 新貌

- **Gemini**: the interface refresh, from `main` with 0.19.0 in it, so the travel, town and outer court pages are included.
- **Claude**: the world map split in two files, one for rules and fingers and one for looks. The map can be dragged and
  brought closer. Fixes for whatever a real phone shows about 0.19.0.
- **Done when**: every page is seen in both languages, upright and sideways, and all tests pass.

### 0.20.0, rivers and mountains 山河

- **Gemini**: the world map: land, six kinds of ground, a seat for each sect, towns, roads and the party on them.
- **Claude**: things worth watching on it: caravans, sects that move and fight each other, beast tides that travel,
  weather and seasons over the land. Each arrives in `RegionMap.facts` with a plain sign first.
- **Done when**: a glance at the map tells who is moving, who is in danger and where to go next.

### 0.21.0, mountain behind, water in front 背山面水

- **Claude**: the valley shape Gemini tried in `f1b2b1b`, for new games only, tuned so that raids and building sites stay
  fair. Buildings that can be raised to a higher grade.
- **Gemini**: the ridge, the river and the shore; the look of each grade; the outer court and the finds on the road.
- **Done when**: old saves keep their valley, and a computer player wins as often on the new one as on the old.

### 0.22.0, the long story 长卷

- **Claude**: a story in chapters through one game, with an enemy who grows alongside the sect, choices that come back
  later, and an ending of its own.
- **Gemini**: a painted picture for each chapter and for the great events, and portraits for the people in it.
- **Done when**: each ending can be reached, and a game without the story still works.

### 1.0, the finished scroll 功成

- **Claude**: balance over long games, a gentler first hour, saves that can be copied out of the phone, sound and music,
  and smooth battles on the phone.
- **Gemini**: one pass over everything for a single style, the icon and the title screen.

No new systems in 1.0.

## The handover

1. **Claude's half lands on `main` first**, with facts to draw from, names and sizes in `docs/ART.md`, plain drawings,
   and tests.
2. **Gemini starts from that `main`** on `gemini/<topic>`, changes only the files it holds, and adds pictures or
   drawing code. If a fact is missing, it goes under **For Claude**; it is not worked out in the drawing.
3. **Each brings `main` into its branch every day it works** and pushes a draft early, so the other can see it.
4. **The first finished goes first.** The other merges `main` in and settles the clash. On looks, Gemini's side wins; on
   rules, saves and text, Claude's.
5. **The owner says yes to every merge.** Claude numbers and publishes.

## Files both of us need

| File | Agreement |
| --- | --- |
| `ui/hud.gd` | The builders (`btn`, `lab`, `row`, `_card` and so on) keep their names and arguments. Gemini owns how they look, Claude which page calls them. New pages get files of their own. |
| `ui/valley.gd` | Looks move out into files of Gemini's in 0.21.0, as with the map. Until then, ask first. |
| `ui/pictures.gd`, `tests/` | Claude's. Ask for new names. |
| `art/atlas.png` | Gemini's alone. It cannot be merged. |
| `lang/zh.tsv` | Claude's. Gemini writes new English text in the pull request, and Claude adds both. |
