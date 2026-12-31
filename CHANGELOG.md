# Experimental v0.8.1i

Align Avigora sights and animate recoil, trigger, slide lock and magazine exchange. Add player-only dry clicks and aim diagnostics. Prefer NVIDIA on supported hybrid Linux desktops. Introduce rigged infected, scanned terrain, a photographic sky, distance meshes and simpler shadow rendering. See [credits](docs/alder-assets.md).

# Experimental v0.8.1h

Add a gloved first-person grip to the Avigora. Show pickup, ammo and equipped-weapon prompts in the house. Block restocks through walls. Randomize the forest group, keep one initial infected in sight of the porch and support routes west of the origin. Preserve v0.8.1g saves on migration.

# Experimental · v0.8.1g

Unofficial experimental release. Alder House opens in a furnished bedroom. Walk through the kitchen, lounge and bathroom, then out to a porch, gravel drive, forest and street on a 100 × 100 m site. The Avigora pistol is on the right nightstand. E collects it when you look at it, and E by the bedroom door restocks ammunition. Up to 20 infected use the existing sight and hearing rules in the side and rear forest. Try the earlier stages with `bash play.sh --phase=1` or `--phase=2`.

F6 switches between the house and the range. Return from the depot with L before switching. Experimental progress uses a separate save. See [the playtest card](docs/builds/v0.8.1g.md) and [checks and limitations](lab/STATUS.md). A desktop session on Intel graphics connected no shots and ran near 18 fps. This is not an official release.

# Unreleased · Hunt sight, hearing and grenades

Once spotted, you must be both fully behind cover and beyond your current stance range to break contact. Close cover hides movement and blocks new strikes. The infected remembers your last known position and can still hear you. After contact breaks, approach within its forward view and normal range to be seen again.

Standing reaches 18 m and crouching 13 m. Crawling in daylight or lying in direct sun reaches 10.4 m. Lying still in shade or going prone with the sun off reaches 8 m. Sight samples the centres and corners of 19 animated body regions. Narrow gaps between samples can still hide a sliver of the player.

The infected investigates a grenade at its impact or final arc point. A gunshot still attracts attention to the firing position. A visible player shadow can prompt investigation of the projected spot within 18 m without confirming the player. Shadow checks sample seven body regions against sunlight and solid surfaces.

Direct grenade hits on infected and unobstructed bursts within 1 m of the head are lethal. Other bursts fall off linearly from 95 damage to zero at 4.3 m from exposed anatomy. Low bursts up to 45 cm above the feet prioritize exposed legs and feet. One blast credits at most the remaining health. Range targets retain training damage.

Godot 4.8 passed 701 headless checks, including perception tests at 30, 60 and 120 FPS. Desktop testing of shadow alignment, cover edges and perceived timing remains open.

# Range 01 · v0.8.1c — Hunt

One infected can spot you, investigate a sound, follow you around cover and attack from a new angle. A dodge buys time. A kill or death triggers a fresh round after five seconds.

Godot 4.8 passed 611 headless checks. Test visual feedback and movement feel on a desktop. [Playtest card](docs/builds/v0.8.1c.md)

# Range 01 · v0.8.1b — Pursuit

The infected follows sight and sound around the depot. Lose it behind cover and it investigates the last known location. This checkpoint stops short of striking.

Godot 4.8 passed 586 headless checks. Test visual feedback and movement feel on a desktop. [Playtest card](docs/builds/v0.8.1b.md)

# Range 01 · v0.8.1a — Watch

A fifth drill tests infected awareness. Infected stay at their posts while tracking sight and noise. Completed Contact drills now distinguish a surviving opponent from a kill.

Godot 4.8 passed 579 headless checks. Test visual feedback and movement feel on a desktop. [Playtest card](docs/builds/v0.8.1a.md)

# Range 01 · v0.8.0e — Free practice

Fire or swing before, during and after drills. Practice spends ammo and counts in overall usage and accuracy without enemy damage or XP. The brief player respawn still locks weapons. Normal handling delays apply. No calorie system yet. F7 reports Free practice. Godot 4.8 passed 559 headless checks including migration, countdown swings, post-defeat ammo and repeated swings. Visual timing needs live testing. Movement and menu diagnostics remain partial.

# Range 01 · v0.8.0d — Resupply and close combat

Press E at either training crate between drills. R reloads from reserves. Contact with a moving infected now starts a fight and allows repeated strikes. Press F7 for recent outcomes and F8 to export the trace. Backspace ends a run.

Godot 4.8 headless tests passed 556 checks including the five-click knife regression, two valid hits, resupply, profile migration and request reconciliation. Input tracing covers weapon use, reload and item interactions. Movement, UI navigation and camera inputs lack full request tracking. The new interaction tests use 60 Hz. Multi-rate contact tests cover 30, 60 and 120 Hz. Full interruption and storage-failure coverage remains open.

# Range 01 · Milestone 1.04 · First Contact

## v0.8.0c — Infected contact

542 passing headless checks. One infected with a distinct gait, arm telegraph, geometry-based attacks, evasion, optional barrier, health, injury slowdown, collapse and repeatable runs. Added the incoming damage diagram, scene-aware performance log, attack records and activity filters. Preserved older profiles and both training environments. See docs/contact_v0.8.0c.md.

## v0.8.0b — Moving trainer

480 headless checks passed. Shared query rig, four timed drills, session traces, J activity filters and the region overlay. See docs/moving_v0.8.0b.md.

## v0.8.0a — Depot walkthrough

380 headless checks passed, including five round trips, migration, cover, orbit, and movement accounting. See docs/depot_v0.8.0a.md.

# Range 01 · Phase 01 · 1.03

## 0.7.0 · Anatomical tracking

Six segmented trainers, 114 independently collidable body regions, point feedback, range checks, regional history, per-contact event details and isolated profile migration. Direct hit scores use the original trainer point values for consistency. The first release focuses on the test range. Zombies, skill unlocks and web deployment remain future work.

Godot 4.8 headless suite passed 188 checks including repeated regression cases. See docs/tests_v0.7.0.txt.

## 0.7.1 · Handling and feedback

Added per-instance ammo reserves, reload completion and cancellation events, rifle mode toggle, spread, recovering kick, draw and reload poses, finite impact mark and effect pools, eleven synthetic sounds and collision-sampled training arcs. Added timing, ammo exhaustion, switch, pause, area scoring and feedback tests.


Godot 4.8 headless suite passed 212 checks including repeated regression cases. See docs/tests_v0.7.1.txt.

## 0.7.2 · Combat record and diagnostics

Added six combat views, crouch, jump, measured travel categories, equipped time, usage share, performance overlay and CSV history, GPU identification, separate PNG capture, automatic exit reports and unclosed-session trace recovery. Added tests for legacy classifications, two copies of one model, movement, journal controls, PNG encoding, report content and session isolation.

Godot 4.8 headless suite passed 236 checks including repeated regression cases. See docs/tests_v0.7.2.txt.

## 0.7.3 · Controls and scoring preview

R reloads and can queue during draw. X places equipment. Left Ctrl toggles prone with a horizontal collider, crawling, a lowered camera and clearance checks. C still crouches. Statistics include prone travel and entries. Firearm hits show damage and distance-based training XP separately. J and exports include the preview. The new save forks from 0.7.2 or the newest earlier profile once. No previous profile is overwritten.

Godot 4.8 passed 270 headless checks including repeated regression cases. See docs/tests_v0.7.3.txt. The migration test uses a synthetic 0.7.2 save with an empty rifle and 48 rounds in reserve. Kill, assist and stacking checks use standalone simulations. Physical keyboard input, animation appearance, audio output and GPU rendering require a graphical playtest.

## 0.7.4 · Directional movement

Added eight movement directions, backward and diagonal summaries, per-mode starts and time, crouch steps, crawl strokes, separate airborne travel and airtime, K movement panel and movement.csv. A 0.75 m estimate credits each completed step once. The previous profile stays intact and historical directions are left unknown.

Godot 4.8 passed 298 headless checks including repeated regression cases. See docs/tests_v0.7.4.txt. These cover eight headings, wall contact and sliding, rotation, ground travel, vertical and diagonal jumps, crouching, crawling, persistence, equipment and report scopes. Visual output and the feel of physical input still require a desktop playtest.

## 0.7.5 · Agility baseline and ammunition

Backward sprint starts at half speed. Inventory boxes feed R directly, with partial transfers, shared compatible ammo and source IDs in reload events. Removed T resupply. Added a synthesized warning on the final five shots. See README for migration and range exchange rules. Godot 4.8 passed 322 headless checks including regressions. Audio timing was checked by trigger and stream selection only.

## 0.7.6 · Perspective, knife alignment and low ammo
Added first-person weapon presentation, independent orbit, centered knife camera and forward grip. Changed storage to Z. The low-ammo sound follows firing mode with a semi shotgun exception. Godot 4.8 passed 333 headless checks including regressions. Visual clipping and audio require desktop review.

## 0.7.7 · Competitive Diversity in orbit
B toggles orbit. Character-relative attacks, locomotion and weapon handling stay active. J and K support B-only statistics with separate report files. 340 Godot headless checks passed including repeated regressions. Desktop camera feel, clipping and projected reticle visibility require playtesting.

## 0.7.7a · A, B and All

Separate normal, orbit and combined statistics. Older untagged events archived. Passed 345 headless checks including regressions. Desktop UI review remains.
