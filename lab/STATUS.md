# Alder House · experimental v0.8.1i

[Desktop guide](../docs/builds/v0.8.1i.md) · [Credits](../docs/alder-assets.md) · [Audit](plans/CHECKPOINTS.md)

Both v0.8.1i desktop reports confirm the NVIDIA GeForce RTX 4090 Laptop GPU. The earlier v0.8.1h report used Intel Mesa and recorded 15.8 median FPS. Both the renderer and build changed between versions.

## Frame pacing

| RTX desktop run | FPS samples | Median FPS | Peak FPS | Median use duration | Longest recorded frame |
| --- | ---: | ---: | ---: | ---: | ---: |
| First | 28 | 221.8 | 240.2 | 45.5 ms | 150 ms |
| Follow-up | 20 | 220.6 | 241.4 | 40 ms | 150 ms |

The operator reported improved play. Throughput stayed similar across these short sessions. Neither export records the launcher arguments, V-Sync state or panel refresh rate, so the peaks alone cannot establish a frame cap.

In the follow-up, the initial sample contained the longest frame. Two later samples exceeded 137 ms during firing. Six completed pistol shots registered hits. The slowest took 132 ms. One additional press was rejected during cooldown. Aim, release and reload completed. All ten intents matched one decision and one outcome each.

The main thread serializes and checksums the full history for each committed action. A read-only headless benchmark of the follow-up export took a median 0.17 ms without history, 2.69 ms with 500 events and 30.29 ms with all 3,016 events. The first export took 29.82 ms with 2,991 events. These measurements exclude auditing and disk writes. Reconstructed JSON types and machine load can differ from the desktop game. This identifies a cost worth reducing, but cannot attribute every long frame to saving.

Use `godot --headless --script lab/build/save_cost.gd -- path/to/report.zip` locally for a read-only comparison. The next performance experiment should measure small durable event writes with periodic snapshots against full saves. Preserve immediate crash recovery, duplicate rejection and the complete history.

## Earlier software rendering comparison

| 800 × 500 view | Primitives before → after | Draw calls before → after |
|---|---:|---:|
| Bedroom | 5,482,398 → 2,267,043 | 1,840 → 772 |
| Porch | 2,714,962 → 1,532,194 | 426 → 215 |
| Facing house | 6,121,580 → 1,367,445 | 3,089 → 818 |

Fixed cameras on llvmpipe, one sample per view after warmup. Randomized spawns vary slightly. Both the source and the [verified prerelease](https://github.com/Juniorduc44/zombieSurvival/releases/tag/v0.8.1i) passed 1,058 checks in 46 runs each. The 500 FPS target requires 2 ms per frame and remains unverified.

## Previous v0.8.1h

[Download and test](../docs/builds/v0.8.1h.md) · [Ten tool results](plans/tool-results.md) · [Release checks](plans/CHECKPOINTS.md)

The [experimental prerelease](https://github.com/Juniorduc44/zombieSurvival/releases/tag/v0.8.1h) uses game commit `7475cad` and manifest `a2c6d78`. The downloaded ZIP matched the local archive byte for byte. The earlier v0.8.1g remains available.

The full post-route suite passed 1,015 checks. After adding the camera-only glove, the fresh ZIP passed 1,018 checks in 46 runs. Godot 4.8 opened in the bedroom on Xvfb. Inspection covered the pickup ring, grip, aimed view and porch sightline. The 342 archive entries passed the privacy scan.

Next · Record F2 renderer and frame times, audible shot and reload timing, then export a private F8 report. The [later experiments](plans/00-sequence.md) depend on measured failures.

## Earlier v0.8.1g results

## Checkpoints

| Stage | Source | Evidence |
| --- | --- | --- |
| Tools and plan | `136dcdd` | Blender Cycles rendered via CUDA. Godot 4.8 rendered via Xvfb and llvmpipe. |
| Bedroom | `56f772c` | 784 checks. Tested the player capsule, camera, windows, mattress, chest, closed exit and separate experimental save. |
| House | `38a8a36` | 814 checks. Walked from the bedroom through the kitchen and bathroom and back to the entrance. Tested counter, fridge, tub, vanity and sofa. |
| Site | `fe9a5d6` | 913 checks in 43 runs, repeated after a clean import. Tested both prototypes and the full site. The player walked out in third person and returned in first person. |

The footprint is centered at the origin. All 10,000 metre-cell centers had ground support. All four map limits blocked movement rays and had no walkable extension. The road meets the gravel at Z = 42 m. The street and mountains beyond the fence are scenery. Tests also covered 238 tree placements in the rear sample area and checked all rendered tree transforms against their source data on the virtual display.

The original bedroom, house, veranda and terrain meshes total 890,628 triangles before Godot level-of-detail selection, the radio and vegetation. Repeated plants share meshes. The actual per-frame count varies with view and distance. The radio uses one verified Blendkit finish. [Sources and build instructions](build/SOURCES.md) cover the other surfaces and plants.

## Reproduce

1. Run `bash lab/check_tools.sh` on the provisioned Docker host to probe the local art tools. For a game-only check, run `bash play.sh --test` with Godot 4.8 Standard. The runner uses disposable saves. It checks phases 1 and 2 separately and exercises phase 3 at 30, 60 and 120 fixed frames per second. The walking helper explicitly steps at 60 Hz.
2. On a display, run `godot --audio-driver Dummy --script res://tests/alder.gd` after import. The test waits for the depot to render and footsteps to finish before shutdown. Dummy rendering cannot read MultiMesh transforms, so headless checks use placement data and collision rays. Graphical checks also read the actual transforms.
3. For inspection views run `godot --audio-driver Dummy --fixed-fps 60 --script "$PWD/lab/capture.gd"` from the project root. Add `-- --quick` to capture only the bedroom. It prints a new local output directory. Only reviewed screenshots belong in Git.
4. The local test ZIP is `dist/Range01_Alder_v0.8.1g_experimental.zip`. It contains tracked config, core, game, tests, launcher, project and asset credits from the playable commit. The archive excludes cached imports, logs and profiles. A fresh launch with a disposable profile opened the bedroom. P captured the README bedroom image and F10 exited cleanly.

The earlier version used the wrong profile. The new build uses `range_081g.bin`. Keep v0.8.1e and v0.8.1f tests on disposable profiles. [Earlier audit](REVIEW.md).

## Sidearm and land

The right nightstand shows the Avigora model until that pistol is collected and equipped. E beside the bedroom door runs the existing ammunition restock and does not add a pickup. Misses in the house stay free practice. A hit uses the infected damage rules and does not add range-target score. The pistol shot is `game/alder/sidearm.wav`.

Up to 20 infected stand in the side and rear forest. They use `game/awareness.gd` for sight, cover, shadow and hearing, including the pistol radius. The driveway used by the walk test stays clear. Replacements spawn only after a collapse. The full 913-check suite was not repeated. At 60 Hz, sidearm passed 22, alder 46, watch 33, perception 25, and the handling, ammo, controls, movement, contact, depot, weapons, resupply, pursuit, hunt, live and live-hunt checks passed. Sidearm also passed at 30 and 120 Hz. Headless playback does not prove the shot is audible.

## Desktop report · 31 December

Private export `Range01_v0.8.1g_321a85e0_115644.zip` stays in `logs/` and out of Git. Godot 4.8 on the desktop reported Mesa Intel graphics, not the container GPU. The player started in the bedroom, opened the range, and returned. They walked 115.53 m, fired 16 shots, and connected none. Every shot was free practice. One reload completed. Two later reloads were rejected because the magazine was full.

E was pressed 24 times away from the nightstand pistol and the door restock. Each press was rejected with the range-equipment message. The log recorded 320 rifle hearing checks and no audible result, and it recorded no sight or awareness change. Sixteen shots times 20 infected accounts for those hearing checks, so the forest group existed. The player did not come inside the standing sight range. Diagnostics reconciled: 52 intents, 26 completed, 26 rejected.

One hundred three performance samples, 91 of them in the house, had a median of 17.86 fps and a median frame of 56 ms. The slowest frame was 150 ms. Video memory stayed near 364 MiB. The active-body monitor stayed at 1. That monitor does not count the infected character bodies.

## Open checks

- Confirm the renderer in F2 and measure the forest and porch on the target GPU. The virtual display used Mesa llvmpipe. Blender CUDA worked on the RTX 4090 Laptop GPU. OptiX failed to initialize.
- The container lacks a working audio output driver. Sound quality and timing still need a listening test.
- The house now has land combat. Furniture and the radio are fixed props. Access the existing combat drills through the range and depot.
