# Range 01 · Zombie Survival

A single-player Godot prototype. Learn the weapons on the firing line, then find out how far an infected will follow you through an ambulance depot.

## [Download v0.8.1c · Hunt](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1c/Range01_Godot_v0.8.1c.zip)

[Five-minute playtest](docs/builds/v0.8.1c.md) · [Older builds](#build-history) · [Release notes](CHANGELOG.md)

Extract the ZIP. In **Godot 4.8 Standard**, import **project.godot** and press **F5**. On Linux, you can also run `bash play.sh` inside the extracted project folder.

**Try Hunt.** Press **Q** to face the equipment wall. Collect a weapon with **E**, press **L** for the depot and **N → 5** for Hunt. Walk forward or fire to draw attention. Dodge the raised arm, then watch the infected turn and come back. **Backspace** leaves the loop.

## Development gallery

[![Eight scene previews from the first range to Hunt. Open the full gallery.](docs/images/gallery.gif)](docs/gallery.md)

[View all eight scenes with development notes](docs/gallery.md) · Blender previews of the game geometry

## Build history

<details>
<summary><strong>17 earlier versions · Click to expand guides and direct downloads</strong></summary>

Each ZIP contains the matching Godot project. Choose a version for its playtest guide.

| Version guide | Download | What changed |
|---|---|---|
| [v0.8.1b](docs/builds/v0.8.1b.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1b/Range01_Godot_v0.8.1b.zip) | Pathfinding and last-known-position search |
| [v0.8.1a](docs/builds/v0.8.1a.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.1a/Range01_Godot_v0.8.1a.zip) | Sight, hearing and clear outcomes for Contact |
| [v0.8.0e](docs/builds/v0.8.0e.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.0e/Range01_Godot_v0.8.0e.zip) | Free weapon use during countdown and after drills |
| [v0.8.0d](docs/builds/v0.8.0d.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.0d/Range01_Godot_v0.8.0d.zip) | Training crates, repeat knife strikes and F7 history |
| [v0.8.0c](docs/builds/v0.8.0c.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.0c/Range01_Godot_v0.8.0c.zip) | First infected encounter, regional damage and recovery |
| [v0.8.0b](docs/builds/v0.8.0b.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.0b/Range01_Godot_v0.8.0b.zip) | Moving trainers and shared body regions |
| [v0.8.0a](docs/builds/v0.8.0a.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.8.0a/Range01_Godot_v0.8.0a.zip) | Ambulance depot and room transitions |
| [v0.7.7a](docs/builds/v0.7.7a.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.7a/Range01_Godot_v0.7.7a.zip) | Separate A, B and All statistics |
| [v0.7.7](docs/builds/v0.7.7.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.7/Range01_Godot_v0.7.7.zip) | Competitive Diversity in orbit mode |
| [v0.7.6](docs/builds/v0.7.6.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.6/Range01_Godot_v0.7.6.zip) | Camera perspective, knife alignment and low ammo |
| [v0.7.5](docs/builds/v0.7.5.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.5/Range01_Godot_v0.7.5.zip) | Backward agility baseline and ammunition boxes |
| [v0.7.4](docs/builds/v0.7.4.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.4/Range01_Godot_v0.7.4.zip) | Directional movement and stance tracking |
| [v0.7.3](docs/builds/v0.7.3.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.3/Range01_Godot_v0.7.3.zip) | Controls and scoring preview |
| [v0.7.2](docs/builds/v0.7.2.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.2/Range01_Godot_v0.7.2.zip) | Combat records and diagnostics |
| [v0.7.1](docs/builds/v0.7.1.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.1/Range01_Godot_v0.7.1.zip) | Weapon handling and sound feedback |
| [v0.7.0](docs/builds/v0.7.0.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.7.0/Range01_Godot_v0.7.0.zip) | Anatomical tracking on six stationary targets |
| [v0.6](docs/builds/v0.6.md) | [Download ZIP](https://github.com/Juniorduc44/zombieSurvival/releases/download/v0.6/Range01_Godot_v0.6.zip) | Inventory, item identity, firing range and persistent saves |

</details>

## Playtest

| Action | Controls |
|---|---|
| Collect or restock at a crate | E, then R to reload |
| Switch weapons and rifle fire mode | 1–5 or mouse wheel, V for rifle mode |
| Toggle first person or orbit | X or B |
| Compare the drills | L for depot, then N → 4 for Contact or N → 5 for Hunt |
| Repeat or leave | T or Backspace |
| Review combat, travel and recent actions | J, K and F7 |
| Save a private report and find it | F8, then F9 |

In **Contact**, stepping away can end the drill with the infected alive. **NO KILL** shows the remaining health. In **Hunt**, escape breaks pursuit and keeps the same opponent in play. **KILLED** confirms a defeat. A fresh round starts after a kill or death.

[Controls and earlier drills](docs/range-guide.md) · [Test coverage](docs/testing-v0.8.1.md) · [Publishing guide](docs/publishing.md) · [GitHub Releases](https://github.com/Juniorduc44/zombieSurvival/releases)
