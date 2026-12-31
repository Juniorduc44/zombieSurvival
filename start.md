# Range 01 · Experimental Branch — Start

**Purpose:** Entry point for anyone (human or AI) engaging with the `experimental` branch. Read this first, then proceed to the compatibility assessment below. This file is maintained on `experimental` only — never merge it into `main`.

**How to deal with this space:** Start by reading `lab/GOLDEN_RULES.md` (rules G1–G9), then follow `lab/SOP.md` (PLAN → WORK → IMPROVE → CONTINUE). End every session by reciting the golden rules and updating section 06 below. The golden rules bind all work — if a task conflicts with a rule, revise the task, not the rule.

**Lab files:** `lab/GOLDEN_RULES.md` — binding rules for every session. `lab/SOP.md` — the persistent work loop (PLAN → WORK → IMPROVE → CONTINUE).

## 01 · What this branch is for

The `experimental` branch is a sandbox for integrating external tools (Blender, Godot, BlendKit assets) into the local Zombie Survival development environment. Nothing here is approved for `main` until it passes the compatibility checklist and a desktop playtest.

Current build **v0.8.1g** opens in [Alder House](README.md). Start with [the latest checks](lab/STATUS.md). The [v0.8.1f review](lab/REVIEW.md) covers the previous published ZIP. Keep its profile separate.

## 02 · Compatibility assessment (do this first)

See [the staged rebuild plan](lab/PLAN.md) for the active tool audit, design and acceptance checks. The verified Blendkit add-on is installed locally. Black Plastic from the collection downloaded via the asset API.

Before touching any tool or asset, verify it on the system. Check off each item:

| Tool | Path | Free? | Open source? | Status |
|------|------|-------|--------------|--------|
| Blender 5.3.1 | `/home/coder/aidata/blender/blender-5.3.1-linux-x64/blender` | Yes | Yes | Verified background mode and CUDA on the RTX 4090 Laptop GPU. OptiX unavailable. |
| Godot 4.8 Standard | `/home/coder/aidata/tools/godot/Godot_v4.8-stable_linux.x86_64` | Yes | Yes | Verified offline with `4.8.stable.official.6b1d9928d`. The repaired experimental build passed 913 checks. |
| BlendKit (accessory colors) | https://www.blendkit.com/ | Free plan available | No (proprietary platform) | Add-on 3.23.0-261231 enabled. Black Plastic downloaded and baked onto the radio. |
| Python geometry and baking tools | `~/aidata/tools/range-lab/venv` | Yes | Yes | NumPy 2.6.0, Pillow 13.0.0, trimesh 5.2.6 and embreex 4.4.0.post1 import successfully. |
| Virtual display | `~/aidata/tools/range-lab/bin/display` | Yes | Yes | Private Xvfb with xdotool, Mesa OpenGL Compatibility, keyboard screenshot and clean exit tested. |

Run `bash lab/check_tools.sh` on this host. The five-minute heartbeat in `~/aidata/heartbeat.py` reads [lab/STATUS.md](lab/STATUS.md). Use `--once` for a checkpoint. Local libraries and logs stay outside Git. The full 24-item inventory remains a reference list.

The ten reference tools were checked against Godot 4.8 Standard, GL Compatibility, and Linux x86-64. Installed copies live under `~/aidata/tools/experiments/` and are not part of the playable ZIP.

| ID | Tool | With this playable file | On this machine |
|---|---|---|---|
| 01 | Jolt Physics | Already inside Godot 4.8. The project still uses the default physics engine. | No separate download. |
| 02 | Terrain3D 1.1.0 | Loads in Godot 4.8. Linux library resolves. GL Compatibility is supported by the project. | Unpacked. Not enabled in the game. |
| 03 | Effekseer for Godot 1.80.7 | `EffekseerEmitter3D` loads in Godot 4.8. Linux library resolves. | Unpacked. Not enabled in the game. |
| 04 | Voxel Tools GDExtension 1.7 | `VoxelLodTerrain` loads in Godot 4.8. The module build is a custom engine and was not installed. | Extension unpacked. Not enabled in the game. |
| 05 | Recast Navigation | Godot `NavigationAgent3D` is the compatible interface. The infected still use the half-metre grid. | No separate download. |
| 06 | Material Maker 1.8 | Offline maps import as ordinary textures. The app itself is Godot 4.7.2. | Linux binary unpacked. |
| 07 | ozz-animation | No Godot 4.8 build. The infected are not skeletal. | Not installed. |
| 08 | meshoptimizer / gltfpack 1.3 | Offline glTF optimizer. Godot still imports the result. | `gltfpack` runs. |
| 09 | FastNoise2 | No drop-in for this project. Godot `FastNoiseLite` is the compatible generator. | Not installed. |
| 10 | The Forge | A different renderer. It does not load this Godot project. | Not installed. |

**How to assess:** For each tool, confirm (a) it launches headlessly, (b) its license is acceptable for the project, (c) it works offline or with available network. Record results here before proceeding.

## 03 · BlendKit "Accessory Colors" collection

**Source:** https://www.blendkit.com/creator/juniorduc44/collection/accessory-colors/
**Description:** "This will be for all armor and guns. Colors to choose from."
**License:** Royalty free. Free plan. 24 material assets.
**Download target:** `/home/coder/aidata/downloads/blender-assets/colors/` (contains Black Plastic)

### Material access

The [Blendkit add-on](https://github.com/BlenderKit/Blendkit) is installed locally. The gallery download button supplies an installer. For the verified material, the asset API search by base UUID returned a downloadable Blender library. Use the add-on or a permitted library download, check its terms and keep the original under aidata. The radio model contains the baked finish. See [asset notes](lab/build/SOURCES.md).

### Asset list (24 materials)

| # | Name | Asset UUID | Version UUID | Suggested use |
|---|------|------------|--------------|---------------|
| 1 | Black Plastic | `335d2f7f-b9f3-497d-ac3c-f01c67ff1478` | `7241e7a9-cc3e-4f80-ab34-076465f5e7b7` | Weapon grips, item casings |
| 2 | Old Metal (Rust Metal) | `e0353592-36d2-4744-84b8-9ebf6df638f3` | `5c656d73-da8b-48bc-9e36-d06d4cddd303` | Worn weapons, ruined flooring |
| 3 | Rusty Iron (Old Iron) | `6af488aa-3f3a-457f-8f4d-01593d6ed191` | `7d53f2ee-2382-4752-8e44-04c4726f2040` | Decayed metal props, barriers |
| 4 | Stylized Metal Base | `e08b2593-fb7f-4da4-afe6-2a772619b565` | `f9b0e1bf-57e0-4dee-ae6a-1cd0759b5e1d` | Base metal for guns/armor |
| 5 | Polished Silver Metal | `8239609b-3100-4033-b0ef-71cd45207a4a` | `43025175-0645-4a30-a9f1-f73584f06a75` | High-end weapons, decorative items |
| 6 | Scratched Steel Metal | `1d506b15-1101-4ef9-a00d-c76e5bad94f3` | `4b90ff14-c30c-41d3-aa45-f1a95080e540` | Battle-worn weapons, combat gear |
| 7 | Anisotropic Brushed Metal | `32d69a48-7fb7-48d4-b98f-8b0ae1a52624` | `8ba9f23b-a3d6-4e4e-b9f0-4e5424c39a07` | Modern firearms, armor plating |
| 8 | Wood With Decorative Carvings | `62d3053e-440d-48aa-bf4a-882d47144108` | `263ac666-300d-43bf-b1e6-b777967eed48` | Ornate item handles, furniture |
| 9 | Wood plant wall | `2bb00c16-90a4-4f15-baaf-d96742a70e9a` | `0814137e-ef54-4f19-a294-97c8ba547120` | Decorative walls, cover objects |
| 10 | Natural Wood | `0b217ec7-8ff3-4d7f-97be-25a9681361a8` | `5d528940-4461-410a-bcb4-d01fdff86971` | Crates, flooring, melee weapons |
| 11 | Onyx marble | `b55555d2-1fb1-4540-8b26-a676c2cf4a9b` | `883c0cc5-4be9-4f87-8eeb-8d03231be12b` | Premium flooring, decorative surfaces |
| 12 | Old Metal (Old Iron) | `1d33ce80-5c4a-4889-9687-d43951753fb6` | `5be5eee5-1816-49c2-8d75-d427b47b8cf9` | Aged metal props, ruined structures |
| 13 | Rainbow Prism Glass | `8ec81113-4b0e-4a3b-8c7b-1e65dda3baf5` | `54bf0e8f-d220-4115-9d052ea7bc3b` | Visual effects, special items |
| 14 | Gold | `402d5824-3574-4bf3-9adb-7d1d0df3f754` | `d2f9a8f7-880d-4286-8c41-22b1391f39fb` | Decorative weapons, collectible items |
| 15 | Wood | `b76294bf-f7bd-4c45-bd15-f1978394bae6` | `5389030c-b4b6-4d4b-8881-c0f7eca3ef50` | Generic wood: crates, flooring, melee |
| 16 | Worn Black Metal | `cbf759b1-8e4d-4f8c-83c7-b43aeb2d642e` | `29b5a671-5a82-40a7-bd8c-b9c2eef772d2` | Tactical weapons, dark armor |
| 17 | White Plaster | `ee214967-dc2a-4ae3-b28d-1304dcc17517` | `e6520139-8c1b-4cee-8aa3-820526be4968` | Interior walls, clean surfaces |
| 18 | Oak Wood | `39837795-236c-4f2a-900c-40e6d313caa1` | `841dc37a-a735-4510-bf69-e657e3b02598` | Heavy crates, structural wood, flooring |
| 19 | Red Brick Wall | `5b5e2fa8-1197-4772-bc39-4b978125e21d` | `9aa1a12d-2157-425c-8249-aa447765a09f` | Building exteriors, cover walls |
| 20 | Natural Lawn Grass | `5b9e35dc-d8e7-4e16-a038-b48d5b8a925f` | `5e17ad03-1641-4068-ace0-83ce7a02c2bb` | Outdoor flooring, terrain |
| 21 | Beige Linen Fabric | `23c9cd3e-6892-4c29-add4-0cbaf429f451` | `c433953b-8971-4bc0-ab6c-387bbf8ae85c` | Soft items, clothing, upholstery |
| 22 | Powder coated metal black | `2c994ef8-5590-4191-9ec6-bb25fffa7e35` | `9918bcbd-228e-4923-8923-4fd8bc5056ca` | Modern weapons, equipment frames |
| 23 | Human Skin | `6e6fd776-6854-417e-9996-824c721d60c8` | `0c6a78f8-e8e1-4db0-bf85-874553145770` | Infected character models, NPCs |
| 24 | Concrete Wall | `a58f4a29-c653-4692-9c3d-894bd61e31bb` | `17698a14-ae19-4979-a402-7f12fcdc7f62` | Range flooring, building walls, cover |

### How these colors can be used in the game

**Weapons & guns:** Metal finishes (polished silver, scratched steel, brushed metal, gold, old metal, rusty iron, worn black metal, powder coated black) applied to gun bodies, slides, barrels, and attachments. Black plastic and wood for grips and stocks.

**Items & armor:** White plaster and beige linen for soft gear/clothing. Wood (natural, oak, decorative carvings) for melee weapons, crates, and armor components. Gold and rainbow prism glass for special/collectible items.

**Flooring & environment:** Concrete wall for range floors and building interiors. Red brick wall for exteriors. Natural lawn grass for outdoor terrain. Onyx marble for premium decorative surfaces. Wood plant wall for decorative cover objects.

**Characters:** Human skin for infected and NPC character models.

**Workflow:** Download a material → open in Blender 5.3.1 → assign to a mesh → export to Godot 4.8 as a `.glb` or `.gltf` → use in `res://game/` scenes. Keep all raw downloads under `/home/coder/aidata/downloads/blender-assets/colors/`; do not commit raw BlendKit ZIPs to Git.

## 04 · How to use this start file

If you are a human or AI looking at the `experimental` branch:

1. **Read this file** (`start.md`) — it is the entry point.
2. **Run the compatibility assessment** (section 02) — verify each tool on the local system before use.
3. **Download colors** (section 03) — use Blender's BlendKit add-on or a browser; save to `/home/coder/aidata/downloads/blender-assets/colors/`.
4. **Integrate** — bring materials into Blender, then Godot; test in the range scene.
5. **Report** — document what worked, what didn't, and whether the tool/asset is suitable for `main`.

## 05 · Rules

- Keep this branch isolated from `main`. Never merge `experimental` into `main` without approval.
- Raw downloads stay in `/home/coder/aidata/` — never commit them to the repo.
- Preserve unrelated work on other branches.
- Record test results and blockers here before moving on.

## 06 · Next actions

**Experiment checkpoint** Step 6 · Material Maker · pass. Godot export crashed. Blender target produced 2K maps. Resampled albedo and normals and used material roughness 0.85. Three textures imported. Next — ozz-animation.
- [x] Verify Godot, Blender, Blendkit, asset access and virtual display. Repair the heartbeat status source.
- [x] Isolate saves, test recovery and separate the range from the bedroom spawn.
- [x] Build and verify the bedroom, house and 100 × 100 m yard in sequence. See [checkpoint results](lab/STATUS.md).
- [x] Test a fresh ZIP, capture both player and inspection views and preserve the [old findings](lab/REVIEW.md).
- [x] Place the Avigora sidearm on the bedroom nightstand, restock ammunition at the door, and keep up to 20 land infected on the existing sensing rules. See [checkpoint results](lab/STATUS.md).
- [x] Save the tool-and-pistol sequence in [lab/plans](lab/plans/README.md). Step 0 sidearm check passed, 22 / 0, on `df7b98b`.
- [ ] Run tool steps 1–10 in [the sequence](lab/plans/00-sequence.md) and record each one in [CHECKPOINTS.md](lab/plans/CHECKPOINTS.md).
- [ ] Fix the pistol as v0.8.1h only after those notes exist. Keep v0.8.1g published.
- [ ] On the target desktop, check F2, frame times under the trees, movement through both doorways, footsteps, and the sidearm shot. Record sanitized findings. Keep this build experimental.

[Turnover entry](turnover/START.md) · [Lab operating procedure](lab/SOP.md)
