# Cloudroot: design

**Intent.** An original cultivation sect sim for Android, inspired by the colony-sim / xianxia genre, better than
its peers where players complain: micromanagement, opaque systems, poor tutorials, awkward phone play.
"Cloudroot" is a working title. No names, text, art or code are taken from any other game.

**Scope.** From founding a sect with three disciples to one of them surviving the Golden Core tribulation.
Single-player, offline, no ads, no energy timers.

## Rules
- **Build:** place rooms by finger, choose one of five elemental materials. Each room has a feng shui score made of
  named reasons (material, ley lines, mountain behind, water in front, neighbours). The score is shown before placing.
- **Disciples:** traits, five elemental roots, relationships, an ambition, needs, skills. The player sets a focus or
  per-job priorities; disciples do chores themselves.
- **Cultivate:** mortal, Qi Gathering (3 steps), Foundation (3 steps), Golden Core. Five laws, one per element. Major
  breakthroughs list every factor in the odds. Failure costs Qi and leaves lasting scars; death is possible.
- **Threats:** beast raids, rival sect, wave-by-wave tribulation with a stance per strike and the option to withdraw.
- **Minds:** each disciple has a temperament, up to 24 memories, a daily wish and two-way feelings. Every option (work,
  practice, company, places to visit) is scored by named reasons, then drawn with better ones likelier. The top reasons
  are shown to the player. People talk, gossip, make peace, teach, spar, nurse the wounded and mourn. (`sim/mind.gd`)
- **Beyond the valley:** 18 places and five sect seats on a region map, shuffled per game. Parties of up to three travel,
  meet a story, and carry the results home. Someone always stays behind. (`sim/region.gd`)
- **Sects:** five, each with relations (every change is itemised), strength, trade, alliances, raids and wars. (`sim/sects.gd`)
- **Stories:** data, not code. The effect text is generated from the effects themselves. (`sim/tales.gd`)
- **Learning:** fifteen objectives, each unlocking the next system.
- **Phone:** 44px+ targets, pinch/drag, portrait and landscape, autosave (also when backgrounded), pause any time.

**Non-goals now:** cloud save, iOS, Play Store release signing.

**Anti-goals:** hidden maths; chores needing per-action taps; monetisation hooks.

## Approaches
1. *Godot 4.8 with typed GDScript* (chosen, after the owner asked for the best current engine for an offline, personal
   game): newest stable release, excellent 2D, native Android, MIT licence, no account or online check.
2. *TypeScript in a web view*: easy to test, but not a real game engine.
3. *Unity / Unreal*: powerful, but need accounts and licence activation and could not be verified here.

## Why the minds are not a language model
Decisions must be instant for a dozen people, identical after loading, explainable, and free of battery cost, so they are
scored by rules.

An optional model words the conversations (`ui/voice.gd`, off until the player chooses a .gguf file). It gets who, true
facts and a gist, writes two lines while people walk towards each other, and is replaced by the written lines when it is
slow or talks nonsense. It cannot touch the simulation. Tried on real briefs in both
languages: Gemma 4 E2B writes proper Chinese, follows the gist and is the one to recommend. Qwen3.5 4B writes Chinese at
least as well but takes about seven times as long, as it re-reads its prompt every time. Llama 3.2 3B is fine in English and
makes little sense in Chinese. Qwen3.5 0.8B and 2B, Qwen3 1.7B and Gemma 3 1B were not good enough.

## Look
In the spirit of mid-1990s Chinese role-playing games; every picture is original and painted by code.
- Slanted 2:1 view, 64x32 pixels to a tile. South in the rules is the lower left of the screen, where doors face.
- `ui/pixel.gd` paints shapes at four times the size, then shrinks them to one pixel per unit with few colours, an ordered dither and a dark edge.
- Houses have tiled roofs coloured by element. A house opens to two back walls while someone is inside or it is selected.
- Portraits: three-quarter view, large eyes, layered hair with a ring of shine, headbands, buns, capes. Map figures: long robes, front, back, walking, seated and fighting.
- Menus: dark lacquer with bronze edges. Alegreya / Alegreya Sans.

## Free building
Floors, carpet, walls and ornaments are drawn by dragging, with an optional mirror axis through the valley's centre.
Floors quicken walking, walls slow everyone, ornaments lend their element to rooms within 3 tiles. Unlocked by the first goal.

## Lives of their own (0.5)
- **Missions:** the master asks one person, who may refuse and says why, or pins a paper anyone may take. Everyone else pins papers too.
- **The ladder (0.6.1):** Mortal, Qi Refining (nine layers), Foundation, Golden Core, Nascent Soul, Spirit Transformation, Void Refining,
  Body Integration, Great Vehicle, Crossing Tribulation. A stage is climbed in thirds, shown as layers or early, middle, late and peak;
  each third makes the body a little stronger. (`Data.REALMS`, `sim/cultivation.gd`)
- **Tiers and grades (0.6.1):** gear 凡器 法器 灵器 法宝 仙器, arts 凡黄玄地天, both graded 下中上极; pills by 品, beasts by 阶.
  Grades are close enough that a higher tier always wins. (`Items.rank`)
- **Belongings and arts:** five tiers for gear, forms (功法) and heart methods (心法). Pieces are forged, bought, found or won;
  finders may keep them, and say so or not. Prodigies and the highly cultivated write new arts. (`sim/items.gd`, `sim/arts.gd`)
- **Halls and posts:** seven halls. A post has a wage and a term of ten days; it can be refused, but once signed it binds,
  and during a shift it outweighs nearly everything else. Payday every five days. (`sim/halls.gd`)
- **Economy:** prices move with supply, season, news and what each sect makes; outside orders, caravans, stalls, a lender. (`sim/market.gd`)
- **Admission:** one general day a year, 25 days apart, with few trials for many hopefuls. Between those days people beg to be let in,
  and elders bring back someone to teach, usually a prodigy. Stats are drawn at random. (`sim/admission.gd`)
- **Gatherings:** seven kinds. Some are for righteous sects, some for wicked ones, some for both, and some for a craft. The sect's
  name for good or ill decides who invites it. (`sim/fairs.gd`)
- **The master's heart:** meet, write, court, marry, part, or keep a secret that may come out. Adults only, and told without detail.
  Children take after their parents' roots and are usually better than strangers. (`sim/master.gd`, `sim/lives.gd`)
- **Endless:** chosen at the start or after winning. Six realms past the Golden Core, an age of the world each year that changes
  the rules, goals that never run out, and ascension, which leaves a lasting gift. (`sim/endless.gd`)

## A longer memory (0.6)
- **The desk.** Everything that needs the master is one list, answerable in place. Standing orders settle the routine ones. Each system explains itself once, when it first matters.
- **Raiders with a plan.** At True and Merciless they look for the weak spot: night, the stores, the wounded, two sides, fire, or an absent party. Scouts say which. Merciless adds rot and hard seasons with two days of warning.
- **People come back.** Whoever leaves goes on living elsewhere and returns as friend or rival, sometimes at the head of a raid. Feuds and debts pass to children. A child may read the master's letters.
- **The seat passes on.** Masters age. The player goes on as the heir, whose path gives everyone a gift.
- **The world turns.** Sects fall and others rise on the same peak. The ascended send help and trouble. A second mountain is a managed house with its own head, not a second map; left alone, it becomes a sect of its own.
- **Sound and light.** Music by season and danger, work heard near the camera, and light for breakthroughs, strikes and ascents. Map figures are unchanged.

## Only one of each (0.7)
- **Treasures.** `g.treasures.list` says where each one is: unheard, rumour, prize, sect, ours, lost or gone. The thing itself is an ordinary item with `unique` set, so gear code needs no second system. A daily audit keeps the list and the shelves in step; anything nobody has becomes lost, and is talked about again later. (`sim/relics.gd`)
- **Powers over numbers.** A legendary treasure is a little stronger than the best forged gear. What sets it apart is one rule it breaks. The hooks sit where the rule lives: fights, tribulations, journeys, theft.
- **Ways to get one:** a trail of two stops, the Contest, a purchase, a wager, a rival's champion beaten here, or a smith's one masterpiece. Ways to lose one: raiders who come for it, a traitor, a debt, a lost duel, a death on the road.
- **Mythical treasures** appear only in endless play from day 90, two per world at most. They work only for the keeper their spirit chose, while its trust is 30 or more. Each makes strikes 12% harder and raids 7% larger, cools relations, and can bring a siege.
- **Legendary beasts** choose a person and grow by days spent together. They cannot be given, sold or stolen.
- **Sudden revelation.** About once every nine to sixteen days for the sect and four weeks for a person. Insight, curiosity, loss and danger bring it closer. Three sure choices and one gamble. Its ten gifts are never rolled at birth. (`sim/dawn.gd`)

## People, measured (0.7)
- **Attributes.** Six, ordinary at ten, worked out from the person's looks and id so that old saves get the same ones every time. Traits, realms, practice (at most five) and revelations add to them. Effects are small and centred on ten, so an average sect is as strong as before. (`sim/stats.gd`)
- **Skills.** Five for battle and twelve for daily life. Every one feeds a number or a chance in the rules. Talent of zero to three stars makes learning up to 2.2 times as fast. `labor` from old saves is split over five skills.
- **Obsessions.** Nature and memories decide which of eight an inner demon becomes at 40. It holds until the demon is under 25.
- **Elements.** `Items.element` and `Items.fit`: a root of 30 or less gives nothing extra, 100 gives 50%. Applies to gear, forms and heart methods, and to what people choose to wear and learn.
- **Titles.** Deeds are counted on the person; one new title a day at most, worn one at a time. (`sim/titles.gd`)
- **Family book.** `g.kin` keeps a face, parents and marriages for everyone tied to someone. Strangers who leave without ties are dropped. (`sim/kin.gd`)
- **Callings.** Thirteen posts whose work is moods, records, omens, order, lessons and maps. The annals are made from the chronicle: three lines that mattered most since the last chapter. They speed up study by up to a fifth. (`sim/callings.gd`)
- **Ties and life story.** The page reads bonds, kin and memories that already exist. A person's story keeps the forty chronicle lines about them that were good or bad.

## Elements in a fight (0.8)

- `sim/elements.gd` holds the ring. `edge(blow, body)` is 1.3, 0.8 or 1. Blows carry an element through `Combat._hit_enemy` and `Combat._hurt`; no element means no change, so older raids and thieves are plain.
- A person strikes with their weapon's element and guards with their armour's, and falls back on their law. Forms carry their own.
- Beasts are chosen when the scouts report (`g.raid_beast`), so the report is true.
- `Elements.odds` turns matchups into at most 20 points on the road and 12 to 14 in duels and the contest. Always shown.

## Command and captains (0.9)

- `sim/battle.gd` holds both sides: `g.battle` has stations, formations known, the order in force, the enemy's side (`foe`) and the tally for the account. `Battle.ours` and `Battle.theirs` scale each blow by formation, order and `MEET`, the table of what happens when their order meets ours.
- `sim/captain.gd` chooses the enemy's order. It adds a small network (16 inputs, 10 hidden, 5 orders) to a textbook reply, then picks by weighted chance, so it cannot be learned by heart. Difficulty sets how sure they are, plus how many they bring. Nothing is read that a captain could not see.
- Memory is per sect: `seen` (formations) and `ways` (which order followed which). Both fade.
- Training: `tests/train.gd` fights raids and logs them, `tools/train-captain.py` fits the network. On fresh raids it did clearly better than orders at random and about as well as the textbook alone, which always gives the same reply. `train.gd -- matrix` checks that every order of theirs has an answer.
- `Battle.muster` sizes a sect's raid by our fighters on Normal and Merciless, limited by that sect's power. The plan page says so.
- A language model was considered for the captain and rejected: too slow for a decision every few seconds, and weaker at this than a network trained for it.

## Sect wars (0.10)

- A war is `g.feud`: one at a time, with a score. Two ahead and they ask for terms, two behind and they want to be paid. It goes cold by itself after 25 days. After a peace, 12 days are quiet.
- A battle on another mountain swaps the ground. The keys in `War.HOME` are set aside in `g.away`, the enemy mountain takes their place, and home comes back exactly as it was, time included. So the same fighting, orders, captain, camera and save work in both places, and the valley waits while they fight, though not while they walk.
- What they carry belongs to both places: the stores are not set aside, so nothing in a battle away may touch them.
- The captain picks which way to watch from the sect's character and how we came before, by weighted chance. The scouts' report can be wrong and says how sure it is.
- Their numbers come from the strength of the sect plus a share of ours (the friends they call in), so that a war stays a question late in the game. `War.balance` compares a party with that; arts, treasures, criticals and dodging count.
- Balance is measured on sects that bots really built, not on made-up ones, which were far too weak for their numbers. At an even forecast a player who only charges should lose more often than not on Normal, one who picks an unwatched way and answers orders should mostly win, and Merciless should punish a watched way.

## Updates (0.9)

- `ui/updater.gd` asks the GitHub releases address, at most once a day by itself. It accepts only an APK from this repository's releases with a published SHA-256, checks the file against it, and hands it to Android's installer. Android accepts it only if it is signed with the same key.
- Needs `INTERNET` and `REQUEST_INSTALL_PACKAGES`; `tools/build-apk.sh` fails if either is missing. The rest of the game never uses the network.
