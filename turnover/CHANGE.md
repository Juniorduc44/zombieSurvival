# Change and verify · v2.0

> Implement only the requested change. Define an observable pass condition. Check ownership before editing, test the smallest affected path, then verify regressions. Keep the next milestone gated on explicit approval.

| Task | Open first | Verify |
|---|---|---|
| Detection, search or path | game/awareness.gd and game/yard_path.gd | tests/watch.gd and tests/pursuit.gd |
| Attack, death, reset | game/drill.gd and game/infected.gd | tests/contact.gd and tests/hunt.gd |
| Input, HUD or ammunition | game/range.gd, game/hud.gd and game/handling.gd | tests/resupply.gd and tests/controls.gd |
| Save, stats or export | core/store.gd, core/contact.gd, core/stats.gd and core/recorder.gd | tests/recovery.gd and related report assertions |
| Docs and gallery | README.md and docs/gallery.md | Check relative links and download names. Rebuild changed slides with bash tools/gallery.sh |
| Release | [Publishing](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/publishing.md) and builds.json | Verify pinned source, tag, workflow and named ZIP |

For game changes read [Interaction diagnostics](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/interaction-diagnostics.md). Run `godot --headless --script tests/hunt.gd` with the appropriate test path. Include rejection and retry cases. Run `bash play.sh --test` before release. Keep one writer per task. Use separate branches and worktrees for concurrent work. Reconcile CURRENT before merging.

**Exit** — Failed check goes to [DIAGNOSE](DIAGNOSE.md). Passing work goes to [SAVE](SAVE.md). Publishing requires an authorized release task. Preserve old version IDs and use an increment for each new game build.
