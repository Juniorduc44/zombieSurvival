# Alder House · experimental v0.8.1g
Source `fe9a5d6` passed 913 checks on a fresh extraction. The graphical stage 3 run passed 45 checks.
Next check · Measure frame times and confirm audible playback on the target desktop.
The previous published build remains v0.8.1f. No release or main merge was made.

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

## Open checks

- Confirm the renderer in F2 and measure the forest and porch on the target GPU. The virtual display used Mesa llvmpipe. Blender CUDA worked on the RTX 4090 Laptop GPU. OptiX failed to initialize.
- The container lacks a working audio output driver. Sound quality and timing still need a listening test.
- The house is for exploration. Furniture and the radio are fixed props. Access the existing combat drills through the range and depot.
- The turnover preflight compares the current source with the last published version and flags the expected difference on this development branch. Keep the published IDs intact.
