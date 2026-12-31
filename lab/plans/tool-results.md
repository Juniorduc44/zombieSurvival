# Isolated tool results · Alder House

All probes ran outside the game checkout. A pass applies only to the sample tested. No extra runtime is required.

| Probe | Result | Command or action | Evidence | Notes commit |
|---|---|---|---|---|
| 1 Jolt | pass | godot --headless --fixed-fps 60 --script res://tests/{sidearm,alder}.gd in a Jolt copy | 22 sidearm and 46 Alder checks passed with floor support. | 2f11dc8 |
| 2 Terrain3D | pass | Terrain3DData.add_region_blank(Vector2i.ZERO), 24 steps at 60 Hz | After correcting region coordinates, capsule traveled 0.8 m supported in both headless and GL Compatibility runs. | 02931c5 |
| 3 Effekseer | deferred | Instantiate EffekseerEmitter3D and inventory installed archive | Emitter loaded. Zero bundled effects. Confirmed-hit playback and rejection test deferred. | 7c99b7f |
| 4 Voxel Tools | pass | Mesh 16³ SDF block, save static trimesh, reload twice | Two of two collision rays hit after reload. | b97d243 |
| 5 NavigationAgent3D | pass | Bake around 6 m box, walk agent and query yard grid | Both routed around box. 33 grid cells, agent detour 3.75 m and end error under 0.2 m. | 9b78b89 |
| 6 Material Maker | pass | Export improved_brick.ptex to Blender maps then import 1K set | Godot export crashed. Blender target produced 2K maps. Resampled albedo and normals and used material roughness 0.85. Three textures imported. | 6072203 |
| 7 ozz-animation | pass | CMake build load_from_file and run on pab/skeleton.ozz | Upstream 744eb9d sample loaded skeleton and exited 0. | 7c5ba22 |
| 8 gltfpack | pass | gltfpack -kn -noq on Avigora copy, Godot import and crown transform | 26440596 to 26312920 bytes. Muzzle retained positive X. No replacement. | 34ec0a8 |
| 9 FastNoise2 | pass | CMake Release, sample 64 x 64 Simplex twice with seed 198 and cmp | Two fields matched byte for byte. | e3c0e12 |
| 10 The Forge | deferred | Sparse clone and check documented Steam Deck build prerequisites | Reference cloned. No CodeLite or X11 development headers. Linux sample deferred. Runtime unchanged. | b1e51fa |
