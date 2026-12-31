# START · Range 01 turnover v2.0

**Operator instruction** — Tell the assistant “Follow turnover/START.md.”

## 01 · Execute this prompt

> Take over the standalone Zombie Survival Godot project. Follow the user's current request and applicable repository instructions. Run the read-only checks below. Read [CURRENT.md](CURRENT.md), choose the first matching branch in 02, then execute the prompt in that file. Use the current assignment when the user gave no other task. Continue through its success check. Never infer approval for a new milestone from a request to resume. Report the version, evidence, next action and any blocker in plain language.

From the repository root run `bash turnover/check.sh`. It prints local facts and checks routing files. It does not sync, run the game or change files. With no shell, read [CURRENT.md](CURRENT.md), compare [version](../core/version.gd) and the last [release record](../builds.json) when accessible. Explicitly label what you cannot verify. Respect [AGENTS.md](../AGENTS.md) and applicable directory instructions.

## 02 · First YES wins

| Check | Yes | No |
|---|---|---|
| 1. Stopping, changing models, low budget or interrupted? | [Save progress](SAVE.md) | 2 |
| 2. Missing files, uncertain checkout, wrong version, conflicting edits or first local setup? | [Establish baseline](SETUP.md) | 3 |
| 3. New player report, bug or failed test? | [Diagnose](DIAGNOSE.md) | 4 |
| 4. Explicit task to change code, documentation, assets or publish? | [Make the change](CHANGE.md) | 5 |
| 5. Playtest pending or requested? | [Run playtest](PLAYTEST.md) | 6 |
| 6. Status or design only? | Summarize CURRENT and answer the question. | Report the exact missing assignment. |

After a repair, resume at 02. Skip completed checks within the same session unless the checkout changed. A missing dependency or missing player report is a stopping point once independent checks are done. Never loop on the same failed step.

## 03 · Do not wait for a warning

Use [SAVE.md](SAVE.md) before a long job, after a verified checkpoint, on a new blocker and before switching assistants. If a usage meter is available, reserve the final 10% or 15 minutes for handoff, whichever comes first. If no meter is available, checkpoint by completed work. Never claim to monitor a quota you cannot see. A hard cutoff can happen without warning.

For a sudden restart read CURRENT and compare `git status -sb`, `git diff --stat`, `git diff --cached --stat` and `git log -3 --oneline`. Treat unexplained edits as someone else's work. Verify the last completed step before repeating commands or publishing. For lost handoff text use `git log --oneline -- turnover/CURRENT.md` and `git show REV:turnover/CURRENT.md` with the selected revision.

Use a lower-cost model for routine checks, summaries and docs. Use light reasoning for focused reproductions and small fixes. Escalate cross-system failures, physics, migrations and architecture with a failing test and evidence. The operator selects the model. Git carries saved project state across devices. It cannot transfer unsaved conversations.
