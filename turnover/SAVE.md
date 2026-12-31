# Checkpoint and hand back · v2.0

> Pause at a safe boundary. Update CURRENT.md in place. Preserve active instructions and pending decisions, remove resolved clutter and let Git retain older revisions. Do not spend the last available budget polishing prose.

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

1. Increment the turnover number once per new handoff. Keep CURRENT concise. State the last playable tag separately from any draft. Include relevant prompts, decisions and links. Keep only current work. If a branch changes, update START and the check script together.
2. Run `bash turnover/check.sh`, `git diff --check` and review staged paths. Never stage raw logs, secrets, local paths, user saves or unrelated changes. Checkpoint docs need no release bump.
3. When authorized, commit the intended changes, sync without discarding other work, push and compare remote and local revisions. Record branch and commit in the handback message. If local only, say so. Do not claim a different PC has synced.
4. Give the operator a short summary of completed work, pending tests and the next instruction. For a model change the entire restart prompt is “Follow turnover/START.md.”

If interrupted before saving, use the recovery commands in [START](START.md). No background timer is assumed.
