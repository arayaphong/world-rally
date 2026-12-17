#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 ]]; then
    echo 'Usage: bash replay.sh prepared-game-root new-output-dir guest|serial|threaded|menu' >&2
    exit 2
fi
evidence=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$evidence/../../.." && pwd)
source_game=$(realpath -- "$1")
out=$(realpath -m -- "$2")
mode=$3
case "$mode" in guest|serial|threaded|menu) ;; *) echo "Unknown mode $mode" >&2; exit 2 ;; esac
[[ -f "$source_game/WorldRal/RALLY.EXE" && -f "$source_game/WorldRal/ROAD.EXE" && -d "$source_game/wrf" ]]
mkdir -- "$out"
mkdir -- "$out/game"
cp -aL --reflink=auto -- "$source_game/WorldRal" "$source_game/wrf" "$out/game/"
chmod -R u+w -- "$out/game/WorldRal"
python=${WRF_TEST_PYTHON:-python3}
drive="$evidence/../2026-12-12-road-driving-speed"
opts=()
unset WRF_TRACE
if [[ $mode == menu ]]; then
    unset WRF_SPRITE_RENDER
    runner="$out/rally"
    bash "$repo/scripts/build_runner.sh" "$runner"
else
    export WRF_SPRITE_RENDER="$mode"
    runner="$out/scotland-parent"
    "${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -pthread -I "$repo/runner" \
        "$drive/scotland_parent.cpp" "$repo"/runner/{protected_mode,real_mode,dos,mz,frontend,audio_output}.cpp \
        -lx86emu -lX11 -lasound -o "$runner"
    opts=(--direct)
fi
sha256sum "$runner" "$out/game/WorldRal/ROAD.EXE" "$drive/scotland-handoff.bin" > "$out/inputs.sha256"
"$python" -B "$drive/verify_drive.py" "${opts[@]}" "$runner" "$out/game" "$out/drive"
