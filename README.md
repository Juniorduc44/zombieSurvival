# Range 01 · First Contact v0.8.0c

Run `bash play.sh` with Godot 4.8 on Linux. Press **L**, then **N**, then **4** for the infected encounter. [Controls and testing](#playtest) · [All 13 builds](#build-history)

## Development gallery

Blender previews of the playable scenes. Lighting and HUD visibility differ in Godot.

### v0.6 · Firing line

![v0.6 · Firing line](docs/images/armed.jpg)

### v0.6 · Equipment bay

![v0.6 · Equipment bay](docs/images/supply.jpg)

### v0.8.0b · Crossing drill

![v0.8.0b · Crossing drill](docs/images/trainer.jpg)

### v0.8.0c · First contact

![v0.8.0c · First contact](docs/images/third.jpg)

### v0.8.0c · First-person view

![v0.8.0c · First-person view](docs/images/first.jpg)

## Build history

Reconstructed from the saved releases in development order. Each link opens the full project at that checkpoint. Use **Code → Download ZIP** to play an earlier version.

| Version | Changes |
|---|---|
| [v0.6](https://github.com/Juniorduc44/zombieSurvival/tree/d87ccdcb535c348138e9f436fe64919bae0a88fd) | Inventory, item identity, firing range and persistent saves |
| [v0.7.0](https://github.com/Juniorduc44/zombieSurvival/tree/9811f163e4d0fb5b8714e66526ca2b3cbeca5c8f) | Anatomical tracking on six stationary targets |
| [v0.7.1](https://github.com/Juniorduc44/zombieSurvival/tree/13ff9226a5369b2bd1654c3031d13bf129ef6518) | Weapon handling and sound feedback |
| [v0.7.2](https://github.com/Juniorduc44/zombieSurvival/tree/c127af22b8c17cfb1fe52e370fed356a0384de64) | Combat records and diagnostics |
| [v0.7.3](https://github.com/Juniorduc44/zombieSurvival/tree/2cd0600c7664a2c111fd6ab6d19cb0c8c44ff915) | Controls and scoring preview |
| [v0.7.4](https://github.com/Juniorduc44/zombieSurvival/tree/34504ceba3d0730769b76a2f7562bd7601e4041f) | Directional movement and stance tracking |
| [v0.7.5](https://github.com/Juniorduc44/zombieSurvival/tree/e433dd2f39e44a282ae85c05cee6fc978e511019) | Backward agility baseline and ammunition boxes |
| [v0.7.6](https://github.com/Juniorduc44/zombieSurvival/tree/80f2f95ee9bf224188b537ae9560388431ceb805) | Camera perspective, knife alignment and low ammo |
| [v0.7.7](https://github.com/Juniorduc44/zombieSurvival/tree/03c0c32e56f2eca60b9ef1258b9a02d4cc007e56) | Competitive Diversity in orbit mode |
| [v0.7.7a](https://github.com/Juniorduc44/zombieSurvival/tree/4c5f3c49fc9ed8265be52ac2c16cf056f3cde349) | Separate A, B and All statistics |
| [v0.8.0a](https://github.com/Juniorduc44/zombieSurvival/tree/2d18f9b1954d5416054ae5f736237e732bc0e3bb) | Ambulance depot and room transitions |
| [v0.8.0b](https://github.com/Juniorduc44/zombieSurvival/tree/4b22a7fdd139ac9a3b2dc0682287374b51f0d8f7) | Moving trainers and shared body regions |
| [v0.8.0c](https://github.com/Juniorduc44/zombieSurvival/tree/0501ce68545d1224e0a59875fb29d619e935f895) | First infected encounter, regional damage and recovery |

## Playtest

**Start here** — [First Contact playtest card](docs/contact_v0.8.0c.md). Press **L**, then **N**, then **4** for the first infected. **M** inside the drill menu chooses the harmless mannequin. **T** repeats. **Backspace** aborts to safety.

This project includes the [depot walkthrough](docs/depot_v0.8.0a.md) and [moving trainer](docs/moving_v0.8.0b.md). The newest playtest card takes precedence over earlier instructions.

Godot 4.8 Standard for Linux x86-64. Extract this ZIP and run `bash play.sh` where you see project.godot or import project.godot and press F6 on game/range.tscn or F5. The launcher checks ~/Downloads/games/Godot_Engine first. No web services or add-ons required.

Start with Q to turn, WASD to walk, mouse to look. Approach the rear wall to within two metres and align the little gold ring with a weapon. Press E to collect and automatically equip it. Q turns back. Walk to the booth and hold right mouse to aim. Left click uses the item. Collect matching ammunition with E and reload with R.

I opens your pack. Click a row to select it and Enter to equip. F inspects. G drops. Z places into an empty slot of the same model. Use Shift to sprint, 1–5 or scroll to select weapons, Tab for stats, F3 for IDs, Esc for help and F10 to quit. Only run one copy per profile.

F8 saves a local test ZIP. F9 opens its directory. Check the contents before sharing. A trace includes sampled poses, gameplay commands, local IDs, the profile record and the engine log if available. No upload. The gameplay save is under ~/.local/share/range01 by default.

Run `bash play.sh --test` for the automated test suite in separate local profiles. See docs/tests_v0.8.0c.txt. See CHANGELOG.md for the test total. Automated checks are headless. Test the display and physical controls on your PC.

## First drill

Use the pistol or rifle and step into the left lane. Shoot the close trainer’s head, chest, hands and feet. Press F4 to see all 19 regions. Left and right belong to the mannequin, so its right hand is on your left when you face it. H toggles damage labels. The knife needs a direct hit within 1.65 m. Grenades get area credit only.

Each build keeps its own profile under the same range01 directory. The first launch takes a copy of the latest earlier version available. The order is range_v1.bin (0.6), range_070.bin, range_071.bin, range_072.bin, range_073.bin, range_074.bin, range_075.bin, range_076.bin, range_077.bin, range_077a.bin, range_080a.bin, range_080b.bin and range_080c.bin. Continue playing in the newest build once upgraded. Old branches never merge. Close one copy before launching another. The tests/fixtures folder contains synthetic characters generated by v0.6 and v0.7.2.

The F8 profile.json stores one use event per accepted trigger. Its actor, model, item, id, utc and outcome.aimed apply to every entry in outcome.contacts. Each contact has target, zone, meters and damage. Distance is measured from the character to the point of impact or to the center of an area target. Older saves keep their original hit totals without inventing limb data.

## Handling drill

Equip the rifle with 2. Wait for the draw arc, hold left click, release, then press V for semi-auto. Right click and hold to aim. R starts a timed magazine top-up. Switching, clicking fire during the reload or opening a menu cancels the pending transfer. Z places items. Loose ammo is consumed from your bag. Magazine props remain placeholders.

Press 4 near the left trainer for a knife test. Press 5 for the reusable grenade. The mint dots and amber endpoint use the same obstruction checks as the throw. Scoring commits on release of the simulated projectile at trigger press. The moving ball and burst replay that path visually. The shotgun uses a single scored ray. The training sounds are locally synthesized effects.

Edit config/handling.json before launching to tune timing in seconds, spread and kick in degrees, kick recovery in degrees per second and spatial values in metres. Keep the five model entries in order and use positive durations. Rank arrays reserve tuning space for later skills. All characters currently use baseline speeds. H toggles numeric feedback and F4 shows the last five direct contacts.

## Report drill

1. Carry the rifle. Press 2 to select it if needed. Fire one aimed shot and one from the hip. Start reloading with R, switch to a second weapon and then finish a reload on the rifle.
2. Walk, hold Shift to sprint, press C to toggle crouch, Left Ctrl to toggle prone, stand and jump with Space. J opens the combat record. Up and Down change between six views. Left and Right choose a weapon in model or individual views. Scroll for the full anatomy list. Tab still opens the inventory and collection totals.
3. F2 toggles live performance. P saves the game window as a separate PNG. F8 creates a report immediately. F9 opens the local directory. F10 or normal window close writes a report ending in _exit.zip. Stop with F10 when running from the editor since forcing the editor to stop may bypass final export.

See docs/report_v0.7.7a.md for definitions, privacy and recovery limits. All gameplay remains offline. This range is a mechanics test for the zombie project.

## Controls and XP from 0.7.3

Press R to reload from inventory, including during the draw. E still collects. Z puts a selected item in an appropriate nearby storage slot. Left Ctrl toggles prone. C moves from prone to crouch, then from crouch to standing. Find open floor first. You cannot stand if the bench blocks you.

The hit label separates DMG from projected XP. J shows the new XP breakdown on the combat record. Read docs/progression_v0.7.3.md for examples and the planned skill system. Aimed shots, rifle modes, hit markers, sounds and weapon models keep their previous settings.

## New in 0.7.4

Press K for eight-direction movement statistics. Walk and sprint backward, strafe, then try diagonal crouch walking. Go prone in an open lane, crawl and return to standing. Stand still and jump. Check the breakdown with K, then F8 to export movement.csv or F10 to save and exit. See docs/report_v0.7.7a.md for scoring rules.

This build includes all earlier checkpoints. You can go directly from v0.7.4 to v0.7.7a. Earlier estimates remain in your overall totals. Detailed directional records start here. Read docs/progression_v0.7.3.md for the unchanged XP rules.

## 0.7.7a playtest

Use E to collect boxed ammo. I shows rounds per box. The HUD shows loaded rounds and matching carried ammo. R automatically fills the magazine up to capacity or uses the last available rounds. Both pistols draw from the same boxes. Loaded ammo stays in each weapon. T is disabled. Semi-auto pistol and rifle click on the final three rounds, automatic rifle on the final five. The current shotgun has no warning.

The first upgrade keeps the loaded magazines. The old automatic reserve field is ignored. Each previously uncounted box begins full with 36 pistol rounds, 72 rifle rounds or 18 shells. For repeat training, select an empty ammo box in I, close the menu and use X beside its original slot. E exchanges it for a full box. Dropping and recovering the box preserves its count.

Compare Shift+W with Shift+S and backward diagonals in K. Forward sprint is 5.35 m/s, backward sprint 2.675 m/s and backward walk 2.14 m/s. Future agility design targets 90% through regular progression and reserves 100% for a difficult mastery unlock. Thresholds remain undecided. Magazine packing, alternate ammo and machine gun thresholds are future work.

## Perspective drill

X toggles between first person and third person. Z places items. K remains movement stats. Tap B to enter orbit facing the character. Mouse rotates only the camera. Hold right mouse and move to steer the character and aim. Fire or slash along the character heading. Press B again to restore the prior view. X leaves orbit and changes perspective.

Select the knife with 4. Approach the left trainer straight on, align the center dot with the chest, and attack within 1.65 m. Repeat after toggling X. Try automatic and semi rifle modes with V. Check the final five and three shots respectively. The shotgun is semi-only for now.

## Orbit drill

Start in X first person. Tap B, release and run with W. Orbit the camera while running, then backpedal, jump, crouch and crawl. Try the knife and rifle from the front and behind. The crosshair marks the projected aim point when visible. Fire follows the character even when the target is offscreen. Check that a bench blocks fire and listen for warnings. Switch weapons, try a partial reload and leave orbit with B.


## 0.7.7a · Comparing views

Open J for combat or K for movement. Both start with the active camera mode. Press B inside either screen to cycle A normal, B orbit and All combined. The filter does not change the camera. The selected weapon and scope stay in place. Up and Down change scope. Left and Right change weapon. X switches first and third person within normal gameplay.

All counts each camera-tagged event once. Ratios use the combined numerator and denominator. The longest hit takes the maximum. Mode history begins with v0.7.7. Untagged older events stay in the profile, Tab lifetime totals and legacy_stats.json. They cannot be assigned to a camera reliably.

The ZIP pairs normal_stats.json with normal_movement.csv for A, orbit_stats.json with orbit_movement.csv for B, and stats.json with movement.csv for All. The summary includes a session comparison.

Quick test in an open lane. Walk in A, jump once and shoot twice. Toggle B and backpedal, jump twice and shoot three times. J should show 2, 3 and 5 shots. K should show 1, 2 and 3 jumps in a fresh session. Verify that changing filters leaves the camera unchanged.
