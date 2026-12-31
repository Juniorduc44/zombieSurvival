# Range 01 · Experimental Branch — Start

**Purpose:** Entry point for anyone (human or AI) engaging with the `experimental` branch. Read this first, then proceed to the compatibility assessment below. This file is maintained on `experimental` only — never merge it into `main`.

**How to deal with this space:** Start by reading `lab/GOLDEN_RULES.md` (rules G1–G9), then follow `lab/SOP.md` (PLAN → WORK → IMPROVE → CONTINUE). End every session by reciting the golden rules and updating section 06 below. The golden rules bind all work — if a task conflicts with a rule, revise the task, not the rule.

**Lab files:** `lab/GOLDEN_RULES.md` — binding rules for every session. `lab/SOP.md` — the persistent work loop (PLAN → WORK → IMPROVE → CONTINUE).

## 01 · What this branch is for

The `experimental` branch is a sandbox for integrating external tools (Blender, Godot, BlendKit assets) into the local Zombie Survival development environment. Nothing here is approved for `main` until it passes the compatibility checklist and a desktop playtest.

Reviewed build **v0.8.1f** at `c6d0e31`. See the [visual review](README.md) and [test evidence](lab/REVIEW.md) before starting work. Use a disposable profile for all experimental runs.

## 02 · Compatibility assessment (do this first)

See [the staged rebuild plan](lab/PLAN.md) for the active tool audit, design and acceptance checks. The verified Blendkit add-on is installed locally. Black Plastic from the collection downloaded via the asset API.

Before touching any tool or asset, verify it on the system. Check off each item:

| Tool | Path | Free? | Open source? | Status |
|------|------|-------|--------------|--------|
| Blender 5.3.1 | `/home/coder/aidata/blender/blender-5.3.1-linux-x64/blender` | Yes | Yes | Verified offline in background mode with factory settings and bpy 5.3.1 |
| Godot 4.8 Standard | `/home/coder/aidata/tools/godot/Godot_v4.8-stable_linux.x86_64` | Yes | Yes | Verified offline with `4.8.stable.official.6b1d9928d`. Main passed 701 checks. Experimental failed save migration. |
| BlendKit (accessory colors) | https://www.blendkit.com/ | Free plan available | No (proprietary platform) | Assets are free + royalty-free; CLI download requires add-on/browser |

**Environment review** — Godot 4.8 ran headlessly and rendered on a local Xvfb display using Mesa llvmpipe. Blender 5.3.1 launched in background mode. The local colors directory was empty during the review of v0.8.1f. The 24 entries below are a reference list. Verify each imported material individually.

**How to assess:** For each tool, confirm (a) it launches headlessly, (b) its license is acceptable for the project, (c) it works offline or with available network. Record results here before proceeding.

## 03 · BlendKit "Accessory Colors" collection

**Source:** https://www.blendkit.com/creator/juniorduc44/collection/accessory-colors/
**Description:** "This will be for all armor and guns. Colors to choose from."
**License:** Royalty free. Free plan. 24 material assets.
**Download target:** `/home/coder/aidata/downloads/blender-assets/colors/` (empty — downloads go here)

### How to download (CLI limitation)

BlendKit does not offer a bulk ZIP for the whole collection. Each asset must be retrieved individually:

1. Open the asset detail page: `https://www.blendkit.com/asset-gallery-detail/{asset-uuid}/`
2. The "Get this material" link triggers a download at `https://www.blendkit.com/download/blenderkit.zip?source=get-blenderkit-asset&source_asset_id={asset-uuid}&repository=/api/v1/extensions/&blender_version_min=4.2.0`
3. Direct `curl` returns an HTML page (JavaScript-rendered, session-gated). For unattended CLI download, use the **BlendKit Blender add-on** inside Blender 5.3.1, or download via a browser and copy files into `/home/coder/aidata/downloads/blender-assets/colors/`.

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

The review covered the published v0.8.1f package and a clean experimental checkout. All three assets import. The old range still controls player movement. No gameplay changes were made during the review.

| Phase | Confirmed in Godot | Remaining acceptance check |
| --- | --- | --- |
| 1 · Room | 5 checks pass | Set bedroom scale, seat the bedding and verify one material from the collection. |
| 2 · House | 15 checks pass | Align parent transforms, floors, walls, fixtures and doors. Walk between rooms. |
| 3 · Yard | 10 checks pass | Close grass and driveway gaps. Verify solid terrain from the front door to the street. |
| Playable scene | 50 range checks pass | Separate the house from the firing range. Check spawn, camera clearance, collisions and interaction occlusion. |

**First repair** — Isolate experimental saves. Both v0.8.1e and v0.8.1f select the v0.8.1c filename. See the [controlled comparison](lab/REVIEW.md#save-regression) before changing the version list and recovery tests. Preserve existing profiles. Confirm the intended release channel before publishing another build.

**Retest** — Run the full suite, then launch a clean extraction with a disposable profile. Check the route in both camera modes. Record measured failures and player views alongside asset counts. Keep the reviewed ZIP unchanged.

[Turnover entry](turnover/START.md) · [Lab operating procedure](lab/SOP.md)
