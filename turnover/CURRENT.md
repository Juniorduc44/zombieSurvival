# Range 01 · Turnover 001

**Status — Awaiting the first desktop playtest of v0.8.1.** Branch main. No active writer. Next route is [SETUP](SETUP.md) on a new PC, otherwise [PLAYTEST](PLAYTEST.md). The next session should prepare the test, then review the player's feedback when available. Ask for approval before starting the next milestone.

## Baseline

- Latest playable tag **v0.8.1c** at `675ea6b4a4756e0b8c9f6a53050f8885389bb649`. Main includes subsequent documentation. All 18 releases are published. Compare core/version.gd and the last entry in builds.json before relying on this snapshot.
- Godot 4.8 Standard, Linux x86-64. Target is Pop!_OS. Check local engine availability with `godot --version` or inspect play.sh for discovery and GODOT_BIN. The last older playtest reported Intel graphics. Check F2 before assuming the NVIDIA GPU is active. GPU tuning is deferred.
- [Watch](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1a.md) isolates perception. [Pursuit](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1b.md) adds navigation. [Hunt](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1c.md) adds combat and repeated rounds. [Headless results](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/testing-v0.8.1.md) were 579, 586 and 611 checks respectively. Desktop feel, sound and camera clearance are still open.

## Next session

1. Verify checkout and local prerequisites. Keep the player's saves. Launch with `bash play.sh` or import project.godot and press F5. Use the separate named release ZIPs for comparisons.
2. Equip the knife with 4 after collecting it. L enters the depot. N then 5 starts Hunt. Walk forward, dodge the raised arm, turn and counter. Confirm a second attack, visible fall, kill confirmation and fresh opponent. Backspace leaves the loop.
3. Compare N then 4. In v0.8.0e the last opponent survived at 17.25 HP when Contact ended after a dodge. Check NO KILL and remaining HP. Extra practice swings are intentional. A rejected press alone is insufficient evidence of a bug.
4. Try hiding behind the ambulance, shooting from cover, crouching, crawling and switching B during pursuit. Compare J and K in A, B and All. F7 shows recent actions. F8 exports a private ZIP and F9 opens its folder.
5. Read summary.txt and interactions.json first. Link session.jsonl request IDs to outcomes and use drills.json for HP and encounter state. Separate confirmed defects from hypotheses. Record sanitized findings and a reproducible test here. If no report is available, leave this pending.

## Standing decisions

Functionality first. Competitive Diversity includes everyday actions. Count actual movement and committed effects separately from attempts. Free practice spends ammo and affects overall accuracy without granting kill credit. Backward sprint starts at 50%. Keep local data private and the game standalone. Online leaderboards remain a research note. v0.8.2 injuries and survival is a proposal only.

## Resume point

Main at `80319d6` passed all 611 headless checks with Godot 4.8 via GODOT_BIN. Blender 5.3.1 also started in background mode. No desktop display was configured. Run `bash play.sh` on a graphical host for the sequence above. No jobs running.
On main, create logs/.gdignore inside the ignored logs directory to enable local playtest reports. Verified exit ZIP creation and fallback to the profile when the directory is unwritable.

One package covers all 18 builds through v0.8.1c. The turnover branch holds the live package. Game work stays on main or a task branch. Gameplay is unchanged. No local desktop results for v0.8.1 have been supplied. Success means the local baseline is identified and the player has a runnable Hunt test with instructions for exporting evidence. Once a report arrives use [DIAGNOSE](DIAGNOSE.md). No changes to published builds or online services are pending.

[Return to START](START.md)
