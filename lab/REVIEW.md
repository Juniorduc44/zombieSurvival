# FCC Claude review · Experimental v0.8.1f

**Verdict — partial delivery.** The room, house and yard load in Godot. The requested experience of starting in a furnished house and walking out to the street still fails. [See the screenshots](REVIEW-IMAGES.md).

## What worked

- The [published ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/tag/v0.8.1f) matches the tested archive by SHA-256. The three GLBs, their import sidecars and cached scenes are present. A clean source checkout also imported successfully through `play.sh`.
- The room has a bed, lamp and nightstand. The house adds named kitchen and bathroom fixtures. The yard adds 100 grass patches, 17 two-part trees, a driveway and a street.
- The 50-check range test passed. The separate room, house and environment scripts passed 5, 15 and 10 checks on both source and ZIP. The phase 3 count is 10, despite an earlier checklist reporting 12. Direct runs of Watch, Pursuit and Hunt also passed at 60 FPS.

## Where the tests missed the goal

| Finding | Evidence |
| --- | --- |
| The game still starts in the range | [The scene setup](../game/range.gd#L155) hides one floor mesh and adds the yard to the calibration scene. The existing walls, ceiling, booths, spawn and equipment remain. The player starts at the house partition. Walking toward the equipment brings up a rifle prompt through the wall. |
| The yard cannot be explored normally | A Godot scene inspection counted 146 collision shapes under calibration and zero under the imported environment. A scripted walk stopped at the old rear wall near Z = 6.17 m. Downward physics rays at X/Z = (35, 30) and (0, −40) found no ground. |
| The house does not fit together | The 6 × 6 m floor spans only half the outer wall width. The fridge is at X = 8.3 m beyond the right wall at 6.1 m. The toilet is at Z = −8.2 m beyond the front wall at −6.1 m. Room parents and their children both carry placement offsets. In the bedroom model the sheets start about 20 cm above the mattress. |
| The outdoor layout is discontinuous | The 10 × 10 grid uses 5 m squares on 10 m centers. They cover 2,500 m² of the requested 10,000 m². The driveway spans Z = −39 to −17 m. The near edge of the street is at −48.5 m. Both ends of the driveway need connections. |
| Material quality remains unverified | The [collection inventory](../start.md) lists 24 materials. All three GLBs contain color and surface parameters with zero texture images. The handoff reports procedural substitutes. No verified BlenderKit import was found. The phase 3 test counts 187 meshes with assigned materials, while the file defines 22 distinct materials. |

The [phase tests](../tests/phase3_environment_test.gd) mainly count nodes and check names. A node named `Driveway` can pass even when its ends touch neither destination. The [range test](../tests/range.gd) checks that the environment exists. Neither check establishes that a player can get outside.

## Release status

At review time GitHub listed v0.8.1f as the latest release with the prerelease flag off. Its title says experimental. That exposes the shared-save issue to anyone using the default release download. Confirm the intended release channel before distributing it further. This review left all tags and published files intact.

## Save regression

The full `bash play.sh --test` run stopped at [anatomy.gd](../tests/anatomy.gd#L25) on both experimental copies. The legacy save assertion failed first, followed by a dictionary error. Running the remaining scripts separately also exposed failures in journal, controls, movement, depot and recovery.

[Store.open_revision](../core/store.gd#L329) ends its version list at `081c`. Looking up `081f` returns −1, which selects the last filename and skips the migration loop. An isolated fresh launch created `range_081c.bin`. This can put regular saves at risk.

| Control | Result |
| --- | --- |
| Main at `b204f03` | 701 checks passed. |
| Experimental before integration at `6fc664e` | Same anatomy failure on v0.8.1e. The regression predates the final scene work. |
| Temporary copy with `081e` and `081f` registered | All 33 anatomy checks passed. Nine recovery assertions still expected the hard-coded `081c` filename. |
| Temporary copy with the recovery destination and fixture updated to `081f` | All 733 checks passed. This result applies only to the diagnostic copy. |

## How the screenshots were checked

Godot 4.8 Standard on Linux ran the test suite headlessly with disposable profiles. A local Xvfb virtual display with Mesa llvmpipe rendered the Compatibility scene. The source at `c6d0e31` and ZIP pinned to `8c60fe7` produced identical fifth-frame PNGs at 60 FPS. A second fresh extract ran through `bash play.sh` with keyboard input. The experimental gameplay pictures came from **P** during that run. The main comparison uses Godot’s frame capture. The exterior uses a separate camera in the running scene. The three asset views use isolated GLBs with preview lights. No GPU benchmark or audio assessment was performed.

Archive SHA-256 `f213942d1f03d9f6b4d9ce751cdd48cf41abc78543d678a8ba8f828d0a01af26`.

## Next acceptance checks

1. Isolate experimental saves, reject unknown versions safely and verify that a seeded v0.8.1c profile remains byte-for-byte unchanged.
2. Give the house its own scene, spawn and collision geometry. Keep the calibration range separately accessible. Verify unobstructed first- and third-person views and blocked interactions through walls.
3. Correct room transforms and scale. Walk from the bed through both doorways to the yard, along the driveway and onto the street. Test continuous ground support, wall blocking and return travel.
4. Verify one collection material end to end before claiming the palette is integrated. Recheck a clean package with both physics tests and player screenshots. [The packager](../tools/releases.py) currently takes cached imports from the working directory even when packaging another pinned revision. Build caches per revision before publishing again.
