# Range 01 · v0.8.1 verification

Run `bash play.sh --test` from the extracted folder. Tests use isolated local profiles. Counts are passing checks across a full run, including repeated regression checks.

| Build | Full suite | Fresh ZIP retest | Focus |
|---|---:|---:|---|
| [Watch](builds/v0.8.1a.md) | 579 | 18 | Vision, hearing, cover and alert attribution |
| [Pursuit](builds/v0.8.1b.md) | 586 | 6 | Vehicle and garage routes, injury slowdown and searching |
| [Hunt](builds/v0.8.1c.md) | 611 | 12 | Sidestep, counterattack, kill, death, restart and export |

The Hunt controller reached its first successful contact at physics tick 440 in each live-loop test at 30, 60 and 120 fixed frames per second with 60 Hz physics. These are headless simulation results. They do not measure graphics performance.

## Reproduce the close-range case

In the original Contact drill, dodge during windup and step outside reach. Confirm the live opponent disappears after completion and the result distinguishes survival from a defeat. Practice swings must still work. In Hunt, perform the same dodge. Keep the opponent in view and confirm that it can close the gap again. Use the knife, check for the fall and compare J against the F8 report.

## Remaining desktop checks

Check HUD legibility, attack sound timing and camera clipping while circling the ambulance. Try different angles at the service gate. The navigation tests exercise representative approaches and do not cover every corner. Earlier menu and movement interactions still have partial request tracing. Keep exported reports private.
