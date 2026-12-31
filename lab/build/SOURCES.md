# Alder House asset sources

The studio models, ambient occlusion, collision layouts and ridge illustration are original. The Python build tools write in Godot metres and use a fixed random seed. The game runs from the exported files without Python or Blender.

[Poly Haven](https://polyhaven.com/license) supplies CC0 diffuse and OpenGL normal maps. The repository contains prepared, neutralised WebP pairs for tinting at runtime. Use the 1K JPEG variants of [oak veneer](https://polyhaven.com/a/oak_veneer_01), [plank flooring](https://polyhaven.com/a/plank_flooring_02), [rough linen](https://polyhaven.com/a/rough_linen), [plaster](https://polyhaven.com/a/plastered_wall_02) and [dark wood](https://polyhaven.com/a/dark_wood).

Use Python 3.13 with NumPy, Pillow and embreex. Run `python lab/build/interior.py` and `python lab/build/print.py` from the root to rebuild the bedroom and its wall print. Map preparation is optional. Pass the directory holding the original `ASSET_diff.jpg` and `ASSET_normal.jpg` files to `python lab/build/maps.py DIRECTORY oak floor linen plaster walnut`. Run `godot --headless --import` after rebuilding.

## House

Run `python lab/build/house.py` for the kitchen, bathroom, hall and seating area. Material pairs include [marble](https://polyhaven.com/a/marble_01) and [blue tile](https://polyhaven.com/a/blue_floor_tiles_01).

The radio is a custom Blender model with one baked UV atlas. Its dial surround, speaker grille, knobs, feet and handle use the [Black Plastic](https://www.blendkit.com/asset-gallery-detail/335d2f7f-b9f3-497d-ac3c-f01c67ff1478/) procedural material from the Accessory Colors collection under the [Blendkit royalty-free license](https://www.blendkit.com/docs/licenses/). To rebuild, supply your own download of the library to `blender -b --factory-startup --disable-autoexec --python lab/build/radio.py -- /path/to/material.blend`. The raw library is excluded.

## Yard

The roof, siding, porch, street furniture, cloud cover, mountain silhouette, trees and meadow tufts are generated in metres. Run `python lab/build/veranda.py` and `python lab/build/land.py`. Pass `slate brick grass gravel road bark` to the map tool with the 1K inputs for [roof slates](https://polyhaven.com/a/roof_slates_02), [red brick](https://polyhaven.com/a/red_brick_03), [grass ground](https://polyhaven.com/a/grass_ground), [gravel road](https://polyhaven.com/a/gravel_road), [asphalt](https://polyhaven.com/a/asphalt_01) and [pine bark](https://polyhaven.com/a/pine_bark).

Run `python lab/build/grove.py DIRECTORY` with the following Poly Haven CC0 originals. Name each input by its asset ID and extension. The script reads the local mesh from each glTF and packs its opacity mask into the WebP texture. No online service is needed while playing.

- [Fir tree 01](https://polyhaven.com/a/fir_tree_01) uses the 2K twig diffuse JPG and alpha PNG. The tree shape and curved boughs are original.
- [Fern 02](https://polyhaven.com/a/fern_02) and [Shrub 02](https://polyhaven.com/a/shrub_02) use separate 1K glTF, BIN, diffuse JPG and alpha PNG files.
- [Mossy rocks](https://polyhaven.com/a/rock_moss_set_01) use separate 1K glTF, BIN and diffuse JPG files.

The forest uses a fixed seed and MultiMesh batches by species and 12 m cell. Only trunks and large rocks need solid proxies. Ground extends from −50 to +50 on X and Z. Terrain beyond the fence provides scenery only.

## v0.8.1i

See the [credits included in the ZIP](../../docs/alder-assets.md) for creators, sources and license terms. Keep original drops local under docs/assets. The AR15 display model is excluded. Its embedded license restricts commercial use.

Use the same Python environment with SciPy added. Run the following from the repository root with local copies of the credited source files.

- `python lab/build/survivor.py docs/assets/zombie_woman_00.glb` builds the porch encounter model.
- `python lab/build/walkers.py "3D Zombies Pack.zip"` builds two woodland variants. The high-detail versions use two curvature refinement passes and procedural surface relief. They retain the detail limits of the source art.
- Include 2K grass_medium_01 and shrub_03 in the grove input directory. After importing run `godot --script lab/build/fir_card.gd` with a graphical display to bake the far tree. Run the headless import again.
- The ground uses the 2K diffuse and OpenGL normal maps. The sky uses a tone-mapped 4K panorama. The glove combines 1K neutralized leather with the existing linen.
