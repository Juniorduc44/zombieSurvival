# Checkpoint audit

One block per step from [00-sequence.md](00-sequence.md). Do not leave a hole behind a later pass.

```text
Step / time = Plan saved / 2026-12-31
Command or action = Copy the approved sequence into lab/plans and push experimental plus turnover. No gameplay edit.
Expected = README, 00-sequence.md, and this file exist on experimental. Turnover names this folder.
Observed = Files added in this commit. Baseline before the commit is df7b98b. Turnover before the commit is 58f7f79.
Exit or check count = Not a test step.
Commit = This commit.
Decision (pass, fail, deferred) = pass
Next step = Step 0 baseline is recorded below. Tool step 1 has not started.
```

```text
Step / time = 0 Baseline / 2026-12-31
Command or action = godot --headless --fixed-fps 60 --path . --script res://tests/sidearm.gd
Expected = CHECKS line with 0 failed on experimental at df7b98b or a descendant that still contains v0.8.1g.
Observed = CHECKS 22 passed / 0 failed. HEAD was df7b98b. v0.8.1g remains the published ZIP.
Exit or check count = 22 passed / 0 failed
Commit = df7b98b
Decision (pass, fail, deferred) = pass
Next step = Step 1 Jolt probe in a disposable copy. The game project stays on default physics.
```

```text
Step / time = 1 Jolt / 2026-12-31 18:03 UTC
Command or action = godot --headless --fixed-fps 60 --script res://tests/{sidearm,alder}.gd in a Jolt copy
Expected = Sequence step 1 acceptance criteria
Observed = 22 sidearm and 46 Alder checks passed with floor support.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = Terrain3D
```

```text
Step / time = 2 Terrain3D / 2026-12-31 18:04 UTC
Command or action = Terrain3DData.add_region_blank(Vector2i.ZERO), 24 steps at 60 Hz
Expected = Sequence step 2 acceptance criteria
Observed = After correcting region coordinates, capsule traveled 0.8 m supported in both headless and GL Compatibility runs.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = Effekseer
```

```text
Step / time = 3 Effekseer / 2026-12-31 18:05 UTC
Command or action = Instantiate EffekseerEmitter3D and inventory installed archive
Expected = Sequence step 3 acceptance criteria
Observed = Emitter loaded. Zero bundled effects. Confirmed-hit playback and rejection test deferred.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = deferred
Next step = Voxel Tools
```

```text
Step / time = 4 Voxel Tools / 2026-12-31 18:05 UTC
Command or action = Mesh 16³ SDF block, save static trimesh, reload twice
Expected = Sequence step 4 acceptance criteria
Observed = Two of two collision rays hit after reload.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = navigation comparison
```

```text
Step / time = 5 NavigationAgent3D / 2026-12-31 18:05 UTC
Command or action = Bake around 6 m box, walk agent and query yard grid
Expected = Sequence step 5 acceptance criteria
Observed = Both routed around box. 33 grid cells, agent detour 3.75 m and end error under 0.2 m.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = Material Maker
```

```text
Step / time = 6 Material Maker / 2026-12-31 18:07 UTC
Command or action = Export improved_brick.ptex to Blender maps then import 1K set
Expected = Sequence step 6 acceptance criteria
Observed = Godot export crashed. Blender target produced 2K maps. Resampled albedo and normals and used material roughness 0.85. Three textures imported.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = ozz-animation
```

```text
Step / time = 7 ozz-animation / 2026-12-31 18:08 UTC
Command or action = CMake build load_from_file and run on pab/skeleton.ozz
Expected = Sequence step 7 acceptance criteria
Observed = Upstream 744eb9d sample loaded skeleton and exited 0.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = gltfpack
```

```text
Step / time = 8 gltfpack / 2026-12-31 18:08 UTC
Command or action = gltfpack -kn -noq on Avigora copy, Godot import and crown transform
Expected = Sequence step 8 acceptance criteria
Observed = 26440596 to 26312920 bytes. Muzzle retained positive X. No replacement.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = FastNoise2
```

```text
Step / time = 9 FastNoise2 / 2026-12-31 18:09 UTC
Command or action = CMake Release, sample 64 x 64 Simplex twice with seed 198 and cmp
Expected = Sequence step 9 acceptance criteria
Observed = Two fields matched byte for byte.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = pass
Next step = The Forge
```

```text
Step / time = 10 The Forge / 2026-12-31 18:09 UTC
Command or action = Sparse clone and check documented Steam Deck build prerequisites
Expected = Sequence step 10 acceptance criteria
Observed = Reference cloned. No CodeLite or X11 development headers. Linux sample deferred. Runtime unchanged.
Exit or check count = See observed result
Commit = This checkpoint commit
Decision (pass, fail, deferred) = deferred
Next step = v0.8.1h gameplay
```

```text
Step / time = 11 gameplay / operator usage checkpoint
Command or action = godot --headless --fixed-fps 30, 60, 120 --script tests/sidearm.gd plus Alder at 60
Expected = Real pickup, reload, blocked access, enemy damage and hearing with no range credit
Observed = All passed. Xvfb pickup and porch captures in README. Full suite passed before final navigation correction.
Exit or check count = Sidearm 32/0 at each rate, Alder 46/0
Commit = 90a5312
Decision (pass, fail, deferred) = gameplay pass, packaging and publication deferred
Next step = Repeat bash play.sh --test, package from pinned clean imports, verify extracted ZIP and complete release checklist
```

```text
Step / time = 11 clean extraction / 2026-12-31
Command or action = bash play.sh --test, python3 tools/releases.py --only v0.8.1h on pinned checkout with candidate manifest, unzip, bash play.sh --test
Expected = no failures, clean archive, normal bedroom spawn
Observed = Post-route baseline passed 1015 checks. Added camera-only glove and regression. All 342 ZIP entries unique and clean in path and report scan. Fresh launch through Xvfb and llvmpipe recorded bedroom spawn. No hardware audio test.
Exit or check count = 1018 passed / 0 failed in 46 runs from ZIP
Commit = 7475cad
Decision (pass, fail, deferred) = pass
Next step = Verify experimental prerelease asset by download and compare.
```

```text
Step / time = 11 prerelease verification / 2026-12-31
Command or action = gh release download v0.8.1h, cmp, sha256sum, verify prerelease flag and tag
Expected = Identical archive, unchanged v0.8.1g and main
Observed = Range01_Godot_v0.8.1h.zip verified as an experimental prerelease
Exit or check count = cmp 0, SHA-256 ae5149fd393a7e74ade9c43924eb76c33148c1968d75cc298032a2a577330613
Commit = 7475cad, manifest a2c6d78
Decision (pass, fail, deferred) = pass
Next step = Target desktop playtest. Use measured conditions for later versions.
```

## 2026-12-31 · v0.8.1i source

- Operator priority shifted to pistol functionality and visual fidelity. The v0.8.1h report identified Intel Mesa and 15.8 median FPS.
- Ran Godot 4.8 import, graphical inspection of the supplied GLBs in a separate project, Xvfb gameplay captures, three-camera rendering probe and bash play.sh --test.
- Observed 1,058 passes across 46 runs. Checked the empty slide, interrupted magazine exchange, repeat restock, sight centering, held fire and negative paths. The first reload capture showed the sleeve covering the gun. Corrected and recaptured.
- Raw sources, restricted rifle, save data and private playtest logs remain local. Desktop GPU test outstanding.

## 2026-12-31 · v0.8.1i clean build

- Pinned 9362299. Ran python3 tools/releases.py --only v0.8.1i in a fresh checkout and scanned all 455 ZIP entries. No raw drops, personal logs or untracked probes included.
- Fresh extraction passed 1,058 checks in 46 runs and launched with bash play.sh under Xvfb. The virtual machine used llvmpipe and the dummy audio driver.
- bash lab/build/test_launcher.sh passed nine simulated routes, including a failed NVIDIA renderer probe, user overrides, explicit software rendering and invalid configuration.
- ZIP SHA-256 68be9cd9de9e6448e15a18e76d99aa9361c214b3922c1a7d5405722f5ab9ffee

## 2026-12-31 · v0.8.1i public experimental prerelease

Published the draft after a byte-for-byte download comparison. GitHub reports the same SHA-256 as the local ZIP. Public download returned HTTP 200 for 244,975,366 bytes. The tag targets 9362299, the manifest is 227658d and main remains b204f03. Desktop RTX rendering and audio remain open.

## 2026-12-31 · v0.8.1i desktop feedback

Confirmed NVIDIA in the new F8 export. Added an optional uncapped launcher test and read-only save cost probe in the checkout. Preserved the published game and ZIP. Tested the launcher with simulated routes, normal and uncapped arguments, phases, an invalid option and a graphical Xvfb smoke run. Tested report parsing with a private export and a missing file. See [results](../STATUS.md). No desktop uncapped sample yet.

## 2026-12-31 · v0.8.1i desktop follow-up

- Verified the latest F8 archive integrity and compared both RTX runs. The follow-up recorded 220.6 median FPS and 241.4 peak across 20 samples. The export cannot verify the requested sync mode.
- Reconciled ten request IDs across intents, decisions and outcomes. Six pistol hits completed, one repeat encountered cooldown and one reload completed. The longest completed shot took 132 ms.
- Repeated the read-only save benchmark and launcher routing checks. See [frame pacing](../STATUS.md). Raw reports and player history remain private. No gameplay or release changes.
