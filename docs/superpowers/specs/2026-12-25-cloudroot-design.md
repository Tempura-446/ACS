# Cloudroot: first playable version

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
- **Learning:** twelve objectives, each unlocking the next system.
- **Phone:** 44px+ targets, pinch/drag, portrait and landscape, autosave (also when backgrounded), pause any time.

**Non-goals now:** artifacts, expeditions, diplomacy, cloud save, iOS, Play Store release signing.

**Anti-goals:** hidden maths; chores needing per-action taps; monetisation hooks.

## Approaches
1. *Godot 4.8 with typed GDScript* (chosen, after the owner asked for the best current engine for an offline, personal
   game): newest stable release, excellent 2D, native Android, MIT licence, no account or online check.
2. *TypeScript in a web view*: easy to test, but not a real game engine.
3. *Unity / Unreal*: powerful, but need accounts and licence activation and could not be verified here.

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
