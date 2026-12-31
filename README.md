# Range 01 · playable checkpoint v0.6

Run `bash play.sh` with Godot 4.8 on Linux. [Controls and testing](#playtest)

## Development gallery

Blender previews of the playable scenes. Lighting and HUD visibility differ in Godot.

### v0.6 · Firing line

![v0.6 · Firing line](docs/images/armed.jpg)

### v0.6 · Equipment bay

![v0.6 · Equipment bay](docs/images/supply.jpg)

## Playtest

Godot 4.8 Standard for Linux x86-64. Extract this ZIP and run `bash play.sh` inside Range01 or import project.godot and press F6 on game/range.tscn or F5. The launcher checks ~/Downloads/games/Godot_Engine first. No web services or add-ons required.

Start with Q to turn, WASD to walk, mouse to look. Approach the rear wall to within two metres and align the little gold ring with a weapon. Press E to collect and automatically equip it. Q turns back. Walk to the booth and hold right mouse to aim. Left click uses the item. T refills.

I opens your pack. Click a row to select it and Enter to equip. F inspects. G drops. R places into an empty slot of the same model. Use Shift to sprint, 1–5 or scroll to select weapons, Tab for stats, F3 for IDs, Esc for help and F10 to quit. Only run one copy per profile.

F8 saves a local test ZIP. F9 opens its directory. Check the contents before sharing. A trace includes sampled poses, gameplay commands, local IDs, the profile record and the engine log if available. No upload. The gameplay save is under ~/.local/share/range01 by default.

Run `bash play.sh --test` for the automated test suite in separate local profiles. See docs/tests_v0.6.txt. Includes 88 initial checks and 67 regression checks. No graphical desktop validation yet. This is the Phase 01 test range. Zombie AI and progression are outside v0.7 of the brief.
