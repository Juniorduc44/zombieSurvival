# Checkpoint and hand back · v2.1

> Pause at a safe boundary. Edit turnover/CURRENT.md only in the separate turnover worktree. Run handoff Git commands there. Preserve active instructions and pending decisions, remove resolved clutter and let Git retain older revisions. Do not spend the last available budget polishing prose.

If the worktree is unavailable, give the operator the handoff text and label it unsynced. Never force push. If another writer advanced the branch, reconcile the two handoffs first.

## Emergency path

If time is short, immediately add or refresh this section in CURRENT.md. Replace all placeholders. Save locally before doing more work.

```md
## Resume point
- Turnover number, branch, baseline and active writer or unassigned
- Last confirmed success and evidence
- Unfinished paths, running jobs and unverified results
- Next exact command or action, expected result and stop condition
- Pending approval or blocker
```

## Normal path

1. Keep the same package number across game builds, sessions, credit interruptions and assistant switches. Increment only when the operator formally transfers responsibility. One transfer covers the entire project. Keep CURRENT concise. State the last playable tag separately from any draft. Include relevant prompts, decisions and links. Keep only current work. If a branch changes, update START and the check script together.
2. From the game root run the check script as described in START. In the turnover worktree run `git diff --check` and review staged paths. Never stage raw logs, secrets, local paths, user saves or unrelated changes. Checkpoint docs need no release bump.
3. When authorized, commit the intended changes, sync without discarding other work, push with `git push origin HEAD:refs/heads/turnover` and compare remote and local revisions. Record branch and commit in the handback message. If local only, say so. Do not claim a different PC has synced.
4. Give the operator a short summary of completed work, pending tests and the next instruction. For a model change the entire restart prompt is “Follow turnover/START.md.”

If interrupted before saving, use the recovery commands in [START](START.md). No background timer is assumed.
