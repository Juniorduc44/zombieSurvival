# Bay 03 · v0.8.0b · moving mannequin

This includes the walkthrough, old weapon tests and both camera modes. The mannequin does no damage. Launch with bash play.sh in the extracted directory or open project.godot and run F5. Close previous builds first. The 080b profile forks once from the newest existing branch through 080a.

## Two-minute trial

1. Take a weapon and ammunition in the range. L takes you to the depot. E at the panel on your left or N anywhere in the yard opens the selector. Choose 1. There is a three-second countdown. The trainer crosses in both directions. Turn your view left to find it at the start. O shows region volumes. U toggles guide dots.
2. N then 2 sets up a shot from the middle mark. The trainer passes behind the ambulance and through the service gate. Fire once when it is hidden and again when clear. The obstruction consumes ammunition. Only the clear shot should register a hit. The last confirmed contact point is marked in orange with O enabled.
3. N then 3 starts a 45 m approach. Try X first person, third person and B orbit. Right mouse steers in orbit. Shoot at the hands and feet. Check the highlighted volume as the target walks. F4 shows direct region history. The target uses its own left and right.
4. N then 4 stages a close pass. Step in front to stop the trainer. T repeats your selected run. Backspace returns to the bay, including from Esc pause. L switches rooms. Existing ammunition and travel persist through resets. New runs start standing at a marked point.
5. In J press B to cycle A, B and All. Y filters all activity, range, mannequin and depot free practice. K keeps the original movement categories. F8 exports drills.json with session events, routes, tick rate and the most recent startup probe. F9 opens the directory. P takes a separate screenshot. F10 saves and exits.

## For developers

game/body.gd maps query-only boxes to the same visual joints on both rigs. A scaled pose changes the shape dimensions. Actor capsules handle movement. Layer values are 1 world, 2 fixed, 4 player movement, 8 trainer movement, 16 player regions and 32 trainer regions. Direct shots query world and target regions together. Grenades use a separate area contact and cannot credit a limb. The six stationary mannequin records remain separate.

game/drill.gd owns placement, interval, distances, poses and lifecycle. The trainer is a moving calibration target with unlimited health. Scoring is a local preview. Backspace or switching space records an abort. Exit during a run marks it incomplete. An unmatched start in a recovered profile opens the bay. Camera toggles and movement keep their original controls.

Run bash play.sh --test for tests including real Godot physics queries. The 30, 60 and 120 Hz schedules feed fixed ticks in a headless harness. They measure simulation timing only. Visual fit, audio, actual GPU frame rate and comfort require an interactive check.
