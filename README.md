# Cloudroot

An offline cultivation sect sim for Android, made with Godot 4.8. "Cloudroot" is a working title.
Raise disciples from Qi Gathering to the Golden Core, shape the valley by feng shui, and survive the tribulation,
or play endless mode, where the realms go on and the world changes age every year.
All art and sound is made by code in this repository.

## Install on a phone

Copy `cloudroot.apk` to the phone, open it, and allow installs from that app when Android asks. Needs a 64-bit phone
with Android 7 or newer. It asks for no permissions and never goes online. New builds install over old ones and keep the save.

## Work on it

    godot                                             # open the project or play it
    godot --headless -s tests/run.gd                  # rule tests
    godot --headless -s tests/run.gd -- part 0 4      # every fourth test; run parts 0 to 3 side by side
    godot --headless -s tests/run.gd -- bot 1         # a bot plays valley 1 to the end
    ENDLESS=240 godot --headless -s tests/run.gd -- bot 1   # the same without an end; also HARD=0..2, NEGLECT=1, NOWAGES=1
    godot -s tests/shots.gd -- OUTDIR a               # drive the real screens by touch (parts a to m)
    godot --rendering-driver opengl3 -s tools/bake.gd # repaint art/atlas.png
    ANDROID_HOME=... tools/build-apk.sh               # build/cloudroot.apk

`sim/` holds the rules and knows nothing about the screen: `mind.gd` is how disciples think, `sects.gd` and `region.gd`
the world outside, `tales.gd` the stories, `board.gd` missions, `halls.gd` posts and wages, `market.gd` prices and orders,
`items.gd` and `arts.gd` gear and methods, `lives.gd` loyalty, marriage and children, `admission.gd` the yearly gate,
`fairs.gd` gatherings, `master.gd` your own heart, `endless.gd` play without an end,
`steward.gd` the morning desk, standing orders and explanations, `hardship.gd` hard seasons, `heir.gd` who comes after you,
`saga.gd` people who leave and return, `above.gd` the ascended, `peak.gd` the second mountain. `ui/` draws and takes touches.
`ui/painter.gd` paints people and `ui/house.gd` buildings; `ui/pixel.gd` turns drawings into pixel art.
`ui/studio.gd` does that while playing, `tools/bake.gd` ahead of time for trees, walls and paving.

`android-test.keystore` is public and only for personal test builds. A store release needs its own private key.

## Voices (optional)
In the game, open Chronicle, then Voices, and choose a `.gguf` model file. The engine is the NobodyWho plugin
(EUPL-1.2, https://github.com/nobodywho-ooo/nobodywho), fetched by `tools/get-voice.sh` because it is too big for git.

    godot --headless -s tests/voice.gd -- /path/to/model.gguf 10      # hear what a model makes of real conversations
