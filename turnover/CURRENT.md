# Range 01 · Turnover 001

**Status — Alder House is ready for desktop testing on experimental.** The Avigora sidearm files are saved and unwired. No active writer. Paused after an interrupted Codex checkpoint. The separate Hunt update still awaits PLAYTEST on main. Published ZIPs still have the older detection rules. Ask for approval before wiring the gun or starting the land encounter.

## Resume point

Turnover 001 remains active. Game checkout is on `experimental` at `2265a04`. No running development jobs. Main remains at `b204f03`. The house checkpoint at `31b5d0c` is unchanged aside from the four new asset files. Continue with [PLAYTEST](PLAYTEST.md) on a graphical host. If a fresh report is already available use [DIAGNOSE](DIAGNOSE.md). Do not treat a resume as approval to place the gun or spawn zombies.

**Next action** — Launch `bash play.sh` from the game checkout on a desktop with Godot 4.8 Standard. Set GODOT_BIN to the executable if discovery fails. The current container supports headless checks via `bash play.sh --test` with GODOT_BIN set. Use the target desktop for hardware testing. The container used a temporary Xvfb display with software rendering. A one-shot headless load of the new model and sound succeeded on 2026-12-31. That load freed nothing, so the renderer leak lines are from the probe, not a game failure. The full 913-check suite was not rerun for this asset commit.

**Report identification** — Main and the last release both report v0.8.1c. Record the tested Git revision alongside the private F8 export. Check session.jsonl for the new `sight` and `sound` events after reproducing those cues. All three original desktop reports have already been reviewed. Stop after test preparation if there is no new feedback.

## Experimental branch · separate from main

Alder House source `fe9a5d6` and [screenshots](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/README.md) at `31b5d0c` are pushed. `2265a04` adds only `game/alder/avigora.glb`, its import sidecar, `game/alder/sidearm.wav` and its import sidecar. Godot 4.8 headless loaded the scene (one child, 101 meshes, 112 nodes) and the 1.0 s stereo 48 kHz shot. No script references either file. The desk pickup, endless replenishment station, in-hand view and the request for up to 20 zombies on the land are not started. The [verified checkpoint](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/STATUS.md) still records 913 passing checks on a fresh ZIP and 45 in the graphical yard run at `31b5d0c`. The player starts beside the bed and can walk through the house, across the 100 × 100 m site to the street and back. F6 opens the separate range. Preserve the [v0.8.1f audit](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/REVIEW.md).

**Next experimental action** — Read [start.md](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/start.md), run `bash lab/check_tools.sh` in the provisioned container or `bash play.sh` on the target desktop. Use F2 to verify the GPU, measure porch and forest frame times, and check sound and movement in both views. Stop after documenting feedback. The local test ZIP is `dist/Range01_Alder_v0.8.1g_experimental.zip` and predates `2265a04`. No release or merge is authorized. Source v0.8.1g deliberately differs from published v0.8.1f, so the turnover preflight reports version drift in this checkout.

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
