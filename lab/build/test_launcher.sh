#!/usr/bin/env bash
# Verify PRIME routing without depending on an available GPU or touching game saves.
set -euo pipefail
here=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$here/play.sh" "$work/"
cd "$work"
mkdir .godot
export PATH="$work:$PATH" DISPLAY=:77 XDG_DATA_HOME="$work/data" GODOT_BIN="$work/engine"
unset __NV_PRIME_RENDER_OFFLOAD __GLX_VENDOR_LIBRARY_NAME LIBGL_ALWAYS_SOFTWARE DRI_PRIME ALDER_GPU
cat >engine <<'STUB'
#!/usr/bin/env bash
case "$1" in
    --version) echo 4.8.test ;;
    --headless) exit 0 ;;
    *) echo "$@" >args; echo "driver=${__GLX_VENDOR_LIBRARY_NAME:-default},offload=${__NV_PRIME_RENDER_OFFLOAD:-unset}" ;;
esac
STUB
printf '%s\n' '#!/bin/bash' 'echo NVIDIA' >nvidia-smi
printf '%s\n' '#!/bin/bash' 'echo "OpenGL renderer string: ${PROBE:-NVIDIA}"' >glxinfo
chmod +x engine glxinfo nvidia-smi
check_route() {
    expected=$1
    shift
    actual=$(env "$@" bash play.sh | tail -1)
    [[ "$actual" == "$expected" ]] || { echo "FAIL $* got $actual"; exit 1; }
    echo "PASS $* $actual"
}
check_route driver=nvidia,offload=1
check_route driver=default,offload=unset PROBE=Intel
check_route driver=default,offload=unset DRI_PRIME=1
check_route driver=default,offload=unset DISPLAY=
check_route driver=default,offload=unset LIBGL_ALWAYS_SOFTWARE=1
check_route driver=default,offload=unset ALDER_GPU=system
check_route driver=nvidia,offload=1 ALDER_GPU=nvidia PROBE=Intel
check_route driver=mesa,offload=unset __GLX_VENDOR_LIBRARY_NAME=mesa
if ALDER_GPU=invalid bash play.sh >out 2>&1; then exit 1; fi
grep -q 'ALDER_GPU must' out
echo "PASS invalid request rejected"
[[ "$(cat args)" == "--path $PWD" ]]
bash play.sh --uncapped >out
[[ "$(cat args)" == "--path $PWD --disable-vsync --max-fps 0" ]]
bash play.sh --phase=2 --uncapped >out
[[ "$(cat args)" == "--path $PWD --disable-vsync --max-fps 0 -- --phase=2" ]]
bash play.sh --phase=3 >out
[[ "$(cat args)" == "--path $PWD -- --phase=3" ]]
if bash play.sh --uncaped >out 2>&1; then exit 1; fi
grep -q 'Usage' out
echo "PASS default, uncapped, both phase variants and invalid option"
