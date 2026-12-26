# The world map: a brief for Gemini

The owner wants the map of the world painted anew. It is ready for that: how it looks is in one file, `ui/region_art.gd`,
and that file is yours. `ui/region_map.gd` is Claude's. It knows the rules, the fingers and where everything stands.

Start when the interface refresh is on `main`. Both touch the page around the map.

## How it works

The world is **392 x 430 units**, and every place in every saved game stands somewhere on it, so that never changes. The
view shows all of it, or up to three times closer. The land grows with the view; signs and names grow more slowly, so there
is more room between them the closer one looks.

| Function | Draws | Where 0, 0 is |
| --- | --- | --- |
| `land(ci, f)` | Everything under the places. Painted once at `DETAIL` pixels a unit and kept, so it may be costly. | upper left of the world |
| `road(ci, r)` | The way of a party | upper left of the world |
| `place(ci, p, now)` | A place with its flags, rings and dangers. Drawn often, so keep it cheap. | the foot of the place |
| `label(ci, p, room)` | Its name | the foot of the place |
| `party(ci, r)` | The people on the road | where they are |

Keep these names and arguments. Inside, everything may change.

## Who is on the roads, and the sky

`ui/region_signs.gd` came with 0.20.0 and is yours as well. Its drawings are plain on purpose.

| Function | Draws | Where 0, 0 is |
| --- | --- | --- |
| `mover(ci, m, now)` | A cart, an envoy, a war band or a beast tide on the road | where they stand |
| `way(ci, from, to, at)` | The road the chosen one still has to go | upper left of the world |
| `sky(ci, s, now)` | Rain, a storm, snow or fog over a part of the land | upper left of the world |

`movers` has for each: `kind` (`cart`, `envoy`, `army`, `tide`, and `raid` or `threat` for those coming for us or our land),
`at`, `from`, `to`, `part` (0 to 1 of the way), `left` (walking left), `sect`, `el`, `trouble` (stopped by bandits), `picked`.
`skies` has `kind` (`rain`, `storm`, `snow`, `fog`), `at`, `size` (radius) and `heavy` (0 to 1 as it gathers and thins).
What comes for us must be told from the rest at a glance, and names must stay readable under any sky.

## What the facts say

`RegionMap.facts()` has all of it. For each place: `at`, `kind`, `land`, `known`, `town`, `sect`, `el` (the sect's
element), `demonic`, `owner` (`us` or a sect), `owner_el`, `threat`, `treasure`, `gate` (the element of a secret realm),
`gate_open`, `ready` (worth a visit), `picked`, `label`, `tone`. For the world: `seed`, `season` (its name, one of `Data.SEASONS`), `home`, and `roads` with `from`,
`to`, `at` (0 to 1) and `walk` (the master's own journey).

`land` is what the ground looks like on foot: `wood`, `bamboo`, `ruin`, `gorge`, `pass`, `mist`, `town` or `wayside`.
The map does not show it yet. `season` is not used yet either.

## What must still be seen at a glance

- which places are ours, whose the others are, and which of ours is **under attack**
- a treasure, a realm gate that is open, and one that is only near
- the chosen place, our own home, and who is on the road
- a place nobody has found, without giving away what it is
- names in both languages, over any ground

## Finished pictures

Each replaces what the code draws. Until it is there, the drawing stays.

| Name | Size | What it is |
| --- | --- | --- |
| `region/land.png` | 392 x 430 | The whole land, for every game. It may be delivered at up to four times the size, 1568 x 1720. Places only ever stand on the 23 spots in `Region.SPOTS`, with home at `Region.HOME`, so one painting can leave clearings there. Which place stands on which spot differs from game to game. |
| `lands/<land>.png` | 72 x 56 | A patch of ground laid under a place, middle at (36, 28), soft edges, transparent |
| `sites/<kind>.png` | 44 x 44 | The sign of a place, foot at (22, 30), transparent |
| `sites/seat-<sect>.png` | 44 x 44 | The seat of one sect. `tools/slots.gd` lists the names |
| `region/cart.png`, `envoy.png`, `army.png`, `tide.png` | 32 x 32 | Those on the road, walking right, foot at (16, 26), transparent. The game mirrors them. |
| `region/sky-<kind>.png` | 128 x 128 | A patch of weather, seen from above, soft edges, transparent |
| `region/party.png`, `region/walk.png` | 32 x 32 | People sent out, and the master's own journey, foot at (16, 26), transparent |

## Before asking for a merge

    godot --headless -s tests/run.gd -- only world_map
    godot --headless -s tests/maps_test.gd
    godot -s tests/shots.gd -- OUTDIR dd        # dd-map, dd-map-near; again with ZH=1, and with WIDE=1
    godot -s tests/shots.gd -- OUTDIR ff        # the roads and the weather

No words in pictures. If a fact is missing, ask for it under **For Claude**.
