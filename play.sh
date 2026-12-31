#!/usr/bin/env bash
# Range 01 launcher v0.8.1i | Linux x86_64, Godot Standard 4.8
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
engine_name=Godot_v4.8-stable_linux.x86_64
location="$HOME/Downloads/games/Godot_Engine"
engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
    for option in "$location/$engine_name" "$PWD/$engine_name" "$PWD/../$engine_name" "$(command -v godot4 || true)" "$(command -v godot || true)"; do
        if [[ -x "$option" && -f "$option" ]] && [[ "$("$option" --version)" == 4.8* ]]; then
            engine="$option"
            break
        fi
    done
fi
if [[ -z "$engine" && -f "$location/$engine_name.zip" && ! -e "$location/$engine_name" ]]; then
    printf 'Extracting your existing Godot 4.8 download…\n'
    temp="$(mktemp "$location/.range01.XXXXXXXX")"
    trap 'rm -f -- "$temp"' EXIT
    if command -v unzip >/dev/null; then
        unzip -p "$location/$engine_name.zip" "$engine_name" > "$temp"
    else
        python3 -I - "$location/$engine_name.zip" "$engine_name" "$temp" <<'PY'
import sys,zipfile,shutil
with zipfile.ZipFile(sys.argv[1]) as z, z.open(sys.argv[2]) as src, open(sys.argv[3], 'wb') as dst:
    shutil.copyfileobj(src,dst)
PY
    fi
    test -s "$temp"
    chmod 700 "$temp"
    mv -nT -- "$temp" "$location/$engine_name"
    test ! -e "$temp"
    trap - EXIT
    engine="$location/$engine_name"
fi
if [[ -z "$engine" || "$("$engine" --version)" != 4.8* ]]; then
    echo 'Godot 4.8 is required. Run GODOT_BIN=/full/path/to/godot bash play.sh' >&2
    exit 1
fi
export GODOT_BIN="$engine"
# A previous version may already have a populated import directory.
stamp=.godot/alder-imported
needs_import=false
for asset in game/alder/*.glb game/alder/maps/*.{webp,svg}; do
    if [[ ! -f "$asset.import" || "$asset" -nt "$stamp" || "$asset.import" -nt "$stamp" ]]; then
        needs_import=true
        break
    fi
    target="$(sed -n 's|^path="res://\(.*\)"$|\1|p' "$asset.import")"
    if [[ ! -f "$target" ]]; then
        needs_import=true
        break
    fi
done
if $needs_import; then
    echo "Importing assets (one-time)…"
    "$engine" --headless --path "$PWD" --import >/dev/null 2>&1 || \
        { echo "Asset import failed. Check Godot 4.8 and available storage." >&2; exit 1; }
    touch "$stamp"
fi
echo "Range 01 • Godot $("$engine" --version)"
if [[ "${1:-}" == "--test" ]]; then
    exec bash tests/run.sh
fi
# PRIME offload applies to the game subprocess on hybrid Linux desktops.
# Keep explicit user overrides, CI and software displays intact.
gpu="${ALDER_GPU:-auto}"
if [[ "$gpu" == auto ]]; then
    gpu=system
    if [[ -n "${DISPLAY:-}" && -z "${LIBGL_ALWAYS_SOFTWARE:-}${DRI_PRIME:-}${__GLX_VENDOR_LIBRARY_NAME:-}${__NV_PRIME_RENDER_OFFLOAD:-}" ]] &&
       command -v nvidia-smi >/dev/null && nvidia-smi -L 2>/dev/null | grep -q NVIDIA; then
        if command -v glxinfo >/dev/null; then
            if __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia glxinfo -B 2>/dev/null | grep -qi 'OpenGL renderer string:.*NVIDIA'; then
                gpu=nvidia
            fi
        elif command -v xrandr >/dev/null && xrandr --listproviders 2>/dev/null | grep -q 'NVIDIA-G'; then
            gpu=nvidia
        elif ldconfig -p 2>/dev/null | grep -F 'libGLX_nvidia.so' >/dev/null; then
            gpu=nvidia
        fi
    fi
fi
case "$gpu" in
    nvidia) export __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia ;;
    system) ;;
    *) echo "ALDER_GPU must be auto, system or nvidia" >&2; exit 2 ;;
esac
echo "Graphics request $gpu. Check F2 for the renderer in use."
profile="${XDG_DATA_HOME:-$HOME/.local/share}/range01"
mkdir -p "$profile"
exec 9>"$profile/game.lock"
flock -n 9 || { echo 'Range 01 already running. Close the other game first.' >&2; exit 1; }
# Apply engine options before the separator for game-specific arguments.
engine_args=(--path "$PWD")
phase=""
for option in "$@"; do
    case "$option" in
        --uncapped)
            engine_args+=(--disable-vsync --max-fps 0)
            echo "Uncapped test requested. Driver and compositor limits may still apply."
            ;;
        --phase=[1-3]) phase="$option" ;;
        *) echo "Usage: bash play.sh [--uncapped] [--phase=1|2|3] or bash play.sh --test" >&2; exit 2 ;;
    esac
done
if [[ -n "$phase" ]]; then
    engine_args+=(-- "$phase")
fi
exec "$engine" "${engine_args[@]}"
