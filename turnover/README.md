# Turnover workflow · v1.0

Use the repository as shared memory across local Codex, other assistants and contributors. Git transfers committed changes. Unsaved chats, model settings and private reports stay local.

## Opening a session

Read AGENTS.md and [CURRENT.md](CURRENT.md). Run `git status -sb`, `git log -1 --oneline` and `git fetch origin`. Compare your branch with origin/main. If on clean main and only behind, use `git pull --ff-only`. If offline, report the local revision and mark remote status unknown. Never discard, stash or overwrite someone else's changes to synchronize. Read the refreshed handoff and any relevant nested instructions.

## Choose the smallest useful scope

| Work | Start with | Suggested effort |
|---|---|---|
| Status, docs, link checks, report summaries | CURRENT.md and the specific guide or report | Lower-cost model |
| Isolated reproduction, one small fix, targeted tests | tests/play.gd and the relevant script | Light |
| AI, collision, timing, cross-system debugging | game/awareness.gd, yard_path.gd, drill.gd, infected.gd in game/ | Higher reasoning |
| Migration, scoring integrity, release risks | core/store.gd, core/contact.gd, core/recorder.gd and focused tests | High |
| Controls and UI | game/range.gd and game/hud.gd | Scale to change |

These are recommendations. The operator selects the model. Escalate with a failing test, expected outcome and files inspected. Avoid loading the whole history or all saved events. Use one writer per task. Concurrent writers should use separate branches and worktrees and reconcile before updating CURRENT.md.

## Closing a session

For gameplay changes use the [diagnostic standard](../docs/interaction-diagnostics.md). Run focused tests such as `godot --headless --script tests/hunt.gd` from the project root. Run `bash play.sh --test` before a playable release. Follow the [publishing standard](../docs/publishing.md). Keep named ZIPs, version guides, collapsed history and gallery current. Documentation-only changes need no game version bump.

For each meaningful handoff increment the turnover number and edit CURRENT.md in place. Git history preserves old entries. Keep it short. Include the items below.

- Baseline tag or commit, branch, task owner and current status.
- Changes, affected paths, evidence, tests run and checks still pending.
- Decisions, unresolved questions, blockers and approval boundaries.
- One concrete next action and its success condition.

Review `git diff --check` and staged paths. Keep logs, private paths, player identifiers, saves and credentials out of Git. Commit only intended changes. If publishing is authorized, push and verify the remote revision. Otherwise report local-only status and branch. Never claim another device has synced automatically.
