# Turnover entry · v1.0

**Assistant instruction** — Load the [live START file](https://github.com/Juniorduc44/zombieSurvival/blob/turnover/turnover/START.md) from the turnover branch and execute its workflow. Keep this game checkout on its current branch. Only this pointer belongs on main.

From the game repository root run:

```bash
git fetch origin refs/heads/turnover:refs/remotes/origin/turnover
git show origin/turnover:turnover/START.md
git worktree list
```

Reuse the existing turnover worktree if present. Otherwise, if the sibling path is unused, create a separate checkout once:

```bash
git worktree add --detach ../zombieSurvival-turnover origin/turnover
```

Compare its HEAD with origin/turnover. If behind and clean, fast-forward it with `git -C ../zombieSurvival-turnover merge --ff-only origin/turnover`. Preserve local edits and reconcile divergent work before updating. Adjust paths for an existing checkout. Run the live preflight from the game root.

If read-only, use `git show origin/turnover:turnover/CURRENT.md` and fetch only the routed file the same way. With GitHub access alone use the linked branch. If offline, flag cached status as unverified. Never mistake an inaccessible handoff for approval to start a new milestone.
