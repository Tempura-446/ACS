# The road ahead 路线图

The owner has agreed to this order and can change it at any time. Gemini and Claude both read it before starting anything.

## The idea

Claude builds a system and ships it with plain drawings. Gemini paints it one step behind, when it no longer moves.
Neither waits for the other, and no two people hold the same file.

    version      0.19.0       0.19.1          0.20.0            0.21.0           0.22.0
    Claude    walk the world  map made ready  living world      valley terrain   the long story
    Gemini    interface ....  interface done  world map .....   valley & rooms   story pictures
    Gemini                                                      music ........   story themes

Next:

    version      0.23.0           0.24.0          0.25.0          0.26.0          0.27.0          0.28.0         1.0
    Claude    signs, guardians  will of heaven  teacher & peak  ways of a sect  the wide world  a great sect   balance
    Gemini    guardians, jades  nine heavens    teaching hall   sect dress      court & banners halls & gates  one style

## Who holds what now

Change this table in the first commit of a piece of work and clear it in the last. If a file you need is held, write what
you need under **For Claude** or **For Gemini** in your pull request.

| Work | Who | Files held | State |
| --- | --- | --- | --- |
| Story pictures and themes | Gemini | `art/pictures/story`, `ui/story_art.gd`, `ui/sound.gd` | free to start |

## The versions

### 0.19.1, the new interface 新貌, done

- **Gemini**: the interface refresh, from `main` with 0.19.0 in it, so the travel, town and outer court pages are included.
- **Claude**: the world map split in two files, one for rules and fingers and one for looks. The map can be dragged and
  brought closer. Fixes for whatever a real phone shows about 0.19.0.
- **Done when**: every page is seen in both languages, upright and sideways, and all tests pass.

### 0.20.0, rivers and mountains 山河

- **Gemini**: the world map: land, six kinds of ground, a seat for each sect, towns, roads and everybody on them. It goes
  out as 0.20.2 when it is done.
- **Claude**, done: things worth watching on it: caravans, sects that move and fight each other, beast tides that travel,
  weather and seasons over the land. Each arrives in `RegionMap.facts` with a plain sign first.
- **Done when**: a glance at the map tells who is moving, who is in danger and where to go next.

### 0.20.1, everything we own 百物新绘, done

- **Claude**, at the owner's wish: a picture for every item, painted by `tools/items`, and a frame for them on every page
  (`ui/item_art.gd`). Gemini may replace any of them with a better one; see [ART.md](ART.md).

### 0.21.0, mountain behind, water in front 背山面水

- **Claude, done**: the valley shape Gemini tried in `f1b2b1b`, for new games only, tuned so that raids and building sites
  stay fair (`World.generate`; a new valley has `g.shape` 2). Buildings that can be raised to a higher grade or moved
  (`sim/works.gd`), with pennants as a plain sign of the grade.
- **Gemini**: the ridge, the river and the shore; the look of each grade; the outer court and the finds on the road.
- **Gemini**: the music, see [below](#the-music-音律). It touches no other file, so it may go out with whichever version is next
  when it is done.
- **Done when**: old saves keep their valley, and a computer player wins as often on the new one as on the old.

### 0.21.1, the great hall 宗门大殿

- **Claude, done**, at the owner's wish: one great hall for each sect (`sim/court.gd`, `ui/court_page.gd`), with a plain look in
  `ui/court_view.gd`.
- **Gemini**: the great hall itself, outside and inside, at all three grades. It is the largest building and may be the
  grandest. The big scenes of the story will play in it.

### 0.21.2, the mountain guarding formation 护山大阵 and the discipline hall 执法堂

- **Claude, done**, at the owner's wish: one formation over the whole sect (`sim/aegis.gd`, `ui/aegis_page.gd`), and cases and
  judgement (`sim/justice.gd`, `ui/justice_page.gd`). Both have a plain look for now.
- **Gemini**: the pillars and the dome of light (`ui/aegis_view.gd`; `Aegis.shape` gives its corners, `g.aegis.power` how much is
  left in it, `g.aegis.hits` where it was struck), a sound for raising, striking back and breaking, and the discipline hall outside and
  inside (`ui/justice_view.gd`).
- **Later, if the owner wants them**: a teaching hall 传功堂, a guest court 迎客院 and a star terrace 观星台.

### 0.21.3, formation charts 阵图

- **Claude, done**, at the owner's wish: thirteen formations in five tiers, found by chance in places of different danger, each with
  its own materials (`sim/charts.gd`, `ui/charts_page.gd`). The owner sees the whole game as something of a roguelike: chance and
  choices between random finds should play a part in whatever comes next.
- **Gemini, done**: the music and sounds, with the sounds of the great formation. Not used yet: the wedding and mourning moods
  (`sfx.set_mood`), and sliders for the volumes in the settings.
- **Gemini**: a look of its own for each formation's dome (`Charts.KINDS` has name, tier and element, `g.charts.now` is the one that is
  laid; today only the colour changes with the element), and pictures for the charts, the scraps, the mountain-root jade 镇山玉髓 and the
  star sand 星辰砂.

### 0.22.0, the long story 长卷

- **Claude**: a story in chapters through one game, with an enemy who grows alongside the sect, choices that come back
  later, and an ending of its own.
- **Gemini**: a painted picture for each chapter and for the great events, portraits for the people in it, and a theme for the enemy and for
  each ending.
- **State**: Claude's part is done. The names the pictures and themes go by are in [ART.md](ART.md); everything has a stand-in
  until then. Gemini's world map went out with it.
- **Done when**: each ending can be reached, and a game without the story still works.

## From 0.22.1 to 1.0

It comes from a look at similar games in December 2026, set beside what is in our
code. Nobody starts on it before the owner says so. Each version stands by itself, so the order can change and any of them can be left out.

### What others have and we lack

| What | Where it is seen | What we have today |
| --- | --- | --- |
| The game explains itself | Amazing Cultivation Simulator: on TapTap several players of the phone version gave up in the first hours or lived off guides; GamerSky's review calls the start painful and some rules needlessly fussy | Help steps and a line of help on most pages; nowhere to look a thing up |
| A way back after a disaster | The same: a player lost the sect to a great beast, had no earlier save, and stopped playing | One sect and one spare copy of it, both nearly as new as each other |
| Hours of play without trouble | The same: three players write that it slows down or freezes after two or three hours on a phone, and that loading is slow | Big fights are measured on a computer; nobody has measured three hours on a phone |
| Something to collect over all games | The same: a player with a thousand hours praises its achievements, another has more than 200 | Titles for people, and what the turning wheel opens; no achievements |
| A choice of who tells the story, apart from how hard it is | RimWorld: a rising curve, long rests, or pure chance | Three levels of difficulty, one pace for all |
| A ladder to climb after winning | Slay the Spire: twenty steps, each adds one rule | The turning wheel opens new cards and beginnings, but no game is harder than Merciless. The computer player won all 23 test games of 0.22.0 at the middle level |
| Lines of teaching, and peaks that differ | Players of sect games ask for peaks of their own; in The Scroll of Taiwu a legacy goes on through generations | One pupil for each teacher, lessons, one heir, a second mountain |
| A sect with beliefs that change its rules | RimWorld Ideology: no two colonies live alike | One rule given in the great hall, and the demonic creed |
| Politics between more than two | Tale of Immortal: offices, wars over veins, a meeting of all sects every three years | Friendship, pacts, sworn allies, wars and a contest; nobody serves anybody, and mortals have no ruler |
| Something to do at the very top | A TapTap player asks for an immortal realm to go on to; in No Slackers in My Sect whoever ascends stays as a patriarch who teaches | Nine realms, ages and decrees, but the same valley and the same visitors |

What we should not copy, from the same pages: having to be online for a game played alone, strength for money, and great beasts that end a sect
without warning. Players also ask for people who look after themselves; ours do much of that already, and it should stay our strength.

Read for this: the TapTap reviews, GamerSky's review, and the Steam pages of seven games, with the update notes of Amazing Cultivation
Simulator. TapTap shows about a dozen of its 12,000 reviews, so they tell what goes wrong, not how often. Steam's player reviews could not be read, and what is said
of RimWorld and Slay the Spire comes from search summaries.

### 0.22.1, a careful start

- **Claude**: an urgent answer to the game closing by itself after loading: a start without sound and language model, earlier saves, a report.

### 0.22.2, a lighter pack 行囊

- **Claude**: three places for saves, each with a few earlier days to go back to, and saves that can be copied out of the phone and back. Deeds 功绩
  over all games. A handbook 万法阁 made from the tables of the rules: hold a word to read about it, with blank pages for what this player has not met.
  Everyone called or dressed with one tap. Added after measuring how often a game needs its player: small tales for the first twenty days, which were too
  quiet, and somebody to keep the desk later on, when small approvals pile up.
- **Still to do**: three hours of play, the time the game takes to open and big battles, all measured on a real phone. "Copy how it runs" in Settings makes the report for it.
- **Gemini**: the pictures and themes of the long scroll.
- **Done when**: nothing in the game has to be looked up outside it, and no single evening can cost the player a sect.

### 0.22.3, light on its feet 身轻如燕

- **Claude**: the owner asked for this one: make the game lighter. Measure first, on a real phone with "Copy how it runs": the time from the icon to the
  valley, memory at the title and after loading, frames in the valley, on the big pages and in big fights. Then work on whatever is worst. Places to
  look: pictures kept in memory at full size, everything loaded at the start, the language model, and lists that are built again as a whole.
- **What we know**: on a computer, 60 to 70 days of play in one sitting do not grow in memory or slow down. The owner's phone opens the game in about a second.
- **Measured on a computer, before and after**: opening pages in Chinese, disciples 44 to 14 ms, building 82 to 26, world 40 to 15, desk 45 to 11. Script work for one picture
  of a late valley, about 3.3 to 1.6 ms. The first opening of the disciples, 64 to 36 ms.
  A fight of 20 against 24, 14.0 to 11.5 ms.
- **Gemini**: pictures no larger than they are ever shown.
- **Done when**: every number above is written down before and after, and a phone with little memory can load a late game.

### 0.23.0, four guardians and twelve signs 四象生肖

- **Claude, done**, at the owner's wish: birth signs, own years and red threads, twelve jades (`sim/zodiac.gd`), the four guardians,
  their trials, seals and calls, and the Qilin (`sim/four.gd`). One page for all of it (`ui/signs_page.gd`, `ui/sign_wheel.gd`), with
  carved characters where pictures will be (`ui/sign_seal.gd`).
- **Gemini**: `guards/dragon`, `bird`, `tiger`, `tortoise` and `qilin` (388 x 236), shown when one comes to the gate; `signs/rat` to
  `signs/pig` (80 x 80), the jades. How a guardian comes down in a battle is the effect `four` in `ui/valley.gd`. A cry for each would do a lot.
- **Done when**: a guardian is a sight worth waiting a year for.

### 0.24.0, the will of heaven 天道, done by Claude

- **Claude**: choose who watches over a game: a heaven that tests steadily 天道有常, one that leaves long rests 天道无为, or one that throws dice
  天道无常. Nine heavens 九重天 to climb after a first win: each adds one hard rule to all before it, and a better pick of fate cards.
  Separate settings for how fast people grow and how hard enemies hit. A great danger is always
  seen coming. A game can be shared as a short word, so that two people play the same valley.
- **Not another pile of cards**: Amazing Cultivation Simulator added a mode with hundreds of random heavenly laws in 2024, and a TapTap player
  calls it pointless. We have fate cards already. This version changes the pace of a game and how hard it is, and adds no new kind of card.
- **Gemini**: `heavens/steady`, `idle` and `fickle`, a sign for each heaven, and `heavens/1` to `heavens/9`, a seal for each step (80 x 80). Until then they are
  carved characters.
- **Done when**: the computer player wins easily on the first step and seldom on the ninth, and loses to its own mistakes rather than to one bad roll.

### 0.25.0, teacher and pupil 师承, done by Claude

- **Claude**: a teaching hall 传功堂, where the master or an elder teaches many at once and what is heard depends on the hearer. Lines of teaching: a pupil
  takes a teacher, inherits part of an art, and a line has a name, a manner and a quarrel with the next one. Elders open peaks of
  their own, each with a bent and its own wishes. Peaks compete, and the master keeps the peace or does not.
- **Gemini**: the teaching hall, a banner for each peak, and a family tree of teachers.
- **Done when**: after three generations one can tell from a fighter who taught their teacher.
- **Built**: `sim/lineage.gd` (manners, lines, peaks, quarrels), `sim/lecture.gd` (the hall), pages in `ui/lineage_page.gd` and `ui/lecture_page.gd`, the tree in `ui/teachers_view.gd`.

### 0.25.1, specialty rooms 五行秘室, done by Claude

- Five materials in five ranks, six legendary anchors (`sim/essence.gd`), nineteen specialty rooms (`sim/refit.gd`), `ui/anchor_page.gd`. Asked for by the owner.
- **Gemini**: pictures for the five materials, the six anchors and the nineteen rooms.

### 0.26.0, ways of a sect 道统, done by Claude

- **Claude**: a sect swears to a way made of a few beliefs, drawn and chosen by chance and deed. Beliefs change rules, feasts, dress, who
  wants to join and who takes offence. New beginnings that play differently: a sword sect that lives by its duels, a sect of beasts in human form 妖宗,
  a temple that lives on incense, and one that starts on the demonic path.
- **Gemini**: robes, gates and hall ornaments for each kind of sect.
- **Done when**: two games with different ways ask for different buildings, people and fights.
- **Built**: `sim/tenets.gd` (twelve beliefs, eight pairs, zeal, trials, duels, five beginnings), `ui/tenets_page.gd`. `Studio.way` says how the sect dresses; robes can read it in `ui/painter.gd`.

### 0.27.0, the wide world 天下大势, done by Claude

- **Claude**: spirit veins that all sects want, leagues of several sects, small sects that serve us or somebody else and send tribute, a meeting of
  all sects every few years where things are settled by votes, favours and duels, and a mortal court 朝廷 that taxes, begs, and falls. A guest court 迎客院
  for envoys, spies and hostages.
- **Gemini**: borders and banners on the world map, the meeting ground and the mortal capital.
- **Done when**: one can win a game without a war, and lose one without a raid.
- **Built**: `sim/concord.gd` (veins, leagues, small sects, the assembly every thirty days), `sim/throne.gd`, `sim/envoys.gd`, `ui/concord_page.gd`. What the map can read: `g.concord.veins`, `g.concord.leagues`, `g.concord.small`, `g.throne`.

### 0.28.0 to 0.33.0, a great sect 百人宗门

The owner's wish of 27 December. The whole design is in [2026-12-27-great-sect-design.md](superpowers/specs/2026-12-27-great-sect-design.md):
a sect of a hundred (0.28.0), the master in person (also 0.28.0), a sect laid out on an axis (0.29.0), nine provinces (0.30.0), a hundred arms (0.31.0),
arts and heart methods (0.32.0), a sect that lives by itself (0.33.0).

- **Built for 0.29.0**: `sim/layout.gd` (nine plans in `Layout.PLANS`, plus the master's own design), `ui/plan_page.gd`. A plan is drawn for the right side and mirrored; `Layout.walls` and `Layout.paths` give its tiles.
- **Built for 0.30.0**: `sim/nine.gd` (provinces, places, affairs, far gates), `sim/far.gd` (six sects met later), `sim/rivals.gd` (their people, halls and heirs), `sim/mounts.gd` (twenty mountains), `ui/nine_page.gd`. New places keep an older `kind` for the rules and carry a `sort` for name and picture.
- **Built for 0.31.0**: `sim/arms.gd` (how each weapon fights, materials, inscriptions, sets, fifty named pieces, tempering, dents, spirits, the skill of a hand), `ui/arms_page.gd`, `tools/items/arms.py` (its pictures). Clothes are five slots now: `head`, `armor` (the body), `hands`, `belt`, `feet`; `Arms.BODY` lists them.
- **Built for 0.33.0**: `sim/bazaar.gd` (the evening market, what people carry for themselves, fakes), `sim/debts.gd` (loans, favours, healing each other), `sim/circles.gd` (circles and what they ask for), `sim/contest.gd` (the small contest), `sim/heads.gd` (aims, purses and wishes of those who lead), `sim/beds.gd` (one place for every bed, used by the rules and by the picture), `ui/life_page.gd`, `ui/stall_art.gd`. Everything of the market and circles is kept in `g.life`, with a random stream of its own.
- **Built for 0.32.0**: `sim/canon.gd` (the book: forty heart methods, forty named forms, ten schools), `sim/lore.gd` (layers, pairs, guarded arts, night visits, cave walls, mending, joining), `sim/arts.gd` (what an art does in a fight), `ui/lore_page.gd` (the library). `RegionMap.facts` now carries `vein_el`, `leagues`, `capital` and `assembly`.
- **Gemini** can prepare: gate, covered walks, courtyard walls, pools and lamps for 0.29.0, and a world map of about 784 x 860 for 0.30.0. Sizes follow in
  [ART.md](ART.md) before each of them.

### 0.34.0, written in Chinese 重写中文

The owner found many mistakes in the Chinese. Every line of `lang/zh.tsv` is written again, and new text is written in Chinese first.
[chinese.md](chinese.md) keeps the voice and the words. `ui/zh.gd` learned measure words, lists and rows of effects.

### 0.35.0, the upper realm 上界

- **Claude**: a star terrace 观星台 to read and turn what is coming, and gates to a small upper realm for those past the Golden Core: a second place with its
  own ground, dangers and old faces who rose before. What is won there comes home, and people can choose to stay.
  Those who rose can come down for a while to teach.
- **Gemini**: the upper realm, by day and by night, and its music.
- **Done when**: day 200 of an endless game holds something day 100 did not.
- **Built for 0.35.0** (Claude): `sim/stars.gd` keeps the star terrace (`g.stars`): fourteen signs in `SIGNS`, who reads them, and five ways to
  turn one in `WAYS`. `sim/upper.gd` keeps the upper realm (`g.upper`): thirteen places in three heavens (`PLACES`, numbers from 1000 on), five
  kinds of air that change every twenty days with the roads, eight people who rose long ago (`ANCIENTS`) next to our own, keepers of the
  stairs, the sky market (`GIFTS`) and the empty throne. One walks there by the rules of `sim/roam.gd`. What signs and gifts do goes through
  `Fate.sum` and `Endless.mod`. The page is `ui/stars_page.gd`, plain drawings for it are in `ui/stars_view.gd`.

### 1.0, the finished scroll 功成

- **Claude**: balance over long games, a gentler first hour, and smooth battles on the phone.
- **Gemini**: one pass over everything for a single style, for the ear as well; the icon and the title screen.

No new systems in 1.0.

- **Built for 1.0.0** (Claude): in a fight and in a crowd everybody's full health is worked out once per step (`Person.fighting`), attackers and
  fighters ask what is the same for all of them once, and a crowd's day (`Sim.dailies`) and hour are spread over many steps. `ui/studio.gd` keeps
  finished pictures by size, drops the ones unused for longest, and a `Figure` holds on to what it shows. Only `Steward.URGENT` lessons open by
  themselves, the rest wait on the desk (`Steward.unread`), and `Events.breath` keeps questions apart in the first weeks. Joys and sorrows wear thin
  (`Person._wear`). `CROWD=100` with the picture part `speed` in `tests/shots.gd` measures a fight of a hundred.

## From 1.1 to 2.0: a mountain that is planned 营造

The owner decided in December 2026 that everything from 1.2 to 2.0 goes into building: a sect that is planned, connected and
worth looking at. What had been thought of for the time after 1.1 (people one remembers, power one can feel) waits until after 2.0.

### Why

Building was our weakest part. In a sect of 55 buildings that the computer player had raised by day 75 not one tile was
paved, no plan was chosen, and nothing was the worse for it. From a long house it was 17 tiles on average to the kitchens, halls and fields. The
best order there is gave a building 10 points of feng shui and everybody 5 of mood. Our plans were a drawing one could follow, and the rules never asked for
a road, a neighbour or a middle.

What others do, and what we take from it:

| Game | What it does | What we take |
| --- | --- | --- |
| Foundation | People wear paths into the grass by walking, and living quarters are painted as areas | Trails that appear by themselves and can be paved; areas instead of single houses |
| Anno 1800 | What a public building offers travels along the roads | Reach is counted along the way, not as a circle |
| Against the Storm | Houses, ornaments and services within a hearth's circle raise its level | Courts that grow as a whole |
| Farthest Frontier | Homes only improve in pleasant surroundings | Good and bad neighbours |
| Manor Lords | A main street first, and plots along it | The way from the gate comes first, and buildings turn their doors to it |
| Amazing Cultivation Simulator | Rooms of one's own making, where walls, doors and elements decide how good they are | Feng shui for a whole court and a whole mountain |

### Rules for all of these versions

- **One may build anywhere, always.** A building without a road or a court works, only less well. Nothing is forbidden for the sake of order.
- **The land makes every mountain different.** No plan is best in every valley.
- **A finger is enough.** Drag, tap, undo. No version may need more taps for the same sect than the one before.
- **Old saves go on.** What stands keeps standing, and there is an easy way to bring it into order piece by piece.
- **Each reason can be read.** Whatever a place gives or takes is shown before one builds, as feng shui is today.
- **Measured.** The computer player builds with and without a plan on several maps. Order has to pay, and never to be the only way.

### The order

    version   1.2          1.3        1.4         1.5         1.6         1.7          1.8           1.9            2.0
    Claude    roads        courts     planning    goods       slopes      defence      feng shui     a lived-in     the immortal
              and doors               mode        on the way  and water   by layout    of the whole  mountain       mountain
    Gemini    paving,      walls,     drawing     carts,      stairs,     gates,       Qi one        wonders,       one style,
              trails       gates      style       stores      bridges     damage       can see       gardens        far view

### 1.2, roads and travel 山道与行旅

- **Claude**: the mountain gate 山门 in three grades, and a main way from it. Every building has a door; a path of gravel leads from it to the nearest way
  by itself (this can be turned off), and a building carried close to a way clicks into place beside it. Feet wear trails into the grass where people really walk; trails are paved
  with one tap. Four kinds of way with their own speed. A building shows how many steps it is from the gate, a bed, a kitchen.
  **Travel 行旅** (`sim/travel.gd`): on foot, in a carriage, on horseback, two to a sword, on one's own sword. Each has its speed and moves on the world map; at home
  whoever can fly takes to the air when the way is long. **Work that shows 劳作百态**: whoever has arrived is seen doing it, with a tool, a motion and whatever flies off.
  **Relay stations 驿站** (`sim/relay.gd`): cranes fetch whoever has a long walk ahead, the weary first; a roc carries eight between two stations. Out on the map stations shorten the roads.
  **Bringing it home 搬运** (`sim/haul.gd`): what is cut, dug, picked or harvested is on somebody's shoulder first, and counts once it is set down at the treasury, the great hall
  or a kitchen. Trees fall away from the axe, boulders and crystals come apart.
- **Gemini**: worn earth, gravel, flagstones and imperial stone with proper corners and crossings (`ui/road_art.gd`: `trail`, `gravel`); the gate in three grades (`gate`); the riders,
  the carriage and the flying sword (`ui/travel_art.gd`: `party`, `blade`, `streaks`); the tools and motions of 27 kinds of work (`ui/work_art.gd`: `body` moves the figure, `draw` puts the tool in its hands),
  what people carry (`burden`), and what is left of a boulder or a fallen tree (`shards`, `dust`),
  the crane and the roc (`ui/travel_art.gd`: `bird`, `near_wing`; at home and on the map) and the station itself (`ui/house.gd`, "relay").
  All of these are plain first versions, and may be painted over entirely as long as the functions keep their names.
- **Done when**: nine of ten buildings of the computer player's sect stand on a way without being told to (reached: 44 of 47), and the same trips between its buildings take
  a quarter less time with ways than without (gravel alone: 13 to 19 in a hundred; jade tile: 18 to 25, since much of a trip is inside the buildings).

### 1.3, courts 院落

- **Claude**: drag out a court and give it a purpose: living, study, craft, fields, guard, guests. It brings its wall, gate and paving. Halls of the same purpose
  strengthen each other, and a court rises in grade as a whole. Bad neighbours: a forge beside a meditation hall, a beast garden beside beds. A name on every gate.
- **Gemini**: walls in the dress of each creed, moon gates, corner towers, a ground of its own for each purpose, trees cleared inside.
- **Done when**: from the far view one can tell the courts apart without reading a word.
- **Built** in 1.3.0 (`sim/precinct.gd`, `ui/precinct_page.gd`; plain drawings in `ui/precinct_art.gd`: ground, wall tint, gates, for Gemini to redraw). Measured on two grown sects: bringing buildings into courts keeps feng shui as good as it was, raising the courts adds 3 to 4 on average, and quarrels fall from 5 to 0 and from 9 to 2.

### 1.4, planning mode 蓝图

- **Claude**: time stands still and the whole mountain is seen from above. Draw ways, courts and buildings for nothing, move them, undo, compare two drawings. Builders follow in
  the order one gives. Layers show where people walk, what reaches where, noise, Qi. Keep a court as a pattern and set it down again. Tidying up for old sects: what
  would move, what it costs, one court at a time.
- **Gemini**: the look of a drawing on silk, and of a building that is only planned.
- **Done when**: a court of eight buildings takes under a minute on the phone, and a sect from 1.0 can be put in order without a loss.
- **Built** in 1.4.0 (`sim/draft.gd`, `ui/draft_page.gd`; plain drawings in `ui/draft_art.gd`: courts, ways, planned buildings, arrows, layers, for Gemini to redraw). A court of eight takes about a dozen taps. Two grown sects of 58 and 81 people, put in order court by court over nine days: feng shui on average from 37 to 39 and from 39 to 43, quarrels from 9 to 0 and to 2, no building and nobody lost, as many newcomers, and the mood as good as in the same sect left alone.

### 1.5, goods on the way 物流

- **Claude**: timber, rice and ore lie where they were made until somebody carries them. Stores and larders by district, porters and ox carts on wide ways, a kitchen that feeds as far as its
  way reaches. Quiet by default: it runs by itself and only a bad layout makes it slow.
- **Gemini**: heaps that grow and shrink, carts, people with loads.
- **Done when**: the same buildings in a good layout yield a fifth more than scattered ones, and nobody has to give a single carrying order.
- **Built** in 1.5.0 (`sim/goods.gd`, `ui/goods_page.gd`; plain drawings in `ui/goods_art.gd`: heaps, ox and cart, and `"depot"` in `ui/house.gd`, for Gemini to redraw). The same buildings well laid out
  brought in about half as much again as scattered ones (three days, two runs each: 636 against 422). Most of that was there before: walking to bed and to meals takes a quarter of the hours in a scattered sect, carrying only 2 to 3 of 100.
  A storehouse alone changes the yield too little to measure; its larder cuts the walking for meals by about a fifth. Goods are left lying only where a cart can come, because a second person on foot saves nothing.

### 1.6, slopes and water 依山傍水

- **Claude**: the ground gets height: terraces, stairs, retaining walls, cliffs one builds against, bridges, a stream one can lead through a court. High places are quiet and rich in Qi, and far to carry to.
- **Gemini**: cliffs, waterfalls, stairs, water in motion, mist below the upper terraces.
- **Done when**: two maps call for two different sects, and the upper court is somewhere one wants to send people.
- **Built** in 1.6.0 (`sim/slope.gd`; `g.high` holds a level from 0 to 3 for every tile, `Art.iso` lifts whatever stands there, `Art.ground_at` finds the tile under a finger, and `ui/ground.gdshader`
  draws walls, kerbs and stairs, for Gemini to redraw). New valleys lie in one of four ways. In 8 of 12 valleys the best ground for a meditation hall within 40 steps is now on a height, for a treasury in 3.
  Older valleys stay flat until their master raises something.

- **After it**: 1.6.1 gave everyone in a formation a place of their own and made manuals of them (`sim/zhen.gd`, `sim/forms.gd`). 1.6.2 lets a side stand in several at once (`sim/teams.gd`), adds the last
  formation of a sect (`sim/grand.gd`) and guardian beasts below the four guardians (`sim/wardens.gd`). For Gemini: pictures of the twelve (`art/pictures/guards/KEY`, 388 by 236) and the look of the last formation in `ui/war_light.gd`.

### 1.6.3, one landscape 一方山水

- **What it is**: the map reads as one picture. Woods stand by kind (`Woods.kind`), five great trees stand out (`sim/giants.gd`), some valleys have a lake (`World._lake`), the ground has one quiet palette a season and joined yards round the halls (`ui/ground.gdshader`).
- **How it is drawn**: `tools/trees/grow.py` grows everything green. The great trees are `art/pictures/trees/`, the woods one sheet, `art/woods.png`.
- **For Gemini**: any cell of the woods can be replaced alone (`art/pictures/woods/NAME.png`, 112 by 128), and so can every great tree (416 by 352) and what it drops (400 by 200).

### 1.6.4, streets and lanes 街巷

- **What it is**: a lane between any two houses and two steps of street before a door (`sim/streets.gd`). Suggestions and the snapping of a carried house keep to it; "Place freely" does not. `Streets.lay` draws a grown sect anew on the sheet of `Draft`: broad way, a street every five steps, moves in an order in which nobody waits in a ring.
- **For Gemini**: `RoadArt.gravel` now covers whole streets and crossings; a broad way with a kerb of its own would lift it.

### 1.7, defence by layout 山门防务

- **Claude**: attackers come up the ways. Outer and inner walls, gates that hold or fall, towers with a field of view, a last court to fall back to. Damage and fire stay where they happen and spread to neighbours.
- **Gemini**: gates open, shut and broken; scorched ground; scaffolding for repairs.
- **Done when**: the same people hold a good layout against an attack that breaks a scattered sect, and the report shows where it was decided.
- **What it became**: `sim/bastion.gd` holds the line (gates, what lies within), breaches, the view of towers, fire, mending, the outer wall and the account; `ui/bastion_page.gd` is the page, `ui/bastion_map.gd` the small map. Measured on eight valleys with the same 24 people on day 60: an open sect won three raids of eight, one behind brick six, one behind bluestone all eight.
- **For Gemini**: `ui/bastion_art.gd` is plain on purpose: `leaf` (one step of a shut gate, splintering), `rubble` (fallen wall or gate, with scaffolding while somebody mends it), `fire` on a house, `splash` of a bucket. `RoadArt.broken_gate` and `House.ruin` are in use now. The three grades of wall still look the same: `Art.sprite(ci, "wall%d")` could take a grade. Scorched ground is open.
- **Not in it**: other sects' own mountains keep their old rules.

### 1.8, feng shui of the whole mountain 风水大局

- **Claude**: Qi flows down from the peaks, along water and ways, and gathers or is lost. Gates, ponds, trees and walls lead it. The five elements of the courts feed one another or not. The great formation follows the ground plan.
- **Gemini**: the flow of Qi as a layer one wants to look at, and what a blessed court looks like.
- **Done when**: a player can say why a place is good after looking at the layer once.
- **What it became**: `sim/qi_flow.gd` works out how much Qi arrives at every step (springs, tolls, courses, shelter), the ties between courts and what the lie of the pillars adds; `ui/qi_page.gd` is the page. It is reckoned anew when something is built.
- **For Gemini**: `ui/qi_art.gd`: `draw` is called once a frame while the sight is on, on the ground and behind the houses. Springs, currents in three strengths, running lights and doors without Qi are plain first versions. A blessed court has no look of its own yet.
- **Not in it**: other sects' mountains.

### 1.9, a lived-in mountain 人间烟火

- **Claude**: people use what one lays out: morning practice in the square, tea by the pond, stalls along the way, lanterns at a feast. Guests walk a route and tell others what they saw. Great works 奇观 raised in stages over many days. The other sects' mountains follow the same rules and can be walked through.
  Scaffolding round what is being built. Skill that shows: a master smith throws longer sparks, a master healer's light reaches several people. Scenes for two: a stretcher
  for the wounded, tea together, a teacher correcting a stance. Cranes and tigers to ride for the highest ranks.
- **Gemini**: the great works, gardens by season, squares full of people.
- **Done when**: watching the sect for five minutes without touching it is a pleasure.
- **What it became**: `sim/commons.gd` finds the widest open floor and the pleasant places, and holds morning practice, feasts, sitting and the litter; `sim/marvels.gd` the five great works, one of each, in three stages;
  `sim/sightseers.gd` the visitors, their walk and what they tell. `ui/commons_page.gd` shows it all with reasons. Stalls stand along a way when there is one. On other sects' mountains and in towns people practise and stroll.
  Measured on three late saves: 16 to 25 people come to the square of a sect of 60 to 90, and a step takes about as long as before.
- **For Gemini**, all plain first versions: `ui/marvel_art.gd` (pictures under `buildings/` take its place: `bell`, `lamps`, `swordwall` with `-g2`, `-g3` for the stages, `mirror-inside`, `seasons-inside` with `-inside-g2`, `-inside-g3`; the drawn garden
  shows which bed is in season, a picture would need `Studio.season`), and `ui/life_art.gd`: `draw` ("fist", "cheer"), `pole` and `sky` (lanterns), `scaffold`, `litter`, `master` (what skill adds to common work, 1 to 3). Riders are put together in `Valley._mounted`.

### 2.0, the immortal mountain 仙山

- **Claude**: a sect grows visibly from three huts to an immortal city in five forms, and each form asks something of the ground plan. A new first hour that teaches planning by doing. Balance over long games, speed with everything built, a picture of the whole mountain one can keep.
- **Gemini**: one pass over everything for a single style; the mountain from far away, in cloud and at night.
- **Done when**: two players' mountains look nothing alike, both look planned, and a hundred people walk them smoothly on the phone.
- **What it became**: `sim/stature.gd` holds the five forms: how many people each wants and which things of the ground plan it looks at. `ui/stature_page.gd` shows them, `Valley._pennants` and
  `Valley._draw_aloft` put them on the mountain, `ui/postcard.gd` takes the picture. A plan's place now follows the huts that stand (`Layout.seat`). Building kept the game for almost a second on a
  large map; the crossings, the ground's picture and the grid people walk on are now kept as long as the ground is the same.
- **For Gemini**: done in pull request 97. It covers `ui/stature_art.gd` (pennants, clouds, cranes, floating rocks), pictures `art/pictures/stature/1` to `5` at 396 by 150, the frame and the seal in `Postcard._mount`.
- **Not in it**: how the mountain looks at night from far away.

No new systems in 2.0.

### 2.1, people one remembers 人物, built by Claude

- **What it is**: a handful of people in a crowd of a hundred whom the player knows. `sim/origins.gd` holds the words: sixteen plain beginnings, fourteen pasts
  with their endings, twenty-four habits, five ways to spend an hour. `sim/cast.gd` holds the rules: closeness 0 to 100, chapters at 20, 45 and 75, one every two and
  a half days at most, never the same past twice in a house, and the book of lives. The chapters stand in `sim/tales.gd` as `past_KEY1` to `past_KEY3` and say what
  every answer does like any other tale. `ui/cast_page.gd` shows it all. On the map `Valley._mark` puts a small red seal over whoever is close.
- **For Gemini**: a picture for each past, `art/pictures/pasts/KEY` at 388 by 236, shown with its chapters as soon as it is there (`ash`, `groom`, `thief`, `guard`, `healer`,
  `prince`, `twin`, `dice`, `name`, `opera`, `ferry`, `page`, `wolf`, `star`; the texts say what is in them). The seal `Valley._mark` is plain. Two people at tea, at a
  chessboard, over wine or at a writing table have no scene of their own yet: `WorkArt` uses the bowl and the brush.
- **Next**: power one can feel 神通.

### 2.2, power one can feel 神通, built by Claude

- Great powers 大神通 in `sim/might.gd`: fourteen, each held by one person of the house at a time, waking from Foundation on and gathering for four to seven days. The captains of later raids gather theirs in eight breaths, and can be held, hurt or answered.
- Spells take one of two turns (`Spells.TURNS`), and the element of one clings to an enemy for the next (`Spells.meet`).
- The page is `ui/might_page.gd`, the full-screen moment `ui/might_moment.gd`.

**For Gemini.** Everything one sees is a plain first version:

- `ui/might_art.gd`: `burst(k)` for each of the fourteen (`u` runs from 0 to 1, how long is in `LONG`), `gather`, `clash`, `burning`, `turning`, `soldier`, and `scar(k)` for what stays on the ground.
- `ui/might_moment.gd`, `_draw`: the brush stroke and the writing across the screen. It holds the world still for 1.5 seconds; please keep it that short, and keep the tap that skips it.
- Whoever stands as tall as the sky is their own figure at four times the size, so its pixels show. A larger drawing for `Valley._giants` would help.
- A sound for each power. Now it is the gong and thunder, lower.
- `StatureArt._crane` paints each picture of a crane's wing beat once and keeps it, because five cranes drawn feather by feather took about 8 ms of every picture. Please draw it through that, or something like it, if the crane changes.

### 2.3, grudges and friends 江湖恩怨, built by Claude

- `sim/peers.gd`: whoever leads a raid or a war against us is a person of another house, with a temper, an opinion of us and often one of ours they measure themselves by. They grow by the day, shut themselves away after a defeat, and come back for a duel, with a letter, a warning, or one bag. When a captain falls, the player decides what becomes of them.
- Whoever takes the high seat of a house brings their opinion of us along (`Peers.tilt`). The ranking of all under heaven is written down every ten days. `ui/peers_page.gd` is the page.
- Figures on the map are painted at twice the size (`Studio.figure`, `Studio.foe`), as Gemini proposed in pull request 104.
- **For Gemini**: a picture of a duel at the ford for `Hud._show_bout` when `g.bout` has `peer`; a face for each temper (`Peers.face` says who, `p.temper` how); something on the map that shows which attacker is the captain; the page of the ranking as a scroll on a tavern wall.

### 2.4, sect wars 宗门大战, built by Claude

- `sim/campaign.gd`: the army (`g.host`): teams with a leader and a task, the road, days in camp, scouting, the three posts, rice, terms, and what comes of them later. The same file runs an enemy that camps below our gate.
- `sim/siege.gd`: a storm on their mountain. The wall and the gate are real, teams follow a path of their own (`Siege.road`), the gate keeps its damage between storms.
- `ui/campaign_page.gd` is the page. The small march of 2.0 stays as it is.
- The launcher icon is new, asked for by the owner: `tools/icon.py` makes all three files out of `story/chapter-5.png`.
- **For Gemini**: `ui/camp_art.gd` (tent, banner, weapon rack) and `ui/camp_map.gd` (the plan of the siege) are simple drawings, please make them your own; a picture for each of the letters and scenes (the lamp over the gate, the call from the wall, rain in the tents, the village, the enemy on the road, the branch, the packed bag); an army on the map as a column with banners instead of one walker; a gate that shows cracks; music for the camp and for the storm.

### 2.5, a clear desk 案头清明, built by Claude

No new system, only a smoother game.

- `sim/tray.gd`: questions that can wait lie on the desk as letters (`g.tray`). `KINDS` are what the player may let through, `answer` is an elder deciding in character, `judge` teaches them. Only what arises by itself goes there, never what the player began.
- `sim/deeds.gd`: three small goals at a time (`g.deeds`), a gift for each and one of three boons for every fourth.
- `sim/index.gd` and `ui/index_page.gd`: every page in one list, with search, shortcuts, and the pace at which pages turn up. **A new page goes into `Index.LIST`, `Index.ready` and `IndexPage.open`**; a test looks after it.
- `ui/desk_page.gd` is the last button of the bar: Today, Letters, Pages, Routine, Chronicle.
- **For Gemini**: one pass over all menus, so that buttons, headings and icons match on every page. The search glass (`find` in `ui/icon.gd`) and the desk are simple stand-ins: the desk button still borrows the chronicle's icon. Wanted besides: an icon for every heading in `Index.GROUPS`, a sealed letter for the letters tab (light and weighty), a small picture for each of the ten boons in `Deeds.BOONS`, and a soft sound for a letter being laid down.

### 2.6, secret realms 秘境探幽, built by Claude

- `sim/depths.gd` is what is new about a realm: floors, blessings, curses, riddles, doors, friends, treasures. `sim/depth_lore.gd` holds every word and number of it. `sim/realm.gd` stays the frame: the map, steps, air, fights, the way out.
- `ui/realm_map.gd` draws the map and the signs, darker with every floor. `ui/realm_page.gd` is the page.
- Every picture below is used as soon as the file is there; until then plain drawings stand in.
- **For Gemini**: a background for each kind of realm, `realms/<theme>` at 372 x 372 (`palace`, `tomb`, `garden`, `home`, `school`, `fair`); signs for the twelve new chambers, `chambers/<kind>` at 44 x 44 (`shrine`, `riddle`, `chasm`, `odd`, `champion`, `captive`, `throne`, `blade`, `ember`, `study`, `yard`, `stall`); the six treasures, `keeps/<id>` at 64 x 64 (`tidelamp`, `lastblade`, `ashrose`, `chessboard`, `bronzebell`, `brassscale`); guardians that look as if they had stood there for a thousand years, and sworn ones that bow before they fight; quiet music for the deep floors.

### 2.7, families and generations 家族传承, built by Claude

- `sim/clan.gd` holds the families (`g.clans`): who belongs to which, standing, content, old blood, family arts, heirlooms, wishes, quarrels, matchmaking, and how a child is brought up. `sim/clan_lore.gd` holds every word and number of it.
- A person carries `clan`, `blood {k, v}` and `born_as` (the generation). A child besides carries `way`, `tutor`, `did` and `grab`.
- An heirloom is an ordinary item with `kin`. Nothing lends, melts or sells one by itself.
- `ui/clan_page.gd` is the page: Families, Children, Matches.
- **For Gemini**: a gate board for a family in place of the plain seal with its character (`crest` in `ui/clan_page.gd`), in five grades from a plank to carved gold; a sign for each of the fourteen bloods in `ClanLore.BLOODS`, and a faint light round somebody whose blood is as strong as the first of them; the ten things laid on the red cloth (`ClanLore.GRAB`); a picture for each of the six ways a child may spend its days (`ClanLore.WAYS`); a golden cord round an heirloom; children who look like children, at four, nine and fourteen; a wedding between two houses.

## From 2.8 on: a world that trades 万商

The owner wants more than a cultivation game: a world to live in, where trade is a whole second way to be great. The rule
for all of these versions: **nothing comes from nowhere.** What is sold was made by somebody, carried by somebody and paid
for by somebody, and the player can walk up to every one of them. A sect that never trades must still be able to win.

| Version | Name | What it adds |
| --- | --- | --- |
| 2.8 | the living market 坊市 | A street at home with shops, neighbours, rumours, contracts, sales and a night market |
| 2.9 | roads of silver 商路 | Every town has its own stores, makes some things, lacks others, and sets its own price. Our own carts, with a driver, guards, a route, tolls and robbers. The great houses run carts too, and one can see them on the map. What we know of a price is as old as the last person who came from there |
| 3.0 | a hundred crafts 百工 | Things people make: tea, wine, silk, paper, incense, tools, porcelain. Workshops with masters and apprentices, quality, and our own seal, which is worth something once it is known. Everybody in the sect and in the towns wants some of these things, by purse and by taste |
| 3.1 | stones and oaths 灵石庄 | Spirit notes with our qi in them, loans against heart oaths, shares in the spirit veins of the great houses, escort talismans, a price war, a hoard, and the ebb of the spirit tide, when it all comes due |
| 3.2 | wealth into the Dao 以财入道 | Spirit goods, heart oaths that come due, stones burnt for heaven, red dust, and trade as a Way |
| 3.3 | a lighter hand | Fewer screens, fewer taps, and only what a sect needs |
| 3.4 | the first fifteen minutes | Three founders, a broken gate, a stranger at dusk |
| 3.5 | moments that matter | Slow time, drama on the mountain, real crises |
| 3.6 | everybody has a life 众生 | Customers are people with a home, a trade and a family, who come back, remember, get rich and go under. Towns grow and shrink by how they are fed. New villages settle along a road that is safe |
| 3.7 | the town below the mountain 山下镇 | Families ask to live below the gate. You give them land and lanes, they build. A well, a clinic, a school, a watch and a temple decide who comes and who stays. Rent, goods, hands and children come of it, and raiders reach the town first | houses, needs and people of the town |

### 2.8, a living market 坊市, built by Claude

- `sim/mart.gd` holds the street (`g.mart`): shops, neighbours, rent, peace, customers, rumours, contracts, the hammer, the night market. It has its own dice. `sim/mart_lore.gd` holds every word and number.
- `g.mart.lane` is where the street runs: two rows of shops with a paved lane between them. The master may lay it anywhere.
- `ui/mart_page.gd` is the page: Shops, Dealings, Great houses. `ui/valley.gd` draws a shop with `StallArt`, by the number of its trade.
- **For Gemini**: a front for each of the thirteen trades in `MartLore.TRADES` in place of the four stalls, in three sizes (a counter, a house front, a house with an upper floor), seen from both sides of the lane; hanging signs; an arch at each end of the street in five grades; emblems for the four great houses (`MartLore.HOUSES`); customers who carry baskets, parcels and children; lanterns at dusk; three lamps in the dark for the night market; the red cloth and the hammer; the sound of a street, by its grade.

### 2.9, roads of silver 商路, built by Claude

- `sim/trade.gd` holds the stores and prices of every town (`g.trade.towns`), what we have heard (`seen`), our caravans (`lines`) and our houses in other towns (`branch`). It has its own dice. `sim/trade_lore.gd` holds the words and numbers.
- A caravan is an ordinary trip (`g.region.trips`, aim "line") with a cargo and a purse, so the map shows it like any other. Other people's carts are walkers of kind "cart" in `g.afoot`; `house` says which great house one belongs to.
- `ui/trade_page.gd` is the page: Prices, Caravans, Our houses.
- **For Gemini**: a cart for our own caravans, by the way they travel, that looks full or empty; a cart in the colours of each great house; a house of ours in another town in three sizes; pictures for the eight moments on the road (`TradeLore.MOMENTS`); a sign on the map for a town that has run out of something; the sound of a cart on a road.

### 3.0, a hundred crafts 百工, built by Claude

- `sim/wares.gd` holds what lies on the shelves, the seals, orders and named pieces (`g.wares`), with its own dice. A workshop is the room `workshop` with `r.ware` (its craft) and `r.pace`. People have `d.bench` (their workshop) and `d.hand` (practice by craft). `sim/ware_lore.gd` holds the words and numbers.
- Caravans carry wares in `t.wares`, by "craft:quality". The street sells them through its shops.
- `ui/wares_page.gd` is the page, `ui/craft_art.gd` the plain inside of a workshop.
- **For Gemini**: `ui/craft_art.gd` is yours now: the inside of a workshop for each of the seven crafts (`CraftArt.inside`), perhaps richer with the grade of the hall; a movement for each craft at the bench (task `make`, today borrowed in `ui/work_art.gd` from other work); pictures for the seven wares in five qualities; seals; pictures for the ten moments and the fair (`WareLore.MOMENTS`); sounds for a loom, a potter's wheel and a small hammer.

### 3.2, wealth into the Dao 以财入道, built by Claude

- `sim/ling.gd`: spirit goods 灵品, made in a workshop whose `ling` switch is on, used up by breakthroughs, tribulations, the furnace, the forge and the talisman table, or handed round once a day. `sim/reckon.gd`: what heaven weighs (`Reckon.weighed`), heart oaths that come due, stones burnt in a tribulation, the breath of the vault, beasts and Qi storms on the road, red dust and the Way of trade. Words and numbers in `sim/dao_lore.gd`, everything saved in `g.dao`.
- There is no new page on purpose: `ui/dao_page.gd` draws parts of the crafts page and of the vault's page.
- **For Gemini**: pictures of the seven spirit goods (`DaoLore.LING`), which should glow a little beside their ordinary kind; stones that burn white on the thunder altar, and stones thrown at the lightning (stance `burn`); a Qi storm and beasts around a caravan; the eight moments in `DaoLore.MOMENTS`; a full vault that breathes light.

### 3.7, the town below the mountain 山下镇, built by Claude

- `sim/below.gd` holds the town (`g.below`): its land (`fields`, 15 by 9 steps each, three at most), houses of two by two steps with the door on a lane, five needs, rent and standing orders. Its families are those of `Hearth`, with `below` set and a gladness of their own; `Hearth.where` says where somebody lives. It uses the dice of `Hearth`. `sim/below_lore.gd` holds the words, prices and nine matters, which come in the turn of the village matters, so nothing interrupts more often than before.
- Whoever asks what stands on a tile must ask `Below.ground` too, as `World._weigh`, `World.place_problem`, `Roads._ground` and `Mart._full` do.
- In a raid `Below.landing` puts the enemies on the far side of the town and `Below.aims` sends two in three at the houses (aim `town`). While `Below.holding`, `Bastion` lets our people leave the walls.
- The people in the lanes are only seen, never kept (`Below.strollers`).
- `ui/below_page.gd` is the page: Town, Houses, Decisions. `ui/below_draw.gd` draws the houses.
- **For Gemini**: everything in `ui/below_draw.gd` can be painted better. A picture `art/pictures/town/<kind>.png` (352 x 344, the middle of the ground at 176, 232) takes the place of a drawing: `hut0` to `hut2`, `house0` to `house2`, `court0` to `court2`, `great0` to `great2`, `ash`, `frame` (a house being built), `well`, `clinic`, `school`, `watch`, `temple`. Also: plain clothes for the people of the town, who look like disciples now (`Studio.outsider`); a burning roof while raiders are at a house; the town on lantern nights; a sound for the town (hens, a mallet, children reciting) and for the night watch.

### 3.6, everybody has a life 众生, built by Claude

- `sim/hearth.gd` holds the families (`g.folks`): a head who is a person like any other, their kin, a purse, what they think of us and what they remember. It has its own dice, and `Main` begins it, so a game made in a test is as quiet as before. `sim/hearth_lore.gd` holds every word and price of the fourteen matters.
- `Mart._comes` asks `Hearth.comer` who walks up the road. Six in ten customers are somebody we can know. A tap on one opens their family.
- `Hearth.change` says how a town grows, `Hearth.size` how much more it trades for it (`Trade` asks), `Hearth._found` puts a new village on the map.
- `ui/hearth_page.gd` is the page: Families, Towns.
- **For Gemini**: clothes for townspeople, so that a ferryman and a weaver do not look like disciples (`Studio.outsider`; `Hearth.shows` could name the trade), older faces for heads over fifty and a child's figure for those who are brought along; a village on the map in three sizes, from four roofs to a small town (`Hearth.grown`); and pictures for "a new village" and "the little one can hear the stones".

### 3.5, moments that matter, built by Claude

- `sim/vigil.gd`: a breakthrough to Foundation that takes its time (`g.vigil`), with a ring of onlookers (tasks `vigil` and `witness`) and one thing the master can do. `ui/vigil_bar.gd` stands below it. `Hud._modal(..., low)` is a card for the lower part of the screen, used by the tribulation.
- `Main.linger(seconds)` slows the world down. `Main._weigh` sees when: the last enemy, somebody fallen, somebody on the ground.
- `sim/crisis.gd` and `sim/crisis_lore.gd` (`g.crisis`): six crises, at most four in a game, with an omen before and an echo after. Prices are in `Crisis.fx`, and depend on how large the sect is.
- **For Gemini**: a pose for sitting at the gate of a new stage, with Qi drawn in from the ring; storm clouds over the altar that thicken from the first to the ninth strike (they have the upper third of the screen now); and a picture for each of the six crises (`CrisisLore.LIST`).

### 3.4, the first fifteen minutes, built by Claude

`sim/first.gd` tells the first days and `sim/first_lore.gd` holds their words. `Main` begins it for a new game only, so a game
made in a test is as quiet as before. Seven scenes, each at its hour; which ones come, and what they cost, follows from the
answers. The three founders keep their past (`Cast`), and the fight with the grey dogs does not count as an attack.

For Gemini, when there is time (the cards show faces until then): the broken gate with the name cut off, the shadow of a sword
lying across the valley at sunrise, the half token, and a grey dog of its own (it is drawn as an ash wolf now).

### 3.3, a lighter hand, built by Claude

- `Index.STRIP` says which pages belong together and in which order; `IndexPage.strip` draws the line below the title. A new page needs a place in one of those strips, and never a heading of its own.
- `Steward._step_in` puts somebody at the desk from ten people on. The desk, the chips and the badges ask `Steward.left`, which leaves out what that person answers.
- Measured with a grown sect of eighty: 18 small questions a day before, 6 after.

### 3.1, stones and oaths 灵石庄, built by Claude

- `sim/bank.gd` holds everything (`g.bank`), with its own dice: our spirit notes (`paper`, `trust`), loans we give (`asks`, `loans`) and take (`owed`), the four veins (`veins`), a hoard, a price war, and the ebb (`heat`, `omen`, `ebb`). `sim/bank_lore.gd` holds the words and numbers.
- The room is `bank`, its keeper the post `keeper`, who sits there with the task `vault`. `Market.pull` asks `Bank.pull` what a hoard and a price war do to prices. A caravan with a talisman has `cover`.
- `ui/bank_page.gd` is the page, `CraftArt.vault` the plain inside of the vault.
- **For Gemini**: the inside of the spirit vault (`CraftArt.vault`), its shelves fuller or emptier by `g.stock.spirit`; a spirit note 灵票 and an escort talisman 护行符 as pictures; a heart oath as a thin black line on a hand; pictures for the four veins (`BankLore.VEINS`) and the nine moments (`BankLore.MOMENTS`); the land when the spirit tide is out (`Bank.ebbing(g)`): lamps and stones a little duller; a movement for counting stones (task `vault`).

### 1.1, choices that count 取舍, built by Claude

It comes before all of this and is finished first. Small matters are settled by whoever they concern. Sixteen matters that weigh something
come one at a time; every side has a price, and most return days later. `sim/karma.gd` holds the rules, the tales marked "matter" and "due" in
`sim/tales.gd` the questions. A new sect starts with less, is attacked on the fifth day, and can bear its gate falling twice.

`sim/renown.gd` is the other half: six steps of a name decide who comes by themselves, everybody has a reason for coming (`d.came`), thanks and family letters
bring people in spite of a small name, parties can look for talent, and late bloomers wake where somebody has patience.

## The music 音律

Gemini overhauls the music and the sounds. Today `ui/sound.gd` makes all of it from sums when the game starts: a plucked
string, a flute, a bell and a drum play short phrases in five notes, one mood for each season and one for battle.

- **Free to change**: everything one hears, and how it is made. Better instruments in code, or recorded pieces in
  `art/music/` as `.ogg` files that loop.
- **Moods the game has room for**: the five seasons, day and night, a town, the wilds on foot, a secret realm, a tribulation,
  a raid, a great battle, a wedding, a death, the title screen. Claude adds one word for what is going on now before Gemini
  starts, so nobody has to read the rules to choose a piece.
- **Must stay**: `play(clip, pitch, db)` and `listen(...)` as they are called today, the names of the clips that buttons and
  halls use, and the two switches for music and effects. `test_sounds` in `tests/run.gd` checks them.
- **Limits**: every melody is new. Nothing from The Legend of Sword and Fairy, from any other game or from a recording of
  someone else's, not even slowed down. No download while playing. All recordings together at most 25 MB, and the game
  may not take longer to open.
- **Claude**: the switches and volume sliders on the settings page, and measuring that battles stay smooth.
- **Done when**: an hour of play has no piece one wants to switch off, and it sounds right through a phone's own speaker.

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
| `ui/sound.gd` | Gemini's. Claude only calls `play` with a name that exists, and asks for new ones. |
| `lang/zh.tsv` | Claude's. Gemini writes new English text in the pull request, and Claude adds both. |

## The long game, 4.1 to 4.4

Measured before this: from the eleventh goal on, a sect had three weeks or more with almost nothing to aim for, and then five goals in one day.

- **4.1, the long road 长路**: from the ninth goal on several are open at once and count whenever they are reached (`sim/goals.gd`, `ui/goals_page.gd`). Each size of sect has burdens of its own, which cost something daily until they are dealt with (`sim/burden.gd`; built by Claude).
- **4.2, people you know 知交**: nobody has more than three to five close friends besides family and teachers (`Person.room`); two of similar standing measure themselves by each other for a week or two and end as friends, as equals or in a feud (`sim/rivalry.gd`, state in `g.duels`); the people near the master stand at the lower edge of the valley (`ui/faces_bar.gd`, chosen with `Cast.watch`); small news of everybody else is counted and told at dawn (`Rivalry.murmur`). In the sects measured, close friends went from 12 each to 2 (the best liked from 69 to 8), and messages from about 190 to 100 a day with 150 people.
- **4.3, a weapon of one's own 本命神兵**: the forge makes simple weapons for whoever has none, of the kind that suits them (`Smithy.next`, `Smithy.arm`). Whoever is at home with a weapon may bind themselves to it; it grows with what the two live through, mourns, and goes to an heir (`sim/pact.gd`, state in `it.bound`, `it.past`, `it.grief`). The master forges by hand: bellows, hammer, water, and three bolts for a great one (`sim/smithy.gd`, `ui/anvil_page.gd`, `ui/hands_play.gd`).
- **4.4, the duel of arms 兵道争锋**: six families of weapons in two rings of three, and a great move for each (`sim/clash.gd`, `ui/clash_bar.gd`, state in `g.battle.clash`); rumours of named weapons that decide whom they go with (`sim/hunt.gd`, `ui/seek_page.gd`, state in `g.seek`); weapons on people and on the rack beside the forge (`ui/carried.gd`).
- **4.5, less but better 删繁就简**: no new systems. Battle powers are round pictures (`ui/power_seal.gd`; each page gives its own with `seals()`), a rule for what deserves words (`sim/hush.gd`), and a shelf on the desk. Order pictures are in `BattlePage.ORDER_PIC`, guardian beasts share `anchors/stone` with their character beside it: pictures of their own, 128 by 128 on a clear background, would be welcome.
- **4.6, another life 来生**: a new sect can stand in the world an earlier one left behind (`sim/bygone.gd`, `ui/bygone_page.gd`, state in `g.bygone`; what a sect leaves is kept by `Cycle.keep`). The old sect is one of the great ones or a ruin, its tomb gives one thing a visit, old faces are born again, and one of nine fates changes the rules. Gemini: the nine fates and the three things in the tomb are seals with one character each (`Bygone.LIVES`, `Bygone.THINGS`). Pictures of their own, 128 by 128 on a clear background, and a scene of the door in the hill would be welcome.
- **4.6.1, room for the mountain 开阔**: one strip on top that opens with a touch, only what runs out is shown unasked (`Larder.low`), one button for the tools over the valley, no names in a fight but the master and whoever was touched, honours told after the fight, pictures before buttons on the desk, in Build and in Disciples, and a storeroom (`ui/shelf.gd`). Gemini: the boards are drawn by code. A painted shelf, 220 by 236, empty, with a front board of 76 for the name, would be welcome, and a pile of each of the eight goods in three sizes.
- **4.6.2, blows with weight 力道**: `ui/impact.gd`. Every blow gets a weight from 0 to 3 (`Impact.weight`); a push, a light, a sound, a shake and a held moment follow from it. `fx` entries of kind `hit` and `hurt` now say who, from where, how much of a life, and whether somebody fell. The realms above the Golden Core open by themselves with the first core. Gemini: a struck pose and a fallen pose for people and beasts would replace the leaning and slumping of a standing picture.
- **4.7, beyond the Golden Core 金丹之上**: `sim/beyond.gd`, `ui/beyond_page.gd`, state in `g.beyond`, `d.gifts`, `d.soul`. One gift for each realm from Nascent Soul to Crossing Tribulation (`Beyond.LIST`), a storm with a face of its own on the way out of each (`Beyond.FACES`), and old ancestors who visit or come with an army (`e.ancestor`). Travelling through the void (`ride` `void`) is shown with the sword picture. Gemini: six paintings of the realms, `art/pictures/realms/4.png` to `9.png`, 288 by 288 on a clear background, a small glowing soul for the map and the valley, and a picture of travelling through a tear in the air would be welcome.
- **4.7.1, cleaner edges 精修**: Gemini's outlines, cutouts and ambience (pull requests 142 to 144). Seven cutouts kept their earlier version, because dark parts of the thing itself had become clear: `seals/crow`, `seals/willow`, `tenets/letters`, `tenets/hearth`, `keeps/chessboard`, `keeps/tidelamp`, `veins/water`. Gemini: these seven again, with the dark parts solid, would be welcome. Check them on a bright magenta ground.

Gemini: each burden is shown with a picture that exists already (`pic` in `Burden.LIST`). Scenes of their own would be welcome. The small sword on the faces of two rivals is `banners/sword`; a sign of its own for rivals would be welcome too. For 4.3 the fire, the water and the heat bar at the anvil are drawn in `ui/hands_play.gd`; a painted hearth and trough (360 by 360, clear background) would be welcome. For 4.4 people carry the item pictures (`kind-element`), and the painted fighter always holds a sword, so whoever fights with something else uses the standing pose: a fighting pose with empty hands would be very welcome. So would pictures of their own for the finest named weapons in `Arms.FAMED`, and the rack (`Carried.rack`).

## The master's hand 御物, 3.8 to 4.0

The rule: what stands on the mountain is worked with on the mountain. Pages are only for looking things up.

- **3.8, the hand**: people are picked up and set down at work (`sim/hand.gd`, `ui/palm.gd`); pages show pictures before words (`ui/tile.gd`).
- **3.9, living events**: quarrels, strangers and gifts are seen in the valley and answered there (built: `sim/scenes.gd`, `ui/scene_play.gd`).
- **4.0, battle by touch**: teams follow a line drawn with a finger, and powers are drawn as signs. Iron, lightning and the bell are worked by hand (built: `sim/baton.gd`, `ui/baton_play.gd`, `ui/hands_play.gd`).

**For Gemini**, whenever there is time: pictures of work for the signs over the houses, 64 by 64 in `art/pictures/things`: an axe,
a pick, a tea set for two, crossed wooden swords, a lotus seat for meditation, a sprouting field. Until then a censer, a bowl and a
training dummy stand in for them. Also plain clothes for townspeople and better town houses.
