# Alder House asset sources

The studio models, ambient occlusion, collision layouts and ridge illustration are original. The Python build tools write in Godot metres and use a fixed random seed. The game runs from the exported files without Python or Blender.

[Poly Haven](https://polyhaven.com/license) supplies CC0 diffuse and OpenGL normal maps. The repository contains prepared, neutralised WebP pairs for tinting at runtime. Use the 1K JPEG variants of [oak veneer](https://polyhaven.com/a/oak_veneer_01), [plank flooring](https://polyhaven.com/a/plank_flooring_02), [rough linen](https://polyhaven.com/a/rough_linen), [plaster](https://polyhaven.com/a/plastered_wall_02) and [dark wood](https://polyhaven.com/a/dark_wood).

Use Python 3.13 with NumPy, Pillow and embreex. Run `python lab/build/interior.py` and `python lab/build/print.py` from the root to rebuild the bedroom and its wall print. Map preparation is optional. Pass the directory holding the original `ASSET_diff.jpg` and `ASSET_normal.jpg` files to `python lab/build/maps.py DIRECTORY oak floor linen plaster walnut`. Run `godot --headless --import` after rebuilding.
