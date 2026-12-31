# Setup · v2.0

> Establish a safe working baseline. Preserve other contributors' work. Use read-only checks first and report exactly what is available.

1. In a full clone check `git status -sb`, `git log -1 --oneline`, then `git fetch origin`. Compare `git rev-list --left-right --count HEAD...origin/main`. Left is local-only commits, right is remote-only.
2. Clean main with only remote commits and an assignment to sync? Run `git pull --ff-only origin main` and reread START and CURRENT. Diverged, dirty or on another branch? Inspect diffs, preserve work and avoid a forced sync. Continue unrelated checks. If disconnected, report remote status unknown.
3. Missing .git? A release ZIP can play locally. For development use a separate clone of [the repository](https://github.com/Juniorduc44/zombieSurvival). Never initialize a release ZIP over an existing checkout.
4. For gameplay check `godot --version`, or check the executable selected by play.sh. Use Godot 4.8 Standard. A custom binary works via GODOT_BIN. If a container lacks a display, run headless checks there and leave visual tests for the host. Avoid changes to drivers or other containers.
5. Compare core/version.gd, latest builds.json entry, active branch and CURRENT. A documented in-progress build may be ahead of the release manifest. Do not silently replace it.

**Exit** — Report branch, revision, engine availability and discrepancies. Continue at [START 02](START.md) once verified. For blockers use [SAVE](SAVE.md).
