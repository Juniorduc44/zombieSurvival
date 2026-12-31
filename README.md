# Zombie Survival · Experimental house

**v0.8.1f loads the house inside the shooting range.** At spawn, a partition cuts through the player and blocks the view. The house and yard have no collision shapes, so the old range still determines where you can walk.

| Experimental · v0.8.1f | Main · v0.8.1c |
| --- | --- |
| [![The player and firing booth are mostly hidden by a partition at spawn](lab/review/spawn.png)](lab/review/spawn.png) | [![The original spawn has a clear view of all three shooting lanes](lab/review/baseline.png)](lab/review/baseline.png) |

| After turning and walking 5.1 m | Outside the same scene · inspection camera |
| --- | --- |
| [![A rifle prompt appears through the wall beside the supply bench](lab/review/equipment.png)](lab/review/equipment.png) | [![The shooting range encloses the house, with props sticking through the building](lab/review/exterior.png)](lab/review/exterior.png) |

## What FCC Claude built

The release ZIP includes three Blender exports and their Godot import data. All **30 asset checks passed** on a fresh extract. The full suite stopped on save migration. These inspection views show each model separately under preview lighting. Click any image for the full capture.

| 01 · Bedroom | 02 · House | 03 · Yard |
| --- | --- | --- |
| [![Separated bedding above a mattress beside a lamp](lab/review/room.png)](lab/review/room.png) | [![Disconnected walls and furniture outside the house](lab/review/house.png)](lab/review/house.png) | [![Separated lawn tiles, 17 trees and a driveway ending short of the street](lab/review/yard.png)](lab/review/yard.png) |
| 25 meshes. Bedding floats above the mattress. | 51 meshes. Kitchen and bathroom fixtures sit outside the walls. | 187 meshes. Grass tiles have 5 m gaps. The driveway stops 9.5 m short of the street. |

## Try it with a separate save

**v0.8.1f uses the v0.8.1c save filename.** On Linux, run this from a fresh [v0.8.1f extract](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1f/Range01_Godot_v0.8.1f.zip) with Godot 4.8 Standard available. The temporary profile keeps the experiment away from your regular saves.

```bash
XDG_DATA_HOME="$(mktemp -d)" bash play.sh
```

Press **Q** to turn toward the equipment, **W** to walk, **P** to capture a screenshot and **F10** to exit.

[Read the test results and repair priorities](lab/REVIEW.md) · [See the experiment plan and material list](start.md)
