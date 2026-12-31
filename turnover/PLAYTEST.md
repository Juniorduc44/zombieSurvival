# Desktop playtest · v2.0

> Prepare the player to test the current build. Run automated checks when available. Distinguish automated evidence from direct player observations. Preserve their profile.

1. Read the version guide linked from CURRENT. The current controller is Hunt. Use `bash play.sh --test` for isolated full regression checks, or `godot --headless --script tests/hunt.gd` for a focused check. Check exit status and errors. On failure go to [DIAGNOSE](DIAGNOSE.md).
2. For a requested interactive run on a graphical host use `bash play.sh`. Otherwise provide the player that command. In Godot import project.godot and press F5. A headless pass cannot confirm sound or animation.
3. Follow CURRENT's desktop sequence. If missing equipment, Q faces the equipment wall and E collects. In the depot E at the crate restores reserves and R reloads. T restarts and Backspace leaves.
4. With a new report go to [DIAGNOSE](DIAGNOSE.md). Without one, state exactly which desktop results are pending and stop. Do not fabricate a pass or begin a new milestone.

**Exit** — Record any new evidence in [SAVE](SAVE.md). Skip a redundant update if nothing changed.
