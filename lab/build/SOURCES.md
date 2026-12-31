# Alder House asset sources

The studio models, ambient occlusion, collision layouts and ridge illustration are original. The Python build tools write in Godot metres and use a fixed random seed. The game runs from the exported files without Python or Blender.

[Poly Haven](https://polyhaven.com/license) supplies CC0 diffuse and OpenGL normal maps. The repository contains prepared, neutralised WebP pairs for tinting at runtime. Use the 1K JPEG variants of [oak veneer](https://polyhaven.com/a/oak_veneer_01), [plank flooring](https://polyhaven.com/a/plank_flooring_02), [rough linen](https://polyhaven.com/a/rough_linen), [plaster](https://polyhaven.com/a/plastered_wall_02) and [dark wood](https://polyhaven.com/a/dark_wood).

Use Python 3.13 with NumPy, Pillow and embreex. Run `python lab/build/interior.py` and `python lab/build/print.py` from the root to rebuild the bedroom and its wall print. Map preparation is optional. Pass the directory holding the original `ASSET_diff.jpg` and `ASSET_normal.jpg` files to `python lab/build/maps.py DIRECTORY oak floor linen plaster walnut`. Run `godot --headless --import` after rebuilding.

## House

Run `python lab/build/house.py` for the kitchen, bathroom, hall and seating area. Material pairs include [marble](https://polyhaven.com/a/marble_01) and [blue tile](https://polyhaven.com/a/blue_floor_tiles_01).

The radio is a custom Blender model with one baked UV atlas. Its dial surround, speaker grille, knobs, feet and handle use the [Black Plastic](https://www.blendkit.com/asset-gallery-detail/335d2f7f-b9f3-497d-ac3c-f01c67ff1478/) procedural material from the Accessory Colors collection under the [Blendkit royalty-free license](https://www.blendkit.com/docs/licenses/). To rebuild, supply your own download of the library to `blender -b --factory-startup --disable-autoexec --python lab/build/radio.py -- /path/to/material.blend`. The raw library is excluded.
