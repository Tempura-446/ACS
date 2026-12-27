# A sect of a hundred 百人宗门

The owner's wish: a sect that grows past a hundred people who live among each other: heal, trade, quarrel, teach. A much larger
valley, resources that carry it, and a game that stays smooth on a phone.

## What we know

**Our own numbers**, measured on 0.27.0 on the build computer:

| | 20 people | 100 people |
| --- | --- | --- |
| One step of the world | 1.6 ms | 15.5 ms |
| Choosing what to do next, each time | 2.4 ms | 6.0 ms |
| Bodies (hunger, sleep, wounds), each person each step | 0.03 ms | 0.04 ms |
| Neighbours warming to each other, each hour | 0.5 ms | 23 ms, worst 50 |
| Loves, teachers and feuds, once a day | 7 ms | 289 ms, a stutter one can feel |

Test games end with 5 to 20 people. Three things hold them down: one admission day in 25 days with 4 to 10 at the gate, two beds
in a dormitory of nine tiles, and outer court workers who are only a number.

**Other games**

- *Amazing Cultivation Simulator*: players speak of 9, 14 or 18 people at most, advise a handful of outer disciples and about ten
  inner ones, and say that more of either makes it stutter. Rank changes everything: inner disciples do no labour.
- *Tale of Immortal*: sects of 300 to 940, but nearly all of them are a number. Ranks are climbed by contribution and by
  beating whoever holds the place. Players find handing out tasks every month tiresome, do not trust the automatic
  hand-out, and use mods to run the sect for them.
- *Songs of Syx*: nobles run parts of the realm. The maker says that a city must not need housing given out one by one.
- *RimWorld*: finding paths and jobs is what costs most; what helps is asking less often and remembering the answers.

**So**: nobody has a hundred people who are all somebody. That is our chance. It only works if they run themselves well enough
that the master wants to trust them, and if climbing the ranks is a story each time.

## How it will be

### 1. Fast enough first
- Everybody stays a whole person. No second, thinner kind of people.
- Bodies are counted every fourth step instead of every step. Who is where, which rooms are free and where the nearest tree is are
  kept in lists instead of being searched for each time. At most three people make up their minds in one step.
- Neighbours are found by squares of the map. Loves and feuds are spread over the day, some people each hour.
- **Goal**: 100 people for no more than 2.5 ms a step, and no step above 12 ms, on the build computer.
- People who are far from the camera are not drawn; crowds share one picture for each figure.

### 2. A valley four times as large
- 192 x 192 tiles instead of 96 x 96. The heart stays as it is: ridge behind, shelf, river in front.
- Around it: a high terrace to the north, terraced hills for fields to the east, an old forest with rare herbs to the west, a lake in the
  south, each with its own weather, veins and old places.
- **Peaks of our own 诸峰**: five places with room for a hall, dormitories and a yard, for lineages and elders.
- **Paths**: people walk faster on them, so roads are worth laying. Gates that carry over long ways come late.
- **Games already begun get the new land too**: the old valley stays as it was built, and the world opens around it.
- A small map in the corner, and buttons for home and for each peak.

### 3. People come
- Smaller intakes every five days beside the great admission day. How many depends on fame, on how those who live here speak of us, on
  villages under our wing, and on luck.
- Newcomers begin in the **outer court 外门** with a name, a face, roots, skills and a wish. The number in the outer court of
  today's games becomes people, a few each day.
- Hands off the desk: a rule says whom the gate takes in by itself (roots, nature, a craft we lack), and only the remarkable ones are shown.
- **Growth to aim for**: 10 people by day 10, 30 by day 40, 60 by day 80, 100 by day 130. Free beds, food and mood decide.

### 4. Room for them
- The dormitory stays for the first days, now with four beds. A **long house 弟子院** has twelve. Kitchens take two cooks, more with every grade.
- Rooms hold more with every grade. Fields come in terraces.

### 5. Ranks that are climbed
- Outer 外门, inner 内门, true 真传, elder 长老. Labour belongs to the outer court, crafts and guard duty to the inner, teaching and leading to the rest.
- Work, deeds and healing earn **contribution 贡献**. It buys arts, pills and a place in the trial.
- A **small contest 小比** every season: outer disciples fight, craft or debate for places in the inner court. Every one of them leaves
  a winner, a sore loser, and now and then an old grudge.

### 6. A life of their own
- **They trade.** Pills, gear, herbs and talismans change hands for spirit stones or for a favour. Prices move with what is scarce.
  A **disciples' market 弟子坊市** on every fifth evening, with stalls, bargains, swindlers and finds.
- **They heal.** Whoever knows how looks after the wounded without being told, takes a little for it from strangers and nothing from friends.
- **They lend and owe.** Debts are paid back, worked off, or end in a quarrel that reaches the hall of law.
- **They band together**: circles 小团体 around a craft, a home village, an elder or a grudge, up to twelve people. Circles help, hide and
  compete, and a big one wants to be heard.
- Teaching, sparring, courting, card games and gossip stay, now between many more people. News travels from mouth to mouth.

### 7. The master walks among them 掌门亲临
Until now the master has been a voice: a name, a face, an age and loves, but no health, no skills and no sword. That ends.
- The master becomes a whole person with the same sheet as everyone: attributes, both kinds of skills, a law, a stage, arts, gear, wounds.
- They live on the mountain: sit in the hall, walk the grounds, teach, heal and work. One tap sends them anywhere, or lets them follow their own day.
- They **fight**: on the walls, in sect wars and duels, in secret realms and the contest, as strong as they have cultivated. The first days
  give them a real lead over their pupils, which has to be kept up.
- Every hour spent on cultivation is an hour not spent on the sect: the desk can go to an elder while the master sits behind closed doors 闭关.
- Being struck down costs name and mood, not the game. Dying does what old age does now: the heir takes the seal, or the line ends.
- Foes aim at the master, and rivals may challenge them by name.

### 8. Elders carry the weight 长老理事
The master of a small sect does everything; the master of a large one must not have to. (First half built in 0.28.0.)
- **Every hall leads itself.** The head the master names, or else its best member as acting head, looks at what is needed each morning and hands
  out the work by skill. This is duty 值役: it earns merit, not wages. Paid posts stay the master's own tool.
- **Seats 长老席**: 2, and one more for every 12 people and every grade of the great hall, 12 at most. Whoever is fit but finds no seat waits.
- **Reach**: an acting head from the outer court directs 5 people, an inner disciple 6, a core disciple 8, an elder 20, and good speakers a few more.
- **New hands 分堂** go to a hall when they join, by gift and by where people are short. Once a hall for their gift is built, they may move there.
- Labour belongs to the outer court (5 hours of duty), an easier share to the inner one (3 hours), none to core disciples and elders.
- Later: the master sets a hall's aim and purse; elders lead in their own manner, well or badly; a report from each hall; two people who want the
  same seat; Works Hall, Law Hall 执法堂 and Teaching Hall 传功堂 with buildings of their own.

### 9. Resources that carry a hundred
- One person eats, wears out and earns the same amount all along; larger fields, better tools and grades make up for the greater number.
- What the sect earns: work and trade of its people, places on the map, tribute, missions. What it pays: food, stipends by rank, medicine,
  repairs, and winter wood.
- Trees and stone come back faster near home, and far woods and mines are worth a walk.
- Raids, sect wars and the throne's tax follow our strength, so a hundred people are not safe because they are many.
- **Tested with whole games**: at 10, 30, 60 and 100 people nothing piles up without end, and a well-run sect does not starve.

### 10. Later, once it stands
- Festivals for the whole sect; a stele with everyone's names 名册碑; families and clans with houses of their own; a sect newspaper nailed to the board;
  branch halls 分舵 in towns; whole halls marching to war with banners; the first hundred years written up at the end.

### 11. A sect that is laid out 宗门规制
Our buildings stand where there was room, so they look scattered. Grand sects have an order can be seen at once: one way from the gate to the main
hall, wings that answer each other, courts closed by walls, one paving under it all, and water beside the way.
- **The master draws a plan first.** A few plans of our own (one long axis, courts side by side, terraces up the slope, halls around a lake),
  each with a gate, a processional way, a square, the great hall, side courts for crafts, study and beds, and places for what comes later.
- The plan lies on the ground as faint outlines. Whoever builds taps an outline; the hall is turned, lined up and paved by itself.
- **Pieces that tie it together**: mountain gate, covered walks, steps, bridges, courtyard walls with moon doors, pools, lamps along the way.
- **Halls that already stand** can move into the plan one after the other, by the builders, at a price. Nothing is torn down unasked.
- **Whoever would rather draw freely** gets help too: halls catch on to neighbours and to the axis, and can be placed in mirrored pairs.
- **Order is worth something**: axis, balance, closed courts and paved ways each add a little to feng shui, mood, fame and the sect's grade. A sect
  without a plan loses nothing it has today.

### 12. Nine provinces 九州
- A world map about four times the area, in named provinces. Each has its climate, its goods, a leading sect, a mood towards us, and dangers that
  grow with the distance.
- Sixty to seventy places instead of about twenty-five. New kinds: great cities, passes, ferries, hot springs, old battlefields, caves, islands, hermitages, spirit
  woods, monasteries, demon dens, old gates that carry far, and a market that wanders.
- **Twenty other sects 二十宗门** (agreed: 10 righteous, 8 demonic, 2 neutral; the twelve of today stay, the Drowned Bell among them with a sunken temple of its own, and eight join them):

  | | Righteous 正道 | Demonic 魔道 | Neutral | Together |
  | --- | --- | --- | --- | --- |
  | Overlords 霸主 | 1 | 2 | 0 | 3 |
  | Great sects | 4 | 4 | 1 | 9 |
  | Small sects | 5 | 2 | 1 | 8 |
  | | 10 | 8 | 2 | 20 |

  The righteous are more, the demonic are stronger one by one. Two sects to a province, three in two of them; the small ones near home, the overlords far off.
- **Each has a mountain of its own**, laid out by hand in its own style with the plans of section 11, varied by the game's seed and made when it is first
  needed, so saves stay small. What a sect builds, loses and rebuilds is kept and can be seen on the next visit.
- **They go on developing**: treasury, buildings, recruits, heirs, wars, leagues and falls, by rules, not by living a hundred lives each. Four to six people of each
  are real persons with names, faces and memories. Only sects that are near, known or at odds with us make news.
- **Provincial affairs 州中大事**: every province has troubles and chances that run on without us and end differently when we take a hand.
- The unknown lies under mist, and scouts, maps, envoys and rumours lift it.
- Games already begun keep every place they know; the world grows around it.

### 13. A hundred arms 百兵谱
Today: five weapons, three armours, eight kinds of treasure, four slots.
- **Weapons** in families that fight differently, not only with other numbers: straight sword, sabre, heavy sword, twin blades, spear, halberd, staff, axe,
  hammer, whip, bow, hidden weapons, fan, flute, zither, brush, umbrella, flying sword.
- **Armour** by place on the body: head, body, hands, feet, belt, beside the treasure and the beast. Sets that wake when worn together.
- **What a piece is made of** decides what it can do: ores, woods, bones, silks and cores, each with its own nature.
- **Grown, not only found**: tempering 淬炼, inscriptions 铭文, sockets for spirit stones, repair, melting down, a spirit that wakes inside.
- Every weapon has its skill and its arts. The old five and all pieces in old games keep their worth.

### 14. Arts and heart methods 功法心法
Today: ten heart methods with their marks, and arts put together from seven powers.
- **Heart methods 心法** (thirty or more): what one's Qi is like. One main method and a lesser one beside it; some feed each other, some fight, and forcing two that
  fight is how people go astray 走火入魔. Each has nine layers, a condition to begin and a price.
- **Arts 功法** in schools: sword, sabre, fist and palm, finger, spear, movement, body tempering, sound, soul, formation. Each names the weapons it is for.
- **They are learned**: from the library, a teacher, a scroll, a wall in a cave or a foe watched closely. Each has steps from first grasp to perfection 入门 小成 大成 圆满.
- **They belong to somebody**: arts of a sect are guarded, stolen, bartered and fought over, and incomplete ones can be mended or made worse.
- **Our own**: whoever knows enough can join two arts into a new one and name it.

## In what order

| Version | What | One can feel |
| --- | --- | --- |
| 0.28.0 | Speed, the larger valley, long houses, intakes, halls that lead themselves, first balance | 100 people who run themselves |
| 0.28.1 | The master as a whole person who cultivates and fights | we are one of them |
| 0.29.0 | The laid-out sect, section 11 | it looks like a great sect |
| 0.30.0 | Nine provinces, section 12 | a world to travel |
| 0.31.0 | A hundred arms, section 13 | every find is a question |
| 0.32.0 | Arts and heart methods, section 14 | no two disciples fight alike |
| 0.33.0 | Trade, healing, debts, circles, small contests, elders with aims and purses | the sect lives without us |
| 0.34.0 | The upper realm | |

## For Gemini
Long house, market stalls, the four new lands around the valley, the small map's frame, robes that show the
four ranks, and banners for the halls. Sizes come with each version in `docs/ART.md`.

## What could go wrong
- **The phone is slower than we think.** Settings, 复制运行状况 gives its numbers; each version is measured before the number of people rises.
- **A hundred faces nobody knows.** The remarkable are lifted out by the game: titles, rumours, contests, faces shown again and again.
- **Old games.** The save is copied before the valley grows, and tests open saves from 0.4 on.
