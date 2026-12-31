# Plan · Use every reference tool, then make the pistol work

## What is already true

- Branch `experimental` is at `df7b98b`. Turnover is at `58f7f79`. Main stays at `b204f03`.
- The playable file is already published as unofficial experimental **v0.8.1g**: [Range01_Godot_v0.8.1g.zip](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1g/Range01_Godot_v0.8.1g.zip), playable commit `674bca4`. Do not replace that ZIP or that version id.
- A fresh extract of that ZIP passed 22 sidearm checks. The desktop session `Range01_v0.8.1g_321a85e0_115644.zip` stayed in `logs/` and stays out of Git.
- That desktop session is the pistol failure: Godot 4.8, Mesa Intel graphics, bedroom spawn, 115.53 m walked, 16 shots, 0 hits, every shot free practice, one successful reload, 24 rejected E presses (“F6 Equipment is in the range”), 320 rifle hearing checks and none audible, 0 sight events, median 17.86 fps. Sixteen shots times 20 infected explains the 320 checks, so the forest group existed. The shots were recorded as Rifle, from inside the bedroom, outside the 18 m standing sight range.
- Five tools already sit under `~/aidata/tools/experiments/` and are not enabled in the game: Terrain3D 1.1.0, Effekseer for Godot 1.80.7, Voxel Tools GDExtension 1.7, Material Maker 1.8, gltfpack 1.3. Jolt and `NavigationAgent3D` are already inside Godot 4.8 and are off. ozz-animation, FastNoise2, and The Forge are not installed.

## Approval does this first

The operator asked for the plan to be saved, committed, and pushed before the build work. The first actions after approval, and before any tool probe or gameplay edit:

1. Copy this plan into the tracked folder `lab/plans/` so any later assistant on this checkout can find it. `lab/` is already ignored by Godot imports and is not packed into release ZIPs.
2. Add `lab/plans/README.md` as the index, `lab/plans/00-sequence.md` as this plan, and `lab/plans/CHECKPOINTS.md` as the audit log.
3. Update `turnover/CURRENT.md` in the turnover worktree only. Record the plan path, the current commits, and the rule that each checkpoint updates that file.
4. Commit and push `experimental`, then commit and push `turnover`. Leave `tests/inspect_env.gd`, `tests/load_probe.gd`, `turnover/TURNOVER-REPORT.md`, `logs/`, and `dist/` untracked.

No gameplay code changes in that first commit.

## Where records live

| Record | Path | In Git | Updated when |
|---|---|---|---|
| Plan index and steps | `lab/plans/` | Yes | When the sequence changes |
| Integrity log | `lab/plans/CHECKPOINTS.md` | Yes | After every numbered step below, pass or fail |
| Session status | `lab/STATUS.md` and `start.md` section 06 | Yes | At each verified checkpoint |
| Handoff | turnover `turnover/CURRENT.md` | Yes, turnover branch only | At each verified checkpoint and before any stop |
| Private play reports | `logs/` | No | Never commit |
| Tool binaries | `~/aidata/tools/experiments/` | No | When a download or build finishes |
| Release ZIPs | `dist/` and GitHub Releases | ZIP not in Git; the `builds.json` row is | Only for a new experimental version |

`CHECKPOINTS.md` uses one block per step:

```text
Step / time =
Command or action =
Expected =
Observed =
Exit or check count =
Commit =
Decision (pass, fail, deferred) =
Next step =
```

A missing block is a skipped step. Do not mark a later step done while an earlier block is empty.

## Rules that stay in force

- Stay on `experimental`. Do not merge into `main`.
- Keep v0.8.1g. The next playable version is **v0.8.1h**, then later letters in order. Register each new id in `core/store.gd` and the save tests before using it.
- One experiment at a time. A tool probe uses a copy or a side scene, not the published house, until that probe has a pass block.
- Follow `docs/interaction-diagnostics.md` for the pistol and every other input change. Intent before guards, rejection and retry tests, diagnostic counts separate from range-target score.
- Follow `docs/publishing.md` for v0.8.1h: `builds.json` row titled as experimental, named `Range01_Godot_v0.8.1h.zip`, fresh-extract check, GitHub release. Do not republish older ZIPs.
- Headless pass is not a desktop pass. Record Intel frame time when a display run exists. Do not invent GPU numbers.

## Step 0 · Baseline audit

Before downloads or edits:

- Confirm `experimental` is `df7b98b` or a descendant that still contains v0.8.1g.
- Run `tests/sidearm.gd` at 60 Hz and record the check line in `CHECKPOINTS.md`.
- Re-read the desktop facts above. The first gameplay defect is the pistol the player could not use, not a missing renderer.

## Steps 1–10 · Prove each tool on this machine

Run these in order. Each step gets its own checkpoint block and a turnover update when the step ends, including a failure. Install under `~/aidata/tools/experiments/`. Do not copy an addon into the game project in this phase.

1. **Jolt Physics.** Already in Godot 4.8 (`Jolt Physics` is a project setting; the game uses `DEFAULT`). Copy the project to a disposable folder, set only the physics engine to Jolt, and run `tests/sidearm.gd` plus `tests/alder.gd`. Pass means the same checks pass and bodies do not fall through the bedroom floor. Leave the real project on default physics.
2. **Terrain3D 1.1.0.** Already unpacked. In the existing probe project, instance one `Terrain3D` on a small region, walk a capsule across it, and record whether GL Compatibility renders it headless and whether collision exists. Do not replace the 100 × 100 m land.
3. **Effekseer 1.80.7.** Already unpacked. `EffekseerEmitter3D` already loaded. Play one bundled sample effect in the probe for a confirmed hit and confirm a rejected shot spawns nothing. Keep the current box flash as the fallback.
4. **Voxel Tools GDExtension 1.7.** Already unpacked and `VoxelLodTerrain` loads. Build one tiny voxel block in the probe, reload the scene, and record collision rebuild. Do not convert the house. The custom-engine voxel build stays uninstalled.
5. **Recast / Godot navigation.** Do not add a second navigation runtime yet. In the probe, bake one `NavigationRegion3D` around a box house and move one `NavigationAgent3D` to a point the player can see. Compare that path with `game/yard_path.gd` on the same obstacle. Upstream Recast source is cloned only if the agent cannot represent a case the grid also fails.
6. **Material Maker 1.8.** The Linux binary already runs and reports Godot 4.7.2. Export one 1K color/roughness/normal set into `~/aidata/tools/experiments/materials/` and import those files in the probe. Do not commit the binary.
7. **ozz-animation.** Clone the upstream repo under aidata and build its sample with the system compiler. Pass means the sample runs. It does not replace the box infected. Stop if the build needs a dependency this machine cannot install without root.
8. **gltfpack 1.3.** Already runs. Run it on a copy of `game/alder/avigora.glb` written only under aidata. Record input size, output size, and whether Godot 4.8 still imports the output and keeps the muzzle in front. Do not replace the game file in this step.
9. **FastNoise2.** Clone and build under aidata. Pass means one deterministic sample field is written to a file. The game keeps using Godot `FastNoiseLite` until a later step shows a missing operation. Identical seeds are not expected to match FastNoiseLite.
10. **The Forge.** Clone under aidata as reference. Attempt its smallest Linux sample only if the documented build fits this machine without replacing Godot. Pass for this phase is a recorded build result. The playable project stays on Godot GL Compatibility either way.

After step 10, write a one-page result table into `lab/plans/tool-results.md`: loaded, failed, or deferred, with the command and the commit of the notes.

## Step 11 · First gameplay change, v0.8.1h

This is the first change to the experiment. It starts only after the plan files are pushed and step 0 is recorded. Tool binaries still stay outside the game.

The desktop log showed three separate failures. Fix them in this order, with a test for each:

1. **The fired weapon was the rifle.** On a new experimental save, the nightstand Avigora pistol is the weapon in hand after E, and the hearing cue for that shot is Pistol, not Rifle. A save that already holds another gun must show which weapon is equipped before the shot.
2. **E did nothing on 24 presses.** Looking at the pistol still collects it. Standing at the door still restocks. A press on the floor, a wall, or a closed door records a specific rejection, not the range-equipment sentence, unless the player is actually trying to use range racks.
3. **Sixteen shots hit nobody.** Infected remain capped at 20 and still use `game/awareness.gd`. At least one infected starts within standing sight range of the porch, off the driveway the walk test uses, so a shot from the doorway can meet a body. A bedroom shot that hits only a wall stays free practice and spends a round. A shot that meets an infected reduces that infected’s HP and does not add range-target score. A second press inside the cooldown is rejected. A reload still cancels when the trigger is pressed, then a retry can fill the magazine.

Tests go in `tests/sidearm.gd` and run at 30, 60, and 120 Hz. Also run `tests/alder.gd` so the street walk still fits past the infected. Register `081h` in the save revision list and point the alder save assertion at the new id only after the migration test covers `081g`.

Then update `CHANGELOG.md`, `docs/builds/v0.8.1h.md`, `builds.json`, and the experimental README. Package `Range01_Godot_v0.8.1h.zip`, run the sidearm check from a fresh extract, and publish it as an experimental release without marking it as an official Hunt release. v0.8.1g remains downloadable.

Checkpoint after the tests pass, again after the ZIP publishes, and again in turnover. If work stops in the middle, `CHECKPOINTS.md` names the last green command.

## Later versions, one tool at a time

Do not start these in the same commit as v0.8.1h.

| Next id | Use this tool only if the prior version showed this | Change |
|---|---|---|
| Deferred | Bodies tunnel, jitter, or stick in furniture | Jolt on a branch of the house, same checks as default physics, keep the winner |
| v0.8.1j | An infected knows the player position and cannot walk there | One navigation-agent prototype beside the current grid, then a single-infected comparison |
| v0.8.1k | A hit and a wall impact look the same | One Effekseer effect spawned only from a confirmed hit, native flash kept as fallback |
| v0.8.1l | The pistol or forest misses the frame budget on the desktop GPU | Ship a gltfpack output only if Godot import, muzzle direction, and a desktop frame sample improve |
| v0.8.1m | Surfaces are flat at playing distance | One Material Maker set on one prop, 1K first |
| v0.8.1n | The flat site is the limiting art task | One Terrain3D approach outside the current land collision, old land kept until a walk test passes |
| v0.8.1o | A designed breach needs a real opening | One voxel patch in a side scene, or a pre-broken fence if the patch fails the reload test |
| v0.8.1p | Many skeletal characters are the measured cost | ozz only after the sample from step 7 still passes and a profile says the box rig is the limit |
| v0.8.1q | Authored scatter is not enough | FastNoise2 or FastNoiseLite, fixed seed, paths and spawns masked out |
| Separate note | A Godot renderer cannot do a named job | The Forge stays a research note. It does not become the game runtime inside this sequence |

Each row is a new experimental ZIP, a checkpoint block, and a turnover update. Skip a row when its “only if” condition is still unmeasured.

## Stop conditions

- A tool sample fails to build or load: record the error, leave the game unchanged, continue to the next tool.
- A pistol test fails: stay on that fix. Do not publish v0.8.1h and do not start v0.8.1i.
- A usage limit or an operator stop: write the open checkpoint block, update turnover, commit the notes, and push. Do not leave the handoff only in the chat.

## Desktop feedback · v0.8.1i

The operator prioritized the Avigora, visual quality and measured rendering cost after the Intel playtest. The Jolt comparison remains deferred until a physics fault is observed. Keep the AR15 source drop local. Next compare F2 and F8 on the NVIDIA desktop, then inspect hand articulation and animation in motion.
