# Working on Cloudroot (云根)

An offline xianxia sect sim for Android, made with Godot 4.8 in typed GDScript. Two assistants work on it at the same
time: **Gemini does the art and the music, Claude does everything else.** The owner decides. Read the part that is yours before you start.

What comes next, and who holds which file right now, is in [docs/ROADMAP.md](docs/ROADMAP.md).

## Who owns what

| | Gemini | Claude |
| --- | --- | --- |
| Files only you edit | `art/`, `ui/painter.gd`, `ui/region_art.gd`, `ui/region_signs.gd`, `ui/sound.gd`, `ui/house.gd`, `ui/relic_art.gd`, `ui/icon.gd`, `ui/medal.gd` (the painting), `ui/effects.gd`, `ui/*.gdshader`, `tools/bake.gd`, `tools/icon.gd`, `tools/faces.gd`, `docs/ART.md` | `sim/`, `lang/`, `tests/`, every other file in `ui/`, `tools/`, `docs/`, `README.md`, `project.godot`, `export_presets.cfg`, `.github/` |
| Branches | `gemini/<topic>` | `claude/<topic>` |

- If your work needs a change in the other's file, do not make it. Write it in the pull request under a heading
  **For Claude** or **For Gemini**: which file, what it should do, and why.
- **While the interface refresh is under way**, the owner has given the look of the screens (`ui/look.gd`, colours, frames,
  spacing, layout in `ui/`) to Gemini, and Gemini's design wins where the two disagree. Claude adds what new rules need to
  `ui/` with the shared builders in `ui/hud.gd` and restyles nothing. Gemini keeps the names and arguments of those builders,
  and leaves what buttons do and every English text as they are, because the tests press buttons by their words.
- `art/atlas.png` is one binary file and cannot be merged. Only Gemini repaints it.
- Version numbers, release notes and publishing are Claude's part, so two releases never claim the same number.
- `android-test.keystore` and the signing lines in `tools/build-apk.sh` must not change, or phones refuse the next update.

## How to work without getting in each other's way

1. Start each piece of work from the newest `main`: `git fetch origin && git switch -c gemini/<topic> origin/main`.
2. Keep a pull request to one subject, and small: one set of pictures, one screen.
3. Before asking for a merge, bring `main` into your branch (`git merge origin/main`) and run the checks below.
4. Never force-push `main` or the other's branch, and never merge the other's pull request. The owner merges.

## Checks

    godot --headless --import                      # after adding files; commit the .import files it makes
    godot --headless -s tests/run.gd               # must end with 0 failed; also checks every picture
    godot --headless -s tests/portraits_test.gd    # after touching portraits
    godot --headless -s tests/maps_test.gd         # after touching the valley, the region or the peak
    godot --headless -s tools/slots.gd             # every picture the game can take, and its size
    godot -s tests/shots.gd -- OUTDIR a            # photographs the real screens (parts a to z, aa to ee; speed measures a big fight); ZH=1 for Chinese, WIDE=1 for landscape

GitHub runs the first two and builds the APK on every pull request.

## Rules of the house

- All names, stories, art and code are original. The Legend of Sword and Fairy (1995) and Amazing Cultivation Simulator are
  inspirations for mood, never sources to copy or trace.
- The game works without a connection and fetches nothing except its own updates.
- The rules in `sim/` know nothing of the screen. They write English; `ui/zh.gd` and `lang/zh.tsv` turn it into Chinese.
  A new English text needs a line in `lang/zh.tsv`, written from the scene and not from the English. [docs/chinese.md](docs/chinese.md) has the voice and the words.
- No words inside pictures, so both languages keep working. Seals and single decorative characters are fine.
