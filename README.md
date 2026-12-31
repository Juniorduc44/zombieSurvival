# Range 01 · playable checkpoint v0.7.2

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

Run `bash play.sh --test` for the automated test suite in separate local profiles. See docs/tests_v0.7.2.txt. See CHANGELOG.md for the test total. Automated checks are headless. Test the display and physical controls on your PC.

## First drill

Use the pistol or rifle and step into the left lane. Shoot the close trainer’s head, chest, hands and feet. Press F4 to see all 19 regions. Left and right belong to the mannequin, so its right hand is on your left when you face it. H toggles damage labels. The knife needs a direct hit within 1.65 m. Grenades get area credit only.

Each build keeps its own profile under the same range01 directory. The first launch takes a copy of the latest earlier version available. The order is range_v1.bin (0.6), range_070.bin, range_071.bin and range_072.bin. Continue playing in the newest build once upgraded. Old branches never merge. Close one copy before launching another. The tests/fixtures file is a synthetic v0.6 character.

The F8 profile.json stores one use event per accepted trigger. Its actor, model, item, id, utc and outcome.aimed apply to every entry in outcome.contacts. Each contact has target, zone, meters and damage. Distance is measured from the character to the point of impact or to the center of an area target. Older saves keep their original hit totals without inventing limb data.

## Handling drill

Equip the rifle with 2. Wait for the draw arc, hold left click, release, then press V for semi-auto. Right click and hold to aim. X starts a timed magazine top-up. Switching, clicking fire during the reload or opening a menu cancels the pending transfer. R still places items. T restores the active training weapon's magazine and reserve immediately. Each firearm starts with a reserve of three magazine capacities. Reserve belongs to the individual weapon and stays with it when dropped. Rack magazines and ammo props are still inventory samples.

Press 4 near the left trainer for a knife test. Press 5 for the reusable grenade. The mint dots and amber endpoint use the same obstruction checks as the throw. Scoring commits on release of the simulated projectile at trigger press. The moving ball and burst replay that path visually. The shotgun uses a single scored ray. The training sounds are locally synthesized effects.

Edit config/handling.json before launching to tune timing in seconds, spread and kick in degrees, kick recovery in degrees per second and spatial values in metres. Keep the five model entries in order and use positive durations. Rank arrays reserve tuning space for later skills. All characters currently use baseline speeds. H toggles numeric feedback and F4 shows the last five direct contacts.

## Report drill

1. Carry the rifle. Press 2 to select it if needed. Fire one aimed shot and one from the hip. Start reloading with X, switch to a second weapon and then finish a reload on the rifle.
2. Walk, hold Shift to sprint, press C to toggle crouch, stand and jump with Space. J opens the combat record. Up and Down change between six views. Left and Right choose a weapon in model or individual views. Scroll for the full anatomy list. Tab still opens the inventory and collection totals.
3. F2 toggles live performance. P saves the game window as a separate PNG. F8 creates a report immediately. F9 opens the local directory. F10 or normal window close writes a report ending in _exit.zip. Stop with F10 when running from the editor since forcing the editor to stop may bypass final export.

See docs/report_v0.7.2.md for definitions, privacy and recovery limits. All gameplay remains offline. This range is a mechanics test for the zombie project.
