#!/usr/bin/env bash
# Read-only probes for this Docker workspace. The game itself only needs Godot.
set -euo pipefail
base="${AIDATA:-$HOME/aidata}"
tools="$base/tools/range-lab"
godot="${GODOT_BIN:-$base/tools/godot/Godot_v4.8-stable_linux.x86_64}"
blender="${BLENDER_BIN:-$base/blender/blender-5.3.1-linux-x64/blender}"
"$godot" --headless --version
"$tools/venv/bin/python" - <<'PY'
from importlib.metadata import version
import PIL, numpy, trimesh, embreex
from embreex import rtcore_scene, mesh_construction
for name in ("pillow", "numpy", "trimesh", "embreex"):
    print(name, version(name))
PY
test -x "$tools/bin/display"
test -x "$tools/display/Xvfb-local"
test -x "$tools/display/usr/bin/xdotool"
test -f "$base/heartbeat.py"
test -s "$base/downloads/blender-assets/colors/black_plastic.blend"
echo 'Local display, keyboard driver, heartbeat and material file present'
XDG_CONFIG_HOME="$HOME/.config" "$blender" --background --offline-mode --disable-autoexec \
    --python-exit-code 2 --python-expr '
import bpy, addon_utils
assert addon_utils.check("blenderkit")[1]
print("Blendkit enabled offline")
prefs = bpy.context.preferences.addons["cycles"].preferences
print("Cycles CUDA devices", [d.name for d in prefs.get_devices_for_type("CUDA") if d.type == "CUDA"])
'
