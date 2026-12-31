# Range 01 | Game development tools and next steps

**zombieSurvival · Reference 01 · 31 December 2026**  
**Scope** — Standalone Godot game. This portable reference records research and proposed experiments. It grants no permission to install dependencies, change a milestone or publish a build.

**Start here.** Retest Hunt on the desktop before adding a library. If the infected stays upright, first check whether it survived, whether damage registered and whether a fall actually played. Each outcome calls for a different fix.

[Build snapshot](#build-snapshot) · [Desktop checklist](#desktop-checklist) · [Tool index](#tool-index) · [Ten experiments](#ten-experiments) · [Development sequence](#development-sequence) · [Evaluation record](#evaluation-record) · [Agent instructions](#agent-instructions) · [Sources](#sources)

## Build snapshot

| Item | Evidence and consequence |
|---|---|
| Published Hunt | [v0.8.1c](https://github.com/Juniorduc44/zombieSurvival/releases/tag/v0.8.1c) at [675ea6b](https://github.com/Juniorduc44/zombieSurvival/commit/675ea6b4a4756e0b8c9f6a53050f8885389bb649). Use this for release comparisons. |
| Main at review | [b204f03](https://github.com/Juniorduc44/zombieSurvival/commit/b204f03ab2d4cd03eb7e6d882a00171ec4588be1) also reports v0.8.1c. It includes later perception, logging and grenade changes. Desktop retest is pending in the reviewed handoff. |
| Runtime | Godot 4.8 Standard on Linux x86-64, targeting Pop!_OS. [Project settings](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/project.godot) select GL Compatibility and a custom range01 user directory. Separate checkouts can share saves. |
| Existing gameplay | Watch isolates perception. Pursuit adds routing and investigation. Hunt adds close combat, escape and repeated rounds. Preserve these smaller drills for diagnosing failures. |
| Prior evidence | The [published verification record](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/testing-v0.8.1.md) lists 611 Hunt suite checks and 12 fresh ZIP checks. Those historical counts do not establish a pass for a later commit, visual quality or frame rate. |
| Live direction | Read [START](https://github.com/Juniorduc44/zombieSurvival/blob/turnover/turnover/START.md) and [CURRENT](https://github.com/Juniorduc44/zombieSurvival/blob/turnover/turnover/CURRENT.md) before resuming. Those files take precedence as the project advances. |

Keep this file wherever convenient. All external references use absolute links. Run project commands from the game checkout containing play.sh and project.godot. Keep handoff edits on the turnover branch. Never merge that branch into main or advance the turnover number for a routine experiment.

## Desktop checklist

### Establish which build is running

Use a clean comparison checkout or record local changes separately. Back up the player profile before interactive comparisons. A release archive may have no Git history, so record the archive name and release commit instead.

```bash
git status --short --branch
git rev-parse HEAD
godot --version
bash play.sh --test
```

If Godot is outside PATH, inspect play.sh and set GODOT_BIN to the installed executable. Check the suite exit status and errors. The project test runner uses isolated profiles. For a focused headless check, use `godot --headless --script tests/hunt.gd`. For the graphical pass, run `bash play.sh` and record the active GPU shown by F2. Earlier desktop reports identified Intel graphics. Compare results on the same GPU, resolution, renderer and power profile.

### Reproduce before changing anything

1. **Hunt.** Q faces the equipment wall. Collect the knife with E and select it with 4. Press L for the depot, then N followed by 5. After the countdown, sidestep the raised arm. Allow the same infected to approach again, then counter. On a lethal hit check KILLED, the fall and the subsequent reset. The guide describes a five-second delay followed by a three-second countdown. A reset preserves spent ammunition.
2. **Contact control.** Leave with Backspace. Select N then 4. Dodge without landing a lethal blow. NO KILL with positive HP is a surviving opponent leaving the drill. Record remaining HP before interpreting an upright target as an animation defect.
3. **Loss of contact.** In Hunt, get fully behind the ambulance, move beyond close detection range and stop making noise. Look for Search followed by Quiet. Reacquire with a shot. Compare the opponent’s identity and HP before and after. Repeat crouched and crawling. Switch view with B and check camera clearance.
4. **Grenade comparison.** In matched attempts vary only cover between the burst and the infected. Compare clear exposure, partial cover and full obstruction at similar distances. Record the burst position, investigated location, HP change and available event evidence. Check sound investigation separately from damage. Do not assume hearing the blast means taking damage.
5. **Controls and counters.** T restarts. Backspace exits. J and K show statistics. Compare A, B and All. Free practice spends ammo and affects accuracy without awarding a kill. Confirm retrying or replaying an effect never adds credit.

### Follow the evidence

| Observation | Inspect first | Decision |
|---|---|---|
| Input appears to do nothing | F7, then request ID, decision and outcome | Identify a blocked action, cooldown or equipment state before touching hit detection. |
| Swing executes but HP never changes | Hit trace, range, timing, target state and reported result | Reproduce at fixed distance with a stationary target. |
| HP stays positive and Contact ends | Drill outcome and NO KILL | Check whether the UI communicated survival clearly. |
| KILLED appears while the target remains upright | Death-state transition, fall trigger, animation priority and reset timer | Reproduce in both views. Test interrupted attacks and repeated hits. |
| Search continues behind cover | Most recent sight and sound cues, distance and last known position | Repeat silently. Separate a refreshed sensory cue from a routing issue. |
| Correct target position but movement stalls | Collision geometry, path, steering and doorway width | Use one agent before testing congestion. |

F8 saves a private report. F9 opens its folder. Start with `summary.txt` and `interactions.json`. Correlate request IDs in `session.jsonl` with HP and encounter records in `drills.json`. On newer main, look for `sight` and `sound` after deliberately generating both cues. Keep exports, identifiers and local paths out of Git. Share a sanitized reproduction with the commit, controls, observed result and expected result.

## Tool index

The [Short by Soltane Yousfi](https://www.youtube.com/shorts/rIWmppww07s) names the first five projects in its description. It gives categories for five more. The spoken transcript could not be retrieved. Entries 6–10 are research candidates from related lists, and their numbering is for this document only. No tool here was installed or benchmarked for this review.

| ID | Repository | Evidence | First use in Range 01 |
|---|---|---|---|
| 01 | [Jolt Physics](https://github.com/jrouwe/JoltPhysics) | Named | Check existing engine physics before changing collision behavior |
| 02 | [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Named | Prototype one outdoor approach to the depot |
| 03 | [Effekseer](https://github.com/effekseer/Effekseer) | Named | Compare one authored impact effect with native particles |
| 04 | [Voxel Tools for Godot](https://github.com/Zylann/godot_voxel) | Named | Investigate only if editable ground becomes a mechanic |
| 05 | [Recast Navigation](https://github.com/recastnavigation/recastnavigation) | Named | Diagnose routing and future crowd movement |
| 06 | [Material Maker](https://github.com/RodZill4/material-maker) | Candidate | Author a reusable weathered surface offline |
| 07 | [ozz-animation](https://github.com/guillaumeblanc/ozz-animation) | Candidate | Investigate measured skeletal playback cost |
| 08 | [meshoptimizer](https://github.com/zeux/meshoptimizer) | Candidate | Optimize a measured geometry bottleneck offline |
| 09 | [FastNoise2](https://github.com/Auburn/FastNoise2) | Candidate | Explore reproducible outdoor variation |
| 10 | [The Forge](https://github.com/ConfettiFX/The-Forge) | Candidate | Keep as graphics architecture reading |

A coding agent can consult these projects without importing them. A standalone authoring tool can produce assets with no new game dependency. A native C++ library generally needs an integration layer, a compatible build and an export test. Choose the smallest change that addresses the observed problem.

## Ten experiments

### 01 · Jolt Physics — collision and physical response

**Question:** Does the current physics setup actually fail a gameplay case?

- Inspect the running project's 3D physics setting and engine defaults. The reviewed project file contains no explicit 3D physics override. Godot includes a [Jolt backend](https://docs.godotengine.org/en/stable/tutorials/physics/using_jolt_physics.html). Cloning upstream is unnecessary for a backend comparison.
- Reuse the same obstacle course and collision layers. Test a dropped prop, a grenade near a wall and a body settling against a curb. Record tunneling, jitter, physics time and repeatability.
- Keep damage, kill credit and round progression in gameplay code. A visual ragdoll should never determine whether a kill occurred. Retain the existing setup if a backend change introduces unstable contacts or alters valid hits.

### 02 · Terrain3D — expand beyond the depot

**Question:** Would terrain editing save time on the next approved map?

- Create a separate scene with a short road, ditch and hill. Preserve the existing depot as a fixed reference. Check the chosen add-on release against Godot 4.8, Linux and GL Compatibility before committing map data.
- Walk the road edge and hillside. Compare visual ground with collision, pathfinding, sight lines and camera clearance. Reopen the scene and test an exported build without editor caches.
- Adopt if iteration gets faster and the intended routes remain playable. For a flat fenced yard, ordinary meshes may be sufficient. Keep original heightmaps and texture sources for recovery.

### 03 · Effekseer — readable combat effects

**Question:** Can a player tell a wall impact from a confirmed hit without opening statistics?

- Build a native particle baseline for a wall impact. Compare against one effect using the [Godot 4 integration](https://github.com/effekseer/EffekseerForGodot4/releases). The editor and the game runtime are separate components.
- Check alpha blending, depth, scale, first-use stutter and visibility in both views. Repeat during rapid fire, pause, death and reset. Test the Linux export with GL Compatibility before committing to an effect library.
- Spawn feedback from a confirmed outcome. A rejected shot must produce no impact. Track active emitters through repeated resets and retain the native effect as a fallback.

### 04 · Voxel Tools — editable terrain

**Question:** Does digging or breaching change a player's route enough to justify persistent terrain edits?

- Start with one breakable fence panel using intact and broken meshes. If arbitrary holes are essential, prototype a single voxel patch away from the production map.
- Check the [installation options](https://voxel-tools.readthedocs.io/en/latest/installation/) for the selected version. Determine whether the selected build requires a custom engine or extension and which export templates it needs.
- Open a passage, cross it, lure an infected through it, reload and reset. Check collision rebuild time, navigation updates and save growth. Prefer the fence solution when the design needs only predefined openings.

### 05 · Recast Navigation — pursuit and crowds

**Question:** Is the failure in perception, route planning, local avoidance or physical movement?

- Mark the actual destination, computed route and observed movement separately. Compare existing pursuit against a small Godot [NavigationAgent3D](https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html) prototype. A navigation mesh describes walkable space. Local avoidance handles nearby agents. Neither decides when an infected hears a shot.
- Test the ambulance, service gate, Dispatch corner and an unreachable destination. Record route completion, time stuck, replans and search behavior. A closed route should not cause endless rapid replanning.
- Later, in an isolated scene, compare 1, 4 and 12 agents with the same starting layout. These are proposed stress cases. Preserve the single-opponent Hunt rules. Consider direct Recast integration only if the engine interface lacks a demonstrated capability.

### 06 · Material Maker — surface authoring

**Question:** Can one reusable material improve the depot without increasing runtime complexity?

- Author painted metal with exposed edges and grime. Export base color, normal and roughness maps. Keep the editable graph alongside the art sources. Import the exported maps into a standard Godot material.
- Compare 1K and 2K variants under identical lighting at normal playing distance. Inspect seams, normal direction, shine and target contrast. Check texture memory and download size.
- Keep the smaller version if players cannot distinguish the difference during ordinary movement. Check redistribution rights for any imported photos, brushes or third-party graphs.

### 07 · ozz-animation — character motion

**Question:** Is the issue a transition error or the cost of playing many skeletons?

- Start with the current controller. If the model is rigged, inspect [AnimationTree](https://docs.godotengine.org/en/stable/classes/class_animationtree.html), clip priorities, blend durations and root motion. Confirm a lethal hit can interrupt windup, strike and recovery without allowing a later hit.
- Test each interruption with a live opponent and a lethal counter. Check for sliding feet, a frozen upper body, duplicate damage and canceled falls. Compare the same sequence at different render frame rates.
- ozz is a C++ skeletal animation runtime. It requires compatible animation data and integration work. Consider it only after profiling demonstrates a playback bottleneck and a small comparison justifies the conversion cost.

### 08 · meshoptimizer — geometry and delivery

**Question:** Is model complexity limiting the target GPU or inflating the shipped build?

- Pick the most expensive repeated model identified by profiling. Keep the original source. Compare the existing Godot import and generated levels of detail against a separately optimized asset.
- Measure imported size, exported size, visible triangles and frame time from the same camera. Check hands, weapon sockets, skin weights, UV seams, silhouette and collision. Verify that the actual shipping importer reads the output.
- Keep a reproducible offline conversion command and pinned version if it helps. A smaller source file alone does not prove faster rendering. Investigate draw calls or transparency separately if reducing triangles has little effect.

### 09 · FastNoise2 — procedural variation

**Question:** Does the game need runtime generation, or can the team bake variation during authoring?

- First generate a field with Godot's [FastNoiseLite](https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html). Use a fixed seed and world coordinates. Mask out spawn points, drill lanes and required paths. Test adjacent tile seams.
- Save the seed, generator version and parameters. Reload the same layout and compare landmarks. Check several additional seeds for inaccessible spawns or unfair cover.
- FastNoise2 is a separate native library. Compare it only when generation time or a missing noise operation matters. Identical seeds across different generators do not guarantee identical worlds. Preserve old baked data if saves depend on it.

### 10 · The Forge — graphics architecture

**Question:** Which specific rendering requirement is beyond the current engine?

- Keep this as a reference for resource management and cross-platform rendering. Write down the missing capability and reproduce it in the smallest Godot scene possible.
- Compare a shader, importer change or isolated extension before considering separate engine work. Include Linux packaging, asset conversion, input, saves, physics and test maintenance in any migration estimate.
- If a separate research project is approved, render one representative scene and document the measured benefit. Keep engine experiments outside the playable game checkout.

## Development sequence

| Order | Proposed work | Evidence needed to move forward |
|---|---|---|
| 0 · Current handoff | Desktop retest of main | Commit ID, GPU, reproduction steps and sanitized results. Record unresolved observations. |
| 1 · Combat clarity | Address one confirmed failure in hit response, falls or feedback | A failing case, a passing fix, a negative control and a repeatable desktop demonstration |
| 2 · Pursuit | Reproduce stalls in the existing depot before testing crowds | Correct destination and stable single-opponent behavior through cover and reset |
| 3 · Visual pass | Try one Material Maker surface and one native effect separately | Matched screenshots, frame times and preserved visibility of the opponent |
| 4 · Scale | Profile repeated models and isolated agent counts | Identify whether CPU, physics, rendering or memory limits the scene |
| 5 · World expansion | Test a small outdoor scene, then procedural variation if needed | Stable traversal, navigation, save compatibility and export on the target machine |

These are planning options. The reviewed handoff lists injuries and survival as a proposed v0.8.2 direction. Obtain the project owner's milestone decision before development. If injuries are selected, start by comparing movement before and after a leg injury, preserving damage attribution across loss of contact and clearing injury state on a new round. Defer new dependencies until a test demonstrates the need.

### Compare changes fairly

1. Choose one hypothesis and a measurable success condition before editing. Record the build, OS, Godot version, renderer, GPU, resolution, frame cap and scene.
2. Capture the first run separately to expose shader compilation or asset loading. For a practical starting protocol, warm up for 20 seconds, then repeat the same 60-second route three times per variant. Alternate variants to reduce thermal bias.
3. Record median and 95th-percentile frame time in milliseconds when samples are available. A 60 FPS target allows about 16.7 ms per frame. A 30 FPS target allows about 33.3 ms. These are examples, not established project requirements. Mark unavailable metrics as unmeasured.
4. Compare identical gameplay outcomes, frame pacing, memory, loading and export size. A correct gameplay change may be worthwhile even when it offers no speedup. Report the tradeoff explicitly.
5. Test a clean Linux export, including launch, input, audio, save/load and restart. Disable the experimental path and confirm the original still works. A passing headless suite cannot verify presentation or controller feel.

### Dependency review

- Record the upstream URL, release tag, exact revision, supported Godot versions, renderer and Linux architecture. Verify the license at that revision, bundled dependencies, required notices and separate asset licenses.
- Decide whether the component is reference material, an offline tool, a Godot add-on or a shipped native dependency. Record who will rebuild binaries and how a clean installation can reproduce the result.
- Review install scripts and binary provenance before execution. Keep source assets and conversion settings. Avoid importing an entire upstream repository into the game resource directory.
- Use one isolated change per experiment. Preserve unrelated work and player data. If rejected, disable the feature, restore the prior asset or scene reference and remove only the experiment's dependencies. Re-run the original test.

## Evaluation record

Copy this block for each investigation. Leave unknown fields blank until measured.

```text
Experiment / date / owner =
Problem visible to the player =
Baseline commit / local differences =
Tool / upstream revision / license / notices =
Godot / OS / GPU / renderer / resolution =
Scene / seed / equipment / initial HP =
Expected result and acceptance threshold =
Reproduction steps =
Control case / negative case =
Baseline observations =
Candidate observations =
Median and p95 frame time / memory / build size =
Automated command / exit status / errors =
Desktop observation / clean export result =
Save and restart behavior =
Rollback steps and result =
Decision (adopt, defer, reject) / reason =
Open question / next action =
```

## Agent instructions

Use these prompts with Codex, Claude Code or a local assistant that can read the project. Give it the actual checkout and this reference. An agent with GitHub access alone cannot establish the state of another machine's working tree.

### A. Read-only review

> Follow turnover/START.md for zombieSurvival. Read the active handoff and repository instructions. Identify the branch, commit, working-tree changes, build label, renderer and current test status. Compare the current checkout with the published release. Trace the existing implementation of the requested feature to specific files and functions. Explain the smallest reproducible failure and which evidence is missing. Make no edits, installations, commits or pushes.

### B. Evaluate a tool

> Evaluate [tool] for [specific problem] in Range 01. Check the existing code, Godot's built-in options and the upstream documentation. Identify compatibility with the installed engine, GL Compatibility and Linux export. Compare implementation cost, ongoing dependencies, license obligations and rollback. Propose one isolated experiment with baseline measurements, a failure case and a stop condition. Label unverified assumptions. Return a recommendation before implementation.

### C. Implement an approved experiment

> Implement only [approved experiment] within the agreed project scope. Preserve the existing playable route, saves, controls and prior release identifiers. Follow the interaction diagnostics guide. Trace input intent, execution decisions and actual outcomes separately. Test rejected actions, interrupted actions, repeated rounds and rollback. Report the diff, commands, exit status, measured results and remaining desktop checks. Keep personal reports private. Follow the current turnover and publishing instructions for any separately authorized handoff or release.

## Sources

- **Original context** — [YouTube Short](https://www.youtube.com/shorts/rIWmppww07s) and [standard watch page](https://www.youtube.com/watch?v=rIWmppww07s). The five named projects come from the expanded description. This guide paraphrases the available material.
- **Candidate identification** — [Related ten-project list](https://nnets.ru/news/10-github-repozitoriev-dlja-igr-pochti-aaa-urovnja-s-claude-code-i-codex) and [alternative list](https://djeonail.com/blog/10-repo-game-aaa-claude-code). The latter names FastNoiseLite and bgfx for the final two categories. That disagreement is why the candidate names remain provisional.
- **Game behavior** — [Hunt guide](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1c.md), [Pursuit guide](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/builds/v0.8.1b.md) and [desktop playtest workflow](https://github.com/Juniorduc44/zombieSurvival/blob/turnover/turnover/PLAYTEST.md).
- **Project rules** — [Contributor instructions](https://github.com/Juniorduc44/zombieSurvival/blob/main/AGENTS.md), [interaction diagnostics](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/interaction-diagnostics.md) and [publishing](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/publishing.md).
- **Technical references** — The tool index links to the upstream repositories. Godot documentation links follow the stable edition. Select the edition matching the installed engine before relying on version-specific details.
