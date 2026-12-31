#!/usr/bin/env bash
# Range 01 v0.1, isolated profiles only
set -euo pipefail
cd "$(dirname "$0")/.."
engine="${GODOT_BIN:-godot}"
hz=60
check() {
    local output
    output="$(timeout 90 "$engine" --headless --fixed-fps "$hz" --path . --script "res://tests/$1.gd" -- "${@:2}" 2>&1)" || { printf '%s\n' "$output"; exit 1; }
    printf '%s\n' "$output"
    if grep -Eq 'ERROR:|^FAIL ' <<<"$output" || ! grep -q 'CHECKS .* passed / 0 failed' <<<"$output"; then exit 1; fi
}
identity() {
    check identity
    local id="restart_${RANDOM}_$$_${RANDOM}"
    for phase in before after verify; do check restart "$id" "$phase"; done
}
identity
check range
check weapons
check anatomy
check handling
check journal
check controls
check movement
check ammo
check views
identity
check phase1_room_test
check phase2_house_test
check phase3_environment_test
check range
check depot
check rig
check contact
check recovery
check alder --phase=1
check alder --phase=2
for hz in 30 60 120; do
    echo "Fixed frame loop at $hz Hz, Godot physics at 60 Hz"
    check live
    check live_hunt
    check alder
    check perception
    check sidearm
done
check resupply
check watch
check pursuit
check hunt
