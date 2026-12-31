# Range 01 · Turnover 001

**Status — Alder House v0.8.1i on experimental.** Main remains at `b204f03`. Preserve the v0.8.1h download.

## Resume point

Source `9362299`, manifest `227658d`. The local archive is dist/Range01_Godot_v0.8.1i.zip. The [published experimental ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1i/Range01_Godot_v0.8.1i.zip) matched a byte-for-byte download comparison. No active writer. Do not replace any published release.

The fresh extraction passed 1,058 checks in 46 runs and launched in the bedroom under Xvfb with llvmpipe and dummy audio. Nine simulated launcher cases passed. See [render counts and test notes](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/STATUS.md).

**Desktop follow-up** — Both v0.8.1i reports confirm the RTX 4090 Laptop GPU. Median FPS held near 221. The new report peaked at 241.4 FPS. Six pistol shots hit, one repeat met cooldown and reload completed. All ten intents reconciled. The slowest completed shot took 132 ms. See [frame pacing results](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/STATUS.md).

**Next action** — Profile the full-history save path before changing graphics again. Serialization and checksum alone measured 30.29 ms with 3,016 events in the read-only probe. Preserve durability and history. Both F8 exports lack V-Sync state and launcher arguments. Record the effective sync mode before drawing conclusions about a cap. The checkout supports `bash play.sh --uncapped`. The published ZIP predates that option. Keep operator reports private.

Prioritize the Avigora. The original rifle drop in docs/assets is CC BY-NC and includes display props. Keep it local. Zombie Woman by samsikua is credited in docs/alder-assets.md. The staged sample still has stiff shoulders and the reload lacks a second hand. The bedroom and furnishings need a separate realism pass. Compare desktop numbers before more GPU changes.

Preserve the two local probe scripts and TURNOVER-REPORT.md untracked.

## Previous reports

The v0.8.1h desktop session ran on Intel Mesa, median 15.8 FPS. It recorded 27 rejected nightstand interactions, 16 pistol shots, 11 rifle shots, four hits and one kill.

The v0.8.1g desktop run recorded 24 rejected interactions, 16 rifle shots, zero hits and a median of 17.86 FPS on Intel graphics. These measurements predate the fixes. The separate mainline Hunt retest is still pending.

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
