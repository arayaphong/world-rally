#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$root/src
cxx=$(bash "$root/scripts/find_cxx.sh")
"$cxx" -std=c++23 -O2 -Wall -Wextra -Wpedantic -pthread -DHWY_SHARED_DEFINE \
    -I"$src/abi" -I"$src/compat" -I"$src/scenes/common" \
    "$src/host/native_main.cpp" "$src/host/module_loader.cpp" "$src/host/scene_runner.cpp" "$src/host/module_services.cpp" \
    "$src/host/game_files.cpp" "$src/host/native_mixer.cpp" "$src/host/native_frontend.cpp" "$src/host/audio_output.cpp" \
    "$src/scenes/common/simd_blit.cpp" \
    -lX11 -lXext -lasound -lvorbisfile -lhwy -ldl -o "${1:?specify output executable}"
