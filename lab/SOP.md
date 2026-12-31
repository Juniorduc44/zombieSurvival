# Range 01 · Experimental Branch — SOP (Standard Operating Procedure)

**Purpose:** Self-sufficient, persistent work loop for the experimental branch. Follow this for every session. Update this file dynamically as you learn what works.

---

## The Loop: PLAN → WORK → IMPROVE → CONTINUE

### Phase 0 — Plan (start of every session)
1. **Read `start.md`** — entry point, compatibility checklist, BlendKit inventory.
2. **Read `GOLDEN_RULES.md`** — rules G1–G9 bind all work.
3. **Check `start.md` section 06** — next actions from last session. Pick the first unchecked item.
4. **Verify tool status** — Blender 5.3.1 headless, Godot 4.8 headless, BlendKit download path. Confirm before touching assets.
5. **Define the session goal** — one concrete deliverable (e.g., "Phase 1 room walls modeled and colored"). Write it down.
6. **Set a checkpoint plan** — when to commit/push (at verified completion, or before any long/blocking job).

### Phase 1 — Work
7. **Create in `/home/coder/aidata/`** — all downloads, models, textures, scratch files. Never use `~/Downloads`.
8. **Model in Blender 5.3.1** — headless if possible, GUI if available. Apply BlendKit colors from section 03 of `start.md`. Target: high-poly, graphically pleasing.
9. **Export to Godot** — `.glb`/`.gltf` from Blender, place under `res://game/` scenes or `lab/` for experiments.
10. **Test in Godot 4.8** — `bash play.sh --test` with `GODOT_BIN` for headless; graphical launch on desktop.
11. **Log outcomes** — record what worked, what failed, download paths, material UUIDs used, export settings.

### Phase 2 — Improve
12. **Compare against goal** — did the session deliverable meet the quality bar? High detail? Quality colors? Graphically pleasing?
13. **Fix what failed** — re-export, re-place, re-test. Negative-path tests: missing textures, wrong scale, collision issues.
14. **Update `start.md` section 06** — cross off done, add next actions.
15. **Commit and push `experimental`** — at every verified checkpoint. Include attribution line.

### Phase 3 — Continue
16. **Recite `GOLDEN_RULES.md`** — G1–G9 at session end. Confirm no rule was broken.
17. **Prepare next session** — write the next concrete goal in `start.md` section 06.
18. **Stop only on user request or hard blocker** — if blocked, document the blocker precisely and what unblocks it.

---

## Phase acceptance

Track progress in [start.md section 06](../start.md#06--next-actions). For each phase, verify dimensions, placement and collisions in addition to named nodes. Compare an ordinary player camera with isolated previews, using a fresh extraction and disposable profile. Record the source revision and test failures separately from results on temporary fixes. See [the v0.8.1f review](REVIEW.md).

## Tool Checkpoints (verify before use, record in `start.md` section 02)

| Tool | Path | Headless? | License | Verified |
|------|------|-----------|---------|----------|
| Blender 5.3.1 | `/home/coder/aidata/blender/blender-5.3.1-linux-x64/blender` | Yes (`bpy OK`) | Free + open source | Yes |
| Godot 4.8 | `/home/coder/aidata/tools/godot/Godot_v4.8-stable_linux.x86_64` | Yes (see [current results](STATUS.md)) | Free + open source | Yes |
| BlendKit | https://www.blendkit.com/ | Add-on and offline bake | Check each asset license | Black Plastic verified |

---

Use `bash lab/check_tools.sh` for the local probes. The project builds with Godot alone. [Authoring instructions](build/SOURCES.md) cover Blender, the Python geometry tools and the local asset inputs. Run [the clean extraction and camera checks](STATUS.md) for each new playable revision.

## When Stuck
- Document the blocker precisely (what, where, error, attempted fixes).
- Check `start.md` section 03 for BlendKit download URL patterns and CLI limitations.
- If BlendKit download is blocked, use free alternatives on BlendKit or create procedural materials in Blender.
- Commit what works, note what's blocked, move to the next doable item.

---

*This SOP is dynamic — update it whenever you learn something that changes how you work.*