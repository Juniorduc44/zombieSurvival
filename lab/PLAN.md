# Alder House · 0.8.1 experimental

## Scope and art direction

Build a playable forest field station in three increments. Contrast warm pools of lamplight, hand-finished timber and woven textiles with cool daylight and an evergreen treeline. Use real dimensions, curved profiles, rounded edges, continuous terrain and separate collision volumes. Keep the original range and Hunt accessible without combining their geometry with the house. The previous release remains unchanged.

## Stage 0 · Tools and assets

- Godot 4.8 Standard works headless. A private Xvfb display runs the OpenGL Compatibility renderer with Mesa software rendering and keyboard input. Test real frames. Do not infer laptop frame rates from this setup.
- Blender 5.3.1 rendered a factory scene with Cycles and CUDA on the RTX 4090 Laptop GPU. OptiX failed to initialize. Blendkit 3.23.0 loaded offline after installation and a material from Accessory Colors downloaded successfully.
- Use Python 3.13, NumPy, Pillow, trimesh and Embree for repeatable geometry, material preparation, ray queries and validation. Keep raw library downloads and user-specific paths out of Git. Prefer CC0 texture maps for source distribution. Check provenance of each asset.
- The local five-minute heartbeat reads STATUS.md. Update that file at each verified checkpoint. Start monitoring for development sessions only. A status report never substitutes for a test.

## Build and test loop

1. **Bedroom.** Fix the experimental save destination and test migration against synthetic older profiles. Spawn in a furnished bedroom, build the bed, bedding, window, lighting and bedside items to human scale. Test camera, player capsule, walls and furniture. Capture a gameplay frame. Retain separate access to the range.
2. **House.** Reuse the bedroom without duplicating its transforms. Add a kitchen, bathroom, hall, exterior doors, trim and roof. Test passage through doorways and blocked movement at walls and appliances. Verify fixtures sit within their rooms. Inspect rendered frames.
3. **Yard.** Center the house on a 100 × 100 m continuous site. Add a forest behind it, driveway and street to the front. Test ground support, boundary, trees and an actual walk to the road and back. Control repeated mesh cost with instancing.
4. **Proof.** Run all regressions, fresh-import test, capture new screenshots, and update the experimental README, start file and handoff. Keep diagnostics separate from competitive credit. No automatic release or merge.

A checkpoint needs both spatial tests and visual review. A mesh count alone does not qualify.
