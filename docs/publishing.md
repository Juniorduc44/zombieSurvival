# Range 01 publishing standard · v1.2

Each playable checkpoint gets a permanent tag, one named ZIP, a short description, a test to try and a version guide. Add a preview when the change is visual. Keep personal saves, screenshots with private details, machine paths and local playtest logs out of Git.

1. Run the [interaction diagnostics release checks](interaction-diagnostics.md#release-checks) for all changed actions. Document coverage and gaps in release notes. Test the project and commit the playable source with its version in `core/version.gd`. Use a new version for changes to a published build.
2. Append a record to [builds.json](../builds.json) in release order. Pin the full game commit SHA. Include version, title, notes, try_first and images. Each image is the stem of a JPG in docs/images in that commit. Use an empty list for mechanics-only changes.
3. Run `python3 tools/releases.py` in a full clone. Inspect the ZIP and launch it from a fresh extraction. Keep generated dist files out of Git.
4. Push the manifest to main. [The workflow](https://github.com/Juniorduc44/zombieSurvival/actions/workflows/releases.yml) packages each pinned tree, creates missing releases as drafts and verifies downloaded assets before publishing. Existing files must match. A mismatch stops the run. Never replace an older version.
5. After the run succeeds, add the version guide to docs/builds and link it in the README. Move the previous latest version into the collapsed build history, update the count and link the current version above it. Use a download link with the exact URL pattern `https://github.com/Juniorduc44/zombieSurvival/releases/download/VERSION/Range01_Godot_VERSION.zip`. VERSION includes the leading v. Verify both links and retain the older rows.
6. For a new preview, add a heading and image in docs/gallery.md in chronological order, with a description and guide link. Run `bash tools/gallery.sh` with ImageMagick and DejaVu fonts, check frame order and update the gallery count. Keep the README image linked to the full gallery.

The first 13 releases were reconstructed from archived builds. The ZIPs contain Godot projects for Godot 4.8 Standard. Preview images show Blender renders of the game geometry.
