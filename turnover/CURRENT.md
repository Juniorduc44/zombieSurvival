# Range 01 · Turnover 001

**Experiment checkpoint** Step 6 · Material Maker · pass. Godot export crashed. Blender target produced 2K maps. Resampled albedo and normals and used material roughness 0.85. Three textures imported. Next — ozz-animation.
**Status — The experiment sequence is saved and the pistol fix has not started.** No active writer. v0.8.1g stays published. Do not merge into main. Do not enable a new library inside the playable project during the tool probes.

## Resume point

Turnover 001 remains active. Game checkout is `experimental`. The sequence lives at [lab/plans](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/plans/README.md). Read `00-sequence.md` before editing. Update `CHECKPOINTS.md` and this file after every numbered step, including a failure. An empty checkpoint block means that step was skipped. The playable release commit is `674bca4`. Main remains at `b204f03`. Step 0 passed on `df7b98b`: 22 sidearm checks, 0 failed. Tool step 1 has not started.

**Next action** — Continue at tool step 1 in `lab/plans/00-sequence.md`: a Jolt physics run in a disposable copy, then the other nine tools, each with a checkpoint block. The v0.8.1h pistol fix starts only after those notes exist. The download remains [Range01_Godot_v0.8.1g.zip](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1g/Range01_Godot_v0.8.1g.zip). Keep `logs/` and saves out of Git. Leave `tests/inspect_env.gd`, `tests/load_probe.gd`, and `turnover/TURNOVER-REPORT.md` untracked.

**Tools — checked 31 December against Godot 4.8, GL Compatibility, and Linux x86-64.** Copies are under the local `aidata/tools/experiments` directory, outside Git. Jolt and `NavigationAgent3D` are already in Godot and were not switched on. Terrain3D 1.1.0, Effekseer for Godot 1.80.7, and Voxel Tools GDExtension 1.7 load in a separate probe project. Material Maker 1.8 and gltfpack 1.3 run as offline tools. ozz-animation, FastNoise2, and The Forge were not installed: they do not load this Godot project. FastNoiseLite remains the built-in generator. Recast stays behind Godot’s navigation agent. The infected still use `game/yard_path.gd`.

**Desktop report — private zip `Range01_v0.8.1g_321a85e0_115644.zip`.** Godot 4.8, Linux, X11, Mesa Intel graphics. Audit passed. Diagnostics reconciled: 52 intents, 26 completed, 26 rejected. The player spawned in the bedroom, switched to the range, and returned. Travel was 115.53 m. They fired 16 shots and hit nothing. Every shot was free practice. One reload completed, then two reloads were rejected because the magazine was full. E was rejected 24 times with “F6 Equipment is in the range” because those presses were not aimed at the nightstand pistol and the player was not at the door restock. The session recorded 320 rifle hearing checks, all inaudible, and no sight or awareness change. Sixteen shots times 20 infected explains the 320 checks, so the forest group existed. The player never entered the 18 m standing sight range. House frame samples had a median of 17.86 fps and 56 ms. The slowest frame was 150 ms. Video memory stayed near 364 MiB.

**What that means** — The house can be walked and a carried firearm can be fired and reloaded. The world does not respond to E except at two exact spots. Shots from the bedroom do not meet the forest infected. On this Intel GPU the current house scene is about 18 fps. The tool note in `docs/zombieSurvival_development_reference_01.md` says to retest before adding a library. Jolt is already inside Godot 4.8 and is off. `NavigationAgent3D` is already in Godot and is unused. The infected still path on `game/yard_path.gd`. Do not install Terrain3D, Effekseer, voxel tools, ozz-animation, FastNoise2, or The Forge from this report.

**Report identification** — This export is the experimental house, not a Hunt drill. Drills started: 0. Main and the last release still report v0.8.1c. The three older Hunt desktop reports were already reviewed. A new Hunt report is still absent.

## Experimental branch · separate from main

Alder House source `fe9a5d6` and [screenshots](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/README.md) at `31b5d0c` are pushed. Checkout `df7b98b` records experimental release v0.8.1g. `5909977` places the Avigora pistol on the right nightstand, restocks ammunition with E by the bedroom door, and keeps up to 20 infected in the side and rear forest. Sensing stays in `game/awareness.gd`. Hits damage the infected and do not score range targets. The pistol uses `game/alder/sidearm.wav`. The [verified checkpoint](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/STATUS.md) records the new headless checks. The earlier 913-check fresh ZIP and 45 graphical yard checks remain the `31b5d0c` result and were not repeated. The player starts beside the bed and can walk through the house, across the 100 × 100 m site to the street and back. F6 opens the separate range. Preserve the [v0.8.1f audit](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/REVIEW.md).

**Next experimental action** — Read the desktop report in the resume point and [the tool reference](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/docs/zombieSurvival_development_reference_01.md). The local ZIP `dist/Range01_Alder_v0.8.1g_experimental.zip` predates `5909977`. No release or merge is authorized. Source v0.8.1g deliberately differs from published v0.8.1f, so the turnover preflight reports version drift in this checkout.

Blender CUDA and the Blendkit add-on worked. The radio uses Black Plastic from the collection. Godot rendered via llvmpipe with dummy audio. The private display is closed. Heartbeat runs on demand. Leave pre-existing local probes `tests/inspect_env.gd`, `tests/load_probe.gd` and `turnover/TURNOVER-REPORT.md` untouched. Keep older v0.8.1e and v0.8.1f tests on disposable profiles because they share the v0.8.1c filename. Alder uses its own save.

## Baseline

- Latest mainline tag **v0.8.1c** at `675ea6b4a4756e0b8c9f6a53050f8885389bb649`. Main also contains unreleased logging, perception and grenade changes. The main manifest lists 18 releases. Compare core/version.gd and the last entry in builds.json before relying on this snapshot.
- Godot 4.8 Standard, Linux x86-64. Target is Pop!_OS. Check local engine availability with `godot --version` or inspect play.sh for discovery and GODOT_BIN. All three v0.8.1 desktop reports identified Intel graphics. The container detected an RTX 4090 Laptop GPU. Game rendering on it remains unverified. Check F2 before assuming the NVIDIA GPU is active. GPU tuning is deferred.
- [Watch](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1a.md) isolates perception. [Pursuit](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1b.md) adds navigation. [Hunt](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1c.md) adds combat and repeated rounds. [Headless results](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/testing-v0.8.1.md) were 579, 586 and 611 checks respectively. Desktop feel, sound and camera clearance are still open.

## Desktop test sequence

1. Preserve saves. For private local reports run `mkdir -p logs && touch logs/.gdignore` before launch. Keep reports, paths and identifiers out of Git. Use published ZIPs only for comparisons.
2. Equip the knife with 4 after collecting it. L enters the depot. N then 5 starts Hunt. Walk forward, dodge the raised arm, turn and counter. Confirm a second attack, visible fall, kill confirmation and fresh opponent. Backspace leaves the loop.
3. Compare N then 4. In v0.8.0e the last opponent survived at 17.25 HP when Contact ended after a dodge. Check NO KILL and remaining HP. Extra practice swings are intentional. A rejected press alone is insufficient evidence of a bug.
4. Break contact by getting fully behind the ambulance or building beyond stance range. Try shooting from cover, crouching, crawling and switching B during pursuit. Compare J and K in A, B and All. F7 shows recent actions. F8 exports a private ZIP and F9 opens its folder.
5. Read summary.txt and interactions.json first. Link session.jsonl request IDs to outcomes and use drills.json for HP and encounter state. Separate confirmed defects from hypotheses. Record sanitized findings and a reproducible test here. If no report is available, leave this pending.

## Standing decisions

Functionality first. Competitive Diversity includes everyday actions. Count actual movement and committed effects separately from attempts. Free practice spends ammo and affects overall accuracy without granting kill credit. Backward sprint starts at 50%. Keep local data private and the game standalone. Online leaderboards remain a research note. v0.8.2 injuries and survival is a proposal only.

## Evidence and acceptance checks

Published Watch v0.8.1a desktop evidence supports the original bug. At roughly 13.25 m, crouching while alerted led to Search 0.46 s later and then Quiet. Repeat in the open on main and expect contact to persist. Pursuit and Hunt reports reviewed. Pursuit showed five flat 20-point grenade hits and an alert at the thrower. Hunt confirmed two defeats. These reports predate the fixes.

Main at `b204f03` passed 701 Godot 4.8 headless checks. Grenade, hearing and shadow checks passed at 30, 60 and 120 FPS. Desktop feedback identified immediate sight loss after changing posture. Reproduced in tests and fixed. No jobs running.

In Hunt get spotted at 15 m, crouch, go prone and retreat in the open. Expect continued contact. Nearby full cover should freeze visual memory. Full cover beyond stance range should break contact. Emerge far away and approach again. Verify 18 m standing, 13 m crouched, 10.4 m crawling in daylight or prone in sun, 8 m still in shade or prone with sun off. Check cover edges and perceived timing. Use DIAGNOSE for new reports.

Retest an unseen throw from cover. Expect investigation at the burst. Confirm a direct kill, lethal head splash within 1 m, foot injury at ground level and cover blocking damage. Check a shadow around a corner within 18 m for investigation only. Compare visible shadows with the physics projection. Suppressors remain future work with a proposed 30–80% of each weapon’s unsuppressed hearing radius.

The sight test samples 19 body regions and shadow detection projects seven points. Narrow gaps and visual alignment still need player verification. Check blast timing against the visible burst and compare ground damage near the 4.3 m edge.

Commit and push completed work by default. Keep handoff edits on turnover only and verify remote revisions. No release pending.

[Return to START](START.md)
