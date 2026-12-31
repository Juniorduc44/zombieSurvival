# Range 01 · playable checkpoint v0.7.0

Run `bash play.sh` with Godot 4.8 on Linux. [Controls and testing](#playtest)

## Development gallery

Blender previews of the playable scenes. Lighting and HUD visibility differ in Godot.

### v0.6 · Firing line

![v0.6 · Firing line](docs/images/armed.jpg)

### v0.6 · Equipment bay

![v0.6 · Equipment bay](docs/images/supply.jpg)

## Playtest

Godot 4.8 Standard for Linux x86-64. Extract this ZIP and run `bash play.sh` where you see project.godot or import project.godot and press F6 on game/range.tscn or F5. The launcher checks ~/Downloads/games/Godot_Engine first. No web services or add-ons required.

Start with Q to turn, WASD to walk, mouse to look. Approach the rear wall to within two metres and align the little gold ring with a weapon. Press E to collect and automatically equip it. Q turns back. Walk to the booth and hold right mouse to aim. Left click uses the item. T refills.

I opens your pack. Click a row to select it and Enter to equip. F inspects. G drops. R places into an empty slot of the same model. Use Shift to sprint, 1–5 or scroll to select weapons, Tab for stats, F3 for IDs, Esc for help and F10 to quit. Only run one copy per profile.

F8 saves a local test ZIP. F9 opens its directory. Check the contents before sharing. A trace includes sampled poses, gameplay commands, local IDs, the profile record and the engine log if available. No upload. The gameplay save is under ~/.local/share/range01 by default.

Run `bash play.sh --test` for the automated test suite in separate local profiles. See docs/tests_v0.7.0.txt. See CHANGELOG.md for the test total. Automated checks are headless. Test the display and physical controls on your PC.

## First drill

Use the pistol or rifle and step into the left lane. Shoot the close trainer’s head, chest, hands and feet. Press F4 to see all 19 regions. Left and right belong to the mannequin, so its right hand is on your left when you face it. H toggles damage labels. The knife needs a direct hit within 1.65 m. Grenades get area credit only.

Each build keeps its own profile under the same range01 directory. The first launch takes a copy of the latest earlier version available. The order is range_v1.bin (0.6), range_070.bin, range_071.bin and range_072.bin. Continue playing in the newest build once upgraded. Old branches never merge. Close one copy before launching another. The tests/fixtures file is a synthetic v0.6 character.

The F8 profile.json stores one use event per accepted trigger. Its actor, model, item, id, utc and outcome.aimed apply to every entry in outcome.contacts. Each contact has target, zone, meters and damage. Distance is measured from the character to the point of impact or to the center of an area target. Older saves keep their original hit totals without inventing limb data.
