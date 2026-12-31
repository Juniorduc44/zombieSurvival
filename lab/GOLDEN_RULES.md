# Range 01 · Experimental Branch — Golden Rules

These rules bind every session on the `experimental` branch. They appear at the **start** and **end** of every work loop (see SOP below). If a rule conflicts with a task, the rule wins — revise the task, not the rule.

## G1 · Isolation first
The `experimental` branch is a sandbox. Never merge into `main` without explicit approval. `lab/` is isolated from Godot resource imports (`lab/.gdignore`). All raw downloads live in `/home/coder/aidata/` — never commit them to Git.

## G2 · Tool assessment before use
Before touching any tool or asset, verify it on the local system:
- (a) It launches headlessly
- (b) Its license is acceptable for the project
- (c) It works offline or with available network
Record results in `start.md` section 02 before proceeding.

## G3 · Persistence lives in `/home/coder/aidata/`
This is a Docker instance with no root and no `~/Downloads` persistence. All tooling, downloads, and experimental assets live under `/home/coder/aidata/`. Never rely on `~/Downloads` or `/tmp` for anything that must survive.

## G4 · Colors come from BlendKit "Accessory Colors"
The 24 catalogued materials (weapons, items, flooring, environment, characters) are the project's color palette. Apply them to meshes in Blender, export to Godot as `.glb`/`.gltf`, use in `res://game/`. Keep raw downloads under `/home/coder/aidata/downloads/blender-assets/colors/`.

## G5 · Build detail in phases
- Phase 1: Single high-detail room with quality colors and items
- Phase 2: House — one bedroom + kitchen + bathroom (Phase 1 room is the bedroom)
- Phase 3: Environment — house on a 100×100 grassy grid, forest in backyard, driveway to off-map street
Never start the next phase until the current one is complete and tested.

## G6 · Quality over speed, then iterate
Aim for high-poly, graphically pleasing detail. If a full phase cannot be completed, ship a smaller complete piece rather than nothing. Then improve on the next loop.

## G7 · Diagnostics before credit
For any gameplay/interface/input change, follow `docs/interaction-diagnostics.md`: capture intent before guards, record execution decisions, reconcile actual outcomes. Include negative-path tests. Keep diagnostic counts separate from competitive credit.

## G8 · Publishing discipline
Follow `docs/publishing.md` for releases: tags, named ZIPs, builds.json records, no personal playtest data in Git. Preserve previous build IDs.

## G9 · One session = one checkpoint
Start each session by reading `start.md` and `GOLDEN_RULES.md`. End each session by updating `start.md` section 06 (next actions) with what was done and what's next. Commit and push the branch at every verified checkpoint.

---

*Read at session start. Recite at session end. If in doubt, G1–G3 decide.*