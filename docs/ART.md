# The art of Cloudroot

## The look

Pixel art in the spirit of The Legend of Sword and Fairy (仙剑奇侠传, 1995): painted, warm, a little melancholy. Dark
outlines (`#2b1614`), light from the upper left, a limited palette, soft dithering. The menus are dark lacquer, bronze edges
and old gold (`ui/look.gd`).

The owner has said:

- The small figures walking on the map are **fine as they are**. Leave them alone unless asked again.
- Portraits, clothes and hair should look like The Legend of Sword and Fairy, with refined outlines and better faces.
- Everybody is an adult or, for the sect's own children, plainly a child. Nothing sexual.

## Two ways to add art

**1. Give the game a finished picture.** Put a PNG in `art/pictures/` under the right name. It replaces what the code draws,
and no code changes. Take it away and the old drawing is back. This is the way to prefer.

**2. Change the drawing code** in the files that are yours (see `AGENTS.md`). After changing `ui/house.gd`, `ui/painter.gd`
or `tools/bake.gd`, repaint the sheet: `godot --rendering-driver opengl3 -s tools/bake.gd`.

## Names and sizes

`godot --headless -s tools/slots.gd` lists every name. Sizes are in the game's own pixels. A file has to be that size or
larger in exactly the same proportions; four times is a good size to deliver, at most 1024 x 1280.

| Name | Size | What it is |
| --- | --- | --- |
| `people/hair0-1.png` to `people/hair5-12.png` | 128 x 160 | Portraits, head and shoulders, with their own background. The first number is how the hair is worn, so the portrait agrees with the figure on the map: 0 headband and ponytail, 1 topknot, 2 long and loose, 3 two buns, 4 long with flowers, 5 side tail. The second number is just a count. 0 to 2 are used for men, 3 to 5 for women. |
| `relics/<id>.png` | 112 x 112 | A treasure there is only one of, with its own glowing background. The three beasts have five ages: `relics/dragonling-0` to `-4`. |
| `beasts/dragon-0.png` and so on | 128 x 96 | The great beasts walking on the map, facing right, feet at (58, 82), transparent. |
| `buildings/<type>.png` | varies | A building from outside. `buildings/<type>-jade.png` is used only when it is built of jade; without one, `<type>.png` serves for every material. |
| `buildings/<type>-inside.png` | varies | The floor and furniture, seen when someone is in. Buildings without a roof (field, garden, yard, altar, den, stage, market) have only this one. |
| `buildings/<type>-g2.png`, `-g3.png` | varies | The same building raised to spirit grade 灵阶 and immortal grade 仙阶. With `-inside` they are `<type>-inside-g2.png` and `-inside-g3.png`. Without them the plain building is shown, with a pennant on each front corner from `ui/grade_view.gd`. |
| `sprites/<name>.png` | 96 x 128 | Trees, rocks, ornaments, wild beasts, paving and walls. The foot stands at (48, 112). Transparent. |
| `medals/<skill>.png` | 52 x 52 | The round medallion of a skill, transparent outside the circle. |
| `items/<kind>-<element>.png` | 80 x 80 | Weapons (sword, spear, hammer, fan, flute, saber, great, twins, halberd, staff, axe, whip, bow, darts, zither, pen, parasol, flying), body armour (robe, mail, cloak, plate, silk, hide), headwear (crown, helm, hood), hands (gauntlets, bracers, wraps), belts (sash, girdle, pouch) and feet (boots, shoes, sandals) in `plain`, `wood`, `fire`, `earth`, `metal`, `water`. Transparent, no frame: the page draws that. |
| `items/<name>.png` | 80 x 80 | Treasures (needle, mirror, bell, scale, gourd, brush, root, beads, seal, pagoda, lantern, compass, pendant, rope), `pill-<kind>`, `heart-<element>` and `form-<element>` for manuals, `talisman-<kind>`, and bundle, map, page, ration, satchel. |
| `signs/<sign>.png` | 80 x 80 | The twelve jades: rat, ox, tiger, rabbit, dragon, snake, horse, goat, monkey, rooster, dog, pig. Transparent, like the items. |
| `guards/<name>.png` | 388 x 236 | dragon, bird, tiger, tortoise and qilin, as they stand before the gate. With their own background. |
| `heavens/<name>.png` | 80 x 80 | `steady`, `idle` and `fickle`, the three heavens that may watch over a sect, and `1` to `9`, a seal for each of the nine: 钧天, 苍天, 变天, 玄天, 幽天, 颢天, 朱天, 炎天, 阳天. Transparent, like the items. |
| `things/<name>.png` | 64 x 64 | Everyday things that may wake as a treasure. |
| `story/chapter-1.png` to `-5.png` | 388 x 200 | The painting that opens a chapter of the long scroll: mist rises, undercurrents, cracks, the unrolled map, one mountain. 4 is also shown when the mountain falls, 5 with every other ending. |
| `story/foe-<id>.png` | 128 x 160 | The enemies, head and shoulders with their own background: elder, demon, thief, turned, mask, exile, echo. Who they are is in `sim/scroll.gd` under `FOES`. The game shows them as a dark shape until they are named, so the outline should not give them away. Without one, a borrowed face. |
| `simples/<name>.png`, `eggs/<element>.png` | 32 x 32 | Rare herbs, `core_<element>`, `star` iron, and eggs. |
| `stuff/<material>.png` | 64 x 64 | What a piece is made of: cold, copper, meteor, mystic, thunder, ironwood, bone, horn, icesilk, spider, firefeather, clay. |
| `arts/<school>.png` | 64 x 64 | The book of a form, by its school: sword, saber, palm, finger, spear, step, body, sound, soul, array. Without one, the book in the colour of its element is shown. |
| `sprites/stall0.png` to `sprites/stall3.png` | 96 x 128 | A stall on the evening of the disciples' market, foot at (48, 112), transparent: four different ones with an awning, a table of goods and a lantern. Until then a plain one is drawn by the code. |
| `arts/<key>.png` | 64 x 64 | One named book, by its key in `Canon.HEARTS` or `Canon.FORMS`. It comes before the picture of its school. |
| `relics/made-<kind>.png` | 112 x 112 | A masterwork of our own smiths, with its own background. |
| `essences/<element>.png` | 80 x 80 | The five materials, transparent like the items: wood a leafing bough, fire a small flame that burns alone, earth a handful of living soil, metal a lump of ringing iron, water a deep pearl. |
| `anchors/<name>.png` | 112 x 112 | The six legendary anchors, transparent: `ladder` a branch of the tree people climbed to heaven, `crow` a feather out of the sun, `seal` a stone seal shaped like a mountain, `dawn` white iron that will be a sword, `eye` a drop of the deepest sea, `stone` a stone of five colours. |
| `buildings/spec-<name>.png`, `buildings/spec-<name>-inside.png` | as the building it is made from | The nineteen specialty rooms, names in `Refit.LIST` (`sim/refit.gd`). Without one, the ordinary building is shown with the roof of its element. Rooms in the open air have only the inside. |
| `tenets/<belief>.png` | 96 x 96 | The twelve beliefs of a sect, transparent, names in `Tenets.LIST` (`sim/tenets.gd`): sword, mercy, kin, incense, silence, hearth, coin, cauldron, fang, elders, letters, road. Shown at 54 to 92, beside its name and on its events. Without one, a carved character is shown. |
| `buildings/great-of-<belief>.png`, `buildings/great-of-<belief>-inside.png` | as `buildings/great` | The great hall in the dress of the sect: its gate, plaque and ornaments. One for each belief, and `dark` for a demonic sect. Goes before the ordinary hall and its grades. |
| `veins/<element>.png` | 96 x 96 | A great spirit vein, transparent: a green dragon's back of rock and roots, a red one with fire in its cracks, the yellow mother vein, white metal, black water. |
| `seals/<name>.png` | 96 x 96 | The eight small sects, names in `Concord.SMALL` (`sim/concord.gd`), and `throne` for the imperial seal. Transparent. Without one, a carved character is shown. |
| `buildings/guest.png`, `buildings/guest-inside.png` | as `Studio.room_size` | The guest court 迎客院, 4 x 3 tiles: a welcoming gate, lanterns, guest beds and tea. It has grades like the others. |
| `banners/<bent>.png` | 80 x 120 | A hanging banner for each peak, transparent: sword, pill, craft, field, book. |
| `icons/<goods>.png` | 24 x 24 | Goods in the top bar: wood, stone, rice, meals, herbs, spirit, ore, hide. Must be readable at 24 pixels. |
| `sites/<kind>.png` | 44 x 44 | Places on the world map, foot at (22, 30), transparent. The rest of the world map is in [world-map.md](world-map.md). |
| `sky/<sign>.png` | 64 x 64 | The fourteen signs over the star terrace, round, names in `Stars.SIGNS` (`sim/stars.gd`). Without one, two characters stand there. |
| `sky/chart.png` | 388 x 250 | The night sky behind them, without rings or signs. |
| `buildings/stars-inside.png`, `-inside-g2`, `-inside-g3` | 96 x 96, open air | The star terrace: a round floor with a sky map, and an armillary sphere. |
| `lands/cloud`, `peach`, `star`, `court`, `void` | 72 x 56 | The five grounds of the upper realm. |
| `finds/jade.png`, `finds/throne.png` | 96 x 128 | Sky jade lying about, and the empty throne. |

Buildings are seen from above at a slant: x runs down to the right, y down to the left, and a tile is a diamond 64 wide and
32 high. The top corner of the floor lies at (tiles deep x 32 + 12, 112). Paint over a photograph of the old one so walls,
paths and people still line up. `buildings/field-inside` replaces every stage of the rice, so leave fields and the herb
garden to the code unless that is what you want.

Any new kind of picture (a title painting, scenes for events, weapons in the armoury) needs a place in the game first. Ask
for it under **For Claude**.

## The items

Every item is painted by `python3 tools/items/paint.py`, which needs numpy and Pillow. A part of a name paints only those:
`paint.py sword pill-`. `brush.py` holds the light, the ink and the small grid, so a change there changes them all.
They follow The Legend of Sword and Fairy: deep shade, one dark outline, few colours, a visible grain. To replace one,
put a file of the same name in its place, and take its name out of `paint.py` so nobody paints over it. All of them are original;
keep it that way.

## A first piece of work

1. Three portraits, `people/hair2-1`, `people/hair4-1` and `people/hair3-1`, for the owner to approve the style.
2. When the style is right, the rest, at least four for each way of wearing the hair, so a sect of twenty does not meet itself.
3. Then `relics/`, then buildings.

As soon as one portrait exists for a way of wearing the hair, everybody who wears it that way uses the pictures. So add them
in batches of at least four for one hairstyle, once the style is settled.

## Trees and undergrowth

Everything green in the valley is grown by `python3 tools/trees/grow.py` (needs numpy and Pillow): the great trees in
`art/pictures/trees/` and the woods in one sheet, `art/woods.png`. To replace one, there is no need to touch the script:

| Name | Size | What |
| --- | --- | --- |
| `woods/NAME` | 112 x 128, stands at 56, 112 | one tree, bush, tuft, stone or lotus; the names are in `Woods.cells()` |
| `trees/KEY`, `trees/KEY-snow` | 416 x 352, stands at 208, 330 | a great tree: `cherry`, `maple`, `ginkgo`, `pine`, `wisteria` |
| `trees/KEY-ground` | 400 x 200, round its middle | what it has dropped |

The land keeps to moss, olive and ochre on purpose. Bright colour belongs to the great trees and the halls.
