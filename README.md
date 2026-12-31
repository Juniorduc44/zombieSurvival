# Zombie Survival · Alder House

[![Alder House, a cedar porch and a gravel drive at the edge of the fir forest](lab/alder/gate.jpg)](lab/alder/gate.jpg)

**Experimental v0.8.1h** opens beside the bed. Turn right past the dresser, walk through the kitchen doorway and turn right again toward the porch. Follow the gravel drive to the mailbox and street, or circle behind the house into the fir forest. The playable site measures **100 × 100 metres**.

## Try the sidearm

Aim at the right nightstand and press **E** to equip the Avigora. Restock with **E** beside the bedroom door, then press **R** to reload. Check the lower right for the active weapon. Walk onto the porch and look beside the driveway.

| Pickup | Porch sightline |
| --- | --- |
| ![Pistol interaction](lab/alder/pickup.jpg) | ![Equipped Avigora and infected](docs/images/alder81h.jpg) |

[Playtest guide](docs/builds/v0.8.1h.md) · [Previous v0.8.1g](docs/builds/v0.8.1g.md) · [Nine-frame gallery](docs/gallery.md) · [Current checks](lab/STATUS.md) · [Tool results](lab/plans/tool-results.md)

## Play with Godot 4.8 Standard

[Download Range01_Godot_v0.8.1h.zip](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1h/Range01_Godot_v0.8.1h.zip), extract it and run `bash play.sh` on Linux. This is an unofficial experimental release, in the same sequence as v0.8.1f. The archive includes the import cache. You can also open `project.godot` in Godot 4.8. [Playtest card](docs/builds/v0.8.1g.md). The branch source remains at [experimental.zip](https://github.com/Juniorduc44/zombieSurvival/archive/refs/heads/experimental.zip). Blender and an asset account are optional authoring tools.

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

Godot rendered these views on a virtual display using Mesa software rendering. The bedroom capture uses the player camera. The other views use a positioned camera in the running game. The earlier clean extraction passed 913 checks before the combat changes. Run `bash play.sh --test` to repeat the headless suite. Desktop GPU performance and audible sound still need a hardware test.

[Build notes and tests](lab/STATUS.md) · [Asset credits](lab/build/SOURCES.md) · [FCC Claude v0.8.1f review](lab/REVIEW.md) · [Developer start](start.md)
