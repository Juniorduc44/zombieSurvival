# Zombie Survival · Alder House

[![Alder House, a cedar porch and a gravel drive at the edge of the fir forest](docs/images/yard81i.jpg)](docs/images/yard81i.jpg)

**Experimental v0.8.1i** opens beside the bed. Turn right past the dresser, walk through the kitchen doorway and turn right again toward the porch. Follow the gravel drive to the mailbox and street, or circle behind the house into the fir forest. The playable site measures **100 × 100 metres**.

## Try the sidearm

Press **E** at the bedroom door ammo box and again at the right nightstand. Press **1** if already carrying the pistol. Hold **right mouse** to aim, click **left mouse** once per shot and press **R** to reload. Check **F2** for the active GPU.

| Iron sights | Empty reload |
| --- | --- |
| ![Aiming at the driveway](docs/images/sights81i.jpg) | ![Avigora slide open during reload](docs/images/alder81i.jpg) |

[![Infected in the yard, staged for inspection](docs/images/infected81i.jpg)](docs/alder-assets.md)

[Playtest guide](docs/builds/v0.8.1i.md) · [Previous v0.8.1h](docs/builds/v0.8.1h.md) · [Ten-frame gallery](docs/gallery.md) · [Current checks](lab/STATUS.md) · [Tool results](lab/plans/tool-results.md)

## Desktop frame-rate test

From the current experimental checkout, run `bash play.sh --uncapped` to disable Godot V-Sync and the engine frame limit for one session. The original v0.8.1i release ZIP predates this launcher option. F2 shows the renderer. Compare the same view with a normal launch, then check movement and firing separately. Driver limits may still apply and tearing is possible. [Desktop results](lab/STATUS.md)

## Play with Godot 4.8 Standard

[Download Range01_Godot_v0.8.1i.zip](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1i/Range01_Godot_v0.8.1i.zip), extract it and run `bash play.sh` on Linux. This is an unofficial experimental release, in the same sequence as v0.8.1f. The archive includes the import cache. You can also open `project.godot` in Godot 4.8. [Playtest card](docs/builds/v0.8.1i.md). The branch source remains at [experimental.zip](https://github.com/Juniorduc44/zombieSurvival/archive/refs/heads/experimental.zip). Blender and an asset account are optional authoring tools.

| Explore | Command |
| --- | --- |
| Bedroom with the exit closed | `bash play.sh --phase=1` |
| Furnished house up to the front door | `bash play.sh --phase=2` |
| House, yard, forest and road | `bash play.sh` |

Use **WASD** to walk, the **mouse** to look, **X** to change camera and **P** for a screenshot. **F6** switches between the house and the range. From the range, **L** enters the depot for combat drills. Return with **L** before using **F6**. Up to 20 infected spawn on the land. Hunt stays in the depot.

| Bedroom · earlier interior preview | Kitchen · radio on the island |
| --- | --- |
| [![Bedroom with fir trees through the window](lab/alder/bedroom.png)](lab/alder/bedroom.png) | [![Kitchen, stools and sink facing the woods](lab/alder/kitchen.jpg)](lab/alder/kitchen.jpg) |
| **Bathroom** | **Lounge and front door** |
| [![Bath and vanity](lab/alder/bath.jpg)](lab/alder/bath.jpg) | [![Lounge looking out onto the porch](lab/alder/lounge.jpg)](lab/alder/lounge.jpg) |
| **Backyard forest** | **Street** |
| [![Firs and ferns behind the house](lab/alder/pines.jpg)](lab/alder/pines.jpg) | [![Road, mailbox and power lines](lab/alder/street.jpg)](lab/alder/street.jpg) |

[![Elevated inspection view of the clearing, driveway and forest](lab/alder/lookout.jpg)](lab/alder/lookout.jpg)

## Verification

Godot rendered these views on a virtual display using Mesa software rendering. The pistol and bedroom captures use the player camera. The other views use a positioned camera in the running game. **1,018 checks passed** across 46 runs from the extracted v0.8.1i ZIP. Run `bash play.sh --test` to repeat the headless suite. Desktop GPU performance and audible sound still need a hardware test.

[Build notes and tests](lab/STATUS.md) · [Asset credits](lab/build/SOURCES.md) · [FCC Claude v0.8.1f review](lab/REVIEW.md) · [Developer start](start.md)
